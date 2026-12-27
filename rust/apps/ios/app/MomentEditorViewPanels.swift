// 编辑器视图面板族（上帝文件拆分第二轮二次拆分自
// MomentEditorView.swift 迁出，纯搬移零行为变更）。
// EditorView 的菜单面板/导出面板整段迁出（extension
// EditorView）+ 背景底表本体 BgSheetView（自持订阅
// 的独立视图，fix_bg_sheet_remove_stale 抽出；派生
// 输入收口 BgSheetMirror，fix_bg_sheet_remove_
// stale_r2 再根治，见下段）。
import Combine
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension EditorView {
    /// 背景底表呈现工位：本体 = BgSheetView（见本
    /// 文件下段）。呈递形态与度量全在本体一处；派
    /// 生输入的收口在 BgSheetMirror（本体 @State-
    /// Object 自持），本工位只做工厂呈递。
    var bgSheet: some View {
        BgSheetView(editor: editor, ui: ui)
    }
}

/// 背景底表派生输入镜像（fix_bg_sheet_remove_
/// stale_r2 根治点）：底表全部状态派生（图片分
/// 支/色点选中/移除区可见性 + derive 记行）只读
/// 本镜像，不再直读 EditorModel 的两值。
///
/// 沿革与定因：0.9.114 派生读点独居宿主 Geometry-
/// Reader 闭包子面、零自有订阅——移除后永不刷新；
/// 0.9.115 抽 BgSheetView 自持 @ObservedObject 后
/// 推进为「迟一拍」——第一次变更派生不呈现、第二
/// 次交互（同值重复发布）才呈现（用户真机实报）。
/// 症状形本身分判断点：若断在渲染段（body 已重演
/// 算而显示陈旧），同值重发布产出的树与前一拍全等、
/// 无可刷新之物，第二次点按不可能治愈；第二次点
/// 按能治愈 ⇒ 第一次发布未被底表派生消费。写点/
/// 模型/宿主链同期 proven 无病（Diag 落值行 →
/// BGAPPLY +7ms），断点收窄在「发布 → 底表派生
/// 消费」一段：经呈现工位转交的 @ObservedObject
/// 失效传递在本宿主位（if 分支 + GeometryReader
/// 闭包 + 宿主 body 高频重演算的视图值反复重建）
/// 不可靠（微观步级机制 inferred，与 [169] 宿主
/// 位失效定界同级）。
///
/// 喂入纪律与宿主背景链 armBgChangeSync 同规（该
/// 链对同两发布者的消费已真机 proven、+7ms 收
/// 敛，且其注释记有 0.9.87「willSet 发射内直读得
/// 旧值」的同族前科）：sink 只置合并门、绝不在发
/// 射内读值；跳下一主轮转以模型现值（已落定）回
/// 填镜像。镜像为本体 @StateObject 自持——消费形
/// 式收口为本仓已验两形态之合（命令式 sink 喂入
/// + 自持对象发布），派生关键路径不再经转交订
/// 阅。镜像初值 = 建表时模型现值（开表前变更由
/// 初值承接、开表后变更由 sink 承接，无窗）。
final class BgSheetMirror: ObservableObject {
    @Published private(set) var bgColor: String?
    @Published private(set) var bgImageFileId: String?
    private var sink: AnyCancellable?
    private var syncPending = false

    init(editor: EditorModel) {
        bgColor = editor.bgColor
        bgImageFileId = editor.bgImageFileId
        sink = Publishers.Merge(
            editor.$bgColor.map { _ in () },
            editor.$bgImageFileId.map { _ in () }
        ).sink { [weak self, weak editor] _ in
            guard let self, let editor,
                  !self.syncPending else { return }
            self.syncPending = true
            DispatchQueue.main.async {
                [weak self, weak editor] in
                guard let self, let editor else {
                    return
                }
                self.syncPending = false
                if self.bgColor != editor.bgColor {
                    self.bgColor = editor.bgColor
                }
                if self.bgImageFileId
                    != editor.bgImageFileId {
                    self.bgImageFileId =
                        editor.bgImageFileId
                }
            }
        }
    }
}

/// 背景底表本体（Web BgSheet 口径）：8 色点 + 移除
/// 行。图片区为原生先行面（feat_bg_image_option 方
/// 案 A：Web 呈现后置、数据面已共享），形态沿本表
/// 行口径扩展，不改 Web 既有色面度量。订阅归属
/// （fix_bg_sheet_remove_stale_r2 再根治）：背景
/// 两值的派生只读自持镜像 mirror（@StateObject，
/// 喂入纪律见 BgSheetMirror）；editor 退为纯引用
/// （落值动作 setBgImage + 预览层 library 的目标，
/// 其发布不再驱动本视图派生）；ui（呈现/选图器/
/// 实测高）与 LangStore（Lang 消费面观察全覆盖口
/// 径）保持自持观察。字号度量与 EditorView 同基
/// （f20 title3 / f13 footnote / f15 subheadline /
/// f11 caption2，逐值同源）。
struct BgSheetView: View {
    let editor: EditorModel
    @ObservedObject var ui: EditorView.EditorUI
    @StateObject private var mirror: BgSheetMirror
    @EnvironmentObject private var langStore: LangStore

    init(editor: EditorModel,
         ui: EditorView.EditorUI) {
        self.editor = editor
        _ui = ObservedObject(wrappedValue: ui)
        _mirror = StateObject(
            wrappedValue: BgSheetMirror(editor: editor))
    }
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

    // 8 列只许真横屏宽面（内宽 ≥436 容 44
    // 色点+12 gap）；竖屏恒 4 列不重叠。形态
    // 派生单点抽静态式，呈现面与景期望共读。
    static func bgColumns(fullViewH: CGFloat,
                          viewW: CGFloat) -> Int {
        fullViewH < 500
            && min(600, viewW - 28) - 40 >= 436
            ? 8 : 4
    }
    var bgColumns: Int {
        Self.bgColumns(fullViewH: ui.fullViewH,
                       viewW: ui.viewW)
    }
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
                count: bgColumns),
                      spacing: 12) {
                ForEach(Self.bgColors, id: \.self) { hex in
                    Button {
                        ui.beginBgClose(
                            apply: true, color: hex)
                    } label: {
                        // 选中态 = 生效态（feat_bg_image_
                        // option）：图在位时图优先、色点
                        // 不显对勾（存储色仍作回落面）。
                        let selected = mirror.bgColor == hex
                            && mirror.bgImageFileId == nil
                        ZStack {
                            Circle()
                                .fill(T.colorOf(hex))
                                .frame(width: 44, height: 44)
                                .overlay(Circle().strokeBorder(
                                    selected
                                        ? T.panelIcon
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
                        (mirror.bgColor == hex
                            && mirror.bgImageFileId == nil)
                        ? [.isButton, .isSelected]
                        : .isButton)
                    .onGeometryChange(for: CGRect.self) {
                        $0.frame(in: .global)
                    } action: { f in
                        let idx = Self.bgColors.firstIndex(of: hex) ?? 0
                        while ui.bgDotFrames.count <= idx {
                            ui.bgDotFrames.append(.zero)
                        }
                        if ui.bgDotFrames[idx] != f { ui.bgDotFrames[idx] = f }
                    }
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
            if let bgFid = mirror.bgImageFileId {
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
                            .foregroundStyle(T.panelIcon)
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
                    .foregroundStyle(T.panelIcon)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(RowPressStyle(radius: 16))
                .padding(.top, 10)
            }
            if mirror.bgColor != nil
                || mirror.bgImageFileId != nil {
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
                            .foregroundStyle(T.glassSubtitle)
                    }
                    .foregroundStyle(T.dangerBright)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(RowPressStyle(radius: 16))
                .onGeometryChange(for: CGRect.self) {
                    $0.frame(in: .global)
                } action: { f in
                    if ui.bgRemoveFrame != f { ui.bgRemoveFrame = f }
                }
                .padding(.top, 10)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 20 + ui.deviceSafeBottom)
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
                : (bgColumns == 8 ? 240 : 300),
            max(0, ui.fullViewH - 28)))
        .overlayCard(radius: Radius.panel)
        .onAppear {
            ui.bgSheetColumns = bgColumns
            DiagLog.shared.log(.info,
                "EDIT bgsheet layout cols=\(bgColumns)"
                + " fullH=\(Int(ui.fullViewH))"
                + " sheetH=\(Int(ui.bgSheetH))")
            logDerive()
            reportBranch()
        }
        .onChange(of: mirror.bgImageFileId) { _ in
            logDerive()
            reportBranch()
        }
        .onChange(of: mirror.bgColor) { _ in
            logDerive()
            reportBranch()
        }
    }

    /// 底表派生决策记行（fix_bg_sheet_remove_stale
    /// 补覆盖，r2 改读镜像）：表开/镜像两值变更各一
    /// 行——派生选了哪支（image = 预览 + 换/移除钮、
    /// add = 选择图片钮）与移除区可见性随行可读；
    /// 模型落值行（EDIT bg image *）之后无本行 =
    /// 派生输入没到（断点在喂入段）、有本行而呈现
    /// 不符 = 渲染段，两段自此可分判。
    private func logDerive() {
        DiagLog.shared.log(.trace,
            "EDIT bgsheet derive fid="
            + (mirror.bgImageFileId ?? "-")
            + " color=" + (mirror.bgColor ?? "-")
            + " branch="
            + (mirror.bgImageFileId != nil
                ? "image" : "add")
            + " removeAll="
            + ((mirror.bgColor != nil
                || mirror.bgImageFileId != nil)
                ? "1" : "0"))
    }

    /// 呈报分支量测通道（r2 新增，非 @Published 回
    /// 写、与 menuPanelFrame 同纪律）：把本视图最近
    /// 一次完成更新后所呈的分支写入 EditorUI 通道，
    /// 供自检驱动 editor.bgSheet 面直读——通道只由
    /// 本视图的 onAppear/镜像变更钩子推进，派生没跑
    /// 则通道恒停旧值，驱动据此分判「派生未达」与
    /// 「呈现未随」（后者通道已翻而真机目检不符）。
    private func reportBranch() {
        ui.bgSheetPresentedBranch =
            mirror.bgImageFileId != nil
                ? "image" : "add"
    }
}

extension EditorView {

    /// 菜单/导出面板锚位单点：认钮在编辑
    /// ZStack 命名系的实测帧——面板顶 = 钮
    /// 底+6、右缘与钮右缘齐，insets 不入公
    /// 式。旧式认 window 帧减根探针 insets，
    /// 两量分属根树与编辑承载树，整页原点
    /// 上移时面板随 ZStack 移一次、公式认
    /// 已移钮帧再移一次（2026-12-27 真机
    /// 横屏菜单多移约 36pt 定因）。帧未量
    /// 得回落 59/16（inline 钮底 7+46+6）。
    var menuPanelTopPad: CGFloat {
        guard let f = ui.moreBtnLocalFrame else {
            return 59
        }
        return max(0, f.maxY + 6)
    }
    var menuPanelTrailingPad: CGFloat {
        guard let f = ui.moreBtnLocalFrame,
              ui.viewW > 0 else { return 16 }
        return max(16, ui.viewW - f.maxX)
    }

    // ••• 面板（Web .editor-menu-panel 度量：宽 246、radius
    // 22、浮层 overlay 档、行高 50、图标 accent）。条目 =
    // Web 六项口径、无分隔线（双栏开关仅宽屏显示，
    // iPhone 竖屏同 Web 的 display:none 不呈现；删除
    // 备忘项与分隔线已按用户 2026-11-26 裁定移除）。
    /// 菜单项数派生（锁定批三）：撤销/重做/查
    /// 找/附件/导出/锁定/背景恒 7 项，双栏行
    /// 在场 +1——首帧估高认本派生，不再写死
    /// 322/372（锁定行入列后旧值少算一项，
    /// 首帧裁切后跳高）。双栏判据与行呈现同
    /// 谓词同尺寸。
    var menuItemCount: Int {
        // 批二：已锁定多「立即锁定」一行。
        7 + (editor.locked ? 1 : 0)
            + (duoChrome.twoPaneVisibleNow(
                CGSize(width: ui.viewW,
                       height: ui.viewH)) ? 1 : 0)
    }
    /// 首帧估高 = 内距 14 + 项数 × 50 行高 +
    /// 项间距 8（附件/背景行上距 4×2）。
    var menuInitialH: CGFloat {
        14 + CGFloat(menuItemCount) * 50 + 8
    }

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
                    if duoChrome.twoPaneVisibleNow(
                        CGSize(width: ui.viewW,
                               height: ui.viewH)) {
                        twoPaneRow
                    }
                    menuItem(icon: Icons.arrowUturnBackward,
                             title: Lang.t("menu.undo"),
                             sub: Lang.t("menu.undo_sub"),
                             dimmed: !editor.canUndo) {
                        editor.undo()
                    }
                    menuItem(icon: Icons.arrowUturnForward,
                             title: Lang.t("menu.redo"),
                             sub: Lang.t("menu.redo_sub"),
                             dimmed: !editor.canRedo) {
                        editor.redo()
                    }
                    // 附件行上距 4（Web layers.rs 内联
                    // margin-top:4px，J2-F06）。
                    menuItem(icon: Icons.magnifyingglass,
                             title: Lang.t("editor.find")) {
                        ui.showMenu = false
                        ui.showFind = true
                    }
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
                             sub: ui.lockVerifying
                                 ? Lang.t(
                                     "lock.verifying")
                                 : Lang.t(
                                     "menu.export_sub"),
                             chevron: true,
                             dimmed: ui.lockVerifying) {
                        // 导出/分享先验证（锁定篇，
                        // 批二）：30s 内会话解锁/60s
                        // 票据免二次，否则验证过才进
                        // 导出面板（分享卡同在面板
                        // 内、同一守卫覆盖）；验证中
                        // 行禁用、失败菜单保留重试。
                        guard !ui.lockVerifying
                        else { return }
                        if editor.locked {
                            ui.lockVerifying = true
                            Task { @MainActor in
                                let ok =
                                    await NoteLockSession
                                    .shared
                                    .verifyForExport(
                                        memos: [editor
                                            .liveItem],
                                        src: "editor-export")
                                ui.lockVerifying = false
                                if ok {
                                    ui.showExport = true
                                }
                            }
                        } else {
                            ui.showExport = true
                        }
                    }
                    noteLockMenuRow
                    // 背景行上距 4 + 图标紫（Web
                    // layers.rs 内联 margin-top:4px、
                    // palette stroke --color-purple，
                    // J2-F07/F08）。
                    menuItem(icon: Icons.paintpalette,
                             title: Lang.t("menu.bg"),
                             sub: Lang.t("menu.bg_sub"),
                             chevron: true,
                             iconColor: T.panelIconPurple) {
                        ui.showMenu = false
                        // 进场从出场态起播（Web sheet-wrap
                        // 首帧 is-closing 的等价处理）。
                        ui.bgClosing = true
                        ui.showBgSheet = true
                    }
                    .padding(.top, 4)
                    // 背景行帧量测（自检真点通道）。
                    .modifier(FrameMeasure {
                        ui.bgRowFrame = $0
                    })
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
                // 首帧估高认 menuInitialH 项数派生
                // （锁定批三，实测回写后认实测）。
                .frame(height: min(
                    ui.menuPanelH > 0
                        ? ui.menuPanelH
                        : menuInitialH,
                    max(200, ui.fullViewH
                        - menuPanelTopPad - 8)))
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
                .padding(.top, menuPanelTopPad)
                .padding(.trailing,
                         menuPanelTrailingPad)
                .transition(.opacity)
            }
        }
        // 菜单 ↔ 导出面板切换（M14）：同浮层淡入切换。
        .animation(.easeInOut(duration: 0.18),
                   value: ui.showExport)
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
                    .foregroundStyle(danger ? T.panelIconDanger
                                     : (iconColor ?? T.panelIcon))
                    .frame(width: 24, height: 24)
                    // 图标纯装饰（过渡优化批三统
                    // 一）：菜单行语义认标题+副文，
                    // 锁形分态不入 VO 树复述。
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(FontFactory.font(size: f15, weight: .bold))
                        .tracking(-0.1)
                        .foregroundStyle(danger ? T.panelIconDanger
                                         : T.textMain)
                    if let sub {
                        Text(sub)
                            .font(FontFactory.font(size: f11, weight: .regular))
                            .foregroundStyle(T.glassSubtitle)
                    }
                }
                Spacer()
                if chevron {
                    RowChevron()
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
            // 禁用档 0.45（线 AT）：0.3 深色约 1.4:1 不可辨，0.45 与常态仍分档。
            .opacity(dimmed ? 0.45 : 1)
        }
        .buttonStyle(RowPressStyle(radius: 17))
        // 置灰项仍可点（Web .dis 口径：点按关菜单、
        // 动作自身 no-op）——原先 .disabled 连关菜单
        // 都吞掉（线 2 #17）。
    }

}

extension EditorView {
    /// 行内原子子编辑面板（除表格外全型）：标题
    /// 认原子型、逐型 chip、正文多行编辑、取消/
    /// 保存双钮；草稿清空语义见 commit 单点。
    /// 面板/按钮行帧探针（线H）：window 系帧回
    /// 写模型通道，景断言按钮底 ≤ 面板底−边距。
    func atomEditPanel(maxH: CGFloat)
        -> some View {
        // 按钮行钉底（线H）：滚动区只含标题/chip/URL/
        // 正文框，限高时滚动区收缩、双钮恒在框内。
        VStack(alignment: .leading, spacing: 10) {
        ScrollView(.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 10) {
            Text(Lang.t(
                editor.atomEdit?.type == "footnote"
                ? "slash.footnote"
                : editor.atomEdit?.markKind.isEmpty
                    == false
                ? "slash.\(editor.atomEdit?.type ?? "bold")"
                : BlockState.atomTitleKey([
                    "type": editor.atomEdit?.type
                        ?? "quote",
                    "attrs": ["level":
                        editor.atomEdit?.level ?? 2],
                ])))
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.textMain)
            // 逐型 chip 行：callout 变体 / heading
            // 级别 / todo 勾选 / numbered 起始号
            // 步进；媒体/divider 无 chip，草稿即
            // 说明/装饰字。
            if editor.atomEdit?.type == "callout" {
                atomChipRow(
                    ["note", "tip", "warning",
                     "important", "caution"].map {
                        ($0, Lang.t("callout.\($0)"))
                    },
                    selected: editor.atomEdit?.variant
                        ?? "note") { v in
                    editor.atomEdit?.variant = v
                }
            }
            if editor.atomEdit?.type == "heading" {
                atomChipRow(
                    [1, 2, 3].map {
                        ("\($0)", "H\($0)")
                    },
                    selected: "\(editor.atomEdit?.level ?? 2)") { v in
                    editor.atomEdit?.level = Int(v) ?? 2
                }
            }
            if editor.atomEdit?.type == "todo" {
                atomChipRow(
                    [("0", Lang.t("slash.todo")),
                     ("1", "\u{2713} "
                        + Lang.t("slash.todo"))],
                    selected: editor.atomEdit?.checked
                        == true ? "1" : "0") { v in
                    editor.atomEdit?.checked = v == "1"
                }
            }
            if editor.atomEdit?.type == "codeBlock" {
                // 语言 chip（I2）：无语言 + core 集序
                // 镜像 + 集外当前值承接，横滚不挤正文。
                let cur = editor.atomEdit?.lang ?? ""
                let langs: [String] = [""] + (cur.isEmpty
                    || BlockState.codeLangChips
                        .contains(cur)
                    ? [] : [cur])
                    + BlockState.codeLangChips
                ScrollView(.horizontal,
                           showsIndicators: false) {
                    atomChipRow(
                        langs.map {
                            ($0, $0.isEmpty
                                ? Lang.t(
                                    "editor.code_lang_none")
                                : $0)
                        },
                        selected: cur) { v in
                        editor.atomEdit?.lang = v
                    }
                }
            }
            if editor.atomEdit?.type
                == "numbered-list" {
                HStack(spacing: 6) {
                    atomChipRow(
                        [("-1", "-"), ("1", "+")],
                        selected: "") { v in
                        let cur = editor.atomEdit?.start
                            ?? 1
                        editor.atomEdit?.start = max(
                            1, cur + (Int(v) ?? 0))
                    }
                    Text("\(editor.atomEdit?.start ?? 1).")
                        .font(FontFactory.font(
                            size: f13, weight: .bold))
                        .foregroundStyle(T.textMain)
                }
            }
            if editor.atomEdit?.type == "link" {
                TextField("", text: Binding(
                    get: { editor.atomEdit?.url ?? "" },
                    set: { editor.atomEdit?.url = $0 }),
                    prompt: Text("https://")
                        .foregroundStyle(T.glassSubtitle))
                    .font(FontFactory.font(
                        size: f13, weight: .regular,
                        mono: true))
                    .padding(.horizontal, 10)
                    .frame(minHeight: 40)
                    .background(T.fillSubtle,
                        in: RoundedRectangle(
                            cornerRadius: 10))
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 10)
                            .strokeBorder(
                                T.borderSoft,
                                lineWidth: 1)
                    }
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(
                        .never)
            }
            TextEditor(text: Binding(
                get: { editor.atomEdit?.draft ?? "" },
                set: { v in
                    // 短代码单行门（输入面）：换行
                    // 折空格，不进多行草稿。
                    editor.atomEdit?.draft =
                        editor.atomEdit?.type
                            == "codeBlock"
                            || editor.atomEdit?.type
                                == "formula"
                            || editor.atomEdit?.type
                                == "mathBlock"
                        ? v.replacingOccurrences(
                                of: "\r\n", with: " ")
                            .replacingOccurrences(
                                of: "\n", with: " ")
                            .replacingOccurrences(
                                of: "\r", with: " ")
                        : v
                }))
                .font(FontFactory.font(
                    size: ["codeBlock", "formula",
                           "mathBlock"].contains(
                            editor.atomEdit?.type ?? "")
                        ? f13 : f14,
                    weight: .regular,
                    mono: ["codeBlock", "formula",
                           "mathBlock"].contains(
                            editor.atomEdit?.type ?? "")))
                // 正文框定高 96（线H）：防弹性撑高顶按钮出框。
                .frame(height: 96)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(T.fillSubtle,
                            in: RoundedRectangle(
                                cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(T.borderSoft,
                                      lineWidth: 1)
                }
                .scrollContentBackground(.hidden)
                .focused($atomDraftFocused)
        }
        // 内容自然高+按钮账（44+10+24）回写 atomPanelH。
        .onGeometryChange(for: CGFloat.self) {
            $0.size.height
        } action: { newH in
            let total = newH + 78
            if abs(total - ui.atomPanelH) > 0.5 {
                ui.atomPanelH = total
            }
        }
        }
            HStack(spacing: 8) {
                Spacer()
                Button(Lang.t("action.cancel")) {
                    editor.closePanel(
                        restore: .snapshot,
                        via: "atom-cancel")
                    DiagLog.shared.log(.info,
                        "EDIT atom edit cancel")
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.textMain)
                .padding(.horizontal, 14)
                .frame(minWidth: 76, minHeight: 44)
                .dialogButtonGlass()
                .background { panelCancelFrameProbe }
                Button(Lang.t("action.save")) {
                    editor.commitAtomEdit()
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.onAccent)
                .padding(.horizontal, 14)
                .frame(minWidth: 76, minHeight: 44)
                .dialogButtonGlass(tint: T.accent)
                .background { panelSaveFrameProbe }
            }
            .background { panelBtnFrameProbe }
        }
        .padding(12)
        // 帧高 = min(所需高 atomPanelH， maxH)，
        // 超限滚动区收缩、按钮钉底不溢（线H）。
        .frame(height: min(
            ui.atomPanelH > 0
                ? ui.atomPanelH : atomEstimateH(), maxH))
        .overlayCard()
        .background { panelFrameProbe }
        .onAppear {
            atomDraftFocused = true
            DiagLog.shared.log(.info,
                "EDIT atom panel layout type="
                + (editor.atomEdit?.type ?? "-")
                + " maxH=\(Int(maxH))"
                + " contentH=\(Int(ui.atomPanelH))")
        }
    }

}
// 页内查找轻量版（2026-12-26 裁定，大纲登记
// 下批）：临时呈现层，不写正文、不碰选区机制；
// 匹配认块可见文本（卡块内文本可定位到卡，
// 原子内不可见文本不命中），大小写/全半角
// 折叠与首页搜索同口径；跳转滚动定位、光标
// 不强制移动，关闭清高亮目标。
import Foundation
import SwiftUI

extension EditorView {
    /// 命中块 id 集（按块序，块内多次只计块，
    /// 命中数口径 = 命中块数）。
    var findMatches: [String] {
        let q = ui.findQuery.folding(
            options: [.caseInsensitive,
                      .widthInsensitive],
            locale: nil)
        guard !q.isEmpty else { return [] }
        return editor.blocks.compactMap { b in
            let text = EditorModel.plainText(of: b)
                .folding(
                    options: [.caseInsensitive,
                              .widthInsensitive],
                    locale: nil)
            return text.contains(q) ? b.id : nil
        }
    }
    func findStep(_ delta: Int) {
        let matches = findMatches
        guard !matches.isEmpty else { return }
        ui.findIndex = (ui.findIndex + delta
            + matches.count) % matches.count
        ui.findTargetKey = matches[ui.findIndex]
        DiagLog.shared.log(.info,
            "EDIT find step n=\(ui.findIndex + 1)"
            + "/\(matches.count) src=editor-find")
    }
    @ViewBuilder var findBar: some View {
        if ui.showFind {
            HStack(spacing: 8) {
                Image(systemName: Icons.magnifyingglass)
                    .iconToken(.glyph, color: T.panelGlyphMuted)
                TextField(Lang.t("editor.find"),
                          text: $ui.findQuery)
                    .onChange(of: ui.findQuery) { _ in
                        ui.findIndex = 0
                        ui.findTargetKey =
                            findMatches.first
                    }
                    .accessibilityLabel(
                        Lang.t("editor.find"))
                Text(Lang.tf("editor.find_count", [
                    "n": "\(findMatches.isEmpty ? 0 : ui.findIndex + 1)",
                    "m": "\(findMatches.count)"]))
                    .foregroundStyle(T.textSecondary)
                Button {
                    findStep(-1)
                } label: {
                    Image(systemName: Icons.chevronUp)
                        .iconToken(.glyph, color: T.panelGlyphMuted)
                }
                .accessibilityLabel(
                    Lang.t("editor.find_prev"))
                Button {
                    findStep(1)
                } label: {
                    Image(systemName: Icons.chevronDown)
                        .iconToken(.glyph, color: T.panelGlyphMuted)
                }
                .accessibilityLabel(
                    Lang.t("editor.find_next"))
                Button {
                    ui.showFind = false
                    ui.findTargetKey = nil
                } label: {
                    Image(systemName: Icons.xmark)
                        .iconToken(.glyph, color: T.panelGlyphMuted)
                }
                .accessibilityLabel(
                    Lang.t("editor.find_close"))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .glassCard(radius: Radius.panel)
            .padding(.horizontal, 16)
            .padding(.bottom, ui.kbPad + 12)
            .frame(maxHeight: .infinity,
                   alignment: .bottom)
        }
    }
}

extension EditorView {
    /// 命中块 → 行单元键（游程锚块口径）。
    func findUnitKey(_ blockId: String) -> String? {
        for unit in rowUnits(for: editor.blocks) {
            switch unit {
            case .run(let blocks)
                where blocks.contains(where: {
                    $0.id == blockId
                }):
                return unit.key
            case .listRun(let host)
                where host.id == blockId:
                return unit.key
            case .single(let block)
                where block.id == blockId:
                return unit.key
            default:
                continue
            }
        }
        return nil
    }
}

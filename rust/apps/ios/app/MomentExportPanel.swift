// ── 导出面板（线 AS 自 MomentEditorViewPanels
// 迁出）：三行入口 Markdown/HTML/PDF；MD 与
// HTML 点按呈现系统 sheet 子面板（形态/压缩
// 选项，系统 Form + 分段 Picker，不自绘弹窗
// 壳）；PDF 直出恒原图保真。
import SwiftUI
import UIKit

extension EditorView {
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
                        .frame(width: 46 * duoChrome.chromeScale,
                                       height: 46 * duoChrome.chromeScale)
                        .glassControl(radius: Radius.pill)
                }
                // P-06：图标返回钮补无障碍标签。
                .accessibilityLabel(
                    Lang.t("export.back_aria"))
                // 返回钮帧量测（自检真点通道）。
                .modifier(FrameMeasure {
                    ui.exportBackFrame = $0
                })
                Text(Lang.t("export.title"))
                    .font(FontFactory.font(size: f15, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .frame(maxWidth: .infinity)
                Color.clear.frame(width: 46 * duoChrome.chromeScale,
                                       height: 46 * duoChrome.chromeScale)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 5)
            .frame(minHeight: 46 * duoChrome.chromeScale)
            .overlay(alignment: .bottom) {
                Rectangle().fill(T.glassBorder)
                    .frame(height: 0.5)
            }
            // 选项列（Web .export-choices 口径，J2-F10）：行间 gap 3、列首顶距 6。
            // 线 AS：MD/资产包合并入口，点按呈现
            // 系统 sheet 子面板（形态/压缩选项）。
            VStack(spacing: 3) {
                exportChoice(badge: "MD", label: "Markdown",
                             detail: Lang.t("export.md_detail")) {
                    ui.exportMdFormBundle =
                        ui.exportMdRecommendBundle
                    ui.exportMdFormUser = false
                    ui.exportSheetKind = 1
                }
                exportChoice(badge: "<>", label: "HTML",
                             detail: Lang.t("export.html_detail")) {
                    ui.exportSheetKind = 2
                }
                exportChoice(badge: "PDF", label: "PDF",
                             detail: Lang.t("export.pdf_detail"),
                             chevron: false) {
                    ui.showMenu = false; ui.showExport = false
                    // 可视化进度（线 BP）：进行中条先
                    // 行，完成态顶替；失败由
                    // exportPDF 内 showError 顶替。
                    FailToast.shared.showProgress(
                        Lang.t("export.exporting"))
                    editor.exportPDF { url in
                        if let url {
                            FailToast.shared.showSuccess(
                                Lang.t("export.done_pdf"))
                            ui.shareURL = url
                        }
                    }
                }
                // 内容卡通道（2026-12-26）：与文件
                // 三格式并列，图片卡+文本双载社交
                // 拉起（干净卡图+标题/摘要/来源预
                // 填，图片失败回落纯文本）；文件不
                // 变。徽章认图标（Web 同行 export
                // 图标同口径）：CARD 四字入 f34 徽
                // 章盒截断成 C…（真机红圈），图标
                // 与 MD/HTML/PDF 同盒同宽、五语无
                // 字长面。
                exportChoice(
                    badgeIcon: Icons.squareAndArrowUp,
                    label: Lang.t("export.card"),
                    detail: Lang.t(
                        "export.card_detail"),
                    chevron: false) {
                    ui.showMenu = false
                    ui.showExport = false
                    let title = editor.title
                        .trimmingCharacters(
                            in: .whitespacesAndNewlines)
                    let resolved = title.isEmpty
                        ? Lang.t("editor.untitled")
                        : title
                    let blockTexts = editor.blocks.map {
                        EditorModel.plainText(of: $0)
                    }
                    let excerpt = ShareCardCore.excerpt(
                        from: blockTexts)
                    let sections = ShareCardCore
                        .cardSections(
                            from: blockTexts,
                            title: resolved)
                    let source = Lang.t("share.source")
                    let text = ShareCardCore.prefill(
                        title: resolved,
                        excerpt: excerpt,
                        source: source)
                    // 图片卡生成（干净原生渲染）：
                    // 进行中条先行，完成/失败均呈分享
                    // 面——失败 image=nil 回落纯文本，
                    // 不阻断。卡图先置位、标题后置位
                    // 触发 sheet，防双载竞态丢图。
                    FailToast.shared.showProgress(
                        Lang.t("export.exporting"))
                    editor.shareCardImage(
                        title: resolved,
                        summary: sections.summary,
                        body: sections.body,
                        source: source) { image in
                        FailToast.shared.showSuccess(
                            Lang.t("export.done"))
                        ui.shareCardImage = image
                        ui.shareCardText = text
                        ui.shareCardTitle = resolved
                    }
                }
            }
            .padding(.top, 6)
            // 尾注（Web .export-note 口径，J2-F14）：10px/行高 1.45、外层 margin 5/4/2、内层
            // padding 9/5/2、顶线挂内层顶缘；文案为 iOS 口径改写（Web 原文是浏览器打印口径、
            // 不适用，已登记改判）。
            Text(Lang.t("export.pdf_file_note"))
                .font(FontFactory.font(size: f10, weight: .regular))
                .lineSpacing(f10 * 0.45)
                .foregroundStyle(T.glassSubtitle)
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
        .onAppear { ui.exportMdRecommendBundle = ExportMarkdown.recommendBundle(editor: editor) }
        .frame(width: 246, height: min(
            ui.exportPanelH > 0 ? ui.exportPanelH : 300,
            max(160, ui.fullViewH
            - menuPanelTopPad - 8)))
        .overlayCard()
        .padding(.top, menuPanelTopPad)
        .padding(.trailing, menuPanelTrailingPad)
        .sheet(isPresented: Binding(
            get: { ui.exportSheetKind > 0 },
            set: { if !$0 { ui.exportSheetKind = 0 } })
        ) {
            exportOptionsSheet
        }
    }

    /// 子面板（系统 sheet）：MD 形态组 + 压缩
    /// 组；HTML 仅压缩组。编辑页与多选共用
    /// ExportOptionsSheet 单点（线 BA 层级重
    /// 排：组标题/分段/一行说明，主操作实心）。
    var exportOptionsSheet: some View {
        ExportOptionsSheet(
            isMarkdown: ui.exportSheetKind == 1,
            formBundle: Binding(
                get: { ui.exportMdFormBundle },
                set: {
                    ui.exportMdFormBundle = $0
                    ui.exportMdFormUser = true
                }),
            recommendBundle:
                ui.exportMdRecommendBundle,
            fonts: ExportSheetFonts(
                detail: f11, label: f12,
                title: f13, seg: f14, button: f17),
            contentH: $ui.exportSheetH,
            stamp: $ui.exportOptsStamp,
            onExport: { exportSheetGo() },
            onCancel: { ui.exportSheetKind = 0 })
    }

    func exportSheetGo() {
        if ui.exportSheetKind == 1 {
            DiagLog.shared.log(.info,
                "导出形态 form="
                + (ui.exportMdFormBundle
                    ? "bundle" : "single")
                + " src="
                + (ui.exportMdFormUser
                    ? "user" : "default")
                + " \(ExportImagePrefs.diagFace)"
                + " src=export")
            let bundle = ui.exportMdFormBundle
            ui.exportSheetKind = 0
            // 可视化进度（线 BP）：进行中条先行、
            // 生成延后一拍（同步生成同拍直跑会占
            // 主线程、条无从上屏）；完成态顶替，
            // 失败（nil）给失败条（原静默无反馈）。
            FailToast.shared.showProgress(
                Lang.t("export.exporting"))
            DispatchQueue.main.async { [self] in
                let url = editor.exportFile(
                    format: bundle
                        ? "md-bundle" : "md")
                if url != nil {
                    FailToast.shared.showSuccess(
                        Lang.t("export.done"))
                } else {
                    FailToast.shared.showError(
                        Lang.t("export.failed"))
                }
                // 子面板退场后再呈分享 sheet（同拍
                // 双 sheet 呈现会被系统吞掉）。
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.4) {
                    shareExported(url)
                }
            }
        } else if ui.exportSheetKind == 2 {
            DiagLog.shared.log(.info,
                "导出形态 form=html"
                + " \(ExportImagePrefs.diagFace)"
                + " src=export")
            ui.exportSheetKind = 0
            ui.showMenu = false
            ui.showExport = false
            FailToast.shared.showProgress(
                Lang.t("export.exporting"))
            editor.exportHTMLShare {
                url, title, image in
                ui.sharePreviewTitle = title
                ui.sharePreviewImage = image
                if let url {
                    FailToast.shared.showSuccess(
                        Lang.t("export.done_html"))
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.4) {
                        ui.shareURL = url
                    }
                } else {
                    FailToast.shared.showError(
                        Lang.t("export.failed"))
                }
            }
        }
    }

    func shareExported(_ url: URL?) {
        ui.showMenu = false
        ui.showExport = false
        if let url { ui.shareURL = url }
    }

    func exportChoice(badge: String = "",
                      badgeIcon: String? = nil,
                      label: String,
                              detail: String,
                              chevron: Bool = true,
                              action: @escaping () -> Void)
        -> some View {
        Button(action: action) {
            // 行度量（Web panels.css 最终级联口径）：
            // min-height 54、padding 6/9、radius 14；徽
            // 章玻璃控件胶囊底（线 BT：BA 反色块与玻
            // 璃调性不搭，改 glassTag 控件面+
            // textMain 字，与同面板返回钮同族，深浅
            // 对比 17.4/13.7）、字体族 inherit、11
            // （PDF 小徽章 9）、tracking -0.2；label
            // 14/650、detail 11 主色（玻璃面小字提对
            // 比，层级认字号与字重）；chevron 19 面
            // 板弱字形色 + 左距 4（J2-F11/F12/F13）。
            HStack(spacing: 11) {
                Group {
                    if let badgeIcon {
                        Image(systemName: badgeIcon)
                            .font(FontFactory.font(
                                size: f15, weight: .bold))
                    } else {
                        Text(badge)
                            .font(FontFactory.font(
                                size: badge == "PDF"
                                    ? f9 : f11,
                                weight: .bold))
                            .tracking(-0.2)
                            .lineLimit(1)
                    }
                }
                    .foregroundStyle(T.textMain)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .glassTag(radius: Radius.pill)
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
                        .foregroundStyle(T.textMain)
                }
                Spacer()
                if chevron {
                    Text("›")
                        .font(FontFactory.font(size: f19, weight: .regular))
                        .foregroundStyle(T.glassLabel)
                        .padding(.leading, 4)
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle(radius: 14))
    }
}

// ── 导出选项子面板（线 BA 层级重排单点，
// 线 BT 调性对齐）：编辑页与多选共用。每组
// 只留一行说明（形态说明+大文件提示合并、
// 档位+格式+作用范围合并），组内无
// hairline、间距分组；选中段强调淡染+粗
// 体；导出认弹窗主钮玻璃族、取消文字钮；
// sheet 底认浮层玻璃族；高认内容实测贴合。
struct ExportSheetFonts {
    let detail: CGFloat
    let label: CGFloat
    let title: CGFloat
    let seg: CGFloat
    let button: CGFloat
}

struct ExportOptionsSheet: View {
    let isMarkdown: Bool
    @Binding var formBundle: Bool
    let recommendBundle: Bool
    let fonts: ExportSheetFonts
    // 内容高与重绘戳认宿主状态对象（工具链
    // 状态禁区：状态单源在 EditorUI /
    // MultiSelectState，戳变驱动说明行重算）。
    @Binding var contentH: CGFloat
    @Binding var stamp: Int
    let onExport: () -> Void
    let onCancel: () -> Void

    @EnvironmentObject private var langStore: LangStore

    private var tier: ExportImageTier {
        ExportImagePrefs.tier
    }
    private var format: ExportImageFormat {
        ExportImagePrefs.format
    }

    /// 形态组一行说明：当前形态一句，大文件
    /// 提示并入同行尾注。
    private var formDetail: String {
        var s = Lang.t(formBundle
            ? "export.form_bundle_detail"
            : "export.form_single_detail")
        if recommendBundle {
            s += " · " + Lang.t("export.large_guide")
        }
        return s
    }

    /// 压缩组一行说明：档位说明+格式说明+
    /// 作用范围按选中态动态拼。
    private var compressDetail: String {
        var s = Lang.t(tier.detailKey)
        if tier != .off && format == .webp {
            s += " · "
                + Lang.t("export.format_webp_note")
        }
        s += " · " + Lang.t("export.compress_scope")
        return s
    }

    private var detentH: CGFloat {
        let base = contentH > 0
            ? contentH + 68
            : (isMarkdown ? 540 : 420)
        return min(max(base, 330), 660)
    }

    var body: some View {
        NavigationStack {
            ScrollView(.vertical,
                       showsIndicators: false) {
                VStack(spacing: 14) {
                    if isMarkdown { formSection }
                    compressSection
                    Button {
                        onExport()
                    } label: {
                        Text(Lang.t("export.go"))
                            .font(FontFactory.font(
                                size: fonts.button,
                                weight: .bold))
                            .foregroundStyle(T.onAccent)
                            .frame(maxWidth: .infinity,
                                   minHeight: 44)
                    }
                    // 主钮认应用弹窗主钮族（线 BT：
                    // dialogButtonGlass accent tint，与
                    // 原子保存/备份确认同族，退系统
                    // borderedProminent 亮蓝块）。
                    .dialogButtonGlass(tint: T.accent)
                }
                .padding(16)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .onGeometryChange(
                    for: CGFloat.self
                ) { proxy in
                    proxy.size.height
                } action: { newH in
                    if abs(newH - contentH) > 2 {
                        contentH = newH
                    }
                }
            }
            .navigationTitle(Lang.t(
                isMarkdown
                    ? "export.md" : "export.html"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(
                    placement: .cancellationAction) {
                    Button {
                        onCancel()
                    } label: {
                        Text(Lang.t("action.cancel"))
                            .foregroundStyle(
                                T.textSecondary)
                    }
                }
            }
        }
        .presentationDetents(
            [.height(detentH), .large])
        .presentationDragIndicator(.visible)
        // sheet 底认浮层玻璃族（线 BT：退 T.bg
        // 纯黑/平灰实底，经 overlayCard 玻璃栈
        // 单点呈现，深浅同谓词）。
        .presentationBackground {
            Color.clear.overlayCard(radius: 0)
        }
    }

    private var formSection: some View {
        section(title: Lang.t("export.form_title"),
                detail: formDetail) {
            ExportSegmented(
                title: Lang.t("export.form_title"),
                options: [
                    (false,
                     Lang.t("export.form_single")),
                    (true,
                     Lang.t("export.form_bundle")),
                ],
                selection: $formBundle,
                fontSize: fonts.seg)
        }
    }

    private var compressSection: some View {
        section(title: Lang.t("export.compress"),
                detail: compressDetail) {
            VStack(alignment: .leading,
                   spacing: 10) {
                ExportSegmented(
                    title: Lang.t("export.compress"),
                    options: ExportImageTier
                        .allCases.map {
                            ($0, Lang.t($0.labelKey))
                        },
                    selection: Binding(
                        get: { tier },
                        set: {
                            ExportImagePrefs
                                .setTier($0)
                            stamp += 1
                        }),
                    fontSize: fonts.seg)
                Text(Lang.t("export.compress_format"))
                    .font(FontFactory.font(
                        size: fonts.label,
                        weight: .bold))
                    .foregroundStyle(T.textSecondary)
                ExportSegmented(
                    title: Lang.t(
                        "export.compress_format"),
                    options: ExportImageFormat
                        .allCases.map {
                            ($0, $0.label)
                        },
                    selection: Binding(
                        get: { format },
                        set: {
                            ExportImagePrefs
                                .format = $0
                            stamp += 1
                        }),
                    fontSize: fonts.seg,
                    disabled: tier == .off)
            }
        }
    }

    private func section(
        title: String, detail: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(FontFactory.font(
                    size: fonts.title, weight: .bold))
                .foregroundStyle(T.textMain)
                .accessibilityAddTraits(.isHeader)
            content()
            Text(detail)
                .font(FontFactory.font(
                    size: fonts.detail, weight: .regular))
                .foregroundStyle(T.textSecondary)
                .lineLimit(2)
                .fixedSize(horizontal: false,
                           vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity,
               alignment: .leading)
        .background(
            T.contentBg,
            in: RoundedRectangle(
                cornerRadius: Radius.panelS))
        .overlay {
            RoundedRectangle(
                cornerRadius: Radius.panelS)
                .stroke(T.borderSoft, lineWidth: 0.5)
        }
    }
}

/// 分段选择（线 BT 调性对齐，Web .seg-btn
/// 同语言）：轨道玻璃边框+强填充，选中段
/// accent 16% 淡染底+35% 强调边+强调字
/// （glassLabelAccent，深浅对比 5.74/4.79
/// ≥4.5）+粗体，未选主色常规字重；退 BA
/// 反色块（纯白/纯黑块与玻璃调性不搭）。
/// 命中区恒 ≥44。
struct ExportSegmented<Value: Hashable>: View {
    let title: String
    let options: [(Value, String)]
    @Binding var selection: Value
    let fontSize: CGFloat
    var disabled = false

    var body: some View {
        HStack(spacing: 3) {
            ForEach(options, id: \.0) { opt in
                let selected = opt.0 == selection
                Button {
                    selection = opt.0
                } label: {
                    Text(opt.1)
                        .font(FontFactory.font(
                            size: fontSize,
                            weight: selected
                                ? .bold : .regular))
                        .foregroundStyle(selected
                            ? T.glassLabelAccent
                            : T.textMain)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity,
                               minHeight: 44)
                        .background(
                            selected
                                ? T.accent.opacity(0.16)
                                : Color.clear,
                            in: RoundedRectangle(
                                cornerRadius:
                                    Radius.controlS))
                        .overlay {
                            if selected {
                                RoundedRectangle(
                                    cornerRadius:
                                        Radius.controlS)
                                    .stroke(
                                        T.accent
                                            .opacity(0.35),
                                        lineWidth: 0.5)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(opt.1)
                .accessibilityAddTraits(
                    selected ? .isSelected : [])
            }
        }
        .padding(3)
        .background(
            T.fillHoverStrong,
            in: RoundedRectangle(
                cornerRadius: Radius.concentric(
                    outer: Radius.controlS,
                    inset: -3)))
        .overlay {
            RoundedRectangle(
                cornerRadius: Radius.concentric(
                    outer: Radius.controlS,
                    inset: -3))
                .stroke(T.glassBorder,
                        lineWidth: 0.5)
        }
        .opacity(disabled ? 0.45 : 1)
        .disabled(disabled)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }
}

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
                    editor.exportPDF { url in
                        if let url { ui.shareURL = url }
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
            max(160, ui.fullViewH - 67)))
        .overlayCard()
        .padding(.top, 59)
        .padding(.trailing, 16)
        .sheet(isPresented: Binding(
            get: { ui.exportSheetKind > 0 },
            set: { if !$0 { ui.exportSheetKind = 0 } })
        ) {
            exportOptionsSheet
        }
    }

    /// 子面板（系统 sheet + Form）：MD 形态段 +
    /// 压缩段；HTML 仅压缩段。档位/格式写偏好
    /// 单源（ExportImagePrefs），切换即落盘。
    var exportOptionsSheet: some View {
        NavigationStack {
            Form {
                if ui.exportSheetKind == 1 {
                    Group {
                    Text(Lang.t("export.form_title"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        Picker(
                            Lang.t("export.form_title"),
                            selection: Binding(
                                get: { ui.exportMdFormBundle },
                                set: {
                                    ui.exportMdFormBundle = $0
                                    ui.exportMdFormUser = true
                                })
                        ) {
                            Text(Lang.t("export.form_single"))
                                .tag(false)
                            Text(Lang.t("export.form_bundle"))
                                .tag(true)
                        }
                        .pickerStyle(.segmented)
                        Text(Lang.t(ui.exportMdFormBundle
                            ? "export.form_bundle_detail"
                            : "export.form_single_detail"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        if ui.exportMdRecommendBundle {
                            Text(Lang.t("export.large_guide"))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                Group {
                    Text(Lang.t("export.compress"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Picker(
                        Lang.t("export.compress"),
                        selection: Binding(
                            get: { ExportImagePrefs.tier },
                            set: {
                                ExportImagePrefs.setTier($0)
                                ui.exportOptsStamp += 1
                            })
                    ) {
                        ForEach(ExportImageTier.allCases,
                                id: \.self) { tier in
                            Text(Lang.t(tier.labelKey))
                                .tag(tier)
                        }
                    }
                    .pickerStyle(.segmented)
                    Text(Lang.t(ExportImagePrefs.tier
                        .detailKey))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Picker(
                        Lang.t("export.compress_format"),
                        selection: Binding(
                            get: { ExportImagePrefs.format },
                            set: {
                                ExportImagePrefs.format = $0
                                ui.exportOptsStamp += 1
                            })
                    ) {
                        ForEach(ExportImageFormat.allCases,
                                id: \.self) { format in
                            Text(format.label).tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                    .disabled(ExportImagePrefs.tier == .off)
                    if ExportImagePrefs.tier != .off
                        && ExportImagePrefs.format == .webp {
                        Text(Lang.t("export.format_webp_note"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Text(Lang.t("export.compress_scope"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Group {
                    Button(Lang.t("export.go")) {
                        exportSheetGo()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle(Lang.t(
                ui.exportSheetKind == 1
                    ? "export.md" : "export.html"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(
                    placement: .cancellationAction) {
                    Button(Lang.t("action.cancel")) {
                        ui.exportSheetKind = 0
                    }
                }
            }
            // 偏好切换重绘戳（UserDefaults 非
            // Published，显式依赖本戳刷新 Picker）。
            .id(ui.exportOptsStamp)
        }
        .presentationDetents([.medium, .large])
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
            let url = editor.exportFile(
                format: ui.exportMdFormBundle
                    ? "md-bundle" : "md")
            ui.exportSheetKind = 0
            // 子面板退场后再呈分享 sheet（同拍双
            // sheet 呈现会被系统吞掉）。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.4) {
                shareExported(url)
            }
        } else if ui.exportSheetKind == 2 {
            DiagLog.shared.log(.info,
                "导出形态 form=html"
                + " \(ExportImagePrefs.diagFace)"
                + " src=export")
            ui.exportSheetKind = 0
            ui.showMenu = false
            ui.showExport = false
            editor.exportHTMLShare {
                url, title, image in
                ui.sharePreviewTitle = title
                ui.sharePreviewImage = image
                if let url {
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.4) {
                        ui.shareURL = url
                    }
                }
            }
        }
    }

    func shareExported(_ url: URL?) {
        ui.showMenu = false
        ui.showExport = false
        if let url { ui.shareURL = url }
    }

    func exportChoice(badge: String, label: String,
                              detail: String,
                              chevron: Bool = true,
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
                        .foregroundStyle(T.glassSubtitle)
                }
                Spacer()
                if chevron {
                    Text("›")
                        .font(FontFactory.font(size: f19, weight: .regular))
                        .foregroundStyle(T.placeholderStrong)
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

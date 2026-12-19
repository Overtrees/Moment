// ── 多选导出选项段（线 AS 自 MomentHomeMulti-
// Select 迁出）：系统 Form + 分段 Picker，MD
// 形态段 + 压缩段 / HTML 压缩段，与编辑页子
// 面板同构；偏好走 ExportImagePrefs 单源。
import Foundation
import SwiftUI
import UIKit

extension ListView {
    /// 选项段（系统 Form + 分段 Picker，与编辑
    /// 页子面板同构）：MD 形态段 + 压缩段；
    /// HTML 仅压缩段。返回回格式段。
    var multiExportOptionsForm: some View {
        NavigationStack {
            Form {
                if multiSelect.sheetStage == .mdOptions {
                    Group {
                    Text(Lang.t("export.form_title"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        Picker(
                            Lang.t("export.form_title"),
                            selection: Binding(
                                get: { multiSelect.mdFormBundle },
                                set: {
                                    multiSelect.mdFormBundle = $0
                                    multiSelect.mdFormUser = true
                                })
                        ) {
                            Text(Lang.t("export.form_single"))
                                .tag(false)
                            Text(Lang.t("export.form_bundle"))
                                .tag(true)
                        }
                        .pickerStyle(.segmented)
                        Text(Lang.t(multiSelect.mdFormBundle
                            ? "export.form_bundle_detail"
                            : "export.form_single_detail"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        if multiSelect.mdRecommendBundle {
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
                                multiSelect.optsStamp += 1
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
                                multiSelect.optsStamp += 1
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
                        multiExportOptionsGo()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle(Lang.t(
                multiSelect.sheetStage == .mdOptions
                    ? "export.md" : "export.html"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(
                    placement: .cancellationAction) {
                    Button(Lang.t("action.cancel")) {
                        multiSelect.sheetStage = .format
                    }
                }
            }
            .id(multiSelect.optsStamp)
        }
    }

    func multiExportOptionsGo() {
        if multiSelect.sheetStage == .mdOptions {
            DiagLog.shared.log(.info,
                "导出形态 form="
                + (multiSelect.mdFormBundle
                    ? "bundle" : "single")
                + " src="
                + (multiSelect.mdFormUser
                    ? "user" : "default")
                + " \(ExportImagePrefs.diagFace)"
                + " src=home-multi")
            chooseMultiFormat(multiSelect.mdFormBundle
                ? "md-bundle" : "md")
        } else {
            DiagLog.shared.log(.info,
                "导出形态 form=html"
                + " \(ExportImagePrefs.diagFace)"
                + " src=home-multi")
            chooseMultiFormat("html")
        }
    }

}

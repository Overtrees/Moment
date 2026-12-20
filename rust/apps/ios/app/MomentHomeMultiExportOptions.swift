// ── 多选导出选项段（线 AS 自 MomentHomeMulti-
// Select 迁出）：与编辑页共用 ExportOptions-
// Sheet 单点（线 BA），MD 形态组 + 压缩组 /
// HTML 压缩组；偏好走 ExportImagePrefs 单源。
import Foundation
import SwiftUI
import UIKit

extension ListView {
    /// 选项段（共用子面板单点）：MD 形态组 +
    /// 压缩组；HTML 仅压缩组。取消回格式段。
    var multiExportOptionsForm: some View {
        ExportOptionsSheet(
            isMarkdown:
                multiSelect.sheetStage == .mdOptions,
            formBundle: Binding(
                get: { multiSelect.mdFormBundle },
                set: {
                    multiSelect.mdFormBundle = $0
                    multiSelect.mdFormUser = true
                }),
            recommendBundle:
                multiSelect.mdRecommendBundle,
            fonts: ExportSheetFonts(
                detail: f11, label: f12,
                title: f13, seg: groupFontSize,
                button: f16),
            contentH: $multiSelect.optionsSheetH,
            stamp: $multiSelect.optsStamp,
            onExport: { multiExportOptionsGo() },
            onCancel: {
                multiSelect.sheetStage = .format
            })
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

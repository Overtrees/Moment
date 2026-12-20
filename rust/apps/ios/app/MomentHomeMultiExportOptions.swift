// ── 多选导出选项段（线 AS 自 MomentHomeMulti-
// Select 迁出）：与编辑页共用 ExportOptions-
// Sheet 单点（线 BA），MD 形态组 + 压缩组 /
// HTML 压缩组；偏好走 ExportImagePrefs 单源。
// 分享呈现单点（线 CG）同住本文件（多选文件
// 体量上限拆分）。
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

    /// 分享呈现单点（线 CG）：面板退场未完成时先
    /// 入待呈位、退场完成（onDismiss）再呈——退
    /// 场动画中置 shareItem 的呈现请求会被系统吞
    /// 掉且不重发（真机 194：成功条在、分享面不
    /// 出）；退场已完（PDF 异步生成、桥直达）直
    /// 呈。决策行记呈现路径供真机对账。
    func presentMultiShare(_ item: MultiShareItem) {
        if multiSelect.exportSheetDismissPending {
            multiSelect.pendingShareItem = item
            DiagLog.shared.log(.info,
                "APP multi share pending file="
                + item.url.lastPathComponent
                + " src=home-multi")
        } else {
            multiSelect.shareItem = item
            DiagLog.shared.log(.info,
                "APP multi share present file="
                + item.url.lastPathComponent
                + " via=direct src=home-multi")
        }
    }

    /// 面板退场完成回调（导出 sheet onDismiss）：
    /// 清退场标记并呈待呈分享项（无待呈即空转，
    /// 用户滑退面板不导出时同此路径）。
    func promotePendingMultiShare() {
        multiSelect.exportSheetDismissPending = false
        guard let item = multiSelect.pendingShareItem
        else { return }
        multiSelect.pendingShareItem = nil
        multiSelect.shareItem = item
        DiagLog.shared.log(.info,
            "APP multi share present file="
            + item.url.lastPathComponent
            + " via=dismiss src=home-multi")
    }

}

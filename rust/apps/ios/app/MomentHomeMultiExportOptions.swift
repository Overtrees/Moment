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

    /// 分享呈现单点（线 CI 整替线 CG 待呈位机
    /// 制）：走 UIKit 呈现链——呈现时序由实际转
    /// 场完成回调驱动，不依赖 SwiftUI sheet
    /// onDismiss（真机 195 实证：程序化退场与锚
    /// 子树同拍拆除时 onDismiss 不触发，待呈位
    /// 永不 flush 且标记滞留污染后续导出）。上
    /// 屏完成回调写 shareShownFile 并记 shown 行
    /// ——真机对账认 shown，不认请求已发。
    func presentMultiShare(_ item: MultiShareItem) {
        MultiSharePresenter.present(item) { [self] in
            multiSelect.shareShownFile =
                item.url.lastPathComponent
            DiagLog.shared.log(.info,
                "APP multi share shown file="
                + item.url.lastPathComponent
                + " src=home-multi")
        }
    }

}

/// 多选分享 UIKit 呈现链（线 CI）：从 key window
/// 根 VC 出发——有已呈现 VC（导出面板宿主）或
/// 转场在飞时，先经转场完成回调/dismiss 完成回
/// 调收束再呈现活动 VC；无呈现时直呈。全程由
/// UIKit 完成回调驱动，无时延常数、无轮询、不
/// 依赖 SwiftUI onDismiss。决策行记实际呈现路
/// 径（direct / dismiss-chain），上屏完成由调
/// 用方 onShown 记 shown 行。
enum MultiSharePresenter {
    static func present(
        _ item: MultiShareItem,
        onShown: @escaping () -> Void) {
        guard let root = keyRootVC() else {
            DiagLog.shared.log(.error,
                "APP multi share no-root file="
                + item.url.lastPathComponent
                + " src=home-multi")
            return
        }
        presentFrom(root, item: item, onShown: onShown)
    }

    /// 桥场景收尾：收起当前活动 VC（分享面），
    /// 场景间不留呈现残留。
    static func dismissPresented() {
        guard let root = keyRootVC(),
              root.presentedViewController != nil
        else { return }
        root.dismiss(animated: false)
    }

    private static func keyRootVC()
        -> UIViewController? {
        let scenes = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
        let active = scenes.first {
            $0.activationState == .foregroundActive
        }
        if let root = active?.keyWindow?
            .rootViewController {
            return root
        }
        return scenes.first?.keyWindow?
            .rootViewController
    }

    private static func presentFrom(
        _ vc: UIViewController, item: MultiShareItem,
        onShown: @escaping () -> Void) {
        if let presented = vc.presentedViewController {
            // 转场在飞（含 SwiftUI 已发起的程序化退
            // 场）：挂转场完成回调，转场收束后重新判
            // 读呈现链（回调由 UIKit 保证触发，与
            // SwiftUI 视图拆除无关）。转场标志已立但
            // 协调器未挂时下一 runloop 轮重判，不对
            // 已在退场的 VC 重复 dismiss（其完成回调
            // 不保证触发）。
            if presented.isBeingDismissed
                || presented.isBeingPresented {
                if let tc = presented
                    .transitionCoordinator
                    ?? vc.transitionCoordinator {
                    DiagLog.shared.log(.info,
                        "APP multi share present file="
                        + item.url.lastPathComponent
                        + " via=dismiss-chain"
                        + " src=home-multi")
                    tc.animate(
                        alongsideTransition: nil) { _ in
                        presentFrom(vc, item: item,
                                    onShown: onShown)
                    }
                } else {
                    DispatchQueue.main.async {
                        presentFrom(vc, item: item,
                                    onShown: onShown)
                    }
                }
                return
            }
            if let tc = presented.transitionCoordinator
                ?? vc.transitionCoordinator {
                DiagLog.shared.log(.info,
                    "APP multi share present file="
                    + item.url.lastPathComponent
                    + " via=dismiss-chain"
                    + " src=home-multi")
                tc.animate(alongsideTransition: nil) { _ in
                    presentFrom(vc, item: item,
                                onShown: onShown)
                }
            } else {
                DiagLog.shared.log(.info,
                    "APP multi share present file="
                    + item.url.lastPathComponent
                    + " via=dismiss-chain"
                    + " src=home-multi")
                vc.dismiss(animated: true) {
                    presentFrom(vc, item: item,
                                onShown: onShown)
                }
            }
            return
        }
        let activity = ShareSheet.makeActivityVC(
            url: item.url,
            previewTitle: item.previewTitle,
            previewImage: item.previewImage)
        // iPad 弹层锚点：无锚呈现活动 VC 在 iPad
        // 会崩，锚根视图中心（iPhone 忽略此设）。
        if let pop = activity.popoverPresentationController {
            pop.sourceView = vc.view
            pop.sourceRect = CGRect(
                x: vc.view.bounds.midX,
                y: vc.view.bounds.midY,
                width: 1, height: 1)
            pop.permittedArrowDirections = []
        }
        DiagLog.shared.log(.info,
            "APP multi share present file="
            + item.url.lastPathComponent
            + " via=direct src=home-multi")
        vc.present(activity, animated: true) {
            onShown()
        }
    }
}

extension ListView {
    /// 真面板链桥面（线 CI 场景驱动面）：开面板→
    /// 选 MD→选项导出→选合并，与真机点按同出用
    /// 户路径单点（sheetStage/choose*），场景经
    /// 此覆盖面板退场→分享呈现全链。状态回读面
    /// 同住（阶段/上屏文件对账）。
    var multiPanelBridgeActions:
        [String: (Double?) -> Void] {
        [
            "multiExportOpen": { _ in
                multiSelect.sheetStage = .format
            },
            "multiExportFormatMd": { _ in
                multiSelect.sheetStage = .mdOptions
            },
            "multiExportOptionsGo": { _ in
                multiExportOptionsGo()
            },
            "multiExportChooseMerge": { _ in
                chooseMultiPackage(.merge)
            },
            "multiShareDismiss": { _ in
                MultiSharePresenter.dismissPresented()
            },
        ]
    }
    var multiPanelBridgeState: [String: () -> String] {
        [
            "multiSheetStage": {
                "\(multiSelect.sheetStage)"
            },
            "multiShareShown": {
                multiSelect.shareShownFile
            },
        ]
    }
}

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
        // 锁定验证中（批二）：选项段禁用+转圈，
        // 失败保留本段（阶段关点在守卫成功后）。
        .disabled(multiSelect.lockVerifying)
        .overlay {
            if multiSelect.lockVerifying {
                HStack(spacing: 8) {
                    ProgressView()
                    Text(Lang.t("lock.verifying"))
                        .font(FontFactory.font(
                            size: f13, weight: .bold))
                        .foregroundStyle(T.textMain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassControl(radius: Radius.pill)
            }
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

/// 多选分享专用窗口呈现（线 CI）：活动 VC 呈
/// 于独立 UIWindow，与导出面板的 SwiftUI 退场
/// 完全解耦——面板退场与锚子树拆除的竞态不再
/// 能吞呈现（真机 195 onDismiss 不触发、模拟
/// 器呈现链 dismiss 完成回调偶发不达，两轮实
/// 证同族）。窗口生命周期绑活动 VC 完成回调
/// （完成/取消/滑退均触发），回收时恢复原 key
/// window。决策行记呈现与上屏，真机对账认
/// shown。
enum MultiSharePresenter {
    private static var window: UIWindow?
    private static var previousKey: UIWindow?
    private static var resignObserver: NSObjectProtocol?
    private static var activeObserver: NSObjectProtocol?

    static func present(
        _ item: MultiShareItem,
        onShown: @escaping () -> Void) {
        present(url: item.url,
                previewTitle: item.previewTitle,
                previewImage: item.previewImage,
                src: "home-multi", onShown: onShown)
    }

    /// 通用窗口呈现（日志分享同出此点）：SwiftUI
    /// .sheet 包活动 VC 时完成退场容器滞留，退
    /// 后台快照残留白面（真机 2026-12-22 日志
    /// 分享后后台卡片）；窗口呈现完成回调即隐
    /// 窗，快照无分享面残留。
    static func present(
        url: URL, previewTitle: String? = nil,
        previewImage: UIImage? = nil, src: String,
        onShown: @escaping () -> Void = {}) {
        guard let scene = UIApplication.shared
            .connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: {
                $0.activationState == .foregroundActive
            }) ?? UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else {
            DiagLog.shared.log(.error,
                "APP share no-scene file="
                + url.lastPathComponent
                + " src=" + src)
            return
        }
        dismissPresented()
        previousKey = scene.keyWindow
        let host = UIViewController()
        host.view.backgroundColor = .clear
        let win = UIWindow(windowScene: scene)
        win.rootViewController = host
        win.windowLevel = .alert
        win.makeKeyAndVisible()
        window = win
        // 快照时机根治（真机 212 后台卡片底部白
        // 条仍在）：分享到他 app 时完成回调晚于退
        // 后台快照，.alert 分享窗仍可见，快照复合
        // 入活动面底部白带。失活即隐窗（快照只剩
        // 主窗），回前台且会话仍在则恢复；完成回
        // 调在隐藏期到达走 dismissPresented 清账。
        let center = NotificationCenter.default
        resignObserver = center.addObserver(
            forName: UIApplication
                .willResignActiveNotification,
            object: nil, queue: .main) { _ in
            window?.isHidden = true
            DiagLog.shared.log(.info,
                "APP share window hide"
                + " src=snapshot-guard")
        }
        activeObserver = center.addObserver(
            forName: UIApplication
                .didBecomeActiveNotification,
            object: nil, queue: .main) { _ in
            guard let win = window else { return }
            win.isHidden = false
            win.makeKey()
            DiagLog.shared.log(.info,
                "APP share window show"
                + " src=snapshot-guard")
        }
        let activity = ShareSheet.makeActivityVC(
            url: url,
            previewTitle: previewTitle,
            previewImage: previewImage)
        // iPad 弹层锚点：无锚呈现活动 VC 在 iPad
        // 会崩，锚宿主视图中心（iPhone 忽略此设）。
        if let pop = activity.popoverPresentationController {
            pop.sourceView = host.view
            pop.sourceRect = CGRect(
                x: host.view.bounds.midX,
                y: host.view.bounds.midY,
                width: 1, height: 1)
            pop.permittedArrowDirections = []
        }
        activity.completionWithItemsHandler = {
            _, _, _, _ in
            dismissPresented()
        }
        DiagLog.shared.log(.info,
            "APP share present file="
            + url.lastPathComponent
            + " via=window src=" + src)
        host.present(activity, animated: true) {
            onShown()
        }
    }

    /// 收起分享窗口并恢复原 key window（活动完
    /// 成回调与桥场景收尾同出此点，幂等）。
    static func dismissPresented() {
        let center = NotificationCenter.default
        if let resignObserver {
            center.removeObserver(resignObserver)
        }
        if let activeObserver {
            center.removeObserver(activeObserver)
        }
        resignObserver = nil
        activeObserver = nil
        guard let win = window else { return }
        window = nil
        win.isHidden = true
        previousKey?.makeKey()
        previousKey = nil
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

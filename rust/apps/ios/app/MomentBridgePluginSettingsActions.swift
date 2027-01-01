// ── 插件管理面动作（自 MomentBridgePluginSettings
// 拆分，体量锁 1000；纯搬移零行为变更）──
import SwiftUI
import UIKit

extension BridgePluginSectionView {
func failureNotice(
    _ e: BridgeToolError) -> String {
    let key: String
    switch e.code {
    case "plugin_link_invalid":
        key = "bridge.plugin_link_err_invalid"
    case "plugin_link_https_required":
        key = "bridge.plugin_link_err_https"
    case "plugin_download_failed":
        key = "bridge.plugin_link_err_download"
    case "plugin_download_too_large":
        key = "bridge.plugin_link_err_too_large"
    case "plugin_sha_mismatch":
        key = "bridge.plugin_link_err_sha"
    case "plugin_signature_invalid":
        key = "bridge.plugin_link_err_signature"
    case "plugin_signature_required":
        key = "bridge.plugin_link_err_unsigned"
    case "plugin_source_invalid",
         "invalid_params":
        key = "bridge.plugin_link_err_source"
    case "scope_denied",
         "plugin_api_incompatible":
        key = "bridge.plugin_link_err_declaration"
    default:
        return Lang.t(
            "bridge.plugin_rejected")
    }
    return Lang.t(key)
}
func installFromLink() {
    ui.linkLoading = true
    BridgePluginLink.download(
        raw: ui.linkText, scopes: bridge.scopes
    ) { result in
        ui.linkLoading = false
        switch result {
        case .success(let pkg):
            ui.linkText = ""
            ui.pending = pkg
            ui.detail = .pending
        case .failure(let e):
            ui.notice = e.code
            showToast(failureNotice(e),
                      ok: false, retry: "link")
        }
    }
}
func handleImport(_ urls: [URL]) {
    guard let url = urls.first else { return }
    // 后缀门单点：.mplugin（兼容期含旧
    // .moment-plugin.js）才进预览校验，
    // 裸 .js/.txt 等拒绝点名。
    guard BridgePluginPackageParser
        .isPluginFileName(url.lastPathComponent)
    else {
        ui.notice = "plugin_bad_suffix"
        showToast(Lang.t(
            "bridge.plugin_bad_suffix"),
            ok: false)
        return
    }
    guard let source = try? String(
        contentsOf: url, encoding: .utf8)
    else {
        showToast(Lang.t(
            "bridge.plugin_import_failed"),
            ok: false)
        return
    }
    switch store.preview(
        source: source, scopes: bridge.scopes) {
    case .success(let pkg):
        ui.pending = pkg
        // 选文件 sheet 退场后呈确认，
        // 不与退场动画抢同一宿主。
        ui.deferredDetail = .pending
    case .failure(let e):
        ui.notice = e.code
        showToast(Lang.t(
            "bridge.plugin_rejected"),
            ok: false)
    }
}
func install(_ pkg: BridgePluginPackage) {
    // 唯一安装入口为待安装详情确认（指纹
    // 已全值呈现，一期⑤），故传换钥确认。
    switch store.install(
        pkg, confirmKeyChange: true) {
    case .success:
        showToast(Lang.tf(
            "bridge.plugin_installed",
            ["name": pkg.manifest.name]),
            ok: true)
        // 只读盘点类安装即生效：自动运行
        // 出结果（required 配置未填时宿主
        // 拒跑明示，补填保存后自动重跑）。
        if !pkg.needsManualRun,
           let item = store.installed.first(
               where: { $0.id == pkg.id }) {
            run(item)
        }
    case .failure(let e):
        ui.notice = e.code
        showToast(Lang.t(
            "bridge.plugin_rejected"),
            ok: false)
    }
}
func run(_ item: BridgePluginInstalled) {
    ui.runningId = item.id
    BridgePluginHost.shared.run(
        item, coordinator: bridge) { result in
        ui.runningId = nil
        if result.ok {
            ui.notice = result.detail
            showToast(Lang.tf(
                "bridge.plugin_run_ok",
                ["name": item.package.manifest.name,
                 "calls": "\(result.calls)",
                 "ms": "\(result.ms)"]),
                ok: true)
        } else {
            ui.notice = result.detail
            // required 配置未填给可行动文案
            // （补填路），余失败认通用句。
            showToast(Lang.t(
                result.detail
                    == "plugin_config_missing"
                    ? "bridge.plugin_config_missing"
                    : "bridge.plugin_run_failed"),
                ok: false)
        }
    }
}
}

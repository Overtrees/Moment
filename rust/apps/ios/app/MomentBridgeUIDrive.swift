// ── 界面操控引擎（第四层，docs/UI-DRIVE-DESIGN.md）──
// 自 MomentBridgePluginHost.swift 拆分（单文件上限）。
import Foundation
import JavaScriptCore
import Combine
import SwiftUI
import UIKit

/// 安全面注册表（宿主 API 一期⑦）：不可被
/// 界面操控驱动的面全集单源——标记面以
/// accessibilityIdentifier=moment.safety.*
/// 落各呈现文件，系统面（确认 alert/分享
/// UIActivityViewController）由引擎按呈现
/// 类判定。静态扫描锁核注册表与源码标记
/// 双向一致（漏标/未登记标记即红）。
enum BridgeSafetySurface {
    /// 标记面 id 全集（安装/配对/吊销/配置/
    /// 确认/横幅/笔记锁定验证/系统分享面/
    /// net 逐次确认/AI 与 net 独立授权）。
    static let markedIds: Set<String> = [
        "moment.safety.plugin-install-confirm",
        "moment.safety.pairing-scopes",
        "moment.safety.pairing-confirm",
        "moment.safety.revoke",
        "moment.safety.scope-editor",
        "moment.safety.plugin-detail-actions",
        "moment.safety.client-key",
        "moment.safety.uidrive-banner",
        "moment.safety.note-lock-verify",
        "moment.safety.share",
        "moment.safety.config",
        "moment.safety.commands",
        "moment.safety.net-confirm",
        "moment.safety.ai-grant",
        "moment.safety.net-grant",
    ]
    /// 系统呈现安全面类名（确认/分享）。
    static let presentedClassNames: Set<String> = [
        "UIAlertController",
        "UIActivityViewController",
    ]
}

/// uiDrive 能力集单源（manifest 声明校验、
/// conformance、宿主门同集）。设计
/// docs/UI-DRIVE-DESIGN.md 四门。
enum BridgeUIDriveCapability {
    static let all = ["tap", "scroll", "input",
                      "compose"]
    static let scopeName = "ui"
    /// 安全面标记前缀：驱动命中即落空。
    static let safetyPrefix = "moment.safety."
}

/// 笔记锁定验证面标记（安全面注册表双端同
/// id）：锁定验证呈现（生物识别/PIN 入口整
/// 面）套此修饰，界面操控 tap/scroll/input
/// 命中即拒，不得代点验证面。验证面 UI 落
/// 地时整面套用，不得只标按钮。
extension View {
    func noteLockVerifySafetySurface() -> some View {
        accessibilityIdentifier(
            "moment.safety.note-lock-verify")
    }
}

final class BridgeUIDriveEngine: ObservableObject {
    static let shared = BridgeUIDriveEngine()

    /// 驱动会话呈现态（横幅真源）：插件运行
    /// 且声明 uiDrive 时由宿主置位，运行结束
    /// 清位。
    @Published private(set) var active:
        (id: String, name: String)?
    /// 一键停止标志：用户点横幅停止即置位，
    /// 后续驱动动作全拒（即时断，不等插件
    /// 配合）；新运行开始复位。
    private(set) var stopped = false

    private init() {}

    func beginSession(id: String, name: String) {
        stopped = false
        DispatchQueue.main.async {
            self.active = (id: id, name: name)
        }
        DiagLog.shared.log(.info,
            "UIDRIVE session_start id=\(id) "
            + "src=plugin:\(id)")
    }

    func endSession(id: String) {
        DispatchQueue.main.async {
            if self.active?.id == id {
                self.active = nil
            }
        }
        DiagLog.shared.log(.info,
            "UIDRIVE session_end id=\(id) "
            + "stopped=\(stopped) src=plugin:\(id)")
    }

    /// 横幅停止键（真实用户点按）：即时断。
    func stopByUser() {
        guard let a = active else { return }
        stopped = true
        DiagLog.shared.log(.warn,
            "UIDRIVE stopped_by_user id=\(a.id) "
            + "src=plugin:\(a.id)")
    }

    // ── 驱动动作（主队列执行，宿主门已过）──

    /// 安全面判定：命中链任一视图标记
    /// moment.safety.*，或系统 alert 呈现中
    /// （确认弹窗全拒），即免疫。
    private func isSafetySurface(
        _ view: UIView?) -> Bool {
        var v = view
        while let cur = v {
            if let id = cur.accessibilityIdentifier,
               id.hasPrefix(
                   BridgeUIDriveCapability
                       .safetyPrefix) {
                return true
            }
            v = cur.superview
        }
        return false
    }

    /// 系统安全面呈现判定（一期⑦）：确认
    /// alert 与分享 sheet 呈现中全拒驱动。
    private func alertPresented() -> Bool {
        guard let root = keyWindow()?
            .rootViewController else { return false }
        var vc: UIViewController? = root
        while let presented = vc?.presentedViewController {
            if presented is UIAlertController
                || presented
                    is UIActivityViewController {
                return true
            }
            vc = presented
        }
        return false
    }

    private func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    /// 拒绝回码单点（Diag 必记，src=plugin）。
    private func refuse(
        _ code: String, action: String,
        pluginId: String) -> String {
        DiagLog.shared.log(.warn,
            "UIDRIVE refused action=\(action) "
            + "code=\(code) src=plugin:\(pluginId)")
        return code
    }

    /// 点按：命中链 UIControl 动作优先，无障
    /// 碍按钮元素激活次之，无目标落空。
    func tap(x: Double, y: Double,
             pluginId: String) -> String? {
        if stopped {
            return refuse("ui_drive_stopped",
                          action: "tap",
                          pluginId: pluginId)
        }
        if alertPresented() {
            return refuse("ui_drive_safety_surface",
                          action: "tap",
                          pluginId: pluginId)
        }
        guard let window = keyWindow() else {
            return refuse("ui_drive_no_target",
                          action: "tap",
                          pluginId: pluginId)
        }
        let point = CGPoint(x: x, y: y)
        guard window.bounds.contains(point),
              let hit = window.hitTest(
                  point, with: nil)
        else {
            return refuse("ui_drive_no_target",
                          action: "tap",
                          pluginId: pluginId)
        }
        if isSafetySurface(hit) {
            return refuse("ui_drive_safety_surface",
                          action: "tap",
                          pluginId: pluginId)
        }
        var v: UIView? = hit
        while let cur = v {
            if let control = cur as? UIControl,
               control.isEnabled {
                control.sendActions(
                    for: .touchUpInside)
                DiagLog.shared.log(.info,
                    "UIDRIVE tap x=\(Int(x)) "
                    + "y=\(Int(y)) via=control "
                    + "src=plugin:\(pluginId)")
                return nil
            }
            v = cur.superview
        }
        if hit.accessibilityTraits
            .contains(.button),
           hit.accessibilityActivate() {
            DiagLog.shared.log(.info,
                "UIDRIVE tap x=\(Int(x)) "
                + "y=\(Int(y)) via=a11y "
                + "src=plugin:\(pluginId)")
            return nil
        }
        return refuse("ui_drive_no_target",
                      action: "tap",
                      pluginId: pluginId)
    }

    /// 滚动：窗口中心命中链最近 UIScrollView
    /// 偏移钳制（安全面内滚动面同样免疫）。
    func scroll(dx: Double, dy: Double,
                pluginId: String) -> String? {
        if stopped {
            return refuse("ui_drive_stopped",
                          action: "scroll",
                          pluginId: pluginId)
        }
        if alertPresented() {
            return refuse("ui_drive_safety_surface",
                          action: "scroll",
                          pluginId: pluginId)
        }
        guard let window = keyWindow() else {
            return refuse("ui_drive_no_target",
                          action: "scroll",
                          pluginId: pluginId)
        }
        let center = CGPoint(
            x: window.bounds.midX,
            y: window.bounds.midY)
        var v = window.hitTest(center, with: nil)
        if isSafetySurface(v) {
            return refuse("ui_drive_safety_surface",
                          action: "scroll",
                          pluginId: pluginId)
        }
        while let cur = v {
            if let sv = cur as? UIScrollView {
                let maxX = max(
                    -sv.adjustedContentInset.left,
                    sv.contentSize.width
                        - sv.bounds.width
                        + sv.adjustedContentInset
                            .right)
                let maxY = max(
                    -sv.adjustedContentInset.top,
                    sv.contentSize.height
                        - sv.bounds.height
                        + sv.adjustedContentInset
                            .bottom)
                sv.setContentOffset(CGPoint(
                    x: min(maxX, max(
                        -sv.adjustedContentInset
                            .left,
                        sv.contentOffset.x + dx)),
                    y: min(maxY, max(
                        -sv.adjustedContentInset
                            .top,
                        sv.contentOffset.y + dy))),
                    animated: false)
                DiagLog.shared.log(.info,
                    "UIDRIVE scroll dx=\(Int(dx)) "
                    + "dy=\(Int(dy)) "
                    + "src=plugin:\(pluginId)")
                return nil
            }
            v = cur.superview
        }
        return refuse("ui_drive_no_target",
                      action: "scroll",
                      pluginId: pluginId)
    }

    /// 输入：第一响应者 UITextInput 插入；
    /// 安全面内输入框免疫。
    func input(text: String,
               pluginId: String) -> String? {
        if stopped {
            return refuse("ui_drive_stopped",
                          action: "input",
                          pluginId: pluginId)
        }
        if alertPresented() {
            return refuse("ui_drive_safety_surface",
                          action: "input",
                          pluginId: pluginId)
        }
        guard let window = keyWindow(),
              let responder = window
                  .firstResponderView,
              let textInput = responder
                  as? UITextInput
        else {
            return refuse("ui_drive_no_target",
                          action: "input",
                          pluginId: pluginId)
        }
        if isSafetySurface(responder) {
            return refuse("ui_drive_safety_surface",
                          action: "input",
                          pluginId: pluginId)
        }
        textInput.insertText(text)
        DiagLog.shared.log(.info,
            "UIDRIVE input len=\(text.count) "
            + "src=plugin:\(pluginId)")
        return nil
    }

    /// 组字模拟（半拟真，2026-12-28 用户
    /// 裁定）：对第一响应者 UITextView 驱动
    /// setMarkedText 序列（逐字 marked 增长
    /// 由插件编步）→ 候选上屏（commit 以
    /// insertText 替换 marked / unmark 认
    /// marked 原文上屏），每拍回读 sel/
    /// marked 区间/lag/caretRect/帧高供插件
    /// 断言。半拟真边界：程序化注入无真键
    /// 盘候选时序与系统 IME 事务节奏，结论
    /// 不等价真 IME（插件报告与指南明示，
    /// 真机手打格不销）。probe 步只回读当
    /// 前拍（跨调用 flush 落定后量几何）。
    /// 安全面/停止/alert 门与 input 同口径。
    func compose(steps: [[String: Any]],
                 pluginId: String)
        -> (refusal: String?,
            payload: [String: Any]?) {
        if stopped {
            return (refuse("ui_drive_stopped",
                           action: "compose",
                           pluginId: pluginId), nil)
        }
        if alertPresented() {
            return (refuse(
                "ui_drive_safety_surface",
                action: "compose",
                pluginId: pluginId), nil)
        }
        guard steps.count <= 800 else {
            return (refuse("invalid_params",
                           action: "compose",
                           pluginId: pluginId), nil)
        }
        guard let window = keyWindow(),
              let responder = window
                  .firstResponderView,
              let tv = responder as? UITextView
        else {
            return (refuse("ui_drive_no_target",
                           action: "compose",
                           pluginId: pluginId), nil)
        }
        if isSafetySurface(responder) {
            return (refuse(
                "ui_drive_safety_surface",
                action: "compose",
                pluginId: pluginId), nil)
        }
        // 全步先验后执行：非法步不半执行。
        for step in steps {
            let kinds = ["marked", "commit"]
                .filter { step[$0] is String }.count
                + ((step["unmark"] as? Bool) == true
                    ? 1 : 0)
                + ((step["probe"] as? Bool) == true
                    ? 1 : 0)
            let lenOK = ["marked", "commit"]
                .allSatisfy {
                    ((step[$0] as? String)?
                        .utf16.count ?? 0) <= 2000
                }
            guard kinds == 1, lenOK else {
                return (refuse("invalid_params",
                               action: "compose",
                               pluginId: pluginId), nil)
            }
        }
        var beats: [[String: Any]] = []
        var maxLag = 0
        var foldRows = 0
        var prevMarkedY: CGFloat? = nil
        var commitEnd = -1
        func beat(_ kind: String) {
            let sel = tv.selectedRange
            var mStart = -1, mEnd = -1, lag = 0
            if let mr = tv.markedTextRange {
                mStart = tv.offset(
                    from: tv.beginningOfDocument,
                    to: mr.start)
                mEnd = tv.offset(
                    from: tv.beginningOfDocument,
                    to: mr.end)
                lag = mEnd - sel.location
                if kind == "marked" {
                    maxLag = max(maxLag, lag)
                }
            }
            let cr = tv.position(
                from: tv.beginningOfDocument,
                offset: sel.location)
                .map { tv.caretRect(for: $0) }
                ?? .zero
            if kind == "marked", cr.height > 0 {
                if let py = prevMarkedY,
                   cr.minY > py + 1 {
                    foldRows += 1
                }
                if prevMarkedY == nil
                    || cr.minY > (prevMarkedY ?? 0) {
                    prevMarkedY = cr.minY
                }
            }
            if kind == "commit" || kind == "unmark" {
                commitEnd = sel.location
            }
            beats.append([
                "i": beats.count, "kind": kind,
                "sel": sel.location,
                "selLen": sel.length,
                "markedStart": mStart,
                "markedEnd": mEnd,
                "markedLen": mEnd >= 0
                    ? mEnd - mStart : 0,
                "lag": lag,
                "caretX": Double(cr.minX),
                "caretY": Double(cr.minY),
                "caretW": Double(cr.width),
                "caretH": Double(cr.height),
                "tvW": Double(tv.bounds.width),
                "tvH": Double(tv.bounds.height),
                "storageLen": tv.textStorage.length,
            ])
        }
        for step in steps {
            if let marked = step["marked"]
                as? String {
                guard marked.utf16.count <= 2000
                else {
                    return (refuse(
                        "invalid_params",
                        action: "compose",
                        pluginId: pluginId), nil)
                }
                tv.setMarkedText(
                    marked,
                    selectedRange: NSRange(
                        location: marked.utf16.count,
                        length: 0))
                beat("marked")
            } else if let commit = step["commit"]
                as? String {
                guard commit.utf16.count <= 2000
                else {
                    return (refuse(
                        "invalid_params",
                        action: "compose",
                        pluginId: pluginId), nil)
                }
                // 候选上屏拍：insertText 替换
                // marked（无 marked 时直插，与
                // 真 IME 选候选同落点语义）。
                tv.insertText(commit)
                beat("commit")
            } else if (step["unmark"] as? Bool)
                == true {
                tv.unmarkText()
                beat("unmark")
            } else if (step["probe"] as? Bool)
                == true {
                beat("probe")
            } else {
                return (refuse("invalid_params",
                               action: "compose",
                               pluginId: pluginId),
                        nil)
            }
        }
        DiagLog.shared.log(.info,
            "UIDRIVE compose steps=\(steps.count) "
            + "maxLag=\(maxLag) folds=\(foldRows) "
            + "commitEnd=\(commitEnd) "
            + "semiReal=1 src=plugin:\(pluginId)")
        return (nil, [
            "action": "compose",
            "semiReal": true,
            "beats": beats,
            "maxLag": maxLag,
            "foldRows": foldRows,
            "commitEnd": commitEnd,
        ])
    }
}

private extension UIView {
    var firstResponderView: UIView? {
        if isFirstResponder { return self }
        for sub in subviews {
            if let found = sub.firstResponderView {
                return found
            }
        }
        return nil
    }
}

/// 运行时横幅（根层挂载）：驱动会话期间常
/// 驻，停止键真实用户点按即时断；横幅自身
/// 安全面标记，驱动不可点。
struct BridgeUIDriveBanner: View {
    @ObservedObject private var engine =
        BridgeUIDriveEngine.shared
    @EnvironmentObject private var langStore: LangStore

    var body: some View {
        if let a = engine.active {
            VStack {
                HStack(spacing: 10) {
                    Text(Lang.tf(
                        "bridge.uidrive_banner",
                        ["name": a.name]))
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    13,
                                    style: .footnote),
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    Button(Lang.t(
                        "bridge.uidrive_stop")) {
                        engine.stopByUser()
                    }
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            13, style: .footnote),
                        weight: .bold))
                    .foregroundStyle(T.warning)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(T.cardBg)
                .clipShape(RoundedRectangle(
                    cornerRadius: Radius.controlS))
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .accessibilityIdentifier(
                    "moment.safety.uidrive-banner")
                Spacer()
            }
        }
    }
}

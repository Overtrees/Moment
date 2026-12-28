// 斜杠面板宽高估算（SZ216 拆分自 MomentEditorMenus，纯搬移）。
import Foundation
import SwiftUI
import UIKit

extension EditorView {
    /// 斜杠面板宽（J2-F17，Web render.rs:637-650 公
    /// 式逐项移植）：每行估宽 = 24（图标槽）+ 10（行
    /// 间距）+ 标题字数 ×16 +（有 shortcut 时 8 +
    /// 其字数 ×8）+ 22（行右内距），分组命令另 +20
    /// （最近丸预留）；内容宽初值 240、全命令取大；
    /// 面板宽 = min(360, max(220, 内容宽 + 12,
    /// 视口宽 − 24))。标题取当前呈现串（SlashCmds
    /// 数据表即呈现源，与 Web 的 i18n t() 同源口
    /// 径；i18n I4 换键后自动跟随）。
    func slashPanelWidth(viewW: CGFloat) -> CGFloat {
        var maxContent: CGFloat = 240
        for c in SlashCmds.all {
            var w: CGFloat = 24 + 10
                + CGFloat(c.title.count) * 16 + 22
            if !c.shortcut.isEmpty {
                w += 8 + CGFloat(c.shortcut.count) * 8
            }
            if c.group > 0 { w += 20 }
            if w > maxContent { maxContent = w }
        }
        // 宽公式整替（283）：viewW-24 是上限
        // 不是下限，旧式入 max 致恒 360、栏钳
        // 后内容仍按 360 溢出右缘裁切。
        return min(360, viewW - 24,
                   max(220, maxContent + 12))
    }

    /// 斜杠面板首帧构成估高（实测回写前避免跳变）：
    /// 16（内距）+ 组头数 × 30 + 行数 × 48，钳
    /// [48, 320]；空态约 120。与 slashPanel 同源
    /// （SlashCmds.rows 单源计数）。
    func slashEstimateH() -> CGFloat {
        let rows = SlashCmds.rows(editor.slashQuery)
        var headers = 0
        var cmds = 0
        for r in rows {
            switch r {
            case .head: headers += 1
            case .cmd: cmds += 1
            }
        }
        let est: CGFloat = cmds == 0
            && !editor.slashQuery.isEmpty
            ? 120
            : 16 + CGFloat(headers) * 30
                + CGFloat(cmds) * 48
        return min(max(est, 48), 320)
    }
}

// 编辑会话收口动作（SZ216 拆分自 MomentEditorHeader，纯搬移）。
import Foundation
import SwiftUI
import UIKit

extension EditorModel {
    /// 「完成」单点：页眉胶囊勾、桥面 editor.
    /// doneCapsule 的 done 动作两路同体——记行
    /// → 撤销待投递聚焦请求 → 系统辞焦 → 退出
    /// 卡编辑态。与旧页眉 finishEditing 逐项等
    /// 价：本入口不另做提交与保存（标题字段 →
    /// onEndEditing → commitTitle、块文本视图
    /// → textViewDidEndEditing 的提交/保存，
    /// 各失焦链自理）。完成记行名沿用旧行（桥
    /// 景 doneStep 的三行序断言 done ≤ kb0 ≤
    /// collapse 的首行、名随史）。沿革：0.9.123
    /// 曾随附件条迁出、0.9.125 附件条退役后
    /// 迁回本文件。
    /// 无文本输入面打开前收键盘单点
    /// （fix_ios_editor_popup_kb，用户
    /// 2026-12-15 真机图）：更多菜单/背景色/
    /// 导出/附件/头像/分享等无文本面在输入态
    /// 打开时键盘不收，弹窗被键盘安全区挤压
    /// （viewH 收缩误判横屏、底距含键盘高）。
    /// 判据：无文本输入面打开即辞焦收键盘；
    /// 文本 adjunct（斜杠/原子/链接/标题/音乐
    /// URL）不经此点、保留键盘。保会话：不退
    /// 卡编辑态、不清选区账，失焦链自理提交；
    /// 撤销待投递聚焦请求防辞焦后被拉回弹键盘，
    /// 关闭后不自动弹回，用户点正文恢复。
    func dismissKeyboardForSurface(
        reason: String) {
        DiagLog.shared.log(.info,
            "EDIT kb dismiss surface=\(reason)")
        revokePendingFocusRequest(
            via: "surface-\(reason)")
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil)
    }

    func finishEditingSession() {
        DiagLog.shared.log(.trace,
            "EDIT donecapsule done")
        // 聚焦请求收口（fix_focus_request_
        // revoke）：「完成」= 编辑会话收口——先
        // 经撤销单点清待投递聚焦请求，再发辞
        // 焦；否则请求投递/清账窗口内的 done 会
        // 被残留请求在辞焦后拉回编辑（键盘重
        // 现、branch 恒 editing，0.9.92 判读
        // §1.3）。无条件形：done 时刻任何待投
        // 递请求皆与收口相悖。
        revokePendingFocusRequest(via: "done")
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil)
        // 「完成」语义收全（fix_card_edit_
        // chrome_lifecycle）：卡编辑态与键盘编
        // 辑同为本页编辑态，完成一并退出（经状
        // 态机单点，非在席时 exitCardEdit 自守
        // 卫 no-op、行为不变）。
        exitCardEdit(via: "done")
    }
}

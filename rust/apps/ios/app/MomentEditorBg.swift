// 编辑器背景面（线 N pop 窗根治拆分）：背景色暂存/
// 生效/图单点 + 底表关闭编排修饰器。原居
// MomentEditorModelHistory 与 MomentEditorView，
// SZ216 体量锁拆分增册，行为逐字不变。
import Foundation
import SwiftUI
import UIKit

extension EditorModel {
    /// 背景色意图暂存单点（线 N pop 窗根治，生产
    /// 调用点 = 底表关闭编排发起时点）：选色/移除
    /// 色的意图在点按时点即暂存并同步落盘
    /// （saveNow 经 preparedItem 认暂存值），
    /// 220ms 出场编排只管关表面与渲染生效。L1
    /// 决策行记暂存色值与来源面，与 apply/init
    /// 回读行三段对账锁「意图→落盘→回读」。
    func stageBgSheetColor(_ hex: String?,
                           src: String = "sheet") {
        stagedBgApply = true
        stagedBgColor = hex
        DiagLog.shared.log(.info,
            "EDIT bg color stage hex=\(hex ?? "-") src=\(src)")
        saveNow()
    }

    /// 暂存意图的离场收口（pop/disappear/session
    /// 收口共用）：暂存未消费即按生效语义落模型
    /// （历史入栈+渲染值+清图），使指纹判定与
    /// saveNow 认生效值；消费后暂存清零，生效
    /// 回调以 hasStagedBg 守卫不重复入栈。
    func flushStagedBg(src: String) {
        guard stagedBgApply else { return }
        applyBgSheetColor(stagedBgColor, src: src)
    }

    /// 背景底表颜色面生效单点（生产调用点 = 底表
    /// 关闭编排）：选色/移除色恒同步清图——底表
    /// 选择语义互斥（一次只选定一个背景），图只
    /// 由 setBgImage 引入；呈现的「图优先」只管
    /// 图在位时的覆盖派生、不管选择。旧 setBgColor
    /// 即本面（调用点唯一，随图面扩容改名收口）。
    /// 生效即消费暂存（线 N）：渲染值在此翻转，
    /// 落盘已由暂存时点同步完成、本点防抖落盘
    /// 只作同值重申。L1 决策行记生效色值与来源
    /// 面（sheet/sim/bridge/disappear/session），
    /// 与 stage/init 回读行对账锁断点。
    func applyBgSheetColor(_ hex: String?,
                           src: String = "sheet") {
        pushHistory()
        bgColor = hex
        bgImageFileId = nil
        stagedBgApply = false
        stagedBgColor = nil
        DiagLog.shared.log(.info,
            "EDIT bg color apply hex=\(hex ?? "-") src=\(src)")
        scheduleSave()
    }

    /// 背景图生效单点（选图回程/移除图片）：fid
    /// 非空 = 设/换图（不清色——色是移除图后的
    /// 回落面）；nil = 移除图片（回落色/默认）。
    /// 设/换/移除三态各记一行 Diag（只记 fid）。
    func setBgImage(_ fid: String?) {
        let action = fid == nil
            ? "remove"
            : (bgImageFileId == nil ? "set" : "change")
        pushHistory()
        // 图选择是后发的显式选择，取代未消费的色
        // 暂存意图（线 N：暂存只服务底表关闭窗，
        // 不得在 preparedItem 吞掉后选的图）。
        stagedBgApply = false
        stagedBgColor = nil
        bgImageFileId = fid
        DiagLog.shared.log(.info,
            "EDIT bg image \(action) fid=\(fid ?? "-")")
        scheduleSave()
    }

}

/// 底表关闭编排（线 N）：关闭发起时点即暂存意图
/// 并同步落盘，220ms 后翻转渲染生效并卸载；离场
/// 时暂存未消费即收口生效（pop 在生效窗内完成时
/// 所选色不随析构丢失）。
struct BgCloseOrchestration: ViewModifier {
    @ObservedObject var editor: EditorModel
    @ObservedObject var ui: EditorView.EditorUI

    func body(content: Content) -> some View {
        content
            .onChange(of: ui.bgClosing) { closing in
                guard closing else { return }
                if ui.bgPendingApply {
                    editor.stageBgSheetColor(
                        ui.bgPendingColor)
                }
                let gen = ui.bgGen
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.22) {
                    guard ui.bgGen == gen,
                          ui.bgClosing else {
                        return
                    }
                    if ui.bgPendingApply,
                       editor.stagedBgApply {
                        editor.applyBgSheetColor(
                            ui.bgPendingColor)
                    }
                    ui.showBgSheet = false
                    ui.bgClosing = false
                }
            }
            .onDisappear {
                editor.flushStagedBg(
                    src: "disappear")
            }
    }
}

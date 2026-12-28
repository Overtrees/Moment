// 多选进入/勾选与子列展开（SZ216 拆分自 MomentHomeMultiSelect，纯搬移）。
import Foundation
import SwiftUI
import UIKit

extension MultiSelectStore {
    /// 长按识别点的进入动作（行修饰器共用）：与
    /// ListView.enterMultiSelect 同语义——修饰器
    /// 不持 ListView 本体，进出/切换的呈现无关部
    /// 分收在本点，ListView 侧入口转调本点（桥动
    /// 作亦经 ListView 入口）。
    func enterFromRow(id: String) {
        // 锁定验证中勾选冻结（过渡批二）。
        guard !active, !lockVerifying else { return }
        active = true
        selection = [id]
        pressingId = nil
        DiagLog.shared.log(.trace,
            "APP multi enter id=\(id)")
        // 触发确认触感（tune_longpress_feel 具名
        // 项）：离散触发事件独立于拖拽语境——编辑
        // 页拾起/落位已用同一生成器（.medium/
        // .light，MomentEditorBlockRowDrag 同式），
        // 本点同式接入 .medium；调用事实记行，设备
        // 体感终判归用户真机（生成器无回执 API、
        // 不假装已感知）。
        UIImpactFeedbackGenerator(style: .medium)
            .impactOccurred()
        DiagLog.shared.log(.trace,
            "APP multi haptic impact medium")
    }

    /// 勾选切换单点（行点按与桥 home.row 动作同
    /// 出此点）。
    func toggleFromRow(id: String) {
        // 锁定验证中不可改勾选（过渡批二）：
        // 目标集在验证发起拍冻结，改勾选会使
        // 落锁集与所见选集分叉。
        guard !lockVerifying else { return }
        if selection.contains(id) {
            selection.remove(id)
        } else {
            selection.insert(id)
        }
        DiagLog.shared.log(.trace,
            "APP multi toggle id=\(id) "
            + "n=\(selection.count)")
    }
}

extension ListView {
    func expandSublist(key: String) {
        nav.expandedKeys.insert(key)
        DiagLog.shared.log(.trace,
            "APP row expand tap \(key)")
    }
    /// 子列收起单点（与展开单点成对）。
    func collapseSublist(key: String) {
        nav.expandedKeys.remove(key)
        DiagLog.shared.log(.trace,
            "APP row collapse tap \(key)")
    }
    /// 展开提示重建（派生数据 → 旧同体闭包）：
}

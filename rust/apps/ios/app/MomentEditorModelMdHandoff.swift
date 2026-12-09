// MomentEditorModelMdHandoff.swift：EditorModel 作用域拆分（MD 编辑→预览交接面）
// 体量锁 [216] 合流拆分·纯搬移、行为等价；自 MomentEditorModelMd.swift 迁出。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    /// 编辑→预览同拍交接单点（fix_ios_h3_
    /// flash）：清 editing（分型 run→single、
    /// 宿主换 BlockRow 预览）与尾随空段物化
    /// 必须在同一无动画事务内完成——辞焦引
    /// 发的键盘收起动画事务若被行插入/移除
    /// 继承，标题行与尾随行两行淡入闪白条；
    /// disablesAnimations 使交接恒同帧落定、
    /// 无中间空白/淡入帧。两协调器失焦链与
    /// commitMdEdit 兜底三路同调本点，决策
    /// 记行（锚块/尾随增量）供 Diag 对账：
    /// handoff 行在而 branch preview 不至 =
    /// 行重评断，trails 增量与物化行互证。
    func endEditingToPreview(_ blockId: String) {
        var trails = 0
        var txn = Transaction()
        txn.disablesAnimations = true
        withTransaction(txn) {
            editingBlockId = nil
            trails = materializeMdTrails()
        }
        DiagLog.shared.log(.info,
            "EDIT md handoff \(blockId) "
            + "key=\(blockId) anim=off "
            + "trails=+\(trails)")
    }

    /// 尾随空段物化（Web materialize_trails 口径）：块级
    /// 预览段（列表段除外）之后接文末/原子块/列表段/另
    /// 一预览段时，补一真实空段落（会落盘）；编辑中块
    /// 跳过、失焦时再补。重复调用幂等。
    /// 返回本次物化增量（交接记行对账用）。
    @discardableResult
    func materializeMdTrails() -> Int {
        var inserted = 0
        var i = 0
        while i < blocks.count {
            let b = blocks[i]
            if isBlockPreviewPara(b),
               mdKind(for: b) != "list",
               editingBlockId != b.id {
                var need = false
                if i + 1 >= blocks.count {
                    need = true
                } else {
                    let next = blocks[i + 1]
                    need = BlockKind.trailAfterAtomic
                        .contains(next.type)
                        || next.isList
                        || mdKind(for: next) == "list"
                        || isBlockPreviewPara(next)
                }
                if need {
                    blocks.insert(BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "paragraph",
                        "children": [["text": ""]],
                    ]), at: i + 1)
                    inserted += 1
                    i += 2
                    continue
                }
            }
            i += 1
        }
        if inserted > 0 {
            scheduleSave()
            // 物化是真实改文档（会落盘）：补一行可稽
            // （audit_full_20261129 A-6）——同类物化
            // （空篇种子/落锚）皆有 Diag 行，独此路旧
            // 形态无行，空段去向无从对账。
            DiagLog.shared.log(.info,
                "EDIT md trails materialized +\(inserted)")
        }
        return inserted
    }

}

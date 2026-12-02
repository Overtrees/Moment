import Foundation

// ── 落盘态账本（fix_persist_premutation_leak）──
// 背景（diagnose_persist_premutation_leak 核实账）：
// 编辑器与 Library.memos 共享 BlockState 实例，编辑
// 变异在 persist 落盘前即写活实例。用户界面主面有
// 三重屏蔽（退出冲刷 / 派生缓存键含 updatedAt / 中
// 间态守卫），但直读面（首页 rowsync 封面呈报、桥
// notes 读面）与写失败后的内存派生仍可呈报未落盘
// 态。本账本为「落盘态」立单一真值源：每篇最后一
// 次落盘成功（或加载发布）的 doc 节点序以值持有，
// 直读面只读账本、不读活实例；persist 写失败时镜
// 像块按账本回滚，分歧不驻留。
//
// 记账点（全集由 Library 收口、verify [215] 锁）：
//  - 加载发布 publishMirror：全量对齐（换库零残留）；
//  - persist 成功：按实写 doc 记新账；
//  - 定删漏斗 commitPendingDeletion 成功：摘账。
// 账本只存节点字典（值语义），块实例每次现建不外
// 借——消费方对块的任何写都不回污染账本。

final class PersistedLedger {
    private var docById: [String: [[String: Any]]] = [:]

    /// 记一篇的落盘 doc（flushedNode 规范形节点序，
    /// 与 DB 内 doc 逐值一致）。
    func record(id: String, doc: [[String: Any]]) {
        docById[id] = doc
    }

    /// 以 MemoItem 的 raw doc 记账（加载发布面口径：
    /// raw 即 DB 原典，doc 键缺失按空序）。
    func record(item: MemoItem) {
        record(id: item.id,
               doc: item.raw["doc"] as? [[String: Any]]
                   ?? [])
    }

    /// 全量对齐：以给定集为准重建全账，集外 id 不
    /// 留残账（导入换库后旧库篇目零回填）。
    func align(items: [MemoItem]) {
        var next: [String: [[String: Any]]] = [:]
        for it in items {
            next[it.id] = it.raw["doc"]
                as? [[String: Any]] ?? []
        }
        docById = next
    }

    /// 摘账（定删成功后：该篇已无落盘态可言）。
    func forget(id: String) {
        docById[id] = nil
    }

    /// 落盘 doc 节点序（无账 = 该篇未落过盘）。
    func doc(id: String) -> [[String: Any]]? {
        docById[id]
    }

    /// 落盘块集：按账本节点序现建 BlockState——与
    /// 加载时 makeItem 同路（BlockState(node:)），
    /// text/runs/checked/itemStates 均自节点派生，
    /// 与落盘内容逐值一致。
    func blocks(id: String) -> [BlockState]? {
        docById[id]?.map { BlockState(node: $0) }
    }
}

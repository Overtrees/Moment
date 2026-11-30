// ── 待删集（回收集）决策核心 ────────────────
// 备忘软删两态模型（feat_recycle_bin，用户
// 2026-11-30 裁定）的判定单点：定删提交裁定、
// 撤销条「最近一篇」派生、再水化登记序。纯状态
// 机（仅 Foundation、无 UIKit/SwiftUI 依赖）：
// 输入只是 id → deletedAt 时刻的标记集，输出是
// 裁定——副作用（落盘标记、真删、列表变更）全
// 在 Library 执行面。故可独立编译做表驱动压测
// （verify [120] DC120-3），沿 MomentUndo 先例。
//
// 模型口径（用户 2026-11-30 裁定，取代旧 8 秒
// 撤销窗模型）：备忘只有两态——在库 / 在回收
// 页。软删 = 打 deletedAt 标记落盘 + 登记进待
// 删集（即回收集），持久保留、无到期、无自动
// 真删；定删只经 Library.commitPendingDeletion
// 漏斗（回收页删除/清空、桥 delete_permanent）；
// 恢复经 Library.restorePendingDeletion 任意一
// 篇。旧窗模型（每篇各自到期、到期以值键控提
// 交、再水化按剩余窗分流）的 arm/到期/分流机
// 制整套退役，本核心只保留与窗无关的两件判定：
// 定删的值键控裁定（防并发改写标记后误提旧
// 轮）与确定性排序（最近一篇派生、登记序）。

import Foundation

enum PendingDeletionCore {

    /// 定删提交裁定（值键控）：提交方捕获的标记
    /// 时刻与现行登记时刻比对——恢复摘标即自动
    /// 作废（absent）、新一轮删除改写标记后旧提
    /// 交不得动新轮（stale）。fix_consecutive_
    /// delete_crash 立，原语义与窗无关、原样保
    /// 留：提交正确性不押单一取消纪律，值键控是
    /// 第二道闸。
    enum CommitVerdict: Equatable {
        /// 登记在位且时刻与捕获时刻一致：可真删。
        case commit
        /// 未登记（已恢复 / 已提交 / 再水化未含）：
        /// 无操作。
        case absent
        /// 登记在位但时刻已变 = 已进入新一轮删除：
        /// 旧提交无权动新轮，无操作（且不得摘除
        /// 现行登记）。
        case stale
    }

    static func commitVerdict(registeredAt: Int64?,
                              armedAt: Int64) -> CommitVerdict {
        guard let registeredAt else { return .absent }
        return registeredAt == armedAt ? .commit : .stale
    }

    /// 撤销条绑定面：最近一篇 = deletedAt 最大
    /// 者；同值按 id 升序取首——结果只由标记集
    /// 决定、与字典迭代序无关（旧派生
    /// values.max 的同值结果随迭代序漂移）。
    static func latestId(in marks: [String: Int64])
        -> String? {
        marks.max { a, b in
            a.value != b.value
                ? a.value < b.value
                : a.key > b.key
        }?.key
    }

    /// 再水化登记序：标记集全量登记进回收集的
    /// 确定顺序——atMs 升序（同值 id 升序），与
    /// 字典迭代序、磁盘枚举序无关。旧窗模型的
    /// 再水化分流（按剩余窗分过期真删 / 未过期
    /// 重排计时）随到期机制退役：两态模型下标记
    /// 无「过期」概念，全部登记、无一真删。
    static func registrationOrder(
        marks: [(id: String, atMs: Int64)])
        -> [(id: String, atMs: Int64)] {
        marks.sorted {
            $0.atMs != $1.atMs
                ? $0.atMs < $1.atMs
                : $0.id < $1.id
        }
    }
}

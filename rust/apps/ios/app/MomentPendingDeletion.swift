// ── 待删集决策核心（fix_consecutive_delete_crash）──
// 备忘软删撤销窗（8 秒）的全部判定单点：到期提
// 交裁定、撤销条「最近一篇」派生、再水化分流。
// 纯状态机（仅 Foundation、无 UIKit/SwiftUI 依
// 赖）：输入只是 id → deletedAt 时刻的标记集与
// 时刻，输出是裁定——副作用（落盘标记、真删、
// 计时器、列表变更）全在 Library 执行面。故可
// 独立编译做表驱动压测（verify [120] DC120-3），
// 沿 MomentUndo 先例。
//
// 模型口径（与 Web U3 同构，main.rs soft_delete_
// memo / arm_purge）：每篇独立 deletedAt 标记落
// 盘、各自到期；到期真删以「标记值仍是 arm 时
// 的值」为提交条件（值键控）——撤销摘标即自动
// 作废、新一轮删除改写标记后旧计时不得动新轮。
// 原生旧形态只查待删集在册与否（在位键控），提
// 交正确性全押 DispatchWorkItem 取消纪律一闸；
// 本核心把值键控补成第二道闸，取消漏网时旧计
// 时也无权提交。

import Foundation

enum PendingDeletionCore {

    /// 到期提交裁定（值键控）：arm 时刻由计时器
    /// 闭包捕获、提交时与现行登记时刻比对。
    enum CommitVerdict: Equatable {
        /// 登记在位且时刻与 arm 时刻一致：可真删。
        case commit
        /// 未登记（已撤销 / 已提交 / 再水化未含）：
        /// 无操作。
        case absent
        /// 登记在位但时刻已变 = 已进入新一轮删除：
        /// 旧计时无权动新轮，无操作（且不得摘除
        /// 现行登记、不得取消现行计时）。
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

    /// 再水化计划：标记集按剩余窗分流——已过期
    /// （age ≥ 窗）归 expired 待真删，未过期归
    /// rearm 并给剩余毫秒（按此重 arm、arm 时刻
    /// 恒为原标记时刻，值键控不因重启失效）。
    /// 两列均按 atMs 升序（同值 id 升序），应用
    /// 顺序确定性。边界与 Library reload 旧内联
    /// 判定 `now - at >= window` 逐项等价。
    struct RehydratePlan: Equatable {
        var rearm: [(id: String, atMs: Int64,
                      remainingMs: Int64)]
        var expired: [String]

        static func == (a: RehydratePlan,
                        b: RehydratePlan) -> Bool {
            a.expired == b.expired
                && a.rearm.count == b.rearm.count
                && zip(a.rearm, b.rearm).allSatisfy {
                    $0.id == $1.id && $0.atMs == $1.atMs
                        && $0.remainingMs
                            == $1.remainingMs
                }
        }
    }

    static func rehydratePlan(
        marks: [(id: String, atMs: Int64)],
        now: Int64, windowMs: Int64) -> RehydratePlan {
        var plan = RehydratePlan(rearm: [], expired: [])
        let sorted = marks.sorted {
            $0.atMs != $1.atMs
                ? $0.atMs < $1.atMs
                : $0.id < $1.id
        }
        for m in sorted {
            let age = now - m.atMs
            if age >= windowMs {
                plan.expired.append(m.id)
            } else {
                plan.rearm.append(
                    (id: m.id, atMs: m.atMs,
                     remainingMs: windowMs - age))
            }
        }
        return plan
    }
}

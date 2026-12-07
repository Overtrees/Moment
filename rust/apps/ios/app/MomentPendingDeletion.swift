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
// 2026-12-03 P-11 追加（impl_recycle_autopurge）：
// 持久保留之上叠加用户可关的自动清理（待删超
// 30 天启动时经同一漏斗定删，默认开）与容量感
// 知——到期裁定与占用口径在本核心下半部，原
// 「无自动真删」自此读作「无不可关的自动真删」。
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
        switch recycleCommitVerdict(
            registeredAt: registeredAt, armedAt: armedAt) {
        case "commit": return .commit
        case "stale": return .stale
        default: return .absent
        }
    }

    /// 撤销条绑定面：最近一篇 = deletedAt 最大
    /// 者；同值按 id 升序取首——结果只由标记集
    /// 决定、与字典迭代序无关（旧派生
    /// values.max 的同值结果随迭代序漂移）。
    static func latestId(in marks: [String: Int64])
        -> String? {
        let ids = Array(marks.keys)
        return recycleLatestId(
            ids: ids, ats: ids.map { marks[$0]! })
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
        let json = recycleRegistrationOrder(
            ids: marks.map { $0.id },
            ats: marks.map { $0.atMs })
        guard let data = json.data(using: .utf8),
              let rows = try? JSONSerialization
                .jsonObject(with: data) as? [[Any]]
        else { return [] }
        return rows.compactMap { row in
            guard row.count == 2,
                  let id = row[0] as? String,
                  let at = row[1] as? NSNumber
            else { return nil }
            return (id: id, atMs: at.int64Value)
        }
    }

    // ── 自动清理与容量（impl_recycle_autopurge，
    // P-11，用户 2026-12-03 令）──────────────
    // 两态模型的持久保留口径之上叠加一条用户可
    // 关的自动清理：待删超过阈值者于启动时经定
    // 删漏斗永久删除。本核心只裁定「到期集」与
    // 「占用口径」，执行（漏斗提交/Diag/开关读
    // 写）在 Library 执行面与回收页。

    /// 自动清理阈值登记值：待删满 30 天（毫秒）。
    /// 裁定阈值唯一定义在 core
    /// recycle::AUTOPURGE_THRESHOLD_MS（经 FFI 计
    /// 划消费），本常量只作登记/对账面、不参与裁定。
    static let autopurgeThresholdMs: Int64 =
        30 * 86_400_000

    /// 开关的 UserDefaults 键（默认开：键缺失视
    /// 为开——执行面与回收页 @AppStorage 同口径
    /// 单点在此登记，防两处默认值漂移）。
    static let autopurgeDefaultsKey =
        "recycleAutopurge"

    /// 自动清理计划（纯裁定）：开关关 → 空计划；
    /// 开 → 到期者 id 集（now − atMs 严格大于阈
    /// 值，恰满 30 天整不算超期），按登记序
    /// （atMs 升序、同值 id 升序）返回——执行面
    /// 逐个以登记时刻走定删漏斗值键控提交。
    static func autopurgePlan(
        enabled: Bool,
        marks: [(id: String, atMs: Int64)],
        nowMs: Int64) -> [String] {
        recycleAutopurgePlan(
            enabled: enabled,
            ids: marks.map { $0.id },
            ats: marks.map { $0.atMs },
            nowMs: nowMs)
    }

    /// 任意 JSON 值递归引用普查（core
    /// attachment_refs_in_memo_json 同语义：
    /// fileId 键的字符串值 + items 的字符串元
    /// 素，空串不计）——与场景侧
    /// ScenarioAttachmentHygiene.collectRefs 逐
    /// 项同义，容量口径的生产面落点在此。
    static func collectRefs(
        _ v: Any, into out: inout Set<String>) {
        if let dict = v as? [String: Any] {
            for (k, val) in dict {
                if k == "fileId",
                   let s = val as? String,
                   !s.isEmpty {
                    out.insert(s)
                } else if k == "items",
                          let arr = val as? [Any] {
                    for el in arr {
                        if let s = el as? String,
                           !s.isEmpty {
                            out.insert(s)
                        }
                    }
                }
                collectRefs(val, into: &out)
            }
        } else if let arr = v as? [Any] {
            for el in arr {
                collectRefs(el, into: &out)
            }
        }
    }

    /// 一篇备忘（raw 原文）的附件引用集。
    static func refs(ofRaw raw: [String: Any])
        -> Set<String> {
        var out = Set<String>()
        collectRefs(raw, into: &out)
        return out
    }

    /// 回收占用口径（纯函数）：两面合计——附
    /// 件面：计入集 = 回收集引用集 − 在库引用
    /// 集（与在库共享的附件定删也回收不到、不
    /// 计其体积），按 sizes 求和、缺条目计 0
    /// （不虚报）；内容面（fix_recycle_
    /// footprint_content 扩）：待删各篇的内容
    /// 载荷字节，按 pendingIds 对 contentSizes
    /// 求和（在库篇不计、缺条目计 0），载荷口
    /// 径在 core content_payload_bytes——只计
    /// 实际内容（文本/卡片载荷），结构包装与
    /// 附件引用不计、空篇恰为 0。bytes = 两面
    /// 合计，即清空回收页可释放的实占，与定删
    /// 漏斗回收账同口径。
    static func footprint(
        pendingRefs: Set<String>,
        liveRefs: Set<String>,
        sizes: [String: Int64],
        pendingIds: Set<String> = [],
        contentSizes: [String: Int64] = [:])
        -> (fids: Set<String>, bytes: Int64,
            textBytes: Int64) {
        let counted = pendingRefs
            .subtracting(liveRefs)
        var bytes: Int64 = 0
        for fid in counted {
            bytes += sizes[fid] ?? 0
        }
        var textBytes: Int64 = 0
        for id in pendingIds {
            textBytes += contentSizes[id] ?? 0
        }
        return (counted, bytes + textBytes,
                textBytes)
    }
}

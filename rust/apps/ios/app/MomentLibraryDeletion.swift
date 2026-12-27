// 删除与撤销衔接（上帝文件第二轮拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）：
// Library extension——待删标记/撤销 toast/回收衔接。
// 存储属性恒住 MomentLibrary.swift 类体（extension
// 不能含存储属性），本文件只含方法。
import Foundation
import SwiftUI
import UIKit

extension Library {
    /// 待删标记落盘：以 raw 为底只改 deletedAt 键
    /// （置值 = 打标、传 nil = 摘标），不碰
    /// updatedAt（Web soft_delete/undo 同——删与
    /// 撤销不影响排序和时间显示）。失败记 error
    /// 并回 false——软删入口据此中止（fix_
    /// consecutive_delete_crash：标记是软删的耐
    /// 久前提，落盘失败不得继续摘除/登记）。
    @discardableResult
    func persistDeletionMark(_ item: MemoItem,
                                     atMs: Int64?) -> Bool {
        if writeBlocked("delete") { return false }
        var memo = item.raw
        memo["id"] = item.id
        // 新建篇 raw 未回填（persist 另组 JSON）：
        // 缺 createdAt 致标记落盘被 core 拒、硬删
        // 失败（empty-note pristine 实证）。缺键
        // 以 item 本体补齐，不覆既有 raw 值。
        if memo["createdAt"] == nil {
            memo["createdAt"] = item.createdAt
        }
        if memo["updatedAt"] == nil {
            memo["updatedAt"] = item.updatedAt
        }
        if memo["title"] == nil {
            memo["title"] = item.title
        }
        if memo["pinned"] == nil {
            memo["pinned"] = item.pinned
        }
        if memo["blocks"] == nil {
            memo["blocks"] = item.blocks.map {
                $0.flushedNode()
            }
        }
        if let atMs {
            memo["deletedAt"] = NSNumber(value: atMs)
        } else {
            memo.removeValue(forKey: "deletedAt")
        }
        guard let lib,
              let data = try? JSONSerialization.data(
                withJSONObject: memo),
              let s = String(data: data, encoding: .utf8)
        else {
            DiagLog.shared.log(.error,
                "待删标记落盘失败 id=\(item.id)")
            return false
        }
        do {
            try lib.upsertMemoJson(json: s)
            return true
        } catch {
            DiagLog.shared.log(.error,
                "待删标记落盘失败 id=\(item.id): \(error)")
            return false
        }
    }

    /// toast 呈现 arm（纯呈现计时，用户
    /// 2026-11-30 裁定）：收起闭包只收起 toast
    /// 本身——不提交、不摘登记、不触任何删除
    /// 状态；过期零副作用是两态模型的硬约束，
    /// 此处是其唯一执行点。
    /// 呈现时序（fix_delete_crash_0981 重构）：
    /// 本函数只登记呈现请求，真呈现（置
    /// undoToastId + 起收起计时）延到下一主
    /// 拍——调用方 softRemove 的同步段刚改完
    /// memos/pendingDeletions，List 行阵 diff
    /// 在本周期内先行独占完成，toast 插入落
    /// 后续周期，呈现段复合度收敛为每周期一
    /// 件事（两次真机删除死亡同死于该复合周
    /// 期，定界见该报告）。呈现轮次 token 防
    /// 过期：连删时旧请求被新请求取消 + 轮次
    /// 不符自弃；待呈现期被收起（恢复/定删/
    /// reload）则永不呈现——终点与旧同步形
    /// 态同为「toast 不在屏、状态正确」。
    private func presentUndoToast(id: String) {
        undoToastPresentWork?.cancel()
        undoToastPresentToken += 1
        undoToastPendingId = id
        let token = undoToastPresentToken
        let work = DispatchWorkItem { [weak self] in
            guard let self,
                  self.undoToastPresentToken == token
            else { return }
            self.undoToastPresentWork = nil
            self.undoToastPendingId = nil
            self.undoToastWork?.cancel()
            self.undoToastId = id
            // 呈现段终点耐久行（fix_delete_
            // crash_0981 分段打点 P3）：呈现执
            // 行点同点记行 + 刷盘——与首页派生
            // 段 P1、对账段 P2（rows sync）三
            // 行把软删后的呈现段钉成三段，下
            // 次同类事故读盘上最后一行即死亡
            // 段上界（普通行 1s 节流、进程死即
            // 丢，故本行走 flushNow 耐久口径，
            // DC120-2 落点改判 4→5 注沿革）。
            DiagLog.shared.log(.trace,
                "APP home toast present id=\(id)")
            DiagLog.shared.flushNow()
            let dismiss = DispatchWorkItem {
                [weak self] in
                guard let self,
                      self.undoToastId == id
                else { return }
                self.undoToastId = nil
                self.undoToastWork = nil
                // 到期退场同散撤销组（与收起单点
                // 同口径：组只在 toast 在屏期成立）。
                self.undoToastGroup = []
            }
            self.undoToastWork = dismiss
            DispatchQueue.main.asyncAfter(
                deadline: .now() + .milliseconds(
                    Int(Self.undoToastMs)),
                execute: dismiss)
        }
        undoToastPresentWork = work
        DispatchQueue.main.async(execute: work)
    }

    /// toast 收起（恢复命中呈现篇 / 定删命中 /
    /// 镜像换代时）：取消待呈现 + 收已呈现，只
    /// 清呈现态，待删集分毫不动。
    func dismissUndoToast() {
        undoToastPresentWork?.cancel()
        undoToastPresentWork = nil
        undoToastPresentToken += 1
        undoToastPendingId = nil
        undoToastWork?.cancel()
        undoToastWork = nil
        undoToastId = nil
        // 撤销组随 toast 同生命周期：收起即组散
        // （组撤销只在 toast 在屏期成立）。
        undoToastGroup = []
    }

    /// 按目标收起（fix_cover_fid_follow 收起单
    /// 点）：目标命中已呈现（undoToastId）或
    /// 待呈现（undoToastPendingId）任一态即收
    /// 起——定删/恢复的收起判据一律经此点，
    /// 待呈现窗内的同拍提交/恢复自此结构性覆
    /// 盖，不再依赖调用方与呈现拍的时序。
    func dismissUndoToast(ifTargeting id: String) {
        if undoToastId == id
            || undoToastPendingId == id {
            dismissUndoToast()
        }
    }

    /// 软删（feat_recycle_bin 两态模型）：打标落
    /// 盘 + 列表摘除 + 登记待删集（= 进回收页），
    /// 到此即完成——无计时、无到期；随后只起
    /// toast 呈现（纯反馈 + 快捷撤销）。连删多
    /// 篇互不影响（fix_consecutive_delete_crash
    /// 的身份键控/落盘前提沿用）。
    func softRemove(_ item: MemoItem) {
        if writeBlocked("delete") { return }
        // 删除点按意图行（G4），与定删结果行成对。
        DiagLog.shared.log(.info,
            "APP row delete tap \(item.id)")
        guard let staged = stagePendingDeletion(item)
        else { return }
        let now = staged.atMs
        // 单篇软删恒空撤销组（撤销目标 = 本篇）。
        undoToastGroup = []
        presentUndoToast(id: item.id)
        // 提交点耐久行（fix_single_delete_
        // crash，0.9.81 合流保留）：模型层变更
        // （摘除/登记/toast 呈现）全部落定后记
        // 行 + 刷盘——与变更前的意图/落盘两行
        // 把死亡窗二分：2026-11-29 连删与
        // 2026-11-30 单删两次事故都只见落盘
        // 行、不见 rows sync 行，死亡点在「落
        // 盘后、呈现同步前」的整段里不可再
        // 分；本行在位后，后续事故若本行在盘
        // 而 rows sync 缺失，死亡点即钉在呈现
        // 同步（List diff）一段，反之在本函数
        // 变更尾段。旧 arm 调用随撤销窗整套退
        // 役（feat_recycle_bin 两态模型）。
        DiagLog.shared.log(.info,
            "软删提交 id=\(staged.item.id) at=\(now)")
        DiagLog.shared.flushNow()
    }

    /// 待删登记核心（用户软删与内部静默删除的
    /// 共享单点）：身份键控回现行项 → 打标 →
    /// 落盘（失败整支中止）→ 摘列表 → 登记待
    /// 删集。呈现（意图行/toast/提交行）不入
    /// 核心——由两条通道各自在核心外侧承担，
    /// 语义自此分开（fix_cover_fid_follow）。
    /// - Returns: 登记后的项与登记时刻；只读
    ///   拦截/落盘失败为 nil（调用方据此中止）。
    private func stagePendingDeletion(
        _ item: MemoItem
    ) -> (item: MemoItem, atMs: Int64)? {
        if writeBlocked("delete") { return nil }
        // 身份键控（fix_consecutive_delete_
        // crash）：以 id 回模型现行项为准——调用
        // 方传入的是视图/桥读时刻的快照，其 raw
        // 过期时 persistDeletionMark 的整篇
        // upsert 会把存量文档静默回滚；Web
        // soft_delete_memo 按 id 在模型内解析、
        // 原生旧形态独吞快照，此分叉在此收口。
        let live = memos.first { $0.id == item.id }
            ?? item
        var it = live
        let now = Self.epochMs()
        it.raw["deletedAt"] = NSNumber(value: now)
        // 标记落盘是软删的耐久前提：失败即中止
        // （列表不动、待删不登记、错误行已记）——
        // 旧形态吞失败继续摘除登记，杀进程重开
        // 无标记、本篇静默复活（与 remove 失败保
        // 留列表项同口径）。
        guard persistDeletionMark(it, atMs: now)
        else { return nil }
        DiagLog.shared.log(.info,
            "软删落盘 id=\(it.id) at=\(now)")
        // 落盘行在列表变更前刷盘（fix_
        // consecutive_delete_crash）：进程若死
        // 于变更后的 UI 更新窗，磁盘日志仍能还
        // 原删除链走到哪一步——2026-11-29 事故
        // 中第 4 篇的 tap 行正是被普通行 1s 节流
        // 吞没、死后无从稽考。
        DiagLog.shared.flushNow()
        memos.removeAll { $0.id == item.id }
        touchMemos()
        pendingDeletions[item.id] = (it, now)
        return (it, now)
    }

    /// 批量软删（impl_list_multiselect 多选删除）：
    /// 与单篇 softRemove 同链——逐篇经登记核心
    /// stagePendingDeletion（身份键控/打标落盘/
    /// 摘列表/登记待删集逐项同口径，不新开删除
    /// 路径），呈现收敛为一次 toast：呈现目标 =
    /// 末篇（最近一篇语义），撤销组 = 全部实登记
    /// 篇 id（提交序），toast 撤销整组恢复（见
    /// restoreUndoToastGroup）。逐篇落盘失败只跳
    /// 该篇（核心已记 error 行），余篇继续——批
    /// 量账以实登记集为准，意图行与提交行对账。
    func softRemoveBatch(_ items: [MemoItem]) {
        if writeBlocked("delete") { return }
        DiagLog.shared.log(.info,
            "APP multi delete tap n=\(items.count) "
            + "ids=\(items.map(\.id).joined(separator: ","))")
        var stagedIds: [String] = []
        for item in items {
            if stagePendingDeletion(item) != nil {
                stagedIds.append(item.id)
            }
        }
        guard let last = stagedIds.last else {
            DiagLog.shared.log(.warn,
                "批量软删零登记（全数落盘失败或"
                + "只读）n=\(items.count) src=library-recycle")
            return
        }
        undoToastGroup = stagedIds
        presentUndoToast(id: last)
        DiagLog.shared.log(.info,
            "批量软删提交 n=\(stagedIds.count)/"
            + "\(items.count) "
            + "ids=\(stagedIds.joined(separator: ","))")
        DiagLog.shared.flushNow()
    }

    /// 撤销组整组恢复（多选删除的 toast 撤销面）：
    /// 逐篇走 restorePendingDeletion 同一核心（逆
    /// 提交序，与连删后逐篇撤销的终态等价：全组
    /// 回列表、摘标落盘逐篇为据）。组在首篇恢复
    /// 命中呈现目标时随 toast 收起清空——本函数
    /// 先把组取到本地再逐篇恢复，不受中途清空影
    /// 响。返回实恢复篇数（消费方/场景对账面）。
    @discardableResult
    func restoreUndoToastGroup() -> Int {
        let group = undoToastGroup
        guard group.count > 1 else {
            if let only = group.first {
                return restorePendingDeletion(id: only)
                    ? 1 : 0
            }
            return 0
        }
        var restored = 0
        for id in group.reversed() {
            if restorePendingDeletion(id: id) {
                restored += 1
            }
        }
        undoToastGroup = []
        DiagLog.shared.log(.info,
            "批量撤销恢复 n=\(restored)/\(group.count)")
        DiagLog.shared.flushNow()
        return restored
    }

    /// 静默内部删除（fix_cover_fid_follow 语义
    /// 解耦）：内部清扫专用入口——与 softRemove
    /// 共享登记核心，但不发用户意图行、不 arm
    /// 撤销 toast、不经任何待删呈现语义；调用
    /// 方随后以 commitPendingDeletion 定删（删
    /// 除漏斗与回收账与用户通道同体）。消费方
    /// 限内部清扫：OrphanSweep.sweepFixtures、
    /// 场景 sweep、UITest 夹具清理与定删步。
    /// 账行以 internal 前缀自记，与用户删除链
    /// 在 Diag 中可分。
    func removeSilently(_ item: MemoItem) {
        guard let staged = stagePendingDeletion(item)
        else { return }
        DiagLog.shared.log(.info,
            "APP internal delete staged "
            + "id=\(staged.item.id) at=\(staged.atMs)")
        DiagLog.shared.flushNow()
    }

    /// 恢复回收集内任意一篇（feat_recycle_bin 核
    /// 心操作单点）：摘标落盘 + 摘登记 + 回列表。
    /// 消费方三处同体——首页撤销 toast（经
    /// undoDeletion 取最近一篇）、回收页单项恢
    /// 复、桥 notes_restore_deleted。摘标落盘是
    /// 恢复的耐久前提（audit_full_20261129 E-1
    /// 沿革，旧 undoDeletion 同口径）：先落盘成
    /// 功才摘登记/回列表，失败整支中止——盘上
    /// deletedAt 仍在而会话内已「恢复」即静默分
    /// 叉。旧形态只有 undoDeletion 一路、只认最
    /// 近一篇；任意篇恢复的能力缺口在此补齐，
    /// undoDeletion 降为取最近一篇的薄包装。
    /// - Returns: 是否恢复成功（未登记 / 只读拦
    ///   截 / 落盘失败均 false，消费方据此如实回
    ///   执）。
    @discardableResult
    func restorePendingDeletion(id: String) -> Bool {
        if writeBlocked("delete") { return false }
        guard let entry = pendingDeletions[id]
        else { return false }
        var it = entry.item
        it.raw.removeValue(forKey: "deletedAt")
        guard persistDeletionMark(it, atMs: nil)
        else { return false }
        pendingDeletions[id] = nil
        dismissUndoToast(ifTargeting: id)
        memos.append(it)
        memos.sort(by: Self.memoOrder)
        touchMemos()
        // 恢复结果行（fix_consecutive_delete_
        // crash：删除链全程可稽——tap/落盘/定删/
        // 再水化/恢复各一步一行）。
        DiagLog.shared.log(.info,
            "撤销删除 id=\(id)")
        DiagLog.shared.flushNow()
        return true
    }

    /// 撤销最近一篇待删（首页 toast 与桥旧口径
    /// 的绑定面）：目标经待删核心 latestId 派
    /// 生，本体走 restorePendingDeletion 同一核
    /// 心操作。
    func undoDeletion() {
        guard let target = pendingDeletion else { return }
        restorePendingDeletion(id: target.id)
    }

    /// 直接提交入口（桥永删 / 回收页删除与清空
    /// / 场景清理 / 夹具收尾）：提交当前登记轮
    /// 次——以现行登记时刻作捕获时刻走值键控同
    /// 路；未登记即无操作。
    func commitPendingDeletion(id: String) {
        guard let at = pendingDeletions[id]?.atMs
        else { return }
        commitPendingDeletion(id: id, armedAtMs: at)
    }

    /// 定删漏斗的回收收口点（fix_orphan_
    /// attachment_gc）：FFI removeMemo 是全库
    /// 唯一定删通道——删行与孤儿附件回收在
    /// storage 同一事务内落定（回收判据/失败
    /// 口径见 storage reclaim_orphans_tx）；
    /// 本函数收口回收的端侧账：派生缩略图
    /// （MediaThumbStore 同 fid）随源一并清、
    /// 名册/类型注册表缓存（attachmentNames /
    /// attachmentTypes）按回收 id 集同摘（磁
    /// 盘清单条目已在事务内摘除，端侧缓存是其
    /// 会话镜像，不摘则会话内持续报已回收附
    /// 件 present——fix_gc_scene_step5_
    /// adjudicate 定界的产品面残留）、回收
    /// 件数/字节数记 Diag 行、扫描未成
    /// （skipped）记 warn 留待下次定删。定删
    /// 唯一漏斗 commitPendingDeletion 经此点
    /// 落盘（回收页删除/清空、桥永删、场景清
    /// 理同出漏斗；0.9.81 合流注：旧窗模型下
    /// 的启动再水化过期清理与 remove 直删两
    /// 路已随两态模型退役），不许任何调用方
    /// 直调 lib.removeMemo。
    func removeMemoWithReclaim(id: String,
                               via lib: MomentLibrary)
        throws {
        let line = try lib.removeMemo(id: id)
        let r = Self.parseReclaim(line)
        if r.skipped {
            DiagLog.shared.log(.warn,
                "ATTACH reclaim skipped memo=\(id)"
                + "（引用扫描未成，孤儿保留"
                + "待下次定删） src=library-attach")
        } else if r.count > 0 {
            // 端侧派生/注册面随回收 id 集同摘：
            // 缩略图磁盘缓存 + 名册/类型注册表
            // 内存缓存（摘除键严格等于 FFI 回
            // 串的实回收集——skipped 时回收未
            // 发生、零摘除，保留待下次定删）。
            var registryChanged = false
            for fid in r.ids {
                MediaThumbStore.remove(fid: fid)
                // 呈现真值同摘（feat_media_
                // scheduling_4dim）：字节已被回
                // 收、内存解码层（双池/驻留/背
                // 景派生）不得再供该图回呈——经
                // MediaDecode 失效单点同摘 + 广
                // 播，已挂载面收敛到占位/无图。
                // 回收 id 集恒为已无备忘引用的孤
                // 儿 fid、摘除不误伤在用图。
                MediaDecode.invalidate(fid: fid)
                if attachmentNames.removeValue(forKey: fid) != nil {
                    registryChanged = true
                }
                if attachmentTypes.removeValue(forKey: fid) != nil {
                    registryChanged = true
                }
            }
            if registryChanged {
                touchManifest()
            }
            DiagLog.shared.log(.info,
                "ATTACH reclaim memo=\(id) "
                + "n=\(r.count) bytes=\(r.bytes) "
                + "ids=\(r.ids.joined(separator: ","))")
        }
    }

    /// 回收统计行解析（FFI removeMemo 结果串
    /// `reclaimed=N bytes=B skipped=S ids=a,b,c`，
    /// 按键扫描、未知键忽略，与 import 统计行同
    /// 纪律）。解析不出按零回收对待——删除已落
    /// 定，账面缺失不反转成败（缩略图残留由其
    /// LRU 自行收口）。
    static func parseReclaim(_ s: String)
        -> (count: Int, bytes: Int,
            skipped: Bool, ids: [String]) {
        var count = 0
        var bytes = 0
        var skipped = false
        var ids: [String] = []
        for part in s.split(separator: " ") {
            let kv = part.split(
                separator: "=", maxSplits: 1)
            guard kv.count == 2 else { continue }
            switch kv[0] {
            case "reclaimed":
                count = Int(kv[1]) ?? 0
            case "bytes":
                bytes = Int(kv[1]) ?? 0
            case "skipped":
                skipped = kv[1] == "1"
            case "ids":
                ids = kv[1]
                    .split(separator: ",")
                    .map(String.init)
            default:
                break
            }
        }
        return (count, bytes, skipped, ids)
    }

    /// 单篇定删（全定删的唯一漏斗——回收页删除/
    /// 清空、桥永删、场景清理同出此口；孤儿回
    /// 收线 fix/orphan-attachment-gc 锚在此口内
    /// 收附件）。批 C 结果口径沿用：删成功才记
    /// 已删除，失败/lib 未开记 error。提交先经
    /// 待删核心值键控裁定（fix_consecutive_
    /// delete_crash）：登记时刻与捕获时刻不一
    /// 致 = 已恢复后重删的新一轮，旧提交无权动
    /// 新轮（不摘登记）。登记只在真删成功后摘
    /// 除（audit_full_20261129 E-2）：失败/只读
    /// 拦截/库未开三路均保留登记并如实记行——
    /// 篇留在回收集内可重试（回收页再点删除、
    /// 或重启按落盘标记再水化），不落「不在列
    /// 表、不在集、标记在盘」的悬空态。旧窗模
    /// 型在此三路重 arm 整窗自愈，arm 机制退役
    /// 后自愈面即「登记 + 标记」本身，无需计时。
    func commitPendingDeletion(id: String,
                               armedAtMs: Int64) {
        switch PendingDeletionCore.commitVerdict(
            registeredAt: pendingDeletions[id]?.atMs,
            armedAt: armedAtMs) {
        case .absent:
            return
        case .stale:
            DiagLog.shared.log(.info,
                "定删跳过（轮次已变）id=\(id) src=library-recycle")
            return
        case .commit:
            break
        }
        if writeBlocked("delete") {
            DiagLog.shared.logOnce(
                "commit-blocked-\(id)", .warn,
                "定删被只读拦截（保留待删登记）"
                + "id=\(id)")
            return
        }
        if let lib {
            do {
                try removeMemoWithReclaim(id: id, via: lib)
                pendingDeletions[id] = nil
                // 落盘态摘账（fix_persist_
                // premutation_leak）：篇已定删、
                // 无落盘态可言，账本不留残账。
                persistedLedger.forget(id: id)
                dismissUndoToast(ifTargeting: id)
                DiagLog.shared.log(.info,
                    "备忘已删除（定删）id=\(id)")
                // 定删是删除链的破坏性落点：结果
                // 行立即刷盘，进程随后死亡也不丢
                // 这条事实（同 softRemove 口径）。
                DiagLog.shared.flushNow()
            } catch {
                DiagLog.shared.log(.error,
                    "删除失败 id=\(id): \(error)" + " src=library-delete")
            }
        } else {
            DiagLog.shared.log(.error,
                "删除失败（库未打开）id=\(id)" + " src=library-delete")
        }
    }

    /// 自动清理开关现值（默认开）：键缺失视为
    /// 开——与回收页 @AppStorage 的默认值同口径
    /// （键名单点在待删核心 autopurgeDefaultsKey）。
    var recycleAutopurgeEnabled: Bool {
        let d = UserDefaults.standard
        guard d.object(
            forKey: PendingDeletionCore
                .autopurgeDefaultsKey) != nil
        else { return true }
        return d.bool(
            forKey: PendingDeletionCore
                .autopurgeDefaultsKey)
    }

    /// 启动自动清理（impl_recycle_autopurge，
    /// P-11）：挂 Library.load 完成收尾、与
    /// OrphanSweep 同点——全量发布后待删集已按
    /// 落盘标记再水化完备。到期计划经待删核心
    /// 单点裁定，逐篇以登记时刻走定删漏斗
    /// commitPendingDeletion(id:armedAtMs:)
    /// （全定删唯一漏斗，不新开删除路径；孤儿
    /// 附件回收在漏斗内同程收口）。快照保留策
    /// 略（桥快照 10 份/7 天）是备份域、与本清
    /// 理不同面，互不触碰。决策行每启动一行：
    /// 开关态/到期数/实清数恒记，未执行（只读
    /// 拦截）亦记行——非事件可稽（红线 9）。
    func runRecycleAutopurge() {
        let enabled = recycleAutopurgeEnabled
        let marks = pendingDeletions.map {
            (id: $0.key, atMs: $0.value.atMs)
        }
        let plan = PendingDeletionCore.autopurgePlan(
            enabled: enabled, marks: marks,
            nowMs: Self.epochMs())
        if writeBlocked("delete") {
            DiagLog.shared.log(.info,
                "RECYCLE autopurge skip readonly"
                + " enabled=\(enabled ? 1 : 0)"
                + " due=\(plan.count) src=library-recycle")
            return
        }
        var purged = 0
        var lockedSkipped = 0
        for id in plan {
            guard let entry = pendingDeletions[id]
            else { continue }
            // 到期锁定跳过（锁定批一）：自动清理
            // 永不定删锁定篇，留回收页计数提示、
            // 手动定删先验证。跳过计数入决策行。
            if entry.item.locked {
                lockedSkipped += 1
                continue
            }
            commitPendingDeletion(
                id: id, armedAtMs: entry.atMs)
            if pendingDeletions[id] == nil {
                purged += 1
            }
        }
        DiagLog.shared.log(.trace,
            "RECYCLE autopurge check"
            + " enabled=\(enabled ? 1 : 0)"
            + " due=\(plan.count) purged=\(purged)"
            + " locked_skip=\(lockedSkipped)"
            + " src=library-recycle")
        if purged > 0 {
            DiagLog.shared.flushNow()
        }
    }

    /// 回收占用（呈现真值，回收页容量行单点）：
    /// 篇数 = 待删集量；体积 = 待删独占附件的
    /// 实占字节 + 待删各篇的内容载荷字节（口
    /// 径在待删核心 footprint：附件减与在库共
    /// 享者、内容只计实际载荷——结构包装与引
    /// 用不计、空篇恰为 0），体积源经 FFI
    /// attachmentSizesJson / memoContentSizesJson
    /// 只读长度与载荷、不取字节本体。库未开/
    /// 附件源失败回 (篇数, 0)；内容源失败降级
    /// 只计附件面（Diag 行 textSrc=err 记账、
    /// 不清零已得面）。
    func recycleFootprint()
        -> (count: Int, bytes: Int64) {
        let count = pendingDeletions.count
        guard let lib,
              let json = try? lib
                .attachmentSizesJson(),
              let data = json.data(using: .utf8),
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: NSNumber]
        else { return (count, 0) }
        var sizes: [String: Int64] = [:]
        for (k, v) in obj {
            sizes[k] = v.int64Value
        }
        var contentSizes: [String: Int64] = [:]
        var contentOk = false
        if let cjson = try? lib
                .memoContentSizesJson(),
           let cdata = cjson.data(using: .utf8),
           let cobj = try? JSONSerialization
                .jsonObject(with: cdata)
                as? [String: NSNumber] {
            for (k, v) in cobj {
                contentSizes[k] = v.int64Value
            }
            contentOk = true
        }
        var pendingRefs = Set<String>()
        for entry in pendingDeletions.values {
            pendingRefs.formUnion(
                PendingDeletionCore.refs(
                    ofRaw: entry.item.raw))
        }
        var liveRefs = Set<String>()
        for m in memos {
            liveRefs.formUnion(
                PendingDeletionCore.refs(
                    ofRaw: m.raw))
        }
        let fp = PendingDeletionCore.footprint(
            pendingRefs: pendingRefs,
            liveRefs: liveRefs, sizes: sizes,
            pendingIds: Set(pendingDeletions.keys),
            contentSizes: contentSizes)
        DiagLog.shared.log(.trace,
            "RECYCLE footprint n=\(count)"
            + " attach=\(fp.bytes - fp.textBytes)"
            + " text=\(fp.textBytes)"
            + " total=\(fp.bytes)"
            + " textSrc=\(contentOk ? "ok" : "err")")
        return (count, fp.bytes)
    }

}

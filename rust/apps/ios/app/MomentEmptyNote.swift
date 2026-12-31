// 新建空笔记退出不保存（用户 2026-12-15）：
// 本次新建且内容指纹与新建初始快照等值者，
// 退出编辑会话时硬删、不进回收；存量篇打开
// 退出永不走本机制。机制选择（审计账）：
// create() 即时落盘+入列是头像通道/桥在席/
// 列表镜像/导出等消费面的共同前提，延迟落盘
// 须逐面改判未落盘篇的身份与可见性，牵动面
// 远大于收益；故保留即时落盘，另以库内 meta
// 标记（与库同生共死、不入备忘 JSON、不随
// 导出/同步外泄）记「本次新建未收口 + 初始
// 指纹」，杀进程/崩溃后启动清理按落盘指纹
// 同判据收口。编辑后删空/撤销回初始态同按
// 指纹等值判（等值不保存，用户裁定登记）。
import Foundation
import SwiftUI
import UIKit

/// 内容指纹单源：标题/正文块/头像/背景色/
/// 背景图/双栏布局/置顶全字段规范序列化。
/// 归一口径（登记）：块与行内原子的 id 不入
/// 指纹（删空后新空段 id 必变、内容等值仍须
/// 判等；同内容换 id 视为未编辑）；标签是正
/// 文 hashtag 文本、随 doc 入账；头像 nil 与
/// 空串同归空；合成标题（空标题提交回退
/// 「无标题」）由会话/标记的 syntheticTitle
/// 归一回空，用户明打同一串则为真编辑。
enum EmptyNote {
    static func fingerprint(
        title: String, doc: [[String: Any]],
        bgColor: String?, bgImageFileId: String?,
        layout: [String: Any]?, pinned: Bool,
        avatar: String?, locked: Bool = false
    ) -> String {
        let payload: [String: Any] = [
            "title": title,
            "pinned": pinned,
            "locked": locked,
            "doc": canonicalDoc(stripIds(doc)),
            "bgColor": bgColor ?? NSNull(),
            "bgImage": bgImageFileId ?? NSNull(),
            "layout": layout.map { stripIds($0) }
                ?? NSNull(),
            "avatar": avatar ?? "",
        ]
        guard let data = try? JSONSerialization
                .data(withJSONObject: payload,
                      options: [.sortedKeys]),
              let s = String(data: data,
                             encoding: .utf8)
        else {
            // 理论不可达（载荷全 JSON 形）：唯一
            // 串兜底使等值判恒假、宁留勿删。
            return "unserializable-"
                + UUID().uuidString
        }
        return s
    }

    /// 落盘篇指纹（启动清理面）：doc 取 raw
    /// 落盘形（flushedNode 规范形，与会话面
    /// blocks.flushedNode 同形）；syntheticTitle
    /// 在位且标题恰为其值时归一回空。
    static func fingerprint(
        item: MemoItem, avatar: String?,
        syntheticTitle: String?
    ) -> String {
        let title = syntheticTitle != nil
            && item.title == syntheticTitle
            ? "" : item.title
        return fingerprint(
            title: title,
            doc: item.blocks.map {
                $0.flushedNode()
            },
            bgColor: item.bgColor,
            bgImageFileId: item.bgImageFileId,
            layout: item.raw["layout"]
                as? [String: Any],
            pinned: item.pinned,
            avatar: avatar, locked: item.locked)
    }

    private static func stripIds(_ v: Any) -> Any {
        if var d = v as? [String: Any] {
            d.removeValue(forKey: "id")
            return d.mapValues { stripIds($0) }
        }
        if let a = v as? [Any] {
            return a.map { stripIds($0) }
        }
        return v
    }

    /// doc 规范形：无内容行内子项（空 text 且
    /// 无真值标记/子节点）不入指纹——删空后
    /// children 在 [] 与 [{"text":""}] 间随落盘
    /// 时序漂移（保存重解析归一），形态差不
    /// 得判内容 diverged（empty-note 景实证：
    /// 编辑删空退出被误判 keep）。
    private static func canonicalDoc(_ v: Any) -> Any {
        if var d = v as? [String: Any] {
            if let kids = d["children"] as? [Any] {
                d["children"] = kids.compactMap {
                    child -> Any? in
                    guard let c = child
                        as? [String: Any],
                        (c["text"] as? String) == "",
                        c["children"] == nil,
                        !c.contains(where: { k, val in
                            k != "text"
                                && !(val is NSNull)
                                && (val as? Bool) != false
                                && (val as? String) != ""
                        })
                    else { return canonicalDoc(child) }
                    return nil
                }
            }
            return d.mapValues { canonicalDoc($0) }
        }
        if let a = v as? [Any] {
            return a.map { canonicalDoc($0) }
        }
        return v
    }
}

/// 本次新建会话账（EditorModel 单字段持有）：
/// 初始指纹 + 合成标题 + 收口/已丢弃两位。
struct EmptyNewNoteSession {
    let fingerprint: String
    var syntheticTitle: String?
    var settled = false
    var discarded = false
}

extension EditorModel {
    /// 新建入口武装（createAndOpen 唯一调用）：
    /// 初始指纹由新建篇本体算出、标记同点落
    /// meta——会话内退出判与杀进程后启动判共
    /// 用同一指纹值。
    func armEmptyNewNote() {
        // 初始指纹认会话面当前值（与退出判同
        // 面 flushedNode；raw doc 形态差曾致等
        // 值恒假、pristine 不丢弃 audit 实证）。
        emptyNewNote = EmptyNewNoteSession(
            fingerprint: "")
        let fingerprint =
            emptyNewNoteCurrentFingerprint()
        emptyNewNote = EmptyNewNoteSession(
            fingerprint: fingerprint)
        library.armEmptyNewNoteMarker(
            id: item.id, fingerprint: fingerprint)
        DiagLog.shared.log(.info,
            "EDIT empty-new arm id=\(item.id)")
    }

    /// 当前内容指纹（会话面）：标题经合成归
    /// 一、头像读缓存（setAvatar 同步回写缓存，
    /// 会话内缓存即真值）、置顶读库镜像现值。
    func emptyNewNoteCurrentFingerprint()
        -> String {
        let synthetic = emptyNewNote?.syntheticTitle
        let title = synthetic != nil
            && self.title == synthetic
            ? "" : self.title
        let pinned = library.memos.first {
            $0.id == item.id
        }?.pinned ?? item.pinned
        return EmptyNote.fingerprint(
            title: title,
            doc: blocks.map { $0.flushedNode() },
            bgColor: bgColor,
            bgImageFileId: bgImageFileId,
            layout: layout,
            pinned: pinned,
            avatar: library.avatarDataURL(
                for: item.id), locked: locked)
    }

    /// 标题提交记账（commitTitle 单点调用）：
    /// 空提交的回退值记为合成标题（非用户编
    /// 辑）；合成值原样再提交（聚焦后无改动失
    /// 焦）仍合成；其余提交清合成（明打同串
    /// 是真编辑）。标记同步更新，杀进程后启动
    /// 判与会话判同口径。
    func noteTitleCommit(trimmed: String,
                         final: String) {
        guard var session = emptyNewNote,
              !session.settled else { return }
        let next: String?
        if trimmed.isEmpty {
            next = final
        } else if trimmed == session.syntheticTitle
                    && trimmed == title {
            return
        } else {
            next = nil
        }
        guard next != session.syntheticTitle
        else { return }
        session.syntheticTitle = next
        emptyNewNote = session
        library.updateEmptyNewNoteSyntheticTitle(
            id: item.id, title: next)
    }

    /// 返回首页保存反馈（2026-12-31 用户裁定）：
    /// 编辑页不再常驻「已保存」，退出编辑态自动
    /// 生效后以现有 toast 显示勾+标题+时间；双
    /// 收口（返回钮+宿主 endSession）只发一次，
    /// 丢弃的空新建不发。标题空认首页卡片同口
    /// 径「无标题」，时间认落盘后 liveAgo（与
    /// 首页卡片 meta 同源）。
    private func fireSavedToast() {
        guard !savedToastFired else { return }
        savedToastFired = true
        FailToast.shared.showSavedNote(
            title: title.isEmpty
                ? Lang.t("list.untitled") : title,
            time: liveAgo)
    }

    /// 编辑会话收口单点（返回钮 closeEditor 与
    /// 宿主 endSession 共用，幂等）：非本次新
    /// 建 = 既有 saveNow 逐字不变；本次新建按
    /// 指纹判——等值硬删不进回收（先置 discarded
    /// 封死 onDisappear/防抖的复活保存），不等
    /// 值落盘保留并摘标记。切后台/完成胶囊/
    /// 图片页压栈不经本点（非退出，标记续存）。
    func closeSession(via: String) {
        // 会话收口先消费暂存意图（线 N）：指纹判
        // 定与 saveNow 认生效值，点色即编辑不被
        // 空篇丢弃误判、所选色不随会话收口丢失。
        flushStagedBg(src: "session")
        guard var session = emptyNewNote else {
            saveNow()
            fireSavedToast()
            return
        }
        if session.settled {
            if !session.discarded {
                saveNow()
                fireSavedToast()
            }
            return
        }
        session.settled = true
        saveWork?.cancel()
        saveWork = nil
        if emptyNewNoteCurrentFingerprint()
            == session.fingerprint {
            session.discarded = true
            emptyNewNote = session
            let ok = library.discardEmptyNewNote(
                id: item.id, via: via)
            DiagLog.shared.log(
                ok ? .info : .error,
                "EDIT empty-new discard id=\(item.id)"
                + " via=\(via) ok=\(ok ? 1 : 0) src=library-empty")
            if ok {
                library.clearEmptyNewNoteMarker(
                    id: item.id)
            }
            // 硬删失败保留标记：启动清理同判据
            // 重试，篇暂留列表/回收如实可见。
        } else {
            emptyNewNote = session
            saveNow()
            fireSavedToast()
            library.clearEmptyNewNoteMarker(
                id: item.id)
            let cur = emptyNewNoteCurrentFingerprint()
            func keys(_ s: String) -> [String: Any] {
                (try? JSONSerialization.jsonObject(
                    with: Data(s.utf8))) as? [String: Any] ?? [:]
            }
            let a = keys(session.fingerprint)
            let b = keys(cur)
            let diff = Set(a.keys).union(b.keys).filter {
                String(describing: a[$0] ?? "")
                    != String(describing: b[$0] ?? "")
            }.sorted().joined(separator: ",")
            DiagLog.shared.log(.info,
                "EDIT empty-new keep id=\(item.id)"
                + " via=\(via) reason=diverged"
                + " diff=\(diff)")
        }
    }
}

extension Library {
    /// 未收口新建标记居所：库内 meta（同种子
    /// 标记口径，与库同生共死、随导入 swap 收
    /// 口）；值 = JSON {id, fp, syntheticTitle}。
    static let emptyNewNoteMarkerKey =
        "moment_empty_new_note_v1"

    private func readEmptyNewNoteMarker()
        -> (id: String, fingerprint: String,
            syntheticTitle: String?)? {
        guard let lib,
              let raw = (try? lib.getMeta(
                key: Self.emptyNewNoteMarkerKey))
                ?? nil,
              let data = raw.data(using: .utf8),
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any],
              let id = obj["id"] as? String,
              let fp = obj["fp"] as? String
        else { return nil }
        return (id, fp,
                obj["syntheticTitle"] as? String)
    }

    private func writeEmptyNewNoteMarker(
        id: String, fingerprint: String,
        syntheticTitle: String?
    ) {
        guard let lib else { return }
        var obj: [String: Any] = [
            "id": id, "fp": fingerprint]
        if let syntheticTitle {
            obj["syntheticTitle"] = syntheticTitle
        }
        guard let data = try? JSONSerialization
                .data(withJSONObject: obj,
                      options: [.sortedKeys]),
              let s = String(data: data,
                             encoding: .utf8)
        else { return }
        do {
            try lib.setMeta(
                key: Self.emptyNewNoteMarkerKey,
                value: s)
        } catch {
            // 标记写失败只降级杀进程清理面，会
            // 话内退出判不依赖标记、照常收口。
            DiagLog.shared.log(.error,
                "EDIT empty-new marker write failed"
                + " id=\(id): \(error) src=library-empty")
        }
    }

    func armEmptyNewNoteMarker(
        id: String, fingerprint: String
    ) {
        if let old = readEmptyNewNoteMarker(),
           old.id != id {
            // 上一标记未收口即被新篇覆盖（启动
            // 清理窗内先建新篇/收口摘标记失败的
            // 残留）：旧篇在镜像内先同判据收口
            // 再覆盖，不静默留空篇；不在镜像
            // （分阶未发布）才按保留处置记行。
            if memos.contains(where: { $0.id == old.id })
                || pendingDeletions[old.id] != nil {
                runEmptyNewNoteStartupCleanup()
            } else {
                DiagLog.shared.log(.warn,
                    "EDIT empty-new marker overwrite"
                    + " old=\(old.id) new=\(id)")
            }
        }
        writeEmptyNewNoteMarker(
            id: id, fingerprint: fingerprint,
            syntheticTitle: nil)
    }

    func updateEmptyNewNoteSyntheticTitle(
        id: String, title: String?
    ) {
        guard let marker = readEmptyNewNoteMarker(),
              marker.id == id else { return }
        writeEmptyNewNoteMarker(
            id: id,
            fingerprint: marker.fingerprint,
            syntheticTitle: title)
    }

    /// 摘标记（只摘本篇的标记，防误摘新篇）。
    func clearEmptyNewNoteMarker(id: String) {
        guard let lib,
              readEmptyNewNoteMarker()?.id == id
        else { return }
        try? lib.removeMeta(
            key: Self.emptyNewNoteMarkerKey)
    }

    /// 未保存篇硬删（不进回收）：经静默登记+
    /// 定删漏斗同体收口（孤儿附件回收/账本摘
    /// 账/呈现摘除全在漏斗内），终态不在列表、
    /// 不在待删集。已在待删集（上次硬删半途）
    /// 直接定删续跑。
    @discardableResult
    func discardEmptyNewNote(
        id: String, via: String
    ) -> Bool {
        if writeBlocked("delete") { return false }
        if pendingDeletions[id] != nil {
            commitPendingDeletion(id: id)
        } else if let item = memos.first(
            where: { $0.id == id }) {
            removeSilently(item)
            commitPendingDeletion(id: id)
        }
        let ok = pendingDeletions[id] == nil
            && !memos.contains { $0.id == id }
        if ok {
            avatarCache.removeValue(forKey: id)
        }
        DiagLog.shared.log(.info,
            "EDIT empty-new hard-delete id=\(id)"
            + " via=\(via) ok=\(ok ? 1 : 0)")
        return ok
    }

    /// 启动清理（load 收尾、孤儿扫之前）：上
    /// 次进程死于新建会话内（杀进程/崩溃）时
    /// 标记残留——落盘指纹与初始等值则硬删、
    /// 不等值保留，两路都摘标记。未落盘的防
    /// 抖窗编辑随进程死丢失（既有口径），判
    /// 据只认落盘态。决策行每启动一行。
    func runEmptyNewNoteStartupCleanup() {
        guard let marker = readEmptyNewNoteMarker()
        else {
            DiagLog.shared.log(.trace,
                "EDIT empty-new startup check"
                + " marker=0")
            return
        }
        if writeBlocked("delete") {
            DiagLog.shared.log(.warn,
                "EDIT empty-new startup skip"
                + " readonly id=\(marker.id) src=library-empty")
            return
        }
        // 分阶发布窗内用户已打开该篇（首段先
        // 发布、清理在全量收尾）：在席编辑中
        // 不得脚下硬删，标记保留待下次启动/
        // 下次新建覆盖前同判据收口。
        if EditorSeatRegistry.shared.currentMemoId
            == marker.id {
            DiagLog.shared.log(.warn,
                "EDIT empty-new startup deferred"
                + " seated id=\(marker.id) src=library-empty")
            return
        }
        let item = memos.first { $0.id == marker.id }
            ?? pendingDeletions[marker.id]?.item
        guard let item else {
            clearEmptyNewNoteMarker(id: marker.id)
            DiagLog.shared.log(.info,
                "EDIT empty-new startup gone"
                + " id=\(marker.id)")
            return
        }
        // 头像直读 FFI（缓存未必已载）：读失败
        // 按有头像处置（指纹必不等、宁留勿删）。
        let avatar: String?
        if let data = try? lib?.avatarData(
            memoId: marker.id) {
            let s = String(data: data,
                           encoding: .utf8) ?? ""
            avatar = s.isEmpty ? nil : s
        } else {
            avatar = "unreadable"
        }
        let fp = EmptyNote.fingerprint(
            item: item, avatar: avatar,
            syntheticTitle: marker.syntheticTitle)
        if fp == marker.fingerprint {
            let ok = discardEmptyNewNote(
                id: marker.id, via: "startup")
            DiagLog.shared.log(
                ok ? .info : .error,
                "EDIT empty-new startup discard"
                + " id=\(marker.id) ok=\(ok ? 1 : 0) src=library-empty")
            if ok {
                clearEmptyNewNoteMarker(id: marker.id)
            }
        } else {
            clearEmptyNewNoteMarker(id: marker.id)
            DiagLog.shared.log(.info,
                "EDIT empty-new startup keep"
                + " id=\(marker.id) reason=diverged src=library-empty")
        }
    }
}

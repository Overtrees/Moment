// 反链头像与搜索（上帝文件第二轮拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）：
// Library extension——wiki 反链/头像/搜索。
// 存储属性恒住 MomentLibrary.swift 类体（extension
// 不能含存储属性），本文件只含方法与计算属性。
import Foundation
import SwiftUI
import UIKit

extension Library {
    // ── 反向链接与 wiki 导航（Phase 3b A4 下沉后平台
    // 面）：键归一/剥除/扫描/派生纯逻辑单源在 core
    // wiki，本段只做 FFI 批量派生适配——候选集双端
    // 统一排除待删篇（deletedAtMs 在册不作导航落点/
    // 反链源，与 Web 同规），呈现与未命中留痕在消费
    // 方。旧本地管线已删零残留，边界与分叉裁定由
    // core 单测 + FFI 契约测锁。
    func memo(forWikiTarget target: String) -> MemoItem? {
        let candidates = memos
            .filter { $0.deletedAtMs == nil }
            .map { ["id": $0.id, "title": $0.title] }
        guard let data = try? JSONSerialization.data(
                withJSONObject: candidates),
              let json = String(data: data,
                                encoding: .utf8)
        else {
            DiagLog.shared.logOnce(
                "wiki-nav-encode-failed", .warn,
                "WIKI nav candidates encode failed src=library-wiki")
            return nil
        }
        guard let id = wikiNavMatchIdJson(
                memosJson: json, target: target)
        else { return nil }
        return memos.first { $0.id == id }
    }

    func backlinks(forTitle title: String,
                   excludeId: String) -> [MemoItem] {
        // 只送 id/doc 两键（FFI 只读此二键）；doc 缺失
        // 按空 doc 计，与 FFI 单篇容错同口径。候选排
        // 除待删篇（与导航/Web 反链同规）。
        let candidates: [[String: Any]] = memos
            .filter { $0.deletedAtMs == nil }
            .map { ["id": $0.id, "doc": $0.raw["doc"] ?? []] }
        guard let data = try? JSONSerialization.data(
                withJSONObject: candidates),
              let json = String(data: data,
                                encoding: .utf8)
        else {
            DiagLog.shared.logOnce(
                "wiki-backlinks-encode-failed", .warn,
                "WIKI backlinks candidates encode failed src=library-wiki")
            return []
        }
        let idsJson = wikiBacklinkIdsJson(
            memosJson: json, title: title,
            excludeId: excludeId)
        guard let idsData = idsJson.data(using: .utf8),
              let ids = try? JSONSerialization
                .jsonObject(with: idsData) as? [String]
        else {
            DiagLog.shared.logOnce(
                "wiki-backlinks-decode-failed", .warn,
                "WIKI backlinks ids decode failed src=library-wiki")
            return []
        }
        let byId = Dictionary(
            memos.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first })
        return ids.compactMap { byId[$0] }
    }

    // ── 备忘头像（avatars 通道，值 = data URL 字符串，
    // 与 Web/ZIP 互通；空串缓存表示无头像） ──

    func avatarDataURL(for id: String) -> String? {
        guard let v = avatarCache[id], !v.isEmpty else {
            return nil
        }
        return v
    }

    /// 头像首读在途集（同 id 去重：列表多行与编辑页
    /// 页眉可同篇并发首读，只走一趟 FFI）。

    /// 头像加载（0.9.48 根治 S1 触发源）：FFI 读改
    /// 后台队列、主线程只回写缓存——旧实现是主线程
    /// 同步 FFI + 写 avatarCache（@Published），新
    /// 篇头像必未缓存，列表新行/编辑页页眉的
    /// onAppear 在转场中段同步付一趟 FFI 并引爆
    /// ListView 整趟归组重算。异步化后首帧只出占位
    /// （恐龙线稿），回写发布仍会引 ListView 一趟
    /// body，但归组已按版本缓存、是廉价读缓存（见
    /// fix_new_note_transition_round2）。在途期间被
    /// setAvatar 写过的值不覆盖；读到非空头像时经
    /// 既有 .momentAvatarChanged 通道通知 AvatarView
    /// 回读（空头像不发，避免无谓刷新）。
    func loadAvatar(for id: String) {
        if avatarCache[id] != nil { return }
        if avatarLoadsInFlight.contains(id) { return }
        avatarLoadsInFlight.insert(id)
        let lib = self.lib
        DispatchQueue.global(qos: .userInitiated).async {
            let t0 = CFAbsoluteTimeGetCurrent()
            let data = (try? lib?.avatarData(memoId: id))
                ?? Data()
            let ms = Int((CFAbsoluteTimeGetCurrent()
                - t0) * 1000)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.avatarLoadsInFlight.remove(id)
                if self.createTraceActive {
                    self.createTraceAvatarMs = ms
                    DiagLog.shared.log(.info,
                        "CREATE avatar ms=\(ms)")
                }
                if self.avatarCache[id] != nil { return }
                let url = String(data: data,
                                 encoding: .utf8) ?? ""
                self.avatarCache[id] = url
                if !url.isEmpty {
                    NotificationCenter.default.post(
                        name: .momentAvatarChanged,
                        object: id)
                }
            }
        }
    }

    func setAvatar(for id: String, dataURL: String?) {
        if writeBlocked("attach") { return }
        let bytes = dataURL.map { Data($0.utf8) } ?? Data()
        // 结果侧（批 C）：写入成功才更新缓存/发通知/
        // 记成功行，失败记 error——不再 try? 后无条件
        // 记成功（意图冒充结果）。
        guard let lib else {
            DiagLog.shared.log(.error,
                "头像写入失败（库未打开）\(id)")
            return
        }
        do {
            try lib.setAvatar(memoId: id, data: bytes)
            avatarCache[id] = dataURL ?? ""
            NotificationCenter.default.post(
                name: .momentAvatarChanged, object: id)
            DiagLog.shared.log(.info, dataURL == nil
                ? "头像恢复默认 \(id)" : "头像已设置 \(id)")
        } catch {
            DiagLog.shared.log(.error,
                "头像写入失败 \(id): \(error)")
        }
    }

    /// 搜索路耗时后缀（结果行同点带出）：fts =
    /// FFI 命中路段墙钟（ms）。补充扫描退役后
    /// （ios_sync）搜索只剩 FFI 一段，scan/cand
    /// 账随机制一并退役。
    var searchPathSuffix: String {
        " fts="
            + String(format: "%.1f", lastSearchMs)
            + "ms"
    }

    /// 搜索命中计算单点（P3，ios_sync 改判）：
    /// 只走 FFI searchIdsJson——storage 候选生成
    /// + core::search 双形态并集复验，命中真值
    /// 全仓一份（D1 跨段/D2 跨字段/D3 meta 全
    /// 在 core 口径内）；旧 Swift haystack 补充
    /// 扫描与 gram 候选索引成冗余额外面、整退
    /// 役（批一遗留）。结果按 memos 序（待删篇
    /// 不在 memos 内、天然排除，与旧补充路同
    /// 形）。库未开回 nil；FFI 失败抛错，由调用
    /// 方决定呈现。search、bridgeSearchIds、失
    /// 效刷新三路共用。
    func computeSearchHits(query: String) throws -> [String]? {
        guard let lib else { return nil }
        let t0 = CFAbsoluteTimeGetCurrent()
        let json = try lib.searchIdsJson(query: query)
        let data = json.data(using: .utf8)
        let hits = Set((try? JSONSerialization.jsonObject(
            with: data ?? Data())) as? [String] ?? [])
        lastSearchMs =
            (CFAbsoluteTimeGetCurrent() - t0) * 1000
        return memos.map(\.id).filter {
            hits.contains($0)
        }
    }


    func search(_ q: String) {
        let query = q.trimmingCharacters(in: .whitespaces)
        // 命中集三同步（P3）：每条置 hits 的路径
        // 同步记 query 与当时 memosVersion，失效
        // 判定才有据；空查询三者同清。
        if query.isEmpty {
            searchHits = nil
            searchQuery = nil
            searchHitsVersion = -1
            return
        }
        guard let lib else {
            searchHits = []
            searchQuery = query
            searchHitsVersion = memosVersion
            DiagLog.shared.log(.error,
                "搜索失败（库未打开）")
            FailToast.shared.showWarn(
                Lang.t("failtoast.search_failed"))
            return
        }
        do {
            // 计算单点共用（P3）：lib 在位时不回
            // nil（nil 仅库未开，已由上方守卫排
            // 除），?? [] 仅作可选收口。
            searchHits = Set(try computeSearchHits(query: query) ?? [])
            searchQuery = query
            searchHitsVersion = memosVersion
            // 结果侧（批 C）：0 命中记一行（排障关键
            // 信号）；有命中走 logOnce 同查询只记首行
            // （G4/G7，Web log_once("search:{q}") 口
            // 径），逐键调用不刷屏。
            if searchHits?.isEmpty == true {
                DiagLog.shared.log(.info,
                    "搜索无结果 qlen=\(query.count)"
                    + searchPathSuffix)
            } else {
                DiagLog.shared.logOnce(
                    "search:\(query)", .info,
                    "APP search '\(query)' "
                    + "hits=\(searchHits?.count ?? 0)"
                    + searchPathSuffix)
            }
        } catch {
            // FFI 失败不再静默吞成空结果（批 C）。
            searchHits = []
            searchQuery = query
            searchHitsVersion = memosVersion
            DiagLog.shared.log(.error,
                "搜索失败: \(error)")
            FailToast.shared.showWarn(
                Lang.t("failtoast.search_failed"),
                detail: "\(error)")
        }
    }

    /// 桥只读搜索访问器（M1）：与 search(_:) 同口
    /// 径（FFI core 单源、结果按 memos 序），
    /// 但不写 searchHits、不记 UI 侧日志/徽标——桥
    /// 调用不扰动界面状态。库未开或 FFI 失败回
    /// nil（与「搜过、无命中」的空数组区分）。
    func bridgeSearchIds(_ q: String) -> [String]? {
        let query = q.trimmingCharacters(
            in: .whitespaces)
        if query.isEmpty { return [] }
        // 计算单点共用（P3）：库未开回 nil、FFI
        // 失败抛错——桥口径两者同归 nil，try? 收口。
        return try? computeSearchHits(query: query)
    }

}

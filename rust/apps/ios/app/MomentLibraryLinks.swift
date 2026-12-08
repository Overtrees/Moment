// 反链头像与搜索（上帝文件第二轮拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）：
// Library extension——wiki 反链/头像/搜索。
// 存储属性恒住 MomentLibrary.swift 类体（extension
// 不能含存储属性），本文件只含方法与计算属性。
import Foundation
import SwiftUI
import UIKit

extension Library {
    // ── 反向链接（Web wiki 口径）：他篇正文（跳过代码
    // 块子树、剥反引号段）出现 [[标题]] 即引用本篇；键 =
    // 标题去 # 后缀、去空白、小写；标题空/「无标题」无链。
    static func wikiKey(_ title: String) -> String {
        let t = title.trimmingCharacters(in: .whitespaces)
        if t.isEmpty || t == "无标题" { return "" }
        return (t.split(separator: "#").first
            .map(String.init) ?? t)
            .trimmingCharacters(in: .whitespaces)
            .lowercased()
    }

    /// 反链目标提取（Web wiki.rs 管线逐趟移植，二
    /// 轮 F12 整段重写）：① collect——递归收 text
    /// 叶，code 系子树（code/codeblock/fencedcode/
    /// inlinecode）整棵跳过，叶以 "\n" 拼源；② 反
    /// 引号 run 配对整段剥；③ 转义 \[[…]] 整段剔
    /// 除；④ 扫描 [[…]]。旧实现四分叉已除：管道式
    /// 不拆 |、转义未剔、反引号单字奇偶切分（双反
    /// 引号段内仍计、落单后全文被吞）、inner 含单
    /// ]/换行仍成键另加 200 字上限——全按 Web 语义
    /// 收口（200 字上限删除）。
    static func wikiTargets(
        inDoc doc: [[String: Any]]) -> Set<String> {
        var texts: [String] = []
        func walk(_ node: [String: Any]) {
            let ty = (node["type"] as? String ?? "")
                .lowercased()
            if ["code", "codeblock", "fencedcode",
                "inlinecode"].contains(ty) { return }
            if let t = node["text"] as? String {
                texts.append(t)
            }
            if let kids = node["children"]
                as? [[String: Any]] {
                kids.forEach(walk)
            }
            if let items = (node["attrs"]
                as? [String: Any])?["items"]
                as? [[String: Any]] {
                items.forEach(walk)
            }
        }
        doc.forEach(walk)
        let joined = texts.joined(separator: "\n")
        let clean = stripEscapedWiki(
            stripBacktickSpans(joined))
        return scanWikiTargets(clean)
    }

    /// 反引号 run 配对剥离（Web strip_backtick_spans
    /// 逐字移植）：i 处量 run 长、其后找同形 run 子
    /// 串——命中则 [i, 闭合 run 末) 整段删、从闭合
    /// 处续扫；未命中 i 前进 1（下一位以更短 run 重
    /// 试）。定界符只有 ASCII '`'，字符级与 Web 字
    /// 节级等价。
    private static func stripBacktickSpans(
        _ s: String) -> String {
        let chars = Array(s)
        let n = chars.count
        var out: [Character] = []
        var seg = 0
        var i = 0
        while i < n {
            if chars[i] == "`" {
                var run = 1
                while i + run < n && chars[i + run] == "`" {
                    run += 1
                }
                var close: Int? = nil
                var k = i + run
                while k + run <= n {
                    if Array(chars[k..<(k + run)])
                        == Array(chars[i..<(i + run)]) {
                        close = k
                        break
                    }
                    k += 1
                }
                if let close {
                    out.append(contentsOf: chars[seg..<i])
                    i = close + run
                    seg = i
                    continue
                }
            }
            i += 1
        }
        out.append(contentsOf: chars[seg..<n])
        return String(out)
    }

    /// 转义 \[[…]] 剔除（Web remove_escaped_wiki
    /// 逐字移植）：\[[ 起、inner 禁单 ]/换行、]] 闭
    /// 合才整段删；不成立则逐字保留。
    private static func stripEscapedWiki(
        _ s: String) -> String {
        let chars = Array(s)
        let n = chars.count
        var out: [Character] = []
        var seg = 0
        var i = 0
        while i < n {
            if chars[i] == "\\", i + 2 < n,
               chars[i + 1] == "[", chars[i + 2] == "[" {
                var j = i + 3
                var ok = true
                while j < n {
                    if chars[j] == "]" {
                        if j + 1 < n && chars[j + 1] == "]" {
                            break
                        }
                        ok = false
                        break
                    }
                    if chars[j] == "\n" || chars[j] == "\r" {
                        ok = false
                        break
                    }
                    j += 1
                }
                if ok && j < n {
                    out.append(contentsOf: chars[seg..<i])
                    i = j + 2
                    seg = i
                    continue
                }
            }
            i += 1
        }
        out.append(contentsOf: chars[seg..<n])
        return String(out)
    }

    /// [[…]] 目标扫描（Web wiki_targets_of_clean
    /// 逐字移植）：inner 禁单 ]/换行；拆 | 取目标、
    /// 带 | 时标签须非空、目标须非空（不成立也整段
    /// 消费）；键经 wikiTargetKey 归一。
    private static func scanWikiTargets(
        _ clean: String) -> Set<String> {
        let chars = Array(clean)
        let n = chars.count
        var out = Set<String>()
        var i = 0
        while i + 1 < n {
            if chars[i] == "[" && chars[i + 1] == "[" {
                var j = i + 2
                var ok = true
                while j < n {
                    if chars[j] == "]" {
                        if j + 1 < n && chars[j + 1] == "]" {
                            break
                        }
                        ok = false
                        break
                    }
                    if chars[j] == "\n" || chars[j] == "\r" {
                        ok = false
                        break
                    }
                    j += 1
                }
                if ok && j < n {
                    let inner = String(chars[(i + 2)..<j])
                    let parts = inner.split(
                        separator: "|", maxSplits: 1,
                        omittingEmptySubsequences: false)
                    let target = parts.first
                        .map(String.init) ?? ""
                    let labelOk = parts.count < 2
                        || !parts[1].isEmpty
                    if labelOk && !target.isEmpty {
                        let key = wikiTargetKey(target)
                        if !key.isEmpty {
                            out.insert(key)
                        }
                    }
                    i = j + 2
                    continue
                }
            }
            i += 1
        }
        return out
    }

    /// 目标键归一（Web wiki_title_key）：取首个 #
    /// 之前段 → trim → 小写。# 在首位时首段为空串
    /// （Rust split 语义）——与标题侧 wikiKey 分开
    /// 实现，后者的 Swift split 会吞首位空段。
    private static func wikiTargetKey(
        _ target: String) -> String {
        let head = target.firstIndex(of: "#")
            .map { String(target[..<$0]) } ?? target
        return head.trimmingCharacters(in: .whitespaces)
            .lowercased()
    }

    /// wiki 目标 → 备忘（标题经 wikiKey 归一后全等
    /// 匹配；MD 预览内 wiki 点按跳篇用）。
    func memo(forWikiTarget target: String) -> MemoItem? {
        let key = Self.wikiKey(target)
        guard !key.isEmpty else { return nil }
        return memos.first {
            Self.wikiKey($0.title) == key
        }
    }

    func backlinks(forTitle title: String,
                   excludeId: String) -> [MemoItem] {
        let key = Self.wikiKey(title)
        guard !key.isEmpty else { return [] }
        return memos.filter { m in
            m.id != excludeId
                && Self.wikiTargets(
                    inDoc: m.raw["doc"]
                        as? [[String: Any]] ?? [])
                    .contains(key)
        }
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
            ErrBadge.shared.addWarn(
                Lang.t("errbadge.search_failed"))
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
            ErrBadge.shared.addWarn(
                Lang.t("errbadge.search_failed"),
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

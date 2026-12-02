// 反链头像与搜索（上帝文件第二轮拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）：
// Library extension——wiki 反链/头像/搜索索引。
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

    /// haystack 缓存（audit_perf_data_20261130
    /// F1，G-12 余量根治）：补充扫描的拼装文本只
    /// 随备忘内容变——旧形态每键对全库非命中篇
    /// 现建一遍（递归 walk + join + 整串 lower-
    /// cased，O(全库文本量) 的构建开销逐键重付）。
    /// 本缓存以 memosVersion 为代：版本一变整表
    /// 作废（与归组缓存同据——内容变更必经
    /// touchMemos bump 是既有不变量），同代内每
    /// 篇至多建一次、跨查询复用；扫描本体仍逐篇
    /// contains（Web 子串口径不变，结果逐项等
    /// 价）。

    private func haystack(of memo: MemoItem) -> String {
        if haystackCacheVersion != memosVersion {
            haystackCacheVersion = memosVersion
            haystackCache = [:]
        }
        if let cached = haystackCache[memo.id] {
            return cached
        }
        let built = Self.searchHaystack(of: memo)
        haystackCache[memo.id] = built
        return built
    }

    /// 补充扫描候选索引（fix_scroll_arch_debt
    /// D1）：F1 缓存只免了 haystack 的逐键重建，
    /// 扫描本体仍逐篇 contains、每击键 O(全库
    /// 文本) 主线程同步——规模档下单键扫 ~MB
    /// 级文本。本索引把「可能命中集」先收窄到
    /// 候选再逐篇以同一 contains 验证：结果与
    /// 全扫逐项等价的构造论证——haystack 含
    /// needle ⇒ 含 needle 的每个字符（单字路）
    /// 与每个相邻字对（双字路），故真命中必在
    /// 候选内；候选逐一以原谓词 contains 复验，
    /// 假阳性全滤。索引以 memosVersion 为代
    /// （与 haystack 缓存同据），首查惰性全建
    /// （O(全库文本) 一次/代，与旧首扫建缓存
    /// 同量级），此后逐键只付候选验证。

    private func ensureSearchIndex() {
        if searchIndexVersion == memosVersion { return }
        searchIndexVersion = memosVersion
        searchIndexUnigram = [:]
        searchIndexBigram = [:]
        for m in memos {
            let chars = Array(haystack(of: m))
            for c in Set(chars) {
                searchIndexUnigram[c, default: []]
                    .insert(m.id)
            }
            if chars.count >= 2 {
                var grams = Set<String>()
                for i in 0..<(chars.count - 1) {
                    grams.insert(String(
                        [chars[i], chars[i + 1]]))
                }
                for g in grams {
                    searchIndexBigram[g, default: []]
                        .insert(m.id)
                }
            }
        }
    }

    /// 增量收窄账（同线 D1）：上一查询（同代）
    /// 的完整结果集。新查询以上一查询为前缀
    /// 时，补充命中必在旧结果内——haystack 含
    /// 新针 ⇒ 含旧针 ⇒ 该篇旧轮已命中（FTS 或
    /// 补充任一路），故只须在旧结果内验证，逐
    /// 键成本随结果集收缩。版本一变即弃（与
    /// 索引同据）；非前缀查询走索引路。

    /// 搜索路耗时账（同线 D1 量测面）：最近一
    /// 次 computeSearchHits 的 FTS 段 / 补充段
    /// 墙钟（ms）与补充候选规模，由 search()
    /// 与失效刷新的结果行同点带出（桥路静默
    /// 不读、不另记行）。

    /// 搜索路耗时后缀（结果行同点带出，D1 量测
    /// 面）：fts = FFI 命中路段、scan = 补充候
    /// 选验证段、cand = 实际逐篇验证篇数。
    var searchPathSuffix: String {
        let p = lastSearchPath
        return " fts="
            + String(format: "%.1f", p.ftsMs) + "ms"
            + " scan="
            + String(format: "%.1f", p.scanMs) + "ms"
            + " cand=\(p.candidates)"
    }

    /// 补充扫描候选集（id 集；nil = 全集——空
    /// 针的旧口径 contains("") 恒真、全篇皆候
    /// 选）。收窄路优先（前缀扩展），否则索引
    /// 路（单字查 unigram、双字以上查 bigram
    /// 交集，任一 gram 无帖即空集）。
    private func supplementalCandidateIds(
        needle: String) -> Set<String>? {
        if searchNarrowVersion == memosVersion,
           !searchNarrowNeedle.isEmpty,
           needle.hasPrefix(searchNarrowNeedle) {
            return searchNarrowResult
        }
        let chars = Array(needle)
        if chars.isEmpty { return nil }
        ensureSearchIndex()
        if chars.count == 1 {
            return searchIndexUnigram[chars[0]] ?? []
        }
        var acc: Set<String>?
        for i in 0..<(chars.count - 1) {
            let g = String([chars[i], chars[i + 1]])
            guard let posting = searchIndexBigram[g]
            else { return [] }
            acc = acc.map { $0.intersection(posting) }
                ?? posting
            if acc?.isEmpty == true { return [] }
        }
        return acc ?? []
    }

    /// 搜索命中计算单点（P3）：FTS 加已加载
    /// memos 的 haystack 补充扫描，结果按 memos
    /// 序。库未开回 nil；FFI 失败抛错，由调用方
    /// 决定呈现（search 层记行/徽标，桥与失效刷
    /// 新静默收口）。匹配逻辑全仓一份，search、
    /// bridgeSearchIds、失效刷新三路共用。
    func computeSearchHits(query: String) throws -> [String]? {
        guard let lib else { return nil }
        let ftsT0 = CFAbsoluteTimeGetCurrent()
        let json = try lib.searchIdsJson(query: query)
        let data = json.data(using: .utf8)
        var hits = Set((try? JSONSerialization.jsonObject(
            with: data ?? Data())) as? [String] ?? [])
        let ftsMs = (CFAbsoluteTimeGetCurrent()
            - ftsT0) * 1000
        // 补充扫描（Web matches_search 口径）：FTS 只覆
        // 盖标题+正文 text，卡片 meta 白名单字段、attrs
        // 与条目的 url 不在其中——对已加载备忘的 raw 按
        // 同口径提取拼装文本做整串子串匹配，并入结果。
        // 注：附件文件名与卡片顶层 url Web 亦不匹配，
        // 不扩入（等价而非超过）。
        // 候选收窄（fix_scroll_arch_debt D1）：全扫改
        // 候选验证——候选由索引/增量收窄给出（真命中
        // 必在候选内的论证见 supplementalCandidateIds
        // 上方），逐篇仍以同一 contains 复验，结果与
        // 旧全扫逐项等价；等价由 home_scroll_perf 景
        // 的全扫对照探针在真机逐针锁（computeSearch-
        // HitsFullScan 为其对照源）。
        let needle = query.lowercased()
        let scanT0 = CFAbsoluteTimeGetCurrent()
        let candidates = supplementalCandidateIds(
            needle: needle)
        var verified = 0
        for m in memos where !hits.contains(m.id) {
            if let candidates,
               !candidates.contains(m.id) { continue }
            verified += 1
            if haystack(of: m).contains(needle) {
                hits.insert(m.id)
            }
        }
        let scanMs = (CFAbsoluteTimeGetCurrent()
            - scanT0) * 1000
        lastSearchPath = (ftsMs: ftsMs, scanMs: scanMs,
                          candidates: verified)
        let result = memos.map(\.id).filter {
            hits.contains($0)
        }
        // 增量收窄账更新：本轮（针，结果）为下轮
        // 前缀扩展的收窄源（空针不记——空针结果
        // 为全集、无收窄义）。
        if !needle.isEmpty {
            searchNarrowVersion = memosVersion
            searchNarrowNeedle = needle
            searchNarrowResult = Set(result)
        }
        return result
    }

    /// 全扫参考实现（fix_scroll_arch_debt D1 的
    /// 等价对照源）：computeSearchHits 在 D1 前
    /// 的原算法逐字保留（FTS + 全篇 haystack
    /// contains），只供 home_scroll_perf 景的等
    /// 价探针逐针比对——产品路径不走本函数。
    func computeSearchHitsFullScan(
        query: String) throws -> [String]? {
        guard let lib else { return nil }
        let json = try lib.searchIdsJson(query: query)
        let data = json.data(using: .utf8)
        var hits = Set((try? JSONSerialization.jsonObject(
            with: data ?? Data())) as? [String] ?? [])
        let needle = query.lowercased()
        for m in memos where !hits.contains(m.id) {
            if haystack(of: m).contains(needle) {
                hits.insert(m.id)
            }
        }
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
    /// 径（FTS + raw 补充扫描、结果按 memos 序），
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

    /// Web walk_node/walk_value 口径的拼装文本：标题 +
    /// 节点 text（递归）+ attrs.text + attrs.url（非
    /// data:）+ attrs.items[].url/text + meta 白名单键。
    static func searchHaystack(of memo: MemoItem) -> String {
        var parts: [String] = [memo.title]
        func walkNode(_ n: [String: Any]) {
            if let t = n["text"] as? String { parts.append(t) }
            if let kids = n["children"] as? [[String: Any]] {
                kids.forEach(walkNode)
            }
            if let attrs = n["attrs"] as? [String: Any] {
                if let t = attrs["text"] as? String {
                    parts.append(t)
                }
                if let u = attrs["url"] as? String,
                   !u.hasPrefix("data:") {
                    parts.append(u)
                }
                if let items = attrs["items"]
                    as? [[String: Any]] {
                    for it in items {
                        if let u = it["url"] as? String,
                           !u.hasPrefix("data:") {
                            parts.append(u)
                        }
                        walkNode(it)
                    }
                }
            }
            if let meta = n["meta"] as? [String: Any] {
                for key in ["text", "title", "subtitle",
                            "source", "name", "label", "alt",
                            "description", "content", "url"] {
                    if let s = meta[key] as? String {
                        // url 键与 attrs 两处同口径滤
                        // data:（AUD-A-02 附记）：内嵌
                        // 数据 URL 非可搜文本且体积巨
                        // 大、会污染 haystack；meta 循
                        // 环原为唯一漏滤面。
                        if key == "url",
                           s.hasPrefix("data:") { continue }
                        parts.append(s)
                    }
                }
            }
        }
        (memo.raw["doc"] as? [[String: Any]] ?? [])
            .forEach(walkNode)
        return parts.joined(separator: "\n").lowercased()
    }

}

// 反链头像与搜索（上帝文件第二轮拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）：
// Library extension——wiki 反链/头像/搜索索引。
// 存储属性恒住 MomentLibrary.swift 类体（extension
// 不能含存储属性），本文件只含方法与计算属性。
import Foundation
import SwiftUI
import UIKit

// ── 搜索补充索引纯核心（D-A1 增量维护）──
// 帖表（unigram/bigram → id 集）+ 逐篇克集
// （摘除时按篇扣减的依据）。纯值类型、零外
// 部依赖：verify [218] 以 SEARCH-CORE 标记
// 抽段编译、表驱动实测（变更序列 ↔ 整库重
// 建逐项等价 + 漏登记负对照）。产品面经
// Library 的同步漏斗（ensureSearchIndex）
// 调用，本类型不自知 memos 与版本。
// SEARCH-CORE-BEGIN
struct SearchGramIndex {
    private(set) var unigram:
        [Character: Set<String>] = [:]
    private(set) var bigram:
        [String: Set<String>] = [:]
    private(set) var memoGrams:
        [String: (uni: Set<Character>,
                  bi: Set<String>)] = [:]

    /// 单篇克集（与整库重建同一抽取口径：
    /// 全字符集 + 相邻字对集）。
    static func grams(of haystack: String)
        -> (uni: Set<Character>, bi: Set<String>) {
        let chars = Array(haystack)
        var bi = Set<String>()
        if chars.count >= 2 {
            for i in 0..<(chars.count - 1) {
                bi.insert(String(
                    [chars[i], chars[i + 1]]))
            }
        }
        return (Set(chars), bi)
    }

    /// 登记/更新单篇：先按旧克集扣减、再按新
    /// haystack 挂帖（同篇恒走全扣全挂——逐
    /// 克差分无收益，扣挂口径单点更易对账）。
    mutating func upsert(id: String,
                         haystack: String) {
        remove(id: id)
        let g = Self.grams(of: haystack)
        memoGrams[id] = g
        for c in g.uni {
            unigram[c, default: []].insert(id)
        }
        for b in g.bi {
            bigram[b, default: []].insert(id)
        }
    }

    /// 摘除单篇：按其克集逐帖扣减；帖集空即
    /// 摘键（与整库重建「空帖不存在」的形态
    /// 恒等——等价对账的前提）。
    mutating func remove(id: String) {
        guard let g = memoGrams.removeValue(
            forKey: id) else { return }
        for c in g.uni {
            unigram[c]?.remove(id)
            if unigram[c]?.isEmpty == true {
                unigram[c] = nil
            }
        }
        for b in g.bi {
            bigram[b]?.remove(id)
            if bigram[b]?.isEmpty == true {
                bigram[b] = nil
            }
        }
    }

    /// 整库重建（冷启/整库替换的同步面 + 等
    /// 价对账的参考形态）：清空后逐篇挂帖。
    /// 与增量维护的终态逐项等价是本核心的定
    /// 义性不变量（[218] 表驱动锁）。
    mutating func rebuildAll(
        _ entries: [(id: String, haystack: String)]
    ) {
        unigram = [:]
        bigram = [:]
        memoGrams = [:]
        for e in entries {
            upsert(id: e.id, haystack: e.haystack)
        }
    }

    /// 与另一索引的差分（等价对账）：回分歧
    /// 描述（空 = 逐项等价）。比对面 = 两帖
    /// 表 + 逐篇克集，三面任一分歧即报。
    func diff(against other: SearchGramIndex)
        -> [String] {
        var out: [String] = []
        if unigram != other.unigram {
            out.append("unigram postings differ")
        }
        if bigram != other.bigram {
            out.append("bigram postings differ")
        }
        if memoGrams.count != other.memoGrams.count {
            out.append("memoGrams count "
                + "\(memoGrams.count) vs "
                + "\(other.memoGrams.count)")
        } else {
            for (id, g) in memoGrams {
                if other.memoGrams[id]?.uni != g.uni
                    || other.memoGrams[id]?.bi
                        != g.bi {
                    out.append(
                        "memoGrams[\(id)] differ")
                }
            }
        }
        return out
    }
}
// SEARCH-CORE-END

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
    /// 失效口径改判（D-A1 增量根治）：旧形态以
    /// memosVersion 为代、版本一变整表作废——
    /// 任一篇编辑令全库缓存陪葬、下一轮扫描逐
    /// 篇重建。本缓存改按篇失效：写点经 note-
    /// SearchStale/Removed 摘除变篇条目，未变
    /// 篇跨代复用（内容不变 ⇒ 拼装文本不变，
    /// 逐项等价）；整库替换经 noteSearch-
    /// LibraryReplaced 整表清（新库内容与旧
    /// 缓存无对应关系）。扫描本体仍逐篇
    /// contains（Web 子串口径不变）。

    private func haystack(of memo: MemoItem) -> String {
        if let cached = haystackCache[memo.id] {
            return cached
        }
        let built = Self.searchHaystack(of: memo)
        haystackCache[memo.id] = built
        return built
    }

    /// 搜索派生面变更登记（D-A1 增量根治的写
    /// 点漏斗）：memos 的每个写点在变更落定、
    /// touchMemos 之前调用——persist/回滚/新
    /// 建/恢复走 Stale（内容变或新增）、软删摘
    /// 除走 Removed、整库替换（publishMirror
    /// 发布/prepareNormalStart 清空）走
    /// Replaced。与 touchMemos 同纪律：写点全
    /// 集由 verify [15]（bump 普查）与 [218]
    /// （登记普查）双锁，漏登记即红。登记只动
    /// 账面（缓存摘除 + 标记集），帖表变更恒
    /// 在 ensureSearchIndex 同步点收口（单写
    /// 者纪律——同步外零帖表写）。
    func noteSearchStale(id: String) {
        haystackCache[id] = nil
        searchIndexGone.remove(id)
        searchIndexDirty.insert(id)
    }

    func noteSearchRemoved(id: String) {
        haystackCache[id] = nil
        searchIndexDirty.remove(id)
        searchIndexGone.insert(id)
    }

    /// 整库替换登记（世代隔离）：旧库的脏/摘
    /// 除标记与 haystack 缓存一并清零、新代只
    /// 认整库重建旗——标记跨库残留会把新库同
    /// id 篇按旧内容同步（串版），本点是其唯
    /// 一清道；同步侧另有 id 集审计兜底。
    func noteSearchLibraryReplaced() {
        haystackCache = [:]
        searchIndexDirty = []
        searchIndexGone = []
        searchIndexNeedsRebuild = true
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
    /// 假阳性全滤。

    /// 索引同步（D-A1 增量根治）：D1 旧形态以
    /// memosVersion 为代、首查整库重建帖表
    /// （O(全库文本) 一次/代）——每次编辑 bump
    /// 版本即令下一搜重付全库建索引，与 D1 候
    /// 选验证的收益在规模档对冲（审计 D-A1）。
    /// 新形态惰性增量同步：整库重建旗在位（冷
    /// 启/整库替换登记）才整库建；否则只同步
    /// 登记集——脏篇按现行 haystack 重挂、摘
    /// 除篇按克集扣帖，未变篇帖表原样保留，
    /// 编辑后首搜成本 O(变更篇) 而非 O(全库)。
    /// 同步后以 id 集审计收口（准确性底线）：
    /// 维护态篇集与现行 memos 分歧（登记面有
    /// 漏）即记 warn 并确定性回落整库重建——
    /// 增量是快路、审计保真值。同步账（mode/
    /// 篇数/ms）记 Diag 行并入 searchIndex-
    /// SyncStats 供场景 SI 步读数。
    private func ensureSearchIndex() {
        if searchIndexNeedsRebuild {
            let t0 = CFAbsoluteTimeGetCurrent()
            searchGramIndex.rebuildAll(memos.map {
                (id: $0.id, haystack: haystack(of: $0))
            })
            searchIndexDirty = []
            searchIndexGone = []
            searchIndexNeedsRebuild = false
            searchIndexVersion = memosVersion
            let ms = (CFAbsoluteTimeGetCurrent()
                - t0) * 1000
            searchIndexSyncStats = (
                "full", memos.count, 0, ms)
            DiagLog.shared.log(.trace,
                "SEARCH index sync mode=full "
                + "n=\(memos.count) ms="
                + String(format: "%.1f", ms))
            return
        }
        if searchIndexDirty.isEmpty
            && searchIndexGone.isEmpty
            && searchIndexVersion == memosVersion {
            return
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        var rebuilt = 0
        var removed = 0
        for id in searchIndexGone {
            searchGramIndex.remove(id: id)
            removed += 1
        }
        searchIndexGone = []
        let byId = Dictionary(
            memos.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first })
        for id in searchIndexDirty {
            if let m = byId[id] {
                searchGramIndex.upsert(
                    id: id, haystack: haystack(of: m))
                rebuilt += 1
            } else {
                // 脏篇已不在库（登记后又被摘除而
                // 摘除登记缺位）：按摘除收口，下
                // 方审计统一兜底。
                searchGramIndex.remove(id: id)
                removed += 1
            }
        }
        searchIndexDirty = []
        searchIndexVersion = memosVersion
        if Set(searchGramIndex.memoGrams.keys)
            != Set(byId.keys) {
            DiagLog.shared.log(.warn,
                "SEARCH index audit diverge "
                + "indexed="
                + "\(searchGramIndex.memoGrams.count) "
                + "memos=\(byId.count) "
                + "-> full rebuild")
            searchIndexNeedsRebuild = true
            ensureSearchIndex()
            return
        }
        let ms = (CFAbsoluteTimeGetCurrent()
            - t0) * 1000
        searchIndexSyncStats = (
            "incr", rebuilt, removed, ms)
        if rebuilt + removed > 0 {
            DiagLog.shared.log(.trace,
                "SEARCH index sync mode=incr "
                + "rebuilt=\(rebuilt) "
                + "removed=\(removed) ms="
                + String(format: "%.1f", ms))
        }
    }

    /// 增量↔整库双路对账（场景 SI 步专用）：
    /// 维护态帖表 vs 以现行 memos 现建的参考
    /// 帖表逐项比对（两帖表 + 逐篇克集三面）。
    /// 回分歧数与首条分歧（0 = 逐项等价）。
    func searchIndexEquivalenceAudit()
        -> (mismatches: Int, first: String) {
        ensureSearchIndex()
        var ref = SearchGramIndex()
        ref.rebuildAll(memos.map {
            (id: $0.id, haystack: haystack(of: $0))
        })
        let d = searchGramIndex.diff(against: ref)
        return (d.count, d.first ?? "")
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
            return searchGramIndex.unigram[chars[0]] ?? []
        }
        var acc: Set<String>?
        for i in 0..<(chars.count - 1) {
            let g = String([chars[i], chars[i + 1]])
            guard let posting = searchGramIndex
                .bigram[g]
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

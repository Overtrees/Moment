// 首页族（上帝文件拆分 B15 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。段 30–36：MemoItem 首页
// 派生扩展 + DinoView + AvatarHolder/AvatarView +
// Notification.Name 扩展 + HomeScrollProbe /
// HomeHeaderMath / ScrollOffsetSanitizer +
// ListView（首页）整段迁出。
import Foundation
import SwiftUI
import UIKit

// ── 首页派生（封面/摘要/相对时间/标签，口径同 Web list） ──
extension MemoItem {
    func coverFileId(names: [String: String],
                     types: [String: String])
        -> String? { cover(names: names, types: types).0 }
    func coverURL(names: [String: String],
                  types: [String: String])
        -> String? { cover(names: names, types: types).1 }
    /// 封面（fileId, url）一次探针取齐：卡片同帧
    /// 需要两者时走此口，避免 coverFileId/coverURL
    /// 各跑一趟全树递归探针。
    func coverPair(names: [String: String],
                   types: [String: String])
        -> (String?, String?) {
        cover(names: names, types: types)
    }

    /// 判图（Web att_file_is_image_raw 单一口径）：
    /// 清单 type 非空时以其为准（trim+小写后 image/
    /// 开头即图、非图直接否决，不再看名）；type 缺
    /// 失/空才回落按名判图。type 表经 FFI attach-
    /// mentTypesJson 拉取（J1 契约扩展后补齐，此前
    /// 只出名不出 type 的暂缺已销）。
    static func attIsImage(name: String,
                           type: String?) -> Bool {
        if let t = type?.trimmingCharacters(
            in: .whitespaces), !t.isEmpty {
            return t.lowercased().hasPrefix("image/")
        }
        return attNameIsImage(name)
    }

    /// 按名判图（Web att_file_is_image_raw 的名扩
    /// 展路径）：扩展名取最后一个点后段（无点取全
    /// 名），集合 = png/jpg/jpeg/gif/webp/bmp/
    /// svg/avif/heic/heif。
    static func attNameIsImage(_ name: String) -> Bool {
        let ext: String
        if let dot = name.lastIndex(of: ".") {
            ext = String(name[name.index(after: dot)...])
                .lowercased()
        } else {
            ext = name.lowercased()
        }
        return ["png", "jpg", "jpeg", "gif", "webp",
                "bmp", "svg", "avif", "heic", "heif"]
            .contains(ext)
    }

    /// 封面 URL 白名单（Web safe_image_url /
    /// core inline_html 同规则，AUD-A-01 对齐）：
    /// trim 后 http(s) 直过；data:image/(png|
    /// jpeg|gif|webp|bmp|avif);base64 且载荷非
    /// 空、全为 base64 字符集才过；其余（空串、
    /// file:、非法 data: 等）一律 nil——探针视
    /// 为无命中、继续下探下一候选，不截断。
    static func safeCoverURL(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let url = raw.trimmingCharacters(
            in: .whitespacesAndNewlines)
        let lower = url.lowercased()
        if lower.hasPrefix("http://")
            || lower.hasPrefix("https://") {
            return url
        }
        guard lower.hasPrefix("data:image/")
        else { return nil }
        let rest = lower.dropFirst("data:image/".count)
        guard let sep = rest.range(of: ";base64,")
        else { return nil }
        let ty = rest[..<sep.lowerBound]
        guard ["png", "jpeg", "gif", "webp", "bmp",
               "avif"].contains(ty) else { return nil }
        let b64 = rest[sep.upperBound...]
        guard !b64.isEmpty, b64.allSatisfy({
            $0.isASCII && ($0.isLetter || $0.isNumber
                || $0 == "+" || $0 == "/" || $0 == "=")
        }) else { return nil }
        return url
    }

    private func cover(names: [String: String],
                       types: [String: String])
        -> (String?, String?) {
        func probe(_ nodes: [[String: Any]])
            -> (String?, String?)? {
            for n in nodes {
                let ty = n["type"] as? String ?? ""
                let attrs = n["attrs"] as? [String: Any] ?? [:]
                // URL 口径与 Web cover_in_node 单
                // 口径对齐（AUD-A-01）：image 的
                // URL 过 safeCoverURL 白名单、不
                // 过视为无命中继续下探；imgText-
                // Card/imageTextRow 只取 fileId
                // （Web 无 URL 路，此前同支回退
                // 会派生 Web 不派生的封面）。
                switch ty {
                case "image":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty { return (f, nil) }
                    if let u = MemoItem.safeCoverURL(
                        (attrs["url"] as? String)
                            ?? (attrs["src"] as? String)) {
                        return (nil, u)
                    }
                case "imgTextCard", "imageTextRow":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty { return (f, nil) }
                case "gallery":
                    let items = attrs["items"]
                        as? [[String: Any]] ?? []
                    for it in items {
                        if let f = it["fileId"] as? String,
                           !f.isEmpty { return (f, nil) }
                        if let u = MemoItem.safeCoverURL(
                            it["url"] as? String) {
                            return (nil, u)
                        }
                    }
                case "attachment":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty {
                        if attrs["image"] as? Bool ?? false {
                            return (f, nil)
                        }
                        // 清单判图（二轮小差 10）：
                        // 经「添加附件」选入的照片
                        // image 标志为假——名 = 清单
                        // 名优先、节点名兜底（Web
                        // cover_in_node 同序），判图
                        // 走 attIsImage（清单 MIME 优
                        // 先、名扩展兜底）才认封面。
                        let name = names[f]
                            ?? (attrs["name"] as? String)
                            ?? ""
                        if MemoItem.attIsImage(
                            name: name, type: types[f]) {
                            return (f, nil)
                        }
                    }
                default:
                    break
                }
                if let kids = n["children"] as? [[String: Any]],
                   let hit = probe(kids) {
                    return hit
                }
            }
            return nil
        }
        return probe(blocks.map { $0.node }) ?? (nil, nil)
    }

    func hasCover(names: [String: String],
                  types: [String: String]) -> Bool {
        let c = cover(names: names, types: types)
        return c.0 != nil || c.1 != nil
    }

    /// 归组日期：createdAt 优先（Web 口径），解析失败回退
    /// updatedAt——按更新时间归组会让老备忘一编辑就跳组。
    var bucketDate: Date {
        Clock.parseISO(createdAt) ?? updatedDate
    }

    /// 全部段落块各自的首个文本段（Web summarize 的
    /// 取材口径：遍历全部 paragraph、各取首个子节点
    /// 文本、trim 非空才计入）。此前只取首块——首段
    /// 为空/纯标签时摘要与标签整体丢失（线 3 审计）。
    var paraFirstTexts: [String] {
        var out: [String] = []
        for b in blocks where b.type == "paragraph" {
            let kids = b.node["children"] as? [[String: Any]]
                ?? []
            // 取材口径（Web summarize_uncached 逐
            // 字）：只看首个子节点的 text——缺失即
            // 空、该段不计；不向后找有 text 的子节
            // 点、不下钻 link 子节点（二轮小差 7
            // 取材细差，此前两点均与 Web 分叉）。
            let text = kids.first?["text"] as? String ?? ""
            let trimmed = text.trimmingCharacters(
                in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { out.append(trimmed) }
        }
        return out
    }

    var firstParaText: String {
        paraFirstTexts.first ?? ""
    }

    /// 字符级标签扫描（Web scan_tags）：任意位置的 #词，
    /// 标签字符 = 字母数字/_/-/CJK 等 alphanumerics。
    var tags: [String] {
        var out: [String] = []
        var cur = ""
        var inTag = false
        let allowed = CharacterSet.alphanumerics
            .union(CharacterSet(charactersIn: "_-"))
        for ch in paraFirstTexts.joined(separator: " ") {
            if ch == "#" {
                if inTag, !cur.isEmpty, !out.contains(cur) {
                    out.append(cur)
                }
                cur = ""
                inTag = true
            } else if inTag {
                if ch.unicodeScalars.allSatisfy(
                    { allowed.contains($0) }) {
                    cur.append(ch)
                } else {
                    if !cur.isEmpty, !out.contains(cur) {
                        out.append(cur)
                    }
                    cur = ""
                    inTag = false
                }
            }
            if out.count >= 3 { break }
        }
        if inTag, !cur.isEmpty, !out.contains(cur),
           out.count < 3 {
            out.append(cur)
        }
        return out
    }

    /// Web summarize：全部段落首子文本空格拼接 →
    /// strip_markdown 全规则链 → strip_tag_tokens →
    /// 截断（文本卡 80 / 图文卡 60）；段落全空直接
    /// 回退文案，剥后为空回退首个标签名再回退文案。
    /// 规则链为 Web list.rs strip_markdown 的逐条
    /// 移植（二轮小差 7：此前近似实现缺围栏/公式/
    /// 脚注/wiki/上下标五类规则，MD 源段落会露出
    /// 语法原文）；替换顺序与 Web 严格一致。
    func summary(isImage: Bool) -> String {
        if paraFirstTexts.isEmpty {
            return Lang.t("list.no_more_text")
        }
        let joined = paraFirstTexts.joined(separator: " ")
        let stripped = Self.stripTagTokens(
            Self.stripMarkdown(joined))
        if stripped.isEmpty {
            return tags.first ?? Lang.t("list.no_more_text")
        }
        return String(stripped.prefix(isImage ? 60 : 80))
    }

    // ── strip_markdown 移植（Web list.rs）──
    // 匹配结果：(总长, 捕获范围——相对匹配起点的
    // 字符下标对)。
    typealias StripMatch = (len: Int, cap: (Int, Int)?)

    /// 扫描替换骨架（Web scan_replace）：最左、
    /// 非重叠；matcher 失败则原样输出当前字符。
    static func stripScan(
        _ chars: [Character],
        _ matcher: ([Character], Int) -> StripMatch?,
        _ emit: (ArraySlice<Character>?) -> String
    ) -> [Character] {
        var out: [Character] = []
        out.reserveCapacity(chars.count)
        var i = 0
        while i < chars.count {
            if let m = matcher(chars, i) {
                let slice: ArraySlice<Character>?
                if let cap = m.cap {
                    slice = chars[(i + cap.0)..<(i + cap.1)]
                } else {
                    slice = nil
                }
                out.append(contentsOf: emit(slice))
                i += max(m.len, 1)
            } else {
                out.append(chars[i])
                i += 1
            }
        }
        return out
    }

    static func stripEmitCap(
        _ cap: ArraySlice<Character>?) -> String {
        cap.map { String($0) } ?? ""
    }

    static func stripEmitEmpty(
        _ cap: ArraySlice<Character>?) -> String { "" }

    static func stripAt(_ c: [Character], _ i: Int)
        -> Character? {
        i >= 0 && i < c.count ? c[i] : nil
    }

    static func stripStarts(_ c: [Character], _ i: Int,
                            _ lit: String) -> Bool {
        let l = Array(lit)
        guard i >= 0, i + l.count <= c.count else {
            return false
        }
        for k in l.indices where c[i + k] != l[k] {
            return false
        }
        return true
    }

    static func stripEat(_ c: [Character], _ j: Int,
                         _ pred: (Character) -> Bool) -> Int {
        var j = j
        while j < c.count && pred(c[j]) { j += 1 }
        return j
    }

    static func stripIsASCIIAlnum(_ ch: Character) -> Bool {
        guard let v = ch.asciiValue else { return false }
        return (48...57).contains(v) || (65...90).contains(v)
            || (97...122).contains(v)
    }

    static func stripIsASCIIDigit(_ ch: Character) -> Bool {
        guard let v = ch.asciiValue else { return false }
        return (48...57).contains(v)
    }

    /// 脚注定义（仅行首）→ 整段删除。
    static func stripFootnoteDef(_ c: [Character], _ i: Int)
        -> StripMatch? {
        if i > 0 && c[i - 1] != "\n" { return nil }
        guard stripStarts(c, i, "[^") else { return nil }
        let j = stripEat(c, i + 2) { $0 != "]" }
        if j == i + 2 || !stripStarts(c, j, "]:") {
            return nil
        }
        var end = stripEat(c, j + 2) { $0 != "\n" }
        while end < c.count && c[end] == "\n",
              let next = stripAt(c, end + 1),
              next == " " || next == "\t" {
            let line = stripEat(c, end + 1) {
                $0 == " " || $0 == "\t"
            }
            end = stripEat(c, line) { $0 != "\n" }
        }
        return (end - i, nil)
    }

    /// [[甲|乙]] → 乙。
    static func stripWikiPipe(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "[[") else { return nil }
        let g1 = stripEat(c, i + 2) { $0 != "]" && $0 != "|" }
        if g1 == i + 2 || stripAt(c, g1) != "|" {
            return nil
        }
        let g2s = g1 + 1
        let g2 = stripEat(c, g2s) { $0 != "]" }
        if g2 == g2s || !stripStarts(c, g2, "]]") {
            return nil
        }
        return (g2 + 2 - i, (g2s - i, g2 - i))
    }

    /// [[甲]] → 甲。
    static func stripWiki(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "[[") else { return nil }
        let g = stripEat(c, i + 2) { $0 != "]" }
        if g == i + 2 || !stripStarts(c, g, "]]") {
            return nil
        }
        return (g + 2 - i, (2, g - i))
    }

    /// [^注] → 删除。
    static func stripFootnoteRef(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "[^") else { return nil }
        let g = stripEat(c, i + 2) { $0 != "]" }
        if g == i + 2 || stripAt(c, g) != "]" {
            return nil
        }
        return (g + 1 - i, nil)
    }

    /// $$…$$（惰性）→ 内文。
    static func stripMathBlock(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "$$") else { return nil }
        var k = i + 2
        while k < c.count {
            if stripStarts(c, k, "$$") {
                return (k + 2 - i, (2, k - i))
            }
            k += 1
        }
        return nil
    }

    /// ^(…) / ~(…) 括号形上下标 → 内文。
    static func stripParenForm(_ c: [Character], _ i: Int,
                               _ open: String, _ close: String)
        -> StripMatch? {
        guard stripStarts(c, i, open) else { return nil }
        let bs = i + 2
        let be = stripEat(c, bs) {
            $0 != "(" && $0 != ")" && $0 != "\n"
        }
        if be == bs || !stripStarts(c, be, close) {
            return nil
        }
        return (be + 2 - i, (2, be - i))
    }

    /// ^词^ 上标 → 内文（词 = 字母数字与 ,+-）。
    static func stripSup(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripAt(c, i) == "^" else { return nil }
        guard let first = stripAt(c, i + 1),
              stripIsASCIIAlnum(first) else { return nil }
        let be = stripEat(c, i + 2) {
            stripIsASCIIAlnum($0) || $0 == ","
                || $0 == "+" || $0 == "-"
        }
        if stripAt(c, be) != "^" { return nil }
        return (be + 1 - i, (1, be - i))
    }

    /// ==…== 高亮 → 内文。
    static func stripHighlight(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "==") else { return nil }
        let be = stripEat(c, i + 2) { $0 != "=" }
        if be == i + 2 || !stripStarts(c, be, "==") {
            return nil
        }
        return (be + 2 - i, (2, be - i))
    }

    /// ```…``` 围栏 → 占位词（emit 侧给值）。
    static func stripFence(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "```") else { return nil }
        var k = i + 3
        while k < c.count {
            if stripStarts(c, k, "```") {
                return (k + 3 - i, nil)
            }
            k += 1
        }
        return nil
    }

    /// `…` 行内代码 → 内文。
    static func stripCodeSpan(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripAt(c, i) == "`" else { return nil }
        let be = stripEat(c, i + 1) { $0 != "`" }
        if be == i + 1 || stripAt(c, be) != "`" {
            return nil
        }
        return (be + 1 - i, (1, be - i))
    }

    /// ![图注](址) → 图注。
    static func stripImage(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "![") else { return nil }
        let ae = stripEat(c, i + 2) { $0 != "]" }
        if !stripStarts(c, ae, "](") { return nil }
        let ue = stripEat(c, ae + 2) { $0 != ")" }
        if ue == ae + 2 || stripAt(c, ue) != ")" {
            return nil
        }
        return (ue + 1 - i, (2, ae - i))
    }

    /// [文](址) → 文。
    static func stripLink(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripAt(c, i) == "[" else { return nil }
        let te = stripEat(c, i + 1) { $0 != "]" }
        if te == i + 1 || !stripStarts(c, te, "](") {
            return nil
        }
        let ue = stripEat(c, te + 2) { $0 != ")" }
        if ue == te + 2 || stripAt(c, ue) != ")" {
            return nil
        }
        return (ue + 1 - i, (1, te - i))
    }

    /// 行首锚点（串首或 \n 本身，替换时原样保留）。
    static func stripLineAnchor(_ c: [Character], _ i: Int)
        -> (alen: Int, body: Int)? {
        if i == 0 { return (0, 0) }
        if c[i] == "\n" { return (1, i + 1) }
        return nil
    }

    /// 行首 #{1,6}+空白 → 锚点。
    static func stripHeading(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard let a = stripLineAnchor(c, i) else {
            return nil
        }
        let hashes = stripEat(c, a.body) { $0 == "#" } - a.body
        if hashes == 0 || hashes > 6 { return nil }
        let after = stripEat(c, a.body + hashes) {
            $0.isWhitespace
        }
        if after == a.body + hashes { return nil }
        return (after - i, (0, a.alen))
    }

    /// 行首 >+可选一空白 → 锚点。
    static func stripQuote(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard let a = stripLineAnchor(c, i) else {
            return nil
        }
        guard stripAt(c, a.body) == ">" else { return nil }
        var end = a.body + 1
        if let ch = stripAt(c, end), ch.isWhitespace {
            end += 1
        }
        return (end - i, (0, a.alen))
    }

    /// 行首 [-*+]+空白 → 锚点。
    static func stripBullet(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard let a = stripLineAnchor(c, i) else {
            return nil
        }
        guard let ch = stripAt(c, a.body),
              ch == "-" || ch == "*" || ch == "+" else {
            return nil
        }
        let after = stripEat(c, a.body + 1) {
            $0.isWhitespace
        }
        if after == a.body + 1 { return nil }
        return (after - i, (0, a.alen))
    }

    /// 行首 数字.+空白 → 锚点。
    static func stripNumbered(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard let a = stripLineAnchor(c, i) else {
            return nil
        }
        let digits = stripEat(c, a.body) {
            stripIsASCIIDigit($0)
        } - a.body
        if digits == 0
            || stripAt(c, a.body + digits) != "." {
            return nil
        }
        let after = stripEat(c, a.body + digits + 1) {
            $0.isWhitespace
        }
        if after == a.body + digits + 1 { return nil }
        return (after - i, (0, a.alen))
    }

    /// 成对定界符（Web paired）：delim+内文+delim →
    /// 内文，内文不得含 excl 字符。
    static func stripPaired(_ s: String, _ delim: String,
                            _ excl: Character) -> String {
        let d = Array(delim)
        let out = stripScan(Array(s), { c, i in
            guard stripStarts(c, i, delim) else {
                return nil
            }
            let be = stripEat(c, i + d.count) { $0 != excl }
            if be == i + d.count
                || !stripStarts(c, be, delim) {
                return nil
            }
            return (be + d.count - i, (d.count, be - i))
        }, stripEmitCap)
        return String(out)
    }

    /// ~词~ 单波浪下标（Web strip_single_tilde_sub）：
    /// 前一字符不得为 ~，结尾 ~ 后不得紧跟 ~。
    static func stripSingleTildeSub(_ s: String) -> String {
        let chars = Array(s)
        let n = chars.count
        func bodyChar(_ ch: Character) -> Bool {
            stripIsASCIIAlnum(ch) || ch == ","
                || ch == "+" || ch == "-"
        }
        var out: [Character] = []
        var pos = 0
        while pos < n {
            let prefixLen: Int?
            if pos == 0 {
                prefixLen = 0
            } else if chars[pos] != "~" {
                prefixLen = 1
            } else {
                prefixLen = nil
            }
            var matched: (Int, Int, Int)?
            if let pl = prefixLen {
                var j = pos + pl
                if j < n && chars[j] == "~" {
                    j += 1
                    if j < n && stripIsASCIIAlnum(chars[j]) {
                        let start = j
                        while j < n && bodyChar(chars[j]) {
                            j += 1
                        }
                        if j < n && chars[j] == "~",
                           !(j + 1 < n && chars[j + 1] == "~") {
                            matched = (pl, start, j)
                        }
                    }
                }
            }
            if let (pl, start, end) = matched {
                out.append(contentsOf: chars[pos..<(pos + pl)])
                out.append(contentsOf: chars[start..<end])
                pos = end + 1
            } else {
                out.append(chars[pos])
                pos += 1
            }
        }
        return String(out)
    }

    /// Web looksLikeMathExpression。与 core
    /// `looks_like_math_expression` 同规（本函数是该谓词在
    /// 首页摘要剥除面的移植，三处必须同步改、勿留分叉）。
    /// 2026-11-30 用户裁定放宽：整串全由 Unicode 字母构成
    /// 即认定（纯字母词形也算公式），与原版有意分叉——与
    /// core 同步落此条。
    static func stripLooksLikeMath(_ expr: String) -> Bool {
        let v = expr.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if v.isEmpty { return false }
        let chars = Array(v)
        func isASCIILetter(_ ch: Character) -> Bool {
            guard let x = ch.asciiValue else { return false }
            return (65...90).contains(x)
                || (97...122).contains(x)
        }
        if chars.count == 1 && isASCIILetter(chars[0]) {
            return true
        }
        // 裁定放宽条（与 core 同步）：整串全字母即认定。
        if chars.allSatisfy({ $0.isLetter }) {
            return true
        }
        for (idx, ch) in chars.enumerated() {
            if ch == "\\", idx + 1 < chars.count,
               isASCIILetter(chars[idx + 1]) {
                return true
            }
            if stripIsASCIIDigit(ch) { return true }
            if "=+-*/^_{}<>".contains(ch) { return true }
            if ch.unicodeScalars.count == 1,
               let sv = ch.unicodeScalars.first?.value,
               (0x03B1...0x03C9).contains(sv)
                || (0x0391...0x03A9).contains(sv) {
                return true
            }
        }
        return false
    }

    /// $…$ 行内公式（Web strip_math_inline）：未
    /// 转义且像公式才剥 $，否则原样保留整段。
    static func stripMathInline(_ s: String) -> String {
        let chars = Array(s)
        let n = chars.count
        var out: [Character] = []
        var i = 0
        while i < n {
            if chars[i] == "$" {
                let be = stripEat(chars, i + 1) {
                    $0 != "$" && $0 != "\n"
                }
                if be > i + 1 && stripAt(chars, be) == "$" {
                    let inner = String(chars[(i + 1)..<be])
                    var backslashes = 0
                    var k = i
                    while k > 0 && chars[k - 1] == "\\" {
                        backslashes += 1
                        k -= 1
                    }
                    if backslashes % 2 == 0
                        && stripLooksLikeMath(inner) {
                        out.append(contentsOf: inner)
                    } else {
                        out.append(contentsOf: chars[i...be])
                    }
                    i = be + 1
                    continue
                }
            }
            out.append(chars[i])
            i += 1
        }
        return String(out)
    }

    static func stripCollapseNewlines(_ s: String) -> String {
        var out: [Character] = []
        var inRun = false
        for ch in s {
            if ch == "\n" {
                if !inRun {
                    out.append(" ")
                    inRun = true
                }
            } else {
                inRun = false
                out.append(ch)
            }
        }
        return String(out)
    }

    static func stripCollapseSpaces(_ s: String) -> String {
        var out: [Character] = []
        var inRun = false
        for ch in s {
            if ch.isWhitespace {
                if !inRun {
                    out.append(" ")
                    inRun = true
                }
            } else {
                inRun = false
                out.append(ch)
            }
        }
        return String(out)
    }

    /// 规则链总装（顺序 = Web strip_markdown）。
    /// 围栏占位词：Web 为全语言硬编码的同词，原生
    /// 走语言包 slash.code_block（五语既有键；zh
    /// 与 Web 逐字一致，其余语言为本地化——Web
    /// 硬编码属未本地化形态，按行为等价更优）。
    static func stripMarkdown(_ text: String) -> String {
        func pass(
            _ s: String,
            _ m: @escaping ([Character], Int) -> StripMatch?,
            _ e: @escaping (ArraySlice<Character>?) -> String
        ) -> String {
            String(stripScan(Array(s), m, e))
        }
        var s = pass(text, stripFootnoteDef, stripEmitEmpty)
        s = pass(s, stripWikiPipe, stripEmitCap)
        s = pass(s, stripWiki, stripEmitCap)
        s = pass(s, stripFootnoteRef, stripEmitEmpty)
        s = pass(s, stripMathBlock, stripEmitCap)
        s = pass(s, { stripParenForm($0, $1, "^(", ")^") },
                 stripEmitCap)
        s = pass(s, stripSup, stripEmitCap)
        s = pass(s, { stripParenForm($0, $1, "~(", ")~") },
                 stripEmitCap)
        s = stripSingleTildeSub(s)
        s = pass(s, stripHighlight, stripEmitCap)
        let fenceText = " " + Lang.t("slash.code_block")
            + " "
        s = pass(s, stripFence) { _ in fenceText }
        s = pass(s, stripCodeSpan, stripEmitCap)
        s = pass(s, stripImage, stripEmitCap)
        s = pass(s, stripLink, stripEmitCap)
        s = pass(s, stripHeading, stripEmitCap)
        s = pass(s, stripQuote, stripEmitCap)
        s = pass(s, stripBullet, stripEmitCap)
        s = pass(s, stripNumbered, stripEmitCap)
        s = stripPaired(s, "**", "*")
        s = stripPaired(s, "__", "_")
        s = stripPaired(s, "*", "*")
        s = stripPaired(s, "_", "_")
        s = stripPaired(s, "~~", "~")
        s = stripMathInline(s)
        s = stripCollapseNewlines(s)
        s = stripCollapseSpaces(s)
        return s.trimmingCharacters(
            in: .whitespacesAndNewlines)
    }

    /// Web strip_tag_tokens：删除全部 #标签词（不
    /// 限已收集标签），标签字符口径与 tags 扫描
    /// 同集（字母数字/_/-）；仅 trim 两端、不再
    /// 折叠空格（Web 同）。
    static func stripTagTokens(_ s: String) -> String {
        let allowed = CharacterSet.alphanumerics
            .union(CharacterSet(charactersIn: "_-"))
        let chars = Array(s)
        var out: [Character] = []
        var i = 0
        while i < chars.count {
            if chars[i] == "#" {
                var j = i + 1
                while j < chars.count,
                      chars[j].unicodeScalars.allSatisfy(
                        { allowed.contains($0) }) {
                    j += 1
                }
                if j > i + 1 {
                    i = j
                    continue
                }
            }
            out.append(chars[i])
            i += 1
        }
        return String(out).trimmingCharacters(
            in: .whitespacesAndNewlines)
    }

    /// Web time_ago 四分支：今天→时刻（经 Fmt.timeOfDay，
    /// 12/24 时制与上午/下午词随 app 内语言）、昨天→
    /// 「昨天」（group.yesterday）、同年→M/D、跨年→Y/M/D。
    var ago: String {
        let d = updatedDate
        let cal = Calendar.current
        if cal.isDateInToday(d) {
            return Fmt.timeOfDay(d)
        }
        if cal.isDateInYesterday(d) {
            return Lang.t("group.yesterday")
        }
        let f = DateFormatter()
        f.locale = Fmt.locale
        if cal.component(.year, from: d)
            == cal.component(.year, from: Date()) {
            f.dateFormat = "M/d"
        } else {
            f.dateFormat = "yyyy/M/d"
        }
        return f.string(from: d)
    }

    /// 图文卡判定（Web has_image）：顶层含图类块或
    /// 图片附件即图文卡，再 ∪ 封面可派生（cover 递
    /// 归命中，含清单判图的附件与嵌套图块）——样式
    /// 门与封面派生同源（二轮小差 10）。
    func hasImageShape(names: [String: String],
                       types: [String: String])
        -> Bool {
        for b in blocks {
            switch b.type {
            case "image", "gallery", "imgTextCard",
                 "imageTextRow":
                return true
            case "attachment":
                let attrs = b.node["attrs"] as? [String: Any]
                if attrs?["image"] as? Bool == true {
                    return true
                }
                // 单文件形：清单名优先、节点名兜底
                // 取名，判图走 attIsImage（清单
                // MIME 优先，与 cover 探针同序）。
                if let f = attrs?["fileId"] as? String,
                   !f.isEmpty {
                    let name = names[f]
                        ?? (attrs?["name"] as? String) ?? ""
                    if MemoItem.attIsImage(
                        name: name, type: types[f]) {
                        return true
                    }
                }
                // items 形（导入文档的聚合附件）：
                // 任一项判图即命中（名 = 清单名优
                // 先、项名兜底；无 fid 项只按名判）。
                let items = attrs?["items"]
                    as? [[String: Any]] ?? []
                for it in items {
                    let fid = it["fileId"] as? String
                    let name = (fid.flatMap { names[$0] })
                        ?? (it["name"] as? String)
                        ?? (it["fileName"] as? String) ?? ""
                    if MemoItem.attIsImage(
                        name: name,
                        type: fid.flatMap { types[$0] }) {
                        return true
                    }
                }
                if !items.isEmpty,
                   let n = attrs?["name"] as? String,
                   MemoItem.attNameIsImage(n) {
                    return true
                }
            default:
                break
            }
        }
        return hasCover(names: names, types: types)
    }
}

// ── 恐龙线稿头像（与 Web icons.rs DINO_PATHS 同一份
// path 数据，viewBox 512，描边 icon-muted/22/圆头） ──
struct DinoView: View {
    var size: CGFloat

    static let paths: [String] = [
        "M 90,460 L 90,170 C 90,110 140,70 210,70 L 380,95 C 440,95 470,130 470,185 C 470,225 450,240 410,245 C 350,250 280,230 210,265 C 190,275 190,295 210,310 C 270,350 350,380 410,360 C 435,350 440,325 410,315",
        "M 160,330 C 180,380 230,440 280,460",
        "M 240,365 C 220,400 240,440 310,460",
        "M 90,460 L 310,460",
        "M 415,135 C 425,140 435,150 435,160",
        "M 230,115 C 260,95 310,120 355,140",
        "M 255,140 C 255,170 290,195 320,185 C 345,175 350,150 335,135",
        "M 290,145 C 290,165 315,165 315,150",
        "M 250,243 L 255,265 L 265,243 M 275,245 L 282,270 L 292,245 M 302,246 L 310,273 L 320,247 M 330,248 L 340,275 L 350,248 M 360,249 L 370,274 L 380,248 M 390,248 L 400,270 L 408,246 M 415,244 L 425,263 L 432,240 M 438,235 L 448,252 L 452,228",
        "M 250,323 L 255,305 L 263,326 M 273,329 L 280,308 L 288,333 M 298,336 L 306,313 L 314,340 M 324,343 L 333,318 L 341,346 M 351,348 L 361,323 L 369,351 M 379,352 L 389,328 L 396,353 M 404,351 L 413,330 L 418,348",
    ]

    /// 极简 SVG path 解析（仅 M/L/C，与 DINO_PATHS 实际
    /// 用到的命令集一致），坐标按 viewBox 512 缩放。
    static func parse(_ d: String, scale s: CGFloat) -> Path {
        var path = Path()
        let tokens = d.replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: { $0 == " " || $0 == "\n" })
            .map(String.init)
        var i = 0
        var cmd = ""
        func num() -> CGFloat {
            defer { i += 1 }
            return (CGFloat(Double(tokens[i]) ?? 0)) * s
        }
        while i < tokens.count {
            if tokens[i].allSatisfy({ $0.isLetter }) {
                cmd = tokens[i]
                i += 1
                if cmd == "M" {
                    let x = num(), y = num()
                    path.move(to: CGPoint(x: x, y: y))
                    cmd = "L"
                }
                continue
            }
            switch cmd {
            case "L":
                let x = num(), y = num()
                path.addLine(to: CGPoint(x: x, y: y))
            case "C":
                let x1 = num(), y1 = num()
                let x2 = num(), y2 = num()
                let x = num(), y = num()
                path.addCurve(
                    to: CGPoint(x: x, y: y),
                    control1: CGPoint(x: x1, y: y1),
                    control2: CGPoint(x: x2, y: y2))
            default:
                i += 1
            }
        }
        return path
    }

    var body: some View {
        let s = size / 512
        ZStack {
            ForEach(0..<Self.paths.count, id: \.self) { i in
                Self.parse(Self.paths[i], scale: s)
                    .stroke(T.iconMuted,
                            style: StrokeStyle(
                                lineWidth: 22 * s,
                                lineCap: .round,
                                lineJoin: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

/// 头像面：玻璃圆 + 恐龙线稿；备忘有自定义头像
/// （avatars 通道，data URL）时整圆贴图（Web 同口径）。
final class AvatarHolder: ObservableObject {
    @Published var custom: UIImage?

    func refresh(memoId: String?, library: Library?) {
        guard let id = memoId, let library else {
            custom = nil
            return
        }
        library.loadAvatar(for: id)
        if let url = library.avatarDataURL(for: id) {
            custom = AvatarView.image(fromDataURL: url)
        } else {
            custom = nil
        }
    }
}

struct AvatarView: View {
    var size: CGFloat
    var memoId: String? = nil
    var library: Library? = nil
    @StateObject private var holder = AvatarHolder()

    // 圆内恐龙构图常数（相对圆径 D，用户
    // 2026-11-28 参考图定案，fix_avatar_dino_
    // position）：恐龙描边外接框在 viewBox
    // 512 口径为 x 79…481（宽 402）/ y 59…471
    // （路径坐标 ± 描边半宽 11）；目标占 D 比
    // 例——描边宽 0.698、左距 0.191、顶距
    // 0.337、底边越圆底 0.052 由圆裁切（下巴/
    // 颈部贴圆下缘）。画布 = 0.698÷402×512 =
    // 0.8891；offsetX = 0.191 − 79×0.698÷402
    // = 0.0538；offsetY = 0.337 − 59×0.698÷
    // 402 = 0.2346。首页/编辑页共用本组件，
    // 常数单点、两处同值同源。
    static let dinoCanvasScale: CGFloat = 0.8891
    static let dinoOffsetX: CGFloat = 0.0538
    static let dinoOffsetY: CGFloat = 0.2346

    static func image(fromDataURL s: String) -> UIImage? {
        guard s.hasPrefix("data:"),
              let comma = s.firstIndex(of: ","),
              s[..<comma].contains("base64") else { return nil }
        let b64 = String(s[s.index(after: comma)...])
        guard let d = Data(base64Encoded: b64) else {
            return nil
        }
        return UIImage(data: d)
    }

    var body: some View {
        Group {
            if let custom = holder.custom {
                Image(uiImage: custom)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                // 回退恐龙：圆框本体（尺寸/glass/
                // 点按）零改动，只按上方构图常数
                // 摆圆内绘图。旧 Web 口径（size−8
                // 底对齐，list.rs:1599-1652）下绘
                // 图顶距仅 0.214D、底悬空 0.071D，
                // 与参考图（顶距 0.337D、底贴圆
                // 下缘裁切）分叉，本批改判；Web
                // 侧未动、分叉登记于报告。
                DinoView(size: size * Self.dinoCanvasScale)
                    .offset(x: size * Self.dinoOffsetX,
                            y: size * Self.dinoOffsetY)
                    .frame(width: size, height: size,
                           alignment: .topLeading)
                    .glassControl(radius: Radius.pill)
            }
        }
        .onAppear {
            holder.refresh(memoId: memoId, library: library)
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: .momentAvatarChanged)) { note in
            if (note.object as? String) == memoId {
                holder.refresh(memoId: memoId,
                               library: library)
            }
        }
    }
}

extension Notification.Name {
    static let momentAvatarChanged =
        Notification.Name("momentAvatarChanged")
}

// ── 列表 ───────────────────────────────────────────
/// 首页滚动探针（fix_home_regressions_0957）：直读
/// 承载滚动视图的 contentOffset + adjustedContent-
/// Inset 得「距顶滚动量」，替代旧基线捕获制（旧制
/// 以 spacerRow 几何首读定基线 firstRowMinY：基线
/// 本应在静止于顶时采，却在启动首帧/导航转场等几
/// 何未定帧被首读毒化——误差 ≥30pt 令 compactP
/// 满格、头像与胶囊整隐且命中关死（关门点 = 满
/// 格点，AUD-A-04 阈值对齐后两事同点），
/// 且基线终生不重采、无任何恢复路径，0.9.57 真机
/// 实报 S2/S3）。本探针量测对象即所需量本身：距
/// 顶量 = max(0, offset.y + inset.top)，静止于顶
/// 恒 0、下拉过冲钳 0，无基线、无捕获窗、无可毒
/// 化状态。探针视图挂根 ZStack 背景（与 Editor-
/// NavProbe 同点位族），入窗后经响应链定位自身宿
/// 主控制器、自其视图向下找到首页子树唯一的滚动
/// 视图（窄屏 List / 宽屏 ScrollView 二选一恒在，
/// 编辑器等其它控制器的滚动视图不在本子树内）并
/// KVO 观察；形态切换换滚动视图时经 updateUIView
/// 与有界重试重找；被编辑器覆盖期间探针离窗自动
///  detach、返回时重挂并直读现值（返回瞬间的紧凑
/// 态由滚动视图真值决定，不靠历史状态）。找不到
/// 时只留待后续重试、scrollOffset 保持 0（页眉恒
/// 展开，无害降级），不猜基线。
/// 改判补注（fix_home_header_vanish，0.9.58 用户
/// 装机复报头像/胶囊仍偶尔不见）：直读本身无误，
/// 但旧出口零消毒——attach 同步首读与 KVO 单帧读
/// 数直达呈现层，滚动视图首帧/重挂瞬间 content-
/// Offset 尚未落到静止值（−inset.top）时首读即假
/// 偏移（inset.top≈59 → 距顶量 ≈59，整隐/命中关
/// 死皆可达），且 15–29 的命中带无 Diag 留痕、无
/// 从下手。本批在探针出口加消毒单点（Scroll-
/// OffsetSanitizer：未落定不发布、静止带跨入命中
/// 门带须两读确认、毛刺废弃记 Diag 行），呈现层
/// compactP 收敛为纯函数 HomeHeaderMath（见下）。
struct HomeScrollProbe: UIViewRepresentable {
    var onScroll: (CGFloat) -> Void

    func makeUIView(context: Context) -> ProbeView {
        let v = ProbeView()
        v.isUserInteractionEnabled = false
        v.onScroll = onScroll
        return v
    }

    func updateUIView(_ v: ProbeView, context: Context) {
        v.onScroll = onScroll
        v.tryAttach()
    }

    final class ProbeView: UIView {
        var onScroll: ((CGFloat) -> Void)?
        private weak var scrollView: UIScrollView?
        private var offsetObs: NSKeyValueObservation?
        private var insetObs: NSKeyValueObservation?
        /// 出口消毒状态机（fix_home_header_vanish）：
        /// 全部原始读数经它才许发布到呈现层。
        private var sanitizer = ScrollOffsetSanitizer()
        /// 入树等待登记（补丁债偿还批一 A-5）：滚动
        /// 视图未入子树时经 ViewTreeWait 等待，达成
        /// 或离窗时注销；非空即等待中（防重复登记）。
        private var treeWait: ViewTreeWait.Token?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window == nil {
                detach()
            } else {
                tryAttach()
            }
        }

        func tryAttach() {
            guard window != nil else { return }
            if let sv = scrollView, sv.window != nil {
                return
            }
            detach()
            guard let root = owningRootView(),
                  let found = Self.findScroll(root) else {
                // 滚动视图尚未落定（形态切换同周期）：
                // 经入树等待共享工具（ViewTreeWait）等
                // 其入树——逐帧复查、到期（1s，与旧
                // 20×0.05 同预算）静默降级（scroll-
                // Offset 保持 0、页眉恒展开，后续
                // update/入窗仍可再驱动本函数）。旧
                // 定时重试已收口（补丁债偿还批一
                // A-5）。
                if treeWait == nil {
                    treeWait = ViewTreeWait.shared.wait(
                        condition: { [weak self] in
                            guard let self,
                                  let root =
                                    self.owningRootView()
                            else { return false }
                            return Self.findScroll(root)
                                != nil
                        },
                        action: { [weak self] in
                            self?.treeWait = nil
                            self?.tryAttach()
                        })
                }
                return
            }
            if let t = treeWait {
                ViewTreeWait.shared.cancel(t)
                treeWait = nil
            }
            scrollView = found
            let report: (UIScrollView) -> Void = {
                [weak self] sv in
                guard let self else { return }
                self.feed(sv)
            }
            offsetObs = found.observe(
                \.contentOffset, options: [.new]) { sv, _ in
                report(sv)
            }
            insetObs = found.observe(
                \.adjustedContentInset, options: [.new]) {
                sv, _ in
                report(sv)
            }
            report(found)
            // 挂载复读（消毒两读确认的第二读来源之一）：
            // 首读若跨入命中门带未获确认，120ms 后以
            // 落定读数复核——落定值仍在带内即确认发
            // 布（真滚动/挂载时已滚动态），已落回静
            // 止带即按毛刺废弃并记行（首帧假偏移）。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.12) {
                [weak self, weak found] in
                guard let self, let found,
                      self.scrollView === found else { return }
                self.feed(found)
            }
            DiagLog.shared.log(.info,
                "APP home scrollprobe attach inset="
                + "\(Int(found.adjustedContentInset.top))")
        }

        /// 原始读数入口（KVO 双观察 + 挂载首读/复读
        /// 共用）：距顶量原始值 = contentOffset.y +
        /// adjustedContentInset.top（钳零在消毒器
        /// 内）；布局未落定（bounds 任一维为 0）不
        /// 发布。发布与毛刺废弃均经消毒器单点裁决。
        private func feed(_ sv: UIScrollView) {
            let raw = sv.contentOffset.y
                + sv.adjustedContentInset.top
            let laidOut = sv.bounds.width > 0
                && sv.bounds.height > 0
            let out = sanitizer.feed(raw: raw,
                                     laidOut: laidOut)
            if let peak = out.discardedPeak {
                DiagLog.shared.log(.info,
                    "APP home scrollprobe spike discarded"
                    + " raw=\(Int(peak)) pub="
                    + "\(Int(sanitizer.published))")
            }
            if let d = out.publish {
                onScroll?(d)
            }
        }

        private func detach() {
            offsetObs?.invalidate()
            offsetObs = nil
            insetObs?.invalidate()
            insetObs = nil
            scrollView = nil
            sanitizer = ScrollOffsetSanitizer()
            if let t = treeWait {
                ViewTreeWait.shared.cancel(t)
                treeWait = nil
            }
        }

        /// 自身宿主控制器的根视图（响应链上行，与
        /// EditorNavProbe 同走法）：搜索域限于本控
        /// 制器子树，编辑器/设置等被 push 的控制器
        /// 各有其根、不入本域。
        private func owningRootView() -> UIView? {
            var r: UIResponder? = self
            while let cur = r {
                if let vc = cur as? UIViewController {
                    return vc.view
                }
                r = cur.next
            }
            return nil
        }

        /// 目标滚动视图选取（fix_home_header_vanish
        /// 硬化）：子树内面积最大者——承载面恒为全
        /// 屏主滚动面，嵌套小滚动面（若日后卡内容
        /// 引入）不得夺目标；全员 bounds 未定（面积
        /// 皆 0）时先序首个胜出（祖先即承载面，与
        /// 旧先序语义同结果）。
        private static func findScroll(_ v: UIView)
            -> UIScrollView? {
            var best: UIScrollView?
            var bestArea: CGFloat = -1
            func visit(_ v: UIView) {
                if let sv = v as? UIScrollView {
                    let a = sv.bounds.width
                        * sv.bounds.height
                    if a > bestArea {
                        bestArea = a
                        best = sv
                    }
                }
                for sub in v.subviews { visit(sub) }
            }
            visit(v)
            return best
        }
    }
}

/// 页眉紧凑进度纯函数（fix_home_header_vanish 收
/// 敛为单源）：硬不变量——距顶量 ≤0 恒 0（静止于
/// 顶页眉恒展开）、≥30 恒 1、其间线性。逐档期望：
/// −10→0、0→0、7.5→0.25、15→0.5、30→1、90→1
/// （纯函数执行实证见 fix_home_header_vanish.md）。
enum HomeHeaderMath {
    static func compactP(forOffset d: CGFloat)
        -> CGFloat {
        min(max(d / 30, 0), 1)
    }

    /// 首组头顶距动态规则（AUD-A-08，用户
    /// 2026-11-28 裁定动态适应，fix_home_
    /// header_gap_adaptive）：组头文字顶与上方
    /// 相邻可见元素底之间的视觉间隔恒等于基准
    /// 节奏，不再由各邻居态各写死一个合成数。
    /// 账面（窄屏 List，首组头邻域占位）：
    /// spacer 占位行 insets 0/0、横幅行 0/6、
    /// notice 行 0/6、新建卡行 3/3、组头行
    /// top=T/bottom 3；间隔 = 紧邻行 bottom
    /// inset + T（行距由 insets 唯一合成——
    /// F30-13 零默认依赖锁；组头 Text 无内
    /// padding、行顶≈文字顶，与既有 28/6 账
    /// 同近似）。基准节奏 28 = Web 组间合成
    /// 定案值（前卡 bottom 3 + 组头 top 25，
    /// 见 groupHeader 账）。旧合成：常态
    /// 3+25=28、横幅/notice 紧邻 6+25=31、
    /// loadFailed 时 spacer 紧邻 0+25=25——
    /// 三态漂移。本式以紧邻行 bottom 为唯一
    /// 输入反推 T：T = max(28 − b, 3)，间隔
    /// = b + T ≥ 28 恒成立（横幅强视觉块在
    /// 位时间隔不低于无横幅态、不贴脸）；
    /// 下限 3 = 本 List 卡行 top inset 同值
    /// （行间最小呼吸），仅当 b > 25 的未
    /// 来邻居出现时触发钳制、现行四邻居均
    /// 不触发。补偿项 22（横幅态）= 28 −
    /// 横幅行自身 bottom 6，逐项可追溯、
    /// 非另加数。量测断言见 verify [57]。
    static let groupRhythm: CGFloat = 28
    static let groupTopFloor: CGFloat = 3
    static func firstGroupTopInset(
        aboveBottomInset b: CGFloat) -> CGFloat {
        max(groupRhythm - b, groupTopFloor)
    }
    static func firstGroupGap(
        aboveBottomInset b: CGFloat) -> CGFloat {
        b + firstGroupTopInset(aboveBottomInset: b)
    }
}

/// 距顶量出口消毒状态机（fix_home_header_vanish）：
/// HomeScrollProbe 的全部原始读数经此单点才许发
/// 布到呈现层。病灶：旧出口零消毒——attach 同步
/// 首读/KVO 单帧读数直达 @Published，滚动视图首
/// 帧/重挂瞬间 contentOffset 未落静止值时的假偏
/// 移（可达 inset.top 全量 ≈59）一帧即整隐页眉，
/// 且无从判读。本状态机三条机制：
/// ① 未落定不发布：布局未定（bounds 任一维 0）
/// 的读数整批丢弃；
/// ② 两读确认：已发布值在静止带（<30，compactP
/// <1、命中门未关）时，单读跨入命中门带（≥30）
/// 只记候选不发布，须下一读（KVO 续报或挂载复
/// 读）仍在带内才确认发布——真滚动的 KVO 序列
/// 稠密、确认只迟一读；孤立毛刺无第二读、随即
/// 被回落读废弃。带内移动与回落发布不设确认
/// （迟滞只加在「关门」方向）；
/// ③ 毛刺留痕：候选被回落读废弃时经 discarded-
/// Peak 报出，由探针记 Diag 行（真机再犯凭导
/// 出定因，不靠抓现行）。
/// 发布死区 0.5（沿旧探针口径）。逐序列期望
/// （发布列，门带 30 口径）：[0,59,0]→{0} +
/// 废弃 59；[0,8,25,60,120]→{8,25,120}；
/// [0,5,10,14,16,20,40]→{5,10,14,16,20}（40
/// 只记候选未确认）；[200,200]→{200}（挂载
/// 复读确认）；[100,0]→{0} + 废弃 100（回落
/// 即时）。序列随 AUD-A-04 门带 15→30 改判
/// 重算；机制实证见 fix_home_header_vanish.md。
struct ScrollOffsetSanitizer {
    /// 命中门带下界：距顶量 ≥30 ⇔ compactP ≥1
    /// ⇔ 头像/胶囊命中关门（呈现后果带）。
    /// 与页眉命中阈值同值联动（AUD-A-04 改判：
    /// 旧值 15 ⇔ p≥0.5 关门、页眉 [0.5,1) 成
    /// 命中死区；阈值对齐 p<1 后关门点即满格
    /// 点，本带随之改判 30，两处勿单独改）。
    static let hitGateBand: CGFloat = 30
    static let deadband: CGFloat = 0.5
    private(set) var published: CGFloat = 0
    private var candidate: CGFloat?

    struct Output {
        var publish: CGFloat?
        var discardedPeak: CGFloat?
    }

    mutating func feed(raw: CGFloat, laidOut: Bool)
        -> Output {
        var out = Output()
        guard laidOut else { return out }
        let d = max(0, raw)
        if d < Self.hitGateBand {
            // 静止带/回落：即时发布；待确认候选被
            // 回落废弃 = 孤立毛刺，报峰值留痕。
            if let peak = candidate {
                candidate = nil
                out.discardedPeak = peak
            }
            if abs(d - published) >= Self.deadband
                || out.discardedPeak != nil {
                published = d
                out.publish = d
            }
            return out
        }
        if published >= Self.hitGateBand {
            // 带内移动：无确认、死区过滤后即时发布。
            if abs(d - published) >= Self.deadband {
                published = d
                out.publish = d
            }
            return out
        }
        // 静止带 → 命中门带跨入：两读确认。
        if candidate != nil {
            candidate = nil
            published = d
            out.publish = d
        } else {
            candidate = d
        }
        return out
    }
}

struct ListView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var weather =
        WeatherService.shared
    // 字体代次观察（fix_home_font_hub_follow）：
    // 首页字号原只剩 SwiftUI 环境 → @ScaledMetric
    // 单通道，根容器嵌套承载下类别变更的送达无
    // 在仓证据（diag_home_system_follow §1 定
    // 性）；改与编辑链同式——观察 FontHub（UIKit
    // 通知直达），epoch 一变整树重演，下方喂点
    // 由 hub 显式 traits 派生、与环境穿透脱钩。
    @ObservedObject private var fontHub = FontHub.shared
    @StateObject private var nav = NavState()
    @StateObject private var groupsCache = GroupsCache()
    /// 首页行帧通道（U5）：行 GeometryReader 回报
    /// （window 坐标），供 home.row 注册面的
    /// frameInWindow 与 P4 home_geometry 探针量
    /// 测；纯存储盒（无 @Published，写不触发重演
    /// 算，与 GroupsCache 同例），键 = memo.id。
    final class RowFrameStore: ObservableObject {
        var frames: [String: CGRect] = [:]
    }
    @StateObject private var rowFrameStore =
        RowFrameStore()
    /// 首页行注册对账盒（fix_home_row_registry）：
    /// home.row 注册/注销改由 syncRowRegistry 按
    /// 呈现行集对账单点管辖，本盒只存已管辖行
    /// 的注册 owner（id → UUID）；纯存储盒（无
    /// @Published，与 RowFrameStore 同例）。旧
    /// 制注册/注销挂在行视图的锚点 update/
    /// dismantle 上——即 List 细胞实现/拆卸时
    /// 机：新建行场景窗内未注册、删行条目残留
    /// 成幽灵行且帧永不清（0.9.64 U5 三景 +
    /// home_geometry 探针实跑实证），故废锚点
    /// 制、注册真值源改回呈现行集本身。
    final class RowRegistryStore: ObservableObject {
        var owners: [String: UUID] = [:]
    }
    @StateObject private var rowRegistryStore =
        RowRegistryStore()
    /// 首页呈现段分段打点盒（fix_delete_crash_
    /// 0981）：只存 List 行阵派生签名的上一值，
    /// listRows 派生时签名真变才记耐久行（P1）；
    /// 纯存储盒（无 @Published，与 RowFrameStore
    /// 同例，写不触发重演算）。
    final class PresentMarkStore: ObservableObject {
        var lastDerivedSig: String?
    }
    @StateObject private var presentMarkStore =
        PresentMarkStore()
    /// 搜索输入焦点 = 搜索胶囊展开态的单一真相
    /// （Web onblur 收起同构）：胶囊开合只由此派
    /// 生，任何让键盘消失的路径（回车 onSubmit、
    /// 滚动收起、离开首页、清除）都经辞焦收敛到
    /// 同一状态，不再有独立的开合标志可脱钩（旧
    /// searchOpen 标志只有清除钮一个关写者，回车
    /// 辞焦后胶囊永停展开态——用户实报）。
    @FocusState private var searchFocused: Bool

    /// 归组缓存键：归组的全部输入面——memos/manifest
    /// 版本（Library 写点同步 bump）、搜索命中集、语
    /// 言（组标题经语言包解析，切换即失效）、本地
    /// 日期（audit_perf_data_20261130 R-6：分桶以
    /// 组装时刻的本地日界定，旧键无日期分量——App
    /// 跨午夜不重启且无写操作时今天/昨天桶恒停在
    /// 昨日口径；加日期分量后次日首次求值即重装）。
    struct GroupsKey: Equatable {
        var memos: Int
        var manifest: Int
        var hits: Set<String>?
        var lang: String
        var day: String
    }

    /// 本地日期键（归组缓存代际分量）：Calendar
    /// .current 本地日界，与分桶口径同一时区源。
    private static func localDayKey(_ d: Date)
        -> String {
        let c = Calendar.current.dateComponents(
            [.year, .month, .day], from: d)
        return "\(c.year ?? 0)-\(c.month ?? 0)"
            + "-\(c.day ?? 0)"
    }

    /// 归组结果缓存（引用盒，跨 ListView 值重构存续；
    /// @StateObject 持有故须 ObservableObject，与
    /// NavState 同例——无 @Published，纯存储盒）。
    final class GroupsCache: ObservableObject {
        var key: GroupsKey?
        var value: [MemoGroup] = []
    }
    // 文字大小跟随系统 Dynamic Type（Web 分级是无系统
    // API 时的替代口径，原生走更优路）。喂点派生
    // （fix_home_font_hub_follow）：全数经 FontFactory
    // .scaledSize 以 FontHub 显式 traits 计算——与
    // @ScaledMetric 共用 UIFontMetrics 同一张缩放
    // 表、类别正确时逐值不变；刷新由上方 fontHub
    // 观察驱动，不再押 SwiftUI 环境穿透嵌套承载。
    private var groupFontSize: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var metaFontSize: CGFloat {
        FontFactory.scaledSize(12, style: .body)
    }
    private var titleFontScale: CGFloat {
        FontFactory.scaledSize(1.0, style: .body)
    }
    private var f44: CGFloat {
        FontFactory.scaledSize(44, style: .largeTitle)
    }
    private var f19: CGFloat {
        FontFactory.scaledSize(19, style: .title3)
    }
    private var f11: CGFloat {
        FontFactory.scaledSize(11, style: .caption2)
    }
    private var f10: CGFloat {
        FontFactory.scaledSize(10, style: .caption2)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革：
    // relativeTo = 被替样式本身，现为派生 style）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
    }
    // 搜索图标喂点（fix_search_capsule_glyph_
    // size 改判，supersede feat_home_b_tuning
    // 的 18/20 自立喂点）：与同面文本同喂一
    // 值——展开面 = 字段文字 f15、触发面 =
    // 触发文字 groupFontSize。推导：Web SVG
    // 的 18/20 是盒边、不是字形尺寸——其字
    // 形主体（圆直径 = 盒 × 16/24）触发面
    // 13.3 / 展开面 12.0，与汉字字形高同量
    // 级（CJK 字形高/字号实测 ≈ 0.92：触发
    // 14 → 12.9、展开 15 → 13.8）；SF 符号
    // 按与同字号文本调和设计（同字号下字形
    // 高 ≈ 汉字字形高，本仓 SetRow 图标与
    // 标题同 f16 同喂为既有同值先例）。旧
    // 法把盒边当字号喂 SF：触发面字形实高
    // ≈ 0.92 × 20 = 18.4 对文本字形高
    // 12.9、大 1.43 倍——用户 2026-11-30
    // 实报「文本比图标小」即此。同喂后两面
    // 字形高恒等、图标与文本同 style 派生、
    // Dynamic Type 全档比值恒定；定盒
    // （CA133）盒边随喂点同行（展开 15 /
    // 触发 14），锁义不变；关系锁 CP138。
    private var searchIconIn: CGFloat {
        f15
    }
    private var searchIconOut: CGFloat {
        groupFontSize
    }

    final class NavState: ObservableObject {
        @Published var dest: Dest?
        /// 编辑器转场宿主（0.9.50 呈现重构）：新建/打
        /// 开/关联打开三路呈现都经它以 UIKit push 承
        /// 载（见 MomentEditorTransition.swift）；导航
        /// 控制器由 EditorNavProbe 在根视图入窗后登记。
        let editorHost = EditorTransitionHost()
        @Published var query = ""
        /// 搜索胶囊收起来源（Diag 归因，纯记账不发
        /// 布）：程序化辞焦前由发起方写明（submit/
        /// clear/nav），系统侧辞焦（滚动收起等）走
        /// 默认 system；胶囊状态本体不存于此——由
        /// ListView 的 @FocusState 单一派生（见
        /// searchCapsule 与 fix_home_search_layout）。
        var searchCloseSrc = "system"
        @Published var expandedKeys: Set<String> = []
        /// 距顶滚动量（页眉紧凑进度 compactP 的唯一
        /// 输入）：由 HomeScrollProbe 直读承载滚动视
        /// 图的 contentOffset + adjustedContentInset
        /// 写入（fix_home_regressions_0957 替代旧基
        /// 线捕获制——基线字段 firstRowMinY 已退役
        /// 删除，零残留）。
        @Published var scrollOffset: CGFloat = 0
        /// 首页宽屏网格形态（Web 口径自带判定：宽≥768
        /// 或横屏且高≤560，与编辑页宽屏判定不同）。
        @Published var homeWide = false
        @Published var homeCols = 3
        /// 首页容器实测宽（≥1280 页眉同轴约束用，
        /// C-A4；0 = 未量测、页眉回退 20）。
        @Published var homeW: CGFloat = 0
    }

    /// 栈内目的地（0.9.50 起只剩设置）：编辑器呈现已
    /// 移交 EditorTransitionHost 的 UIKit push，旧
    /// .editor 目的地退役删除（零残留）。
    enum Dest: Identifiable {
        case settings
        var id: String { "settings" }
    }

    var visibleMemos: [MemoItem] {
        guard let hits = library.searchHits else {
            return library.memos
        }
        return library.memos.filter { hits.contains($0.id) }
    }

    struct MemoGroup: Identifiable {
        let id: String
        let title: String
        let memos: [MemoItem]
        // 附件清单名表/MIME 表（组装时由 ListView
        // 注入，图文卡判定按清单判图需要：名兜底、
        // MIME 优先）。
        let manifestNames: [String: String]
        let manifestTypes: [String: String]
        // 图/文分区在组装时一次算清（存量属性）：
        // 此前 images/texts 为计算属性，ListView
        // 每次 body 求值对每组各访问两次（sublist
        // 实参 + isEmpty 检查），每次访问都对全组
        // 备忘重跑 hasImageShape（块扫描 + hasCover
        // 全树探针）——单次 body 即 4 趟全库节点遍
        // 历，且新建点按的同一轮更新里正撞上（转
        // 场首帧前的主线程长尾，见 fix_new_note_
        // transition）。分区口径与原计算属性逐项
        // 等价（同谓词、同序）。
        let images: [MemoItem]
        let texts: [MemoItem]

        init(id: String, title: String,
             memos: [MemoItem],
             manifestNames: [String: String],
             manifestTypes: [String: String]) {
            self.id = id
            self.title = title
            self.memos = memos
            self.manifestNames = manifestNames
            self.manifestTypes = manifestTypes
            var imgs: [MemoItem] = []
            var txts: [MemoItem] = []
            for m in memos {
                if m.hasImageShape(names: manifestNames,
                                   types: manifestTypes) {
                    imgs.append(m)
                } else {
                    txts.append(m)
                }
            }
            images = imgs
            texts = txts
        }
    }

    /// 归组（0.9.48 根治 S1 的趟基数）：按输入版本读
    /// 缓存——body 每趟重演算时版本未变直接回缓存，
    /// 不再逐篇重跑日期解析与封面探针；版本一变才
    /// 整组重装一趟（assembleGroups）。旧实现是 body
    /// 内计算属性：转场窗内点按发布与头像缓存发布
    /// 各引爆一趟全库重算（T2/T7，第二轮排查定案）。
    var groups: [MemoGroup] {
        let key = GroupsKey(
            memos: library.memosVersion,
            manifest: library.manifestVersion,
            hits: library.searchHits,
            lang: langStore.code,
            day: Self.localDayKey(Date()))
        if groupsCache.key == key {
            return groupsCache.value
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        let value = assembleGroups()
        if library.createTraceActive {
            let ms = Int((CFAbsoluteTimeGetCurrent()
                - t0) * 1000)
            library.createTraceListPasses += 1
            library.createTraceListMs += ms
            DiagLog.shared.log(.info,
                "CREATE listpass "
                + "n=\(library.createTraceListPasses) "
                + "ms=\(ms)")
        }
        groupsCache.key = key
        groupsCache.value = value
        return value
    }

    /// 归组按 createdAt（Web 口径）：置顶/今天/昨天/过去
    /// 7天/过去30天/{m}月（同年）/{y}年（跨年）。
    private func assembleGroups() -> [MemoGroup] {
        let pinned = visibleMemos.filter { $0.pinned }
        let rest = visibleMemos.filter { !$0.pinned }
        var out: [MemoGroup] = []
        if !pinned.isEmpty {
            out.append(MemoGroup(
                id: "pinned", title: Lang.t("group.pinned"),
                memos: pinned,
                manifestNames: library.attachmentNames,
                manifestTypes: library.attachmentTypes))
        }
        let cal = Calendar.current
        let now = Date()
        // 归组键与语言无关（组 id / 展开键在语言切换
        // 前后稳定），标题在组装时经语言包解析。
        func bucket(_ d: Date) -> String {
            let days = cal.dateComponents(
                [.day], from: cal.startOfDay(for: d),
                to: cal.startOfDay(for: now)).day ?? 999
            if days <= 0 { return "today" }
            if days == 1 { return "yesterday" }
            // 边界含端点（H1）：Web section_label 与
            // 归档原版两真源同为 diff ≤7 入「过去
            // 7天」、≤30 入「过去30天」；此前 <7/<30
            // 把恰 7/30 天整的备忘错分下一档。
            if days <= 7 { return "week" }
            if days <= 30 { return "month" }
            let y = cal.component(.year, from: d)
            if y == cal.component(.year, from: now) {
                return "m-\(cal.component(.month, from: d))"
            }
            return "y-\(y)"
        }
        func bucketTitle(_ key: String) -> String {
            switch key {
            case "today": return Lang.t("group.today")
            case "yesterday":
                return Lang.t("group.yesterday")
            case "week": return Lang.t("group.week")
            case "month": return Lang.t("group.month")
            default:
                if key.hasPrefix("m-") {
                    return Lang.tf(
                        "group.month_of_year",
                        ["m": String(key.dropFirst(2))])
                }
                return Lang.tf(
                    "group.year",
                    ["y": String(key.dropFirst(2))])
            }
        }
        // 组序 = 扫描遇见序（审计二轮小差 6）：Web
        // build_groups 按标签遇见序成组、归档
        // groupedItems 同口径。rest 沿库序（置顶
        // 在前、其余 updatedAt 倒序）扫描，桶按首
        // 次遇见的先后成序——常态下与时序桶序一
        // 致；编辑旧篇时其 createdAt 桶随扫描位被
        // 顶到前面，与两真源一致。此前固定桶序在
        // 该场景分叉。
        var byBucket: [String: [MemoItem]] = [:]
        var names: [String] = []
        for m in rest {
            let b = bucket(m.bucketDate)
            if byBucket[b] == nil { names.append(b) }
            byBucket[b, default: []].append(m)
        }
        for name in names {
            if let g = byBucket[name], !g.isEmpty {
                out.append(MemoGroup(
                    id: name, title: bucketTitle(name),
                    memos: g,
                    manifestNames: library.attachmentNames,
                    manifestTypes: library.attachmentTypes))
            }
        }
        return out
    }

    // 首页形态对齐 Web 原版：自定义页眉（右上玻璃动作钮 +
    // 34/800 大标题）+ 玻璃搜索胶囊 + 新建卡 + 分组胶囊卡。
    // 滚动/左滑用原生 List（无 Section，梯子定案禁区）。
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                if nav.homeWide {
                    gridHome
                } else {
                List {
                    // 行阵单点渲染（fix_single_
                    // delete_crash）：行集由派生
                    // 核心 HomeRows.listRows 一趟
                    // 算清（结构行 + 卡行同阵、
                    // 身份显式唯一），本 List 只
                    // 以单一 ForEach 平铺渲染——
                    // 旧形态「ForEach(组) ×
                    // ForEach(子列) × 静态兄弟
                    // 行」三层嵌套即席拼装退役：
                    // 两次真机删除死亡（2026-
                    // 11-29 连删 / 2026-11-30 单
                    // 删）同死于行移除的呈现同步
                    // 窗，差分面收敛为一趟平铺
                    // diff；行视图本体逐项复用既
                    // 有构造件（listRowView 分
                    // 发），度量/序/提示逐项不变。
                    ForEach(listRows) { row in
                        listRowView(row)
                    }
                }
                // 最小行高归零（fix_home_spacer_
                // minrow）：List 的 defaultMinList-
                // RowHeight（名义 44、随 Dynamic
                // Type 缩放，真机 ≈52.4）会把一切
                // 矮行槽钳到该值——0.9.68 真机实
                // 测（桥 home_geometry 探针 + 用
                // 户截图同组对读）：组内图/文间隔
                // 行设计 6 被钳成 52.47（卡到卡
                // 58.47 ≠ F30-14 账面 12）、组头
                // 行 45.5 被钳成 ≈52.3（跨组
                // 58.33 ≠ 账面 51.5）、底部留白
                // 行 17 被钳成 52.47（末卡下
                // ≈55.5 ≠ C-A8 账面 20）、notice/
                // 横幅行同钳。本 List 全行高均由
                // insets + 内容显式合成（F30-13
                // 零默认依赖），最小行高是唯一未
                // 声明的系统默认——在此单点归
                // 零，全行按设计高落位；锁 verify
                // F30-25，定因与全行对账见
                // docs/reports/fix_home_spacer_
                // minrow.md。
                .environment(\.defaultMinListRowHeight, 0)
                .listStyle(.plain)
                .scrollDismissesKeyboard(.interactively)
                .scrollContentBackground(.hidden)
                }
                header
                // 撤销 toast 呈现面（feat_recycle_
                // bin）：绑 undoToastId 呈现态而非待
                // 删集——集是持久状态（回收页），
                // toast 只是软删后短时的纯反馈 + 快
                // 捷撤销，退场不带动任何删除状态。
                // toast 动画作用域（fix_delete_
                // crash_0981）：进出场动画只挂本
                // toast 子树——旧形态 .animation
                // 挂在根 ZStack 上、以 undoToastId
                // 为值，删除同周期内 List 的行移
                // 除也被这支 spring 捕获进同一支
                // 显式动画事务（呈现复合周期的放
                // 大器）；收口后 List 的 diff 不再
                // 被 toast 的动画值驱动，toast 自
                // 身的 220ms 弹簧上滑 + 淡入口径
                // （transition 在 undoToast 本体）
                // 由本动画值原样提供、逐值不变。
                Group {
                    if library.undoToastId != nil {
                        undoToast
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity,
                                   alignment: .bottom)
                    }
                }
                .animation(.spring(response: 0.28,
                                   dampingFraction: 0.86),
                           value: library.undoToastId ?? "")
            }
            // 自检驱动注册（U5）：首页根面——状态
            // 读（搜索/命中/紧凑派生/目的地/空态/
            // 待删）与动作同体（focusSearch =
            // activateSearch 具名入口、setText =
            // 搜索字段 Binding 的 set 同式、行动作
            // 见 home.row）；closeDest 为导航绑定
            // 写（系统返回的等价写面，非业务动作）。
            .background(UITestAnchor(
                providesFrame: false) {
                UITestSurfaceEntry(
                    id: "home.view", kind: "page",
                    instance: "-",
                    actions: [
                        "focusSearch": { _ in
                            activateSearch()
                        },
                        "blurSearch": { _ in
                            nav.searchCloseSrc = "system"
                            searchFocused = false
                        },
                        "submitSearch": { _ in
                            nav.searchCloseSrc = "submit"
                            searchFocused = false
                        },
                        "tapAvatar": { _ in
                            resignSearch()
                            nav.dest = .settings
                        },
                        "closeDest": { _ in
                            nav.dest = nil
                        },
                        "undoDelete": { _ in
                            library.undoDeletion()
                        },
                    ],
                    state: [
                        "query": { nav.query },
                        "searchFocused": {
                            searchFocused
                                ? "true" : "false"
                        },
                        "hitsActive": {
                            library.searchHits != nil
                                ? "true" : "false"
                        },
                        "hitsCount": {
                            library.searchHits.map {
                                "\($0.count)"
                            } ?? ""
                        },
                        "visibleCount": {
                            "\(visibleMemos.count)"
                        },
                        "totalCount": {
                            "\(library.memos.count)"
                        },
                        "compactP": {
                            "\(HomeHeaderMath.compactP(forOffset: nav.scrollOffset))"
                        },
                        "scrollOffset": {
                            "\(nav.scrollOffset)"
                        },
                        "wide": {
                            nav.homeWide
                                ? "true" : "false"
                        },
                        "cols": { "\(nav.homeCols)" },
                        "dest": { nav.dest?.id ?? "" },
                        "avatarShown": { "true" },
                        "emptyShown": {
                            (visibleMemos.isEmpty
                             && library.searchHits != nil)
                                ? "true" : "false"
                        },
                        "emptyLibrary": {
                            library.memos.isEmpty
                                ? "true" : "false"
                        },
                        "pendingDeletionId": {
                            library.pendingDeletion?.id
                                ?? ""
                        },
                        "readOnly": {
                            library.isReadOnly
                                ? "true" : "false"
                        },
                        "noticeShown": {
                            !library.notice.isEmpty
                                ? "true" : "false"
                        },
                    ],
                    setText: { q in
                        nav.query = q
                        library.search(q)
                    })
            })
            // 行注册对账触发（fix_home_row_
            // registry）：在位即对账一次，其后呈
            // 现行集签名一变即对账（签名 = 呈现
            // 行 id/形态/判图串，见 rowSyncSigna-
            // ture）；离场全注销。注册真值不经
            // 行视图生命周期。
            .onAppear { syncRowRegistry() }
            .onChange(of: rowSyncSignature) { _ in
                syncRowRegistry()
            }
            .onDisappear { clearRowRegistry() }
            // 搜索胶囊状态迁移打点（展开/回缩各一
            // 行、回缩带来源）：供桥 diag_tail 复核
            // 「键盘消失 ⇒ 胶囊回缩」的同源关系。
            .onChange(of: searchFocused) { open in
                if open {
                    DiagLog.shared.log(.info,
                        "APP search capsule open")
                } else {
                    DiagLog.shared.log(.info,
                        "APP search capsule close src="
                        + nav.searchCloseSrc)
                    nav.searchCloseSrc = "system"
                }
            }
            // 页眉紧凑态迁移打点（fix_home_regres-
            // sions_0957，与编辑页 dockflip 同式）：
            // 头像/胶囊的可见与命中全由 compactP 决
            // 定，其迁移必须在 Diag 可判读——旧基线
            // 制下紧凑态为何卡死无一行证据。此后判
            // 读：静止于顶应恒为 compact 0；出现
            // compact 1 先看同窗 scrollprobe attach
            // 行与 offset 值再定性。
            .onChange(of: compactP >= 1) { c in
                DiagLog.shared.log(.info,
                    "APP home compact \(c ? 1 : 0) "
                    + "offset=\(Int(nav.scrollOffset))")
            }
            // 静止带边沿打点（fix_home_header_van-
            // ish 补全判读面）：旧打点只有满紧凑
            // 0↔1 一条边，中间带（距顶 1–29、消毒
            // 两读确认区；AUD-A-04 前此带后半段
            // 为命中死区）迁移无任何留痕——用户
            // 复报「偶尔不见」时无从
            // 分型。本行记 compactP 离/入 0 的边
            // 沿（带当时距顶量）：静止于顶应恒无
            // 本行；出现 0->p 先看同窗 scrollprobe
            // spike discarded 行有无再定性（有 =
            // 毛刺已被消毒挡下、呈现异常另有其
            // 因；无且 offset 大 = 真滚动或探针
            // 目标漂移）。
            .onChange(of: compactP == 0) { atTop in
                DiagLog.shared.log(.info,
                    "APP home compactband "
                    + (atTop ? "->0" : "0->p")
                    + " offset=\(Int(nav.scrollOffset))")
            }
            .overlay {
                // 首页宽屏判定量测（Web 口径）：宽≥768
                // 或横屏且高≤560 进网格；列数 ≥1280 四列。
                GeometryReader { geo in
                    Color.clear
                        .onAppear { syncHomeSize(geo.size) }
                        .onChange(of: geo.size) { s in
                            syncHomeSize(s)
                        }
                }
                .allowsHitTesting(false)
            }
            .background(T.bg)
            // 转场宿主的导航控制器登记（0.9.50）：探针
            // 入窗后沿响应链找到本 NavigationStack 的
            // UINavigationController 交给宿主，此后编
            // 辑器呈现由宿主以 UIKit push 承载。
            .background(EditorNavProbe { nc in
                nav.editorHost.attach(navController: nc)
                // 桥导航通道接线（U0 地基，与 attach
                // 同点位、幂等）：桥侧经通道请求开/关
                // 编辑器，走宿主 pushEditor 正规路径；
                // 安全模式下本视图不构建、通道恒未接线。
                BridgeNavigationChannel.shared.wire(
                    host: nav.editorHost,
                    library: library) { item in
                    openLinkedMemo(item)
                }
                // 在席边界辞焦接线（fix_home_regres-
                // sions_0957，与上同点位、幂等覆盖）：
                // 编辑器会话开始（seat 是手指/桥/关联
                // 全部呈现路径的单点）即收敛搜索焦
                // 点——桥路径直调宿主 push、不经首页
                // 各辞焦点，焦点若残存于编辑器之下，
                // 返回时被 SwiftUI 焦点系统重新施加、
                // 首页无点按自弹键盘（S1）。不变量在
                // 会话边界收口，不逐路径补辞焦。
                EditorSeatRegistry.shared.onSeatChange = {
                    seated in
                    if seated { resignSearch(src: "seat") }
                }
            })
            // 首页滚动探针接线（fix_home_regres-
            // sions_0957）：距顶滚动量直读滚动视图
            // 真值写 nav.scrollOffset（compactP 唯
            // 一输入），见 HomeScrollProbe。
            .background(HomeScrollProbe { d in
                noteHomeScrolled(d)
            })
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: Binding(
                get: { nav.dest != nil },
                set: { if !$0 { nav.dest = nil } })) {
                switch nav.dest {
                case .settings:
                    SettingsView(library: library)
                case nil:
                    EmptyView()
                }
            }
            .onAppear {
                Library.markScene(LaunchStep.sceneHome)
                library.markFirstFrame()
                if library.memos.isEmpty { library.load() }
                // S13 guard 点：指令点名天气自动刷新
                // 即跳过（天气块走既有缓存/手动刷新）。
                if OpsDirectives.cached().isDisabled(
                    OpsStep.weatherRefresh) {
                    DiagLog.shared.logOnce(
                        "ops-skip-weather", .info,
                        "OPS skip step="
                        + OpsStep.weatherRefresh)
                } else {
                    WeatherService.shared.refreshIfNeeded()
                }
            }
        }
    }

    /// 首页滚动送达（HomeScrollProbe 出口单点）：
    /// 距顶量喂页眉紧凑派生；同点送状态栏引擎重
    /// 估——带下内容随滚动变（卡片穿行带区），答
    /// 案须跟带下实景（fix_statusbar_band_
    /// content）。
    private func noteHomeScrolled(_ d: CGFloat) {
        nav.scrollOffset = d
        StatusBarEngine.shared.inputChanged()
    }

    private func syncHomeSize(_ s: CGSize) {
        if s.width != nav.homeW { nav.homeW = s.width }
        let wide = s.width >= 768
            || (s.width > s.height && s.height <= 560)
        if wide != nav.homeWide {
            nav.homeWide = wide
            // 形态切换 = 承载滚动视图整体替换：距顶
            // 量归零，新容器由 HomeScrollProbe 重挂
            // 后直读其真值（无基线可重捕，fix_home_
            // regressions_0957）。
            nav.scrollOffset = 0
        }
        let cols = s.width >= 1280 ? 4 : 3
        if cols != nav.homeCols { nav.homeCols = cols }
    }

    /// 离开首页前的搜索辞焦（Web input 失焦即收
    /// 起胶囊的同构点）：打开/新建备忘、进设置都经
    /// 此收敛——辞焦后胶囊由焦点派生自动回缩、查
    /// 询词保留（与 Web 一致）。来源记账供 Diag
    /// 归因（见 body 的 onChange 打点）。src 区分
    /// 调用面：手指路径（新建/打开/头像/紧凑标题）
    /// 用缺省 nav；在席边界（EditorSeatRegistry
    /// onSeatChange 钩子，覆盖桥直调宿主 push 等不
    /// 经手指路径的呈现）用 seat——两面共用同一收
    /// 敛本体，不另立第二套辞焦（fix_home_regres-
    /// sions_0957）。
    private func resignSearch(src: String = "nav") {
        if searchFocused {
            nav.searchCloseSrc = src
            searchFocused = false
        }
    }

    /// 搜索展开具名入口（手指点按与 U5 驱动共用
    /// 同一闭包）：点按到达即记 tap 行——与 body
    /// onChange 的 open/close 行构成三段定位（无
    /// tap = 命中未达；有 tap 无 open = 置焦未立；
    /// 有 open 无 close = 辞焦链断）。置焦的目标
    /// 字段恒在层级（searchCapsule 常驻层），请
    /// 求不因目标缺席被吞（fix_search_tap_dead）。
    private func activateSearch() {
        DiagLog.shared.log(.info,
            "APP search capsule tap")
        searchFocused = true
    }

    /// 新建入口收敛（0.9.50）：四处新建（窄屏空态/新
    /// 建行/宽屏新建卡/宽屏空态）原为同形态五步散写，
    /// 收敛于此——建篇 → 模型 → 落焦意图 → 宿主呈现。
    /// 整个回合包在 disablesAnimations 事务里：新篇入
    /// 列的 List 差分插入不带任何动画，杜绝行插入动
    /// 画与编辑器转场同窗共演（呈现重构定案项）；呈
    /// 现本体经宿主 UIKit push（pushEditor 内记
    /// CREATE dest 戳，时点与旧置位点同回合）。
    private func createAndOpen() {
        // 只读入口守卫（救援完整性批，P2-5）：新建
        // 四路收敛于此，只读态一律拦截 + 提示。
        guard !library.readonlyEntryBlocked("create")
        else { return }
        resignSearch()
        var tx = Transaction(animation: nil)
        tx.disablesAnimations = true
        withTransaction(tx) {
            let item = library.create()
            let ed = EditorModel(item: item, library: library)
            ed.wantsInitialFocus = true
            nav.editorHost.pushEditor(ed, kind: "create") {
                item in openLinkedMemo(item)
            }
        }
    }

    /// 打开既有篇（行/卡点按与右键菜单同路）。
    private func openMemo(_ memo: MemoItem) {
        // 只读入口守卫（救援完整性批，P2-5）：列表
        // 卡/网格卡/搜索结果点按与菜单「打开」全经
        // 此漏斗，只读态一律拦截 + 提示，不进编辑页。
        guard !library.readonlyEntryBlocked("open")
        else { return }
        resignSearch()
        nav.editorHost.pushEditor(
            EditorModel(item: memo, library: library),
            kind: "open") { item in
            openLinkedMemo(item)
        }
    }

    /// 编辑器内关联打开（反链/wiki）：宿主以无动画替
    /// 换栈顶承载（旧同层换 dest 的等价形态）。
    private func openLinkedMemo(_ item: MemoItem) {
        nav.editorHost.replaceTopEditor(
            EditorModel(item: item, library: library)) {
            next in openLinkedMemo(next)
        }
    }

    /// 列表首行占位（悬浮页眉的高度补偿）：纯占
    /// 位行——旧版兼作滚动探针本体（几何首读定基
    /// 线）的职责已随基线制退役移交 HomeScroll-
    /// Probe（fix_home_regressions_0957），本行不
    /// 再带任何量测。
    /// 占位账（2026-11-27 复核，fix_home_search_
    /// layout 线 B）：首卡顶目标 = 头像底（顶距 7
    /// + 头像 72 = 79）+ Web 头像下间距 56（.page-
    /// title 底 padding 10 + .container 顶 padding
    /// 46，base.css:76-88/108）= safe+135；本行
    /// 132 + 首行 top inset 3 = 135。旧值 88 只补
    /// 页眉框 82 + 6，头像下间距被吃掉 44 —— 新建
    /// 卡几乎贴着页眉（用户实报「快顶到顶」）；悬
    /// 浮结构本身是 0.9.23 定案、保留，吃掉的纯间
    /// 距段在此补回。网格态占位行同账、值 135
    /// （网格无首行 inset，见 gridHome 注记）。

    /// 首组头紧邻行 bottom inset（AUD-A-08 动态
    /// 规则的唯一输入）：按 body 行序自组头向上
    /// 穷尽——新建卡在位（条件与 body 字面同
    /// 源）时紧邻恒为新建卡（bottom 3）；否则
    /// notice 行在横幅行之下、紧邻组头（6）；
    /// 再否则横幅行（6）；皆无 = loadFailed
    /// 态占位行紧邻（0）。行 bottom 值与各行
    /// 定义单点同源，verify [57] 由定义处提
    /// 取实测值喂量测断言、不另抄数。
    private var firstGroupAboveBottomInset: CGFloat {
        if !library.loadFailed && !library.isReadOnly {
            return 3
        }
        if !library.notice.isEmpty { return 6 }
        if library.isReadOnly { return 6 }
        return 0
    }

    private var spacerRow: some View {
        Color.clear
            .frame(height: 132)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets())
    }

    private var noticeRow: some View {
        Text(library.notice)
            .font(FontFactory.font(size: f12, weight: .regular))
            .foregroundStyle(T.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: 20,
                                      bottom: 6, trailing: 20))
    }

    /// 只读横幅内容（S4，列表/宽屏共用）：常驻告知
    /// + 回安全模式页出口。退出只读的唯一路径 =
    /// 回页后点「尝试正常启动」（prepareNormalStart
    /// 复位），横幅本身不提供切可写钮（防误触）。
    private var readonlyBannerContent: some View {
        HStack(spacing: 8) {
            Image(systemName: Icons.lockFill)
                .font(FontFactory.font(size: f11, weight: .regular))
                .foregroundStyle(T.warning)
            Text(Lang.t("rescue.readonly_banner"))
                .font(.system(size: f12, weight: .bold))
                .foregroundStyle(T.textMain)
            Spacer(minLength: 0)
            Button(Lang.t("rescue.enter")) {
                library.exitReadOnlyToRescue()
            }
            .font(.system(size: f12, weight: .bold))
            .foregroundStyle(T.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var readonlyBannerRow: some View {
        readonlyBannerContent
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: 20,
                                      bottom: 6, trailing: 20))
    }

    /// 顶部渐变罩：页面底色自上而下渐隐（纯色渐变、
    /// 无材质色差、无硬下边），罩住悬浮页眉下方穿行
    /// 的列表内容与状态栏区——用户要的「渐变模糊」
    /// 观感由胶囊自身玻璃 + 此罩共同承担。
    /// 紧凑进度：scrollY/30（Web 口径）；纯函数单
    /// 源 HomeHeaderMath（fix_home_header_vanish：
    /// 硬不变量与逐档期望见其定义处）。
    private var compactP: CGFloat {
        HomeHeaderMath.compactP(
            forOffset: nav.scrollOffset)
    }

    // 页眉（Web 口径）：左侧 72 头像即标题区（点进设置，
    // 无大文本标题）+ 右侧 66 高两态搜索胶囊；滚动紧凑
    // 时头像渐缩淡出、搜索隐藏、中央出现「此刻」胶囊。
    private var header: some View {
        ZStack {
            HStack(alignment: .top, spacing: 12) {
                Button {
                    resignSearch()
                    nav.dest = .settings
                } label: {
                    AvatarView(size: 72)
                }
                // 头像淡出口径（Web 真值）：区间内只降
                // 至 0.7 + 上移 4，进度满才整隐——此前
                // 全程淡没与小标题浮现叠加成整块顶栏
                // 被「换掉」的硬切感。
                .scaleEffect(1 - 0.45 * compactP,
                             anchor: .leading)
                .offset(y: -4 * compactP)
                .opacity(compactP >= 1
                         ? 0 : 1 - 0.3 * compactP)
                // 命中阈值对齐 Web（AUD-A-04）：
                // 头像/搜索在 p<1 全程可点、紧凑
                // 胶囊 p≥1 接管——旧阈值 0.5 令
                // p∈[0.5,1) 三件皆不可点成死区；
                // Sanitizer 命中门带同步改判 30
                // （两处同值联动，见彼处注）。
                .allowsHitTesting(compactP < 1)
                Spacer()
                searchCapsule
                    .opacity(1 - compactP)
                    .allowsHitTesting(compactP < 1)
                    // 搜索展开/收起交叉淡入（M5）：动
                    // 画值 = 焦点派生展开态（单一真相）。
                    .animation(.easeInOut(duration: 0.2),
                               value: searchFocused)
            }
            // 「此刻」小标题（Web 真值）：进度满才出现
            // （Web 为 visibility 阈值切换），呈现加
            // 180ms 淡入（系统惯例）；此前全程半透明
            // 淡入，玻璃胶囊半透态最显「脏」，是硬切
            // 感知的落点。
            Button {
                resignSearch()
                nav.dest = .settings
            } label: {
                CompactTitle(text: Lang.t("app.title"))
            }
            // 纵向顶对齐（C-A2）：Web 胶囊 fixed top =
            // safe+7 与头像行顶同线；原先在 82 高页眉
            // 框内双轴居中、低约 21–25pt。
            .frame(maxHeight: .infinity, alignment: .top)
            .opacity(compactP >= 1 ? 1 : 0)
            .allowsHitTesting(compactP >= 1)
            .animation(.easeOut(duration: 0.18),
                       value: compactP >= 1)
        }
        // ≥1280 页眉同轴（C-A4，Web W-4 定案）：横内
        // 距 = (W−1240)/2 与网格容器边框盒同轴；未满
        // 或未量测时 20（1280 时恰 20、无缝衔接）。
        .padding(.horizontal, nav.homeW >= 1280
            ? (nav.homeW - 1240) / 2 : 20)
        .padding(.top, 7)
        .frame(height: 82)
    }

    /// 搜索胶囊二态（展开 ⟺ 搜索字段持焦，单一真
    /// 相派生）：展开态 = Web .glass-search-panel
    /// （overlay 档、高 66、padding 0/14、gap 8、
    /// 图标随正文色）；回车经 onSubmit 辞焦收起、
    /// 查询词保留续滤（Web onblur 同口径）；清除
    /// 钮为原生增强（清词 + 辞焦同收）。
    /// 结构（fix_search_tap_dead 根治）：常驻层
    /// （字段恒在层级）+ 触发层（收起态真 Button
    /// 覆盖）——分支条件不得是焦点本身：点按同
    /// 事务置焦并条件插入字段时，焦点请求因目标
    /// 缺席被吞、FocusState 回滚、分支随之塌回，
    /// 点按净效果为零（0.9.56 真机实报；与标题
    /// 胶囊 0.9.54 已 proven 的同型故障同构，其
    /// 根治同为字段常驻）。常驻层字段宽由焦点派
    /// 生（0↔140），层命中与焦点同源（收起不可
    /// 命中、展开才可命中）。
    private var searchCapsule: some View {
        ZStack(alignment: .leading) {
            // 常驻层（展开面）：字段恒在层级，置焦
            // 请求永远有活目标。
            HStack(spacing: 0) {
                Image(systemName: Icons.magnifyingglass)
                    // 搜索图标描边字重：字重两档待裁
                    // 项终裁（用户 2026-11-29）归粗
                    // 体，经工厂单点出口（legibility
                    // 随系统派生，不写死 .bold 直
                    // 填；锁 FW94-3）。
                    .font(FontFactory.font(
                        size: searchIconIn,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    // 图标定高正方盒（fix_search_
                    // capsule_align）：与触发面同
                    // 病同口径——SF 符号裸排的盒是
                    // 字体排版盒、不等名义边长且字
                    // 形在盒内偏置；盒边与字号同喂
                    // 点 searchIconIn（字形尺寸
                    // 改判后与字段文字同值，见
                    // 喂点注），定盒后居
                    // 40 高字段盒中心；锁 CA133
                    // （0.9.78 合流自 CA123 改判、
                    // 本段自 MomentApp 对位迁入）。
                    .frame(width: searchIconIn,
                           height: searchIconIn)
                    .padding(.trailing, 8)
                TextField(Lang.t("search.placeholder"),
                          text: Binding(
                    get: { nav.query },
                    set: { nav.query = $0
                           library.search($0) }))
                    // 字段文字走工厂常规档出口
                    // （fix_search_text_font_
                    // factory）：旧裸 .system
                    // (size:) 不响应系统粗体开关、
                    // 与同胶囊图标分叉；字号 f15
                    // 已缩放喂点、工厂出口不二次
                    // 缩放，呈现只多 legibility
                    // 字重响应一维。
                    .font(FontFactory.font(size: f15, weight: .regular))
                    .frame(width: searchFocused ? 140 : 0,
                           height: 40)
                    .focused($searchFocused)
                    .onSubmit {
                        nav.searchCloseSrc = "submit"
                        searchFocused = false
                    }
                    .accessibilityHidden(!searchFocused)
                if !nav.query.isEmpty {
                    Button {
                        nav.query = ""
                        library.search("")
                        nav.searchCloseSrc = "clear"
                        searchFocused = false
                    } label: {
                        Image(systemName: Icons.xmarkCircleFill)
                            .foregroundStyle(T.textSecondary)
                    }
                    .padding(.leading, 8)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 66)
            .overlayCard(radius: Radius.pill)
            .opacity(searchFocused ? 1 : 0)
            .allowsHitTesting(searchFocused)
            // 触发层（收起面）：点按走具名入口
            // activateSearch（手指与驱动共用同一
            // 闭包），字段不在此分支内。
            if !searchFocused {
                Button {
                    activateSearch()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: Icons.magnifyingglass)
                            .font(FontFactory.font(
                                size: searchIconOut,
                                weight: .bold))
                            // 图标定高正方盒（fix_
                            // search_capsule_align）：
                            // SF 符号裸排的盒是字体排
                            // 版盒——高不等名义字号、
                            // 字形在盒内按基线排布偏
                            // 置，与文本行盒（汉字满
                            // 格、视觉中心≈盒中心）按
                            // HStack 盒中心对齐后字
                            // 形错位、呈现高度不一
                            // （用户 2026-11-29 实
                            // 报）。改与设置行同口径
                            // 定盒（SetRow 24 槽 /
                            // BackupRow 28 槽）：盒边
                            // 与图标字号同喂点
                            // searchIconOut（字形尺寸
                            // 改判后与触发文字同值，
                            // 见喂点注），符号居盒中
                            // 心、HStack 盒中心对齐与
                            // Web flex align-items:
                            // center 逐项等价；锁
                            // CA133（0.9.78 合流自
                            // CA123 改判、本段自
                            // MomentApp 对位迁入）。
                            .frame(width: searchIconOut,
                                   height: searchIconOut)
                        Text(Lang.t("search.trigger"))
                            // 触发文字同字段面口径走
                            // 工厂常规档（同上注）。
                            .font(FontFactory.font(size: groupFontSize, weight: .regular))
                            .tracking(-0.1)
                            .foregroundStyle(T.glassLabel)
                    }
                    .foregroundStyle(T.textSecondary)
                    .padding(.horizontal, 18)
                    .frame(height: 66)
                    .glassControl(radius: Radius.pill)
                }
                .buttonStyle(CardPressStyle())
                .transition(.opacity)
            }
        }
    }

    /// 组内子列（先图后文）：>2 折叠——首卡 meta 带
    /// 「▼ 展开 N 条」、展开后末卡带「▲ 收起」（Web 口径）。
    /// 子列折叠派生（fix_home_row_registry 立、
    /// fix_single_delete_crash 收口）：shown/
    /// folded 的出处——折叠规则本体在派生核心
    /// HomeRows.fold，本形（网格子列消费）与行
    /// 集派生（HomeRows.cardRows → shownRows/
    /// listRows）同规则同消费，杜绝「渲染一套、
    /// 注册一套」的分叉（旧制注册随行视图走、
    /// 与折叠派生无关，是行面与模型脱钩的一半
    /// 根源）。
    private func shownInSublist(
        group: MemoGroup, kind: String,
        memos: [MemoItem]
    ) -> (shown: [MemoItem], folded: Bool) {
        let key = "\(group.id)-\(kind)"
        // 折叠规则单点在派生核心（MomentHome
        // Rows.fold，fix_single_delete_crash）：
        // 本形（网格子列消费）与行集派生同规则，
        // 不许再分叉出第二份 >2/首卡口径。
        let (shownCount, folded) = HomeRows.fold(
            total: memos.count,
            expanded: nav.expandedKeys.contains(key))
        return (Array(memos.prefix(shownCount)), folded)
    }

    /// 组形（行集派生输入）：组装分区在
    /// MemoGroup 单点算清，本形只搬 id 序。
    private var groupShapes: [HomeGroupShape] {
        groups.map {
            HomeGroupShape(
                id: $0.id,
                imageIds: $0.images.map { $0.id },
                textIds: $0.texts.map { $0.id })
        }
    }

    /// 可见备忘 id → 本体（行渲染回查：行阵
    /// 只带 id，渲染按 id 取现行项）。
    private var memosById: [String: MemoItem] {
        Dictionary(uniqueKeysWithValues:
            visibleMemos.map { ($0.id, $0) })
    }

    /// 呈现行集：派生核心 cardRows 单点（组
    /// 序 → 组内图子列 → 文子列，折叠经
    /// HomeRows.fold 同点收窄）；注册对账的唯
    /// 一真值源，与 List 行阵同源（listRows 的
    /// 卡行段即本集，SD141 锁）。
    private var shownRows: [(memo: MemoItem,
                             isImage: Bool,
                             form: String)] {
        let form = nav.homeWide ? "grid" : "list"
        let byId = memosById
        return HomeRows.cardRows(
            groups: groupShapes,
            expandedKeys: nav.expandedKeys)
            .compactMap { row in
                guard let mid = row.memoId,
                      let memo = byId[mid]
                else { return nil }
                return (memo, row.isImageCard, form)
            }
    }

    /// 窄屏 List 行阵（派生核心单点）：结构
    /// 行开关与旧 body 条件逐项同义（横幅 =
    /// isReadOnly、notice = 非空、新建卡 =
    /// !loadFailed && !isReadOnly、底部留白
    /// = 可见非空、空态 = 可见为空 &&
    /// didLoad——空态就绪门 fix_splash_flash_
    /// sequence 口径不变）。
    private var listRows: [HomeListRow] {
        let rows = HomeRows.listRows(
            groups: groupShapes,
            expandedKeys: nav.expandedKeys,
            flags: HomeListFlags(
                isReadOnly: library.isReadOnly,
                hasNotice: !library.notice.isEmpty,
                showNewCard: !library.loadFailed
                    && !library.isReadOnly,
                hasVisible: !visibleMemos.isEmpty,
                showEmpty: visibleMemos.isEmpty
                    && library.didLoad))
        // 呈现段分段打点 P1（fix_delete_crash_
        // 0981）：行阵签名真变的第一趟派生记耐
        // 久行——本行在盘即证「派生已完成、List
        // diff 未始」，与对账行 P2（rows sync）
        // 之间隔的正是 List 内部差分段；普通行
        // 走 1s 节流、进程在呈现段死亡即丢行，
        // 故走 flushNow 耐久口径。签名只随行集
        // 变（删除/展开/置顶/搜索等低频动作），
        // 常态滚动不触发，同步落盘的代价只在
        // 变更趟发生。
        let sig = rows.map(\.id)
            .joined(separator: ",")
        if presentMarkStore.lastDerivedSig != sig {
            presentMarkStore.lastDerivedSig = sig
            DiagLog.shared.log(.info,
                "APP home rows derived n=\(rows.count)")
            DiagLog.shared.flushNow()
        }
        return rows
    }

    /// 行阵渲染单点：行视图本体逐项复用既有
    /// 构造件（spacerRow/groupHeader/memoRow
    /// 等一字未动），本点只做行种分发 + 卡行
    /// 按 id 回查本体 + 折叠提示闭包按组键重
    /// 建（与旧 sublist 内提示逐项同体：展开
    /// 插入组键 + 记行、收起移除组键 + 记行）。
    @ViewBuilder
    private func listRowView(_ row: HomeListRow)
        -> some View {
        switch row {
        case .topSpacer:
            spacerRow
        case .readonlyBanner:
            readonlyBannerRow
        case .notice:
            noticeRow
        case .newCard:
            newCardRow
        case .groupHeader(let gid, let isFirst):
            // 首组头顶距走动态规则（紧邻行随
            // 横幅/notice/loadFailed 变，AUD-
            // A-08）；后续组头紧邻恒为前组末卡
            // （bottom 3）、同式算得 25（见
            // groupHeader）。
            groupHeader(
                groups.first { $0.id == gid }?.title
                    ?? "",
                topInset: HomeHeaderMath
                    .firstGroupTopInset(
                        aboveBottomInset: isFirst
                            ? firstGroupAboveBottomInset
                            : 3))
        case .card(let mid, let gid, let isImage,
                   let hint):
            if let memo = liveMemo(mid) {
                let key = "\(gid)-"
                    + (isImage ? "img" : "txt")
                memoRow(
                    memo, isImage: isImage,
                    expandHint: hintExpand(hint, key: key),
                    collapseHint: hintCollapse(
                        hint, key: key))
            }
        case .sublistDivider:
            sublistDividerRow
        case .bottomSpacer:
            bottomSpacerRow
        case .emptyState:
            emptyRow
        }
    }

    /// 展开提示重建（派生数据 → 旧同体闭包）：
    /// 仅 .expand 携带（计数、组键）。
    private func hintExpand(
        _ hint: HomeRowHint, key: String
    ) -> (Int, () -> Void)? {
        guard case .expand(let count) = hint
        else { return nil }
        return (count, {
            nav.expandedKeys.insert(key)
            DiagLog.shared.log(.info,
                "APP row expand tap \(key)")
        })
    }

    /// 收起提示重建：仅 .collapse 携带组键。
    private func hintCollapse(
        _ hint: HomeRowHint, key: String
    ) -> (() -> Void)? {
        guard case .collapse = hint else { return nil }
        return {
            nav.expandedKeys.remove(key)
            DiagLog.shared.log(.info,
                "APP row collapse tap \(key)")
        }
    }

    /// 图/文子列间隔行（C-A3，账面 2026-11-27
    /// 二次核正，fix_home_regressions_0957）：
    /// Web 交界逐项 = .img-card margin-bottom
    /// 0（其在 .swipe-wrapper 内恒为末子、
    /// :last-child 归零）+ .swipe-wrapper
    /// margin-bottom 6 + .gap-16 高 16 = 卡缘
    /// 到卡缘 22（base.css:118/191-192/205，
    /// main.rs gap-16 插入点）。旧账「margin
    /// 24 + gap 16 = 40」误把 .list-group 的
    /// 组间 margin-bottom 24 记到子列交界上、
    /// 本行据此定高 34——0.9.57 的 insets 归
    /// 零只治了默认继承段，账面本身多记 18，
    /// 用户装机仍报偏大。原生合成 = 上卡
    /// inset 3 + 本行 16 + 下卡 inset 3 = 22：
    /// insets 3+3 顶 Web 的 wrapper margin 6
    /// （与子列内卡间距同值同源），本行只补
    /// gap-16 本体（高度见下改判）。本行须显
    /// 式零 insets：0.9.36 落码时漏写，系统默
    /// 认 insets 被静默继承（纵向合计 32），
    /// 实测合成 72——用户 0.9.56 实报（定案
    /// fix_home_card_spacing.md）。本 List 全
    /// 行显式声明 insets、零默认依赖，由
    /// verify F30-13 计数锁守；合成值由
    /// F30-14 锚。改判（用户 2026-11-27 真机
    /// 观感裁定，fix_home_grid_landscape）：
    /// 卡缘到卡缘 22 → 12，覆盖 Web parity
    /// 的 22（上账留痕不删）；本行高按新账反
    /// 推 = 12 − 3 − 3 = 6。同子列内卡间距
    /// （insets 3+3 = 6）与网格 gap 14 不在
    /// 此裁定面、未动。自 List 内联块抽为构
    /// 造件（fix_single_delete_crash 行阵渲
    /// 染单点消费），度量逐字不变。
    private var sublistDividerRow: some View {
        Color.clear
            .frame(height: 6)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }

    /// 列表底部留白行（C-A8）：末卡 inset 3 +
    /// 本行 17 = 20（Web .container padding-
    /// bottom）。自 List 内联块抽为构造件，
    /// 度量逐字不变。
    private var bottomSpacerRow: some View {
        Color.clear
            .frame(height: 17)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }

    /// 对账签名：呈现行集的 id/形态/判图串——
    /// 集变、形态切换（宽窄）、判图迁移（图↔
    /// 文子列）任一发生即变；标题/置顶/封面变
    /// 化不入签名（状态闭包现查模型，不靠重注
    /// 册保鲜）。
    private var rowSyncSignature: String {
        shownRows.map {
            "\($0.memo.id)|\($0.form)|"
                + "\($0.isImage ? 1 : 0)"
        }.joined(separator: ",")
    }

    /// 行面状态/动作的模型现查（注册条目闭包
    /// 恒经此读活值，不吃注册时刻的备忘快照）。
    private func liveMemo(_ id: String)
        -> MemoItem? {
        library.memos.first { $0.id == id }
    }

    /// home.row 条目构造单点（fix_home_row_
    /// registry）：动作与左滑菜单/网格菜单同
    /// 体（resignSearch + 模型单点、open 经
    /// openMemo 漏斗），与旧锚点条目逐项等
    /// 价，唯状态/动作改经 liveMemo 现查、
    /// frameInWindow 仍读行帧通道。
    private func makeRowEntry(
        _ row: (memo: MemoItem, isImage: Bool,
                form: String)
    ) -> UITestSurfaceEntry {
        let id = row.memo.id
        var state: [String: () -> String] = [
            "form": { row.form },
            "isImage": {
                liveMemo(id).map {
                    $0.hasImageShape(
                        names: library.attachmentNames,
                        types: library.attachmentTypes)
                        ? "true" : "false"
                } ?? ""
            },
            "pinned": {
                liveMemo(id).map {
                    $0.pinned ? "true" : "false"
                } ?? ""
            },
            "title": { liveMemo(id)?.title ?? "" },
            "coverFileId": {
                liveMemo(id).map {
                    $0.coverPair(
                        names: library.attachmentNames,
                        types: library.attachmentTypes).0
                        ?? ""
                } ?? ""
            },
        ]
        if row.form == "list" {
            // 行卡圆角派生回读（HOM-17）：与旧
            // 列表行条目同键同值（Radius.cardL）。
            state["radius"] = { "\(Radius.cardL)" }
        }
        return UITestSurfaceEntry(
            id: "home.row", kind: "row",
            instance: id,
            frameInWindow: {
                rowFrameStore.frames[id]
            },
            actions: [
                "pin": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    resignSearch()
                    library.togglePin(m)
                },
                "delete": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    resignSearch()
                    library.softRemove(m)
                },
                "open": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    openMemo(m)
                },
            ],
            state: state)
    }

    /// 单行注销（注册与帧同点收口）：条目摘除
    /// 的同一笔把行帧清掉——帧不再有独立于注
    /// 册面的寿命（旧制帧永不清是幽灵行带帧
    /// 污染 home_geometry 量测的直接通道）。
    private func unregisterRow(_ id: String) {
        if let owner =
            rowRegistryStore.owners[id] {
            UITestRegistry.shared.unregister(
                owner: owner)
            rowRegistryStore.owners[id] = nil
        }
        rowFrameStore.frames[id] = nil
    }

    /// 注册对账（fix_home_row_registry 单点）：
    /// 管辖集与呈现行集对齐——集外注销（连
    /// 帧）、集内以稳定 owner 重注册（条目闭
    /// 包保鲜）；增减非空记一行结果侧 Diag。
    private func syncRowRegistry() {
        let shown = shownRows
        let want = Set(shown.map { $0.memo.id })
        var added = 0
        var removed = 0
        for id in Array(rowRegistryStore
            .owners.keys) where !want.contains(id) {
            unregisterRow(id)
            removed += 1
        }
        for row in shown {
            if rowRegistryStore
                .owners[row.memo.id] == nil {
                rowRegistryStore
                    .owners[row.memo.id] = UUID()
                added += 1
            }
            UITestRegistry.shared.register(
                makeRowEntry(row),
                owner: rowRegistryStore
                    .owners[row.memo.id]!)
        }
        if added > 0 || removed > 0 {
            DiagLog.shared.log(.info,
                "APP home rows sync "
                + "+\(added) -\(removed) "
                + "n=\(shown.count)")
            // 呈现段分段打点 P2（fix_delete_
            // crash_0981）：对账行升耐久口径——
            // 本行在盘即证呈现对账已跑完；旧形
            // 态走 1s 节流时，进程死于对账后、
            // 刷盘前与「未跑到对账」在盘上不可
            // 分（0.9.81 事故定界的证据缺口），
            // 本行起同点刷盘收口。
            DiagLog.shared.flushNow()
        }
    }

    /// 离场全注销（ListView 退出层级时行面不
    /// 留跨场残影）。
    private func clearRowRegistry() {
        for id in Array(rowRegistryStore
            .owners.keys) {
            unregisterRow(id)
        }
    }

    private var undoToast: some View {
        // 全宽条（C-A1，Web .backup-toast）：左右 16、
        // 底 = safe + 16（根 ZStack 底即 safe 底）、
        // radius 28 overlay 档、padding 14/16、gap 10、
        // 删除图标 19、文字 14/500、撤销钮 14/600 带
        // padding 6/10。此前居中胶囊无图标为自创形态。
        HStack(spacing: 10) {
            Image(systemName: Icons.trash)
                .font(FontFactory.font(size: f19, weight: .regular))
                .foregroundStyle(T.textMain)
            Text(Lang.t("list.deleted_toast"))
                .font(FontFactory.font(size: groupFontSize, weight: .regular))
                .foregroundStyle(T.textMain)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            Button(Lang.t("action.undo")) {
                // 撤销 = 恢复 toast 呈现的本篇，走
                // 回收页恢复同一核心操作（feat_
                // recycle_bin）；toast 已退场时此钮
                // 不可达，无「过期触发迁移」一说。
                if let id = library.undoToastId {
                    library.restorePendingDeletion(id: id)
                }
            }
                .font(.system(size: groupFontSize,
                              weight: .bold))
                .foregroundStyle(T.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .buttonStyle(CardPressStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .overlayCard(radius: Radius.panel)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        // 进场（Web 口径）：220ms 弹簧上滑 + 淡入。
        .transition(.move(edge: .bottom)
            .combined(with: .opacity))
    }

    // ── 首页宽屏网格（Web 口径）──────────────────
    /// 网格形态：ScrollView + 组块纵排（3/4 列、gap
    /// 14、容器上限 1240 居中、左右 24；框序 = 内距
    /// 先于框——1240 含内距、内容宽 1192，与 Web
    /// border-box 同账，框缘与页眉收轴同为
    /// (W−1240)/2，审计 L-1）；方卡 aspect 1/1、
    /// radius 26；折叠组首卡叠卡呈现。左滑不可用，
    /// 长按菜单补删除/置顶。
    ///
    /// 结构定案（fix_home_grid_landscape）：全跨
    /// 元素（横幅/公告/组标题/空状态）一律在
    /// LazyVGrid **之外**的纵排里、组内卡片各自
    /// 成网格连续流排。缘由：Web .section-header
    /// 以 grid-column: 1 / -1 全跨（base.css:
    /// 390-401），而 SwiftUI 的跨列修饰 gridCell-
    /// Columns 是 eager Grid 的 API、LazyVGrid
    /// 无列跨越语义、修饰被静默忽略——旧结构把
    /// 标题放进网格并挂该修饰，0.9.58 真机上标
    /// 题退化为普通单元格：折叠组每组恰出「标
    /// 题+图+文」三件凑满一行、标题逐组对齐成
    /// 第一列、卡恒不满 3 列（1180 三列同病、
    /// 1366 四列更散）。纵排与 Web display:
    /// contents 的单网格流在组边界处等价（组头
    /// 在 Web 同样强制换行、卡不在组间混排）；
    /// 纵向间隙按单网格行距 14 逐段合成（组头
    /// 底 −6 与段距 14 合成距首卡 8、组头顶距
    /// = 段距 14 + 头内顶距 8 = 22，与 Web 行
    /// 距 + padding-top 同账）。
    private var gridHome: some View {
        ScrollView {
            VStack(spacing: 0) {
                // 顶占位与窄屏同账不同值：不变量 =
                // 首卡顶 = 头像底 79 + Web 间距 56
                // = 135；窄屏有首行 top inset 3 故
                // 占位 132，网格无行 inset 故占位
                // 135（见 fix_home_search_layout）。
                // 纯占位行（旧兼作基线探针的量测已
                // 随基线制退役移交 HomeScrollProbe，
                // fix_home_regressions_0957）。
                Color.clear
                    .frame(height: 135)
                VStack(spacing: 14) {
                    if library.isReadOnly {
                        readonlyBannerContent
                    }
                    if !library.notice.isEmpty {
                        Text(library.notice)
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                    }
                    if !library.loadFailed && !library.isReadOnly {
                        LazyVGrid(columns: gridColumns,
                                  spacing: 14) {
                            newCardSquare
                        }
                    }
                    ForEach(groups) { group in
                        VStack(spacing: 14) {
                            // 网格组头（Web .container
                            // .section-header：13/600、
                            // 色 --glass-label-color、
                            // letter-spacing .02em、
                            // padding 8/2/0、margin-
                            // bottom −6 → 与段距 14 合
                            // 成距首卡 8，base.css:
                            // 390-401）。此前色用 text-
                            // Secondary、无负底距 →
                            // 合成 14（B9 登记项）。
                            Text(group.title)
                                .font(.system(size: f13, weight: .bold))
                                .foregroundStyle(T.glassLabel)
                                .tracking(0.3)
                                // 大写呈现对齐 Web 网格
                                // 组头 text-transform
                                // （AUD-A-05；与窄屏
                                // groupHeader 同口径）。
                                .textCase(.uppercase)
                                .frame(maxWidth: .infinity,
                                       alignment: .leading)
                                .padding(.top, 8)
                                .padding(.leading, 2)
                                .padding(.bottom, -6)
                            LazyVGrid(columns: gridColumns,
                                      spacing: 14) {
                                gridSublist(group: group,
                                            kind: "img",
                                            memos: group.images)
                                gridSublist(group: group,
                                            kind: "txt",
                                            memos: group.texts)
                            }
                        }
                    }
                    if visibleMemos.isEmpty
                        && library.didLoad {
                        gridEmpty
                    }
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: 1240)
                .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 14),
              count: nav.homeCols)
    }

    @ViewBuilder
    private func gridSublist(group: MemoGroup, kind: String,
                             memos: [MemoItem]) -> some View {
        let key = "\(group.id)-\(kind)"
        let (shown, folded) = shownInSublist(
            group: group, kind: kind, memos: memos)
        ForEach(shown) { memo in
            squareCard(
                memo,
                isImage: kind == "img",
                stacked: folded,
                total: memos.count,
                expand: folded
                    ? { nav.expandedKeys.insert(key)
                        DiagLog.shared.log(.info,
                            "APP row expand tap \(key)") } : nil,
                collapse: (!folded && memos.count > 2
                    && memo.id == shown.last?.id)
                    ? { nav.expandedKeys.remove(key)
                        DiagLog.shared.log(.info,
                            "APP row collapse tap \(key)") } : nil)
        }
    }

    private var gridEmpty: some View {
        // 三态（H3）：与窄屏 emptyRow 同构成——加载
        // 失败 / 搜索零结果 / 空库。此前只有两态：
        // 宽屏搜索无结果（visibleMemos 空）时误显
        // 空库态、动作还是「新建备忘」；搜索态标题
        // 含 query、动作应为「清除搜索」。度量沿批
        // A 已核的网格口径（钮 22/9 + top 10、纵
        // 56），只补状态不改度量。
        let state: (icon: String, title: String,
                    desc: String, action: String,
                    run: () -> Void) = {
            if library.loadFailed {
                return (Icons.exclamationmarkTriangle,
                        Lang.t("empty.load_error_title"),
                        Lang.t("empty.load_error_sub"),
                        Lang.t("empty.retry"),
                        { library.retryLoad() })
            }
            if library.searchHits != nil {
                return (Icons.magnifyingglass,
                        Lang.tf("empty.search_title",
                                ["q": nav.query]),
                        Lang.t("empty.search_sub"),
                        Lang.t("empty.clear_search"), {
                            nav.query = ""
                            library.search("")
                        })
            }
            return (Icons.noteText,
                    Lang.t("empty.library_title"),
                    Lang.t("list.empty_tip"),
                    Lang.t("empty.new_memo"), {
                        createAndOpen()
                    })
        }()
        return VStack(spacing: 8) {
            Image(systemName: state.icon)
                .font(FontFactory.font(size: f44, weight: .regular))
                .foregroundStyle(
                    T.textSecondary.opacity(0.55))
            Text(state.title)
                .font(.system(size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(state.desc)
                .font(FontFactory.font(size: f13, weight: .regular))
                .lineSpacing(7)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: 280)
                .multilineTextAlignment(.center)
            Button {
                state.run()
            } label: {
                Text(state.action)
                    .font(.system(size: groupFontSize,
                                  weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 9)
                    .background(T.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
        }
        .padding(.vertical, 56)
    }

    private var newCardSquare: some View {
        Button {
            createAndOpen()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text(Lang.t("list.new_note"))
                    .font(.system(size: f16, weight: .bold))
                    .foregroundStyle(T.textSecondary)
                Text("\(Lang.t("list.now"))\u{00A0}\u{00A0}"
                     + "\(Lang.t("list.new_note_sub"))")
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                Spacer(minLength: 0)
                if let w = weather.now {
                    // 天气底部整行（C-A5，Web 宽屏规则）：
                    // 温度左、城况右、同行两端分布；原
                    // 右下两行堆叠为自创形态。
                    HStack {
                        Text("\(w.temp)°")
                            .font(.system(size: f16, weight: .bold))
                            .foregroundStyle(T.textMain)
                        Spacer()
                        Text([w.city, w.displayText]
                            .filter { !$0.isEmpty }
                            .joined(separator: " "))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .topLeading)
            .glassCard(radius: Radius.grid)
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(CardPressStyle())
    }

    /// 方卡（Web 宽屏口径）：aspect 1/1、radius 26、
    /// 内边距 14；折叠组首卡带两层幽灵叠卡、整卡点按
    /// 展开；长按菜单补网格无左滑的删除/置顶。
    private func squareCard(
        _ memo: MemoItem, isImage: Bool,
        stacked: Bool, total: Int,
        expand: (() -> Void)?, collapse: (() -> Void)?
    ) -> some View {
        ZStack {
            if stacked {
                RoundedRectangle(cornerRadius: Radius.grid)
                    .fill(T.contentBg)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.grid)
                            .stroke(T.borderSoft,
                                    lineWidth: 0.5)
                    }
                    .scaleEffect(0.94)
                    .offset(y: 7)
                    .opacity(0.68)
                RoundedRectangle(cornerRadius: Radius.grid)
                    .fill(T.contentBg)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.grid)
                            .stroke(T.borderSoft,
                                    lineWidth: 0.5)
                    }
                    .scaleEffect(0.97)
                    .offset(y: 4)
                    .opacity(0.86)
            }
            Group {
                // 图文分类由 gridSublist 的 kind 下传
                // （组分区同一次判定），卡内不再重探。
                if isImage {
                    squareImageCard(memo, expand: expand,
                                    collapse: collapse,
                                    total: total)
                } else {
                    squareTextCard(memo, total: total,
                                   expand: expand,
                                   collapse: collapse)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .contentShape(Rectangle())
            .onTapGesture {
                if let expand {
                    expand()
                } else {
                    openMemo(memo)
                }
            }
            .contextMenu {
                Button {
                    openMemo(memo)
                } label: {
                    Label(Lang.t("list.open"),
                          systemImage: Icons.pencil)
                }
                Button {
                    resignSearch()
                    library.togglePin(memo)
                } label: {
                    Label(memo.pinned
                          ? Lang.t("action.unpin")
                          : Lang.t("action.pin"),
                          systemImage: memo.pinned
                            ? Icons.pinSlash : Icons.pin)
                }
                Button(role: .destructive) {
                    // 网格菜单同辞焦（AUD-A-07）。
                    resignSearch()
                    library.softRemove(memo)
                } label: {
                    Label(Lang.t("action.delete"),
                          systemImage: Icons.trash)
                }
            }
        }
        // 行帧通道（U5）：只报帧；home.row 注
        // 册已收口 syncRowRegistry 对账单点
        // （fix_home_row_registry），行视图不
        // 再自带注册锚点。
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    rowFrameStore.frames[memo.id] =
                        geo.frame(in: .global)
                }
                .onChange(of: geo.frame(
                    in: .global)) { f in
                    rowFrameStore.frames[memo.id] = f
                }
        })
    }

    private func squareTextCard(
        _ memo: MemoItem, total: Int,
        expand: (() -> Void)?, collapse: (() -> Void)?
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 6) {
                if memo.pinned {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 7, height: 7)
                        .padding(.top, 7)
                }
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .item-title
                    // 口径，feat_home_b_tuning_
                    // coverimg 定案）：经工厂单点
                    // 字重两档改判（2026-11-29）：
                    // 原真 650 退役、标题归粗体。
                    .font(FontFactory.font(
                        size: f16,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(3)
                    .lineSpacing(5.6)
            }
            squareTags(memo, small: false)
            Spacer(minLength: 0)
            // meta 行：文案 + 折叠/收起药丸同行（钮
            // 在行右端，与窄屏 metaRow 同构）。
            HStack(alignment: .bottom, spacing: 6) {
                Text("\(memo.ago)  \(memo.summary(isImage: false))")
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                    .lineLimit(3)
                    .lineSpacing(5.4)
                if expand != nil || collapse != nil {
                    Spacer(minLength: 8)
                    squareFoldPill(expand: expand,
                                   collapse: collapse,
                                   total: total)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity,
               alignment: .topLeading)
        .glassCard(radius: Radius.grid)
    }

    private func squareImageCard(
        _ memo: MemoItem, expand: (() -> Void)?,
        collapse: (() -> Void)?, total: Int
    ) -> some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                let pair = memo.coverPair(
                    names: library.attachmentNames,
                    types: library.attachmentTypes)
                ItemImageView(
                    fileId: pair.0,
                    urlString: pair.1,
                    library: library,
                    glassFace: true,
                    anchorScope: "cover")
                    .frame(width: geo.size.width,
                           height: geo.size.height)
            }
            .frame(maxHeight: .infinity)
            // 图区子面按位取角（贴顶只圆上角、与文
            // 区交界直角，内角规矩）。
            .clipShape(CornerRect(tl: Radius.grid,
                                  tr: Radius.grid))
            VStack(alignment: .leading, spacing: 3) {
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .img-text
                    // .t 口径，同 squareTextCard
                    // 注，走工厂单点）。
                    .font(FontFactory.font(
                        size: f13,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(1)
                squareTags(memo, small: true)
                // meta 行：文案 + 折叠药丸同行（小差
                // 9，此前收起钮是 meta 行外的独立行
                // 纯文字、纵位差一行）。药丸与文本
                // 方卡同走 squareFoldPill 单点（AUD-
                // A-06：此前图文卡只有收起支、内联
                // 自绘同视觉一份，折叠态缺展开药丸
                // 「展开 · 共 N 条」——Web 两卡渲染
                // 同一 MemoRow、药丸无分类差）。
                HStack(spacing: 6) {
                    Text("\(memo.ago) · \(memo.summary(isImage: true))")
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.glassLabel)
                        .lineLimit(1)
                    if expand != nil || collapse != nil {
                        Spacer(minLength: 8)
                        squareFoldPill(expand: expand,
                                       collapse: collapse,
                                       total: total)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            // 文区高改内容驱动下限（DT 韧性类 B，
            // impl_dt_home_resilience R-2）：默认
            // 档内容 ≈76.5（题 17 + 标签 18 + meta
            // 15.6 + 间距 6 + 内距 20）< 78、min-
            // Height 托底恒 78 逐值不变；AX 档题/
            // 标签/meta 随字生长、文区随之长高，
            // 图区（maxHeight .infinity）相应让位
            // ——旧定高 78 在 AX5 内容 ≈175 必溢
            // 出裁字。整卡 aspect 1/1 与列表交界
            // 账（22/16）均不经此帧、不受影响。
            .frame(minHeight: 78)
        }
        .glassCard(radius: Radius.grid)
        .clipShape(RoundedRectangle(cornerRadius: Radius.grid))
    }

    /// 方卡标签行（Web 口径）：只显前 2 个 + 多余计数；
    /// 文本卡 11 号、图文卡 10 号。
    private func squareTags(_ memo: MemoItem,
                            small: Bool) -> some View {
        HStack(spacing: small ? 4 : 6) {
            ForEach(memo.tags.prefix(2), id: \.self) { tag in
                // chip 本体与行卡同 .glass-tag 口
                // 径（accent 蓝字 + control 底边）；
                // 高：方卡 font 11 / line-height 20、
                // 图文方卡 font 10 / line-height 18
                // （base.css:474-495、546-556）。
                // 此前灰字无边、高 ≈18.2/14（B2）。
                // 高以 minHeight 承载（DT 韧性类
                // B，impl_dt_home_resilience R-1）：
                // Web 的 20/18 是行高本体——默认
                // 档文字行高小于此值、minHeight
                // 托底恒 20/18 逐值不变；AX 档随
                // 字生长，不再被 glassControl
                // 纵向裁字（旧定高在 AX5 行高
                // ≈42/47 下必裁）。
                Text("#\(tag)")
                    .font(FontFactory.font(size: small ? f10 : f11, weight: .regular))
                    .foregroundStyle(T.glassLabelAccent)
                    .lineLimit(1)
                    .padding(.horizontal, small ? 6 : 7)
                    .frame(minHeight: small ? 18 : 20)
                    .glassControl(radius: Radius.pill)
            }
            if memo.tags.count > 2 {
                Text("+\(memo.tags.count - 2)")
                    .font(FontFactory.font(size: small ? f10 : f11, weight: .regular))
                    .foregroundStyle(T.glassLabelAccent)
                    .lineLimit(1)
                    .padding(.horizontal, small ? 6 : 7)
                    .frame(minHeight: small ? 18 : 20)
                    .glassControl(radius: Radius.pill)
            }
        }
    }

    /// 方卡折叠/收起钮（小差 9）：与窄屏同为 meta
    /// 行内 .expand-btn 玻璃药丸（11 号、padding
    /// 4/10、radius 14、glass-label 色）——Web 网
    /// 格与窄屏渲染同一 MemoRow 组件、同一钮；
    /// 此前原生为独立行 12 号 accent 纯文字（C-A6
    /// 当时以「网格无同名对应物」排除，经查排除
    /// 前提不成立）。
    @ViewBuilder
    private func squareFoldPill(
        expand: (() -> Void)?, collapse: (() -> Void)?,
        total: Int
    ) -> some View {
        if let expand {
            Button(Lang.tf("list.expand_n",
                           ["n": "\(total)"])) { expand() }
                .font(FontFactory.font(size: f11, weight: .regular))
                .foregroundStyle(T.glassLabel)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .glassControl(radius: Radius.controlS)
                .buttonStyle(.plain)
        } else if let collapse {
            Button(Lang.t("list.collapse")) { collapse() }
                .font(FontFactory.font(size: f11, weight: .regular))
                .foregroundStyle(T.glassLabel)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .glassControl(radius: Radius.controlS)
                .buttonStyle(.plain)
        }
    }

    private var newCardRow: some View {
        Button {
            createAndOpen()
        } label: {
            // 横距合成（二轮微差）：左列与天气文案的
            // 最小间距 = spacing 6 ×2（Spacer 两侧）
            // + 天气块 leading 12 = 24，与 Web
            // .list-item gap 12 + 天气 padding-left
            // 12 同值；此前 spacing 10 合成 ≈32。
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(Lang.t("list.new_note"))
                        .font(.system(size: f16, weight: .bold))
                        .foregroundStyle(T.textSecondary)
                    Text("\(Lang.t("list.now"))\u{00A0}\u{00A0}"
                         + "\(Lang.t("list.new_note_sub"))")
                        .font(FontFactory.font(size: f12, weight: .regular))
                        // 副行在 .item-meta 内，同 H4
                        // 走 glass-label 色。
                        .foregroundStyle(T.glassLabel)
                }
                Spacer(minLength: 0)
                // 天气块（Web 口径）：有数才渲染、缺数
                // 整块不出现（无占位无报错）。
                if let w = weather.now {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(w.temp)°")
                            // 温度字重 650（Web
                            // .weather-temp 口径，
                            // 走工厂单点；同卡新建
                            // 标题 Web 本为 600、
                            // 两档改判后同归粗体）。
                            .font(FontFactory.font(
                                size: f16,
                                weight: .bold))
                            .tracking(-0.5)
                            .foregroundStyle(T.textMain)
                        Text([w.city, w.displayText]
                            .filter { !$0.isEmpty }
                            .joined(separator: " "))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    .padding(.leading, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .glassCard()
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 3, leading: 16,
                                  bottom: 3, trailing: 16))
    }

    private func groupHeader(_ title: String,
                             topInset: CGFloat) -> some View {
        Text(title)
            .font(.system(size: groupFontSize,
                          weight: .bold))
            .foregroundStyle(T.textSecondary)
            // 字距与大写（Web .section-header：
            // letter-spacing 0.3 + text-transform
            // uppercase，editor.css:139-146；设置页
            // SectionHeader 已同口径，首页组头此前
            // 漏设——B6 登记项）。
            .tracking(0.3)
            .textCase(.uppercase)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            // 组间合成距对齐 Web 28/6：Web = 前组
            // .list-group margin-bottom 24 + 组头
            // padding-top 4（:first-child——组头恒
            // 为组包裹首子）→ 文字上 28；文字下 =
            // padding-bottom 6。原生合成 = 前卡
            // bottom inset 3 + 本行 top 25 = 28；
            // 本行 bottom 3 + 首卡 top inset 3 =
            // 6。此前 24/6 合成 27/9（B6 登记项）。
            // top 自 AUD-A-08 起形参化：恒经
            // HomeHeaderMath.firstGroupTopInset
            // 按紧邻行 bottom 反推（卡邻居 3 →
            // 25 本账不变；首组头紧邻随横幅/
            // notice/loadFailed 变、间隔恒 28，
            // fix_home_header_gap_adaptive）。
            .listRowInsets(EdgeInsets(top: topInset, leading: 20,
                                      bottom: 3, trailing: 16))
    }

    @ViewBuilder
    private func memoRow(
        _ memo: MemoItem,
        isImage: Bool,
        expandHint: (Int, () -> Void)? = nil,
        collapseHint: (() -> Void)? = nil
    ) -> some View {
        // 整卡点按走手势而非 Button 包裹：折叠提示钮在
        // meta 行内需要独立命中，Button 嵌套会吞掉它。
        // 图文分类由 sublist 的 kind 下传（与组分区同
        // 一次判定、同谓词同清单），行内不再重探
        // hasImageShape（每行省一趟块扫描/封面探针）。
        Group {
            if isImage {
                VStack(spacing: 0) {
                    GeometryReader { geo in
                        let pair = memo.coverPair(
                            names: library.attachmentNames,
                            types: library.attachmentTypes)
                        ItemImageView(
                            fileId: pair.0,
                            urlString: pair.1,
                            library: library,
                            glassFace: true,
                            anchorScope: "cover")
                            .frame(width: geo.size.width,
                                   height: geo.size.height)
                    }
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .clipped()
                    VStack(alignment: .leading, spacing: 3) {
                        titleRow(memo, size: 15,
                                 isImage: true)
                        metaRow(memo, isImage: true,
                                expandHint: expandHint,
                                collapseHint: collapseHint)
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                }
                .glassCard()
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    titleRow(memo, size: 16)
                    metaRow(memo, isImage: false,
                            expandHint: expandHint,
                            collapseHint: collapseHint)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .glassCard()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            // 折叠态整卡点按 = 展开（H2，Web
            // render_sub 折叠分支：首卡 on_open 被
            // 替换为展开动作）；展开态/普通卡才打开
            // 编辑器。与网格 squareCard 同语义；meta
            // 行药丸是另一条展开路径，两边并存。
            if let hint = expandHint {
                hint.1()
            } else {
                openMemo(memo)
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 3, leading: 16,
                                  bottom: 3, trailing: 16))
        .swipeActions(edge: .trailing,
                      allowsFullSwipe: false) {
            Button(role: .destructive) {
                // 列表动作先辞焦（AUD-A-07：搜索
                // 激活态下左滑删除/置顶后焦点与键
                // 盘残留，与点按打开的辞焦口径齐）。
                resignSearch()
                library.softRemove(memo)
            } label: {
                Label(Lang.t("action.delete"),
                      systemImage: Icons.trash)
            }
            .tint(T.danger)
            Button {
                resignSearch()
                library.togglePin(memo)
            } label: {
                Label(memo.pinned
                      ? Lang.t("action.unpin")
                      : Lang.t("action.pin"),
                      systemImage: memo.pinned
                        ? Icons.pinSlash : Icons.pin)
            }
            .tint(.orange)
        }
        // 行帧通道（U5）：window 坐标帧回报（纯存
        // 储盒、不触发重演算），供 home.row 面与
        // P4 探针量测。
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    rowFrameStore.frames[memo.id] =
                        geo.frame(in: .global)
                }
                .onChange(of: geo.frame(
                    in: .global)) { f in
                    rowFrameStore.frames[memo.id] = f
                }
        })
        // home.row 注册已收口 syncRowRegistry
        // 对账单点（fix_home_row_registry）：
        // 条目由对账按呈现行集构造（makeRow-
        // Entry，动作与左滑菜单同体、状态现
        // 查），行视图只留上方帧通道、不再自
        // 带注册锚点。
    }

    private func titleRow(_ memo: MemoItem,
                          size: CGFloat,
                          isImage: Bool = false) -> some View {
        // 标题上限口径（审计二轮更正 C-A7）：Web
        // .item-title-text 的 max-width 60% 以其包含
        // 块 .item-title-main 为基数；title-main 与
        // .item-tag-list 各 flex:1（basis 0）——有
        // 标签时两区各占半行，文本卡标题上限 =
        // 60% × 半行 ≈ 30% 行宽；无标签时 tag-list
        // 不渲染、main 独占整行、上限 60% 行宽。
        // 图文卡 .img-card-title-text 无 max-width，
        // 占满 title-main 全宽。此前恒按 0.6×整行：
        // 有标签时长标题多显约一倍、图文卡截断偏早。
        GeometryReader { geo in
            let w = geo.size.width
            let hasTags = !memo.tags.isEmpty
            // title-main 宽：有标签半行、无标签整行。
            let mainW = hasTags ? w * 0.5 : w
            let titleCap = isImage ? mainW : mainW * 0.6
            HStack(spacing: 6) {
                if memo.pinned {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 6, height: 6)
                }
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .item-
                    // title / .img-text .t 口径，
                    // 窄屏两卡共用本行；走工厂单
                    // 点，feat_home_b_tuning_
                    // coverimg 定案）。
                    .font(FontFactory.font(
                        size: size * titleFontScale,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(1)
                    .frame(maxWidth: titleCap,
                           alignment: .leading)
                Spacer(minLength: 4)
                if hasTags {
                    // 标签区：flex:1 半行封顶、右对
                    // 齐；chip 间距 4（.item-tag-list
                    // gap，二轮微差）。
                    HStack(spacing: 4) {
                        ForEach(memo.tags.prefix(3),
                                id: \.self) { tag in
                            // chip 本体（Web .glass-
                            // tag + 行卡内联度量：accent
                            // 蓝字、control 底 + 边、
                            // font 10 / line-height 18 /
                            // padding 0/5，base.css:354-
                            // 358、list.rs:1164-1172）。
                            // 此前灰字、无边、高 ≈16
                            // （B2 登记项）。高以 min-
                            // Height 18 承载（DT 韧性
                            // 类 B，impl_dt_home_resi-
                            // lience R-1）：18 是 Web
                            // 行高本体、默认档托底逐值
                            // 不变，AX 档随字生长不裁；
                            // 行盒 20×titleFontScale
                            // 同步缩放、恒容得下。
                            Text("#\(tag)")
                                .font(FontFactory.font(size: f10, weight: .regular))
                                .foregroundStyle(
                                    T.glassLabelAccent)
                                .lineLimit(1)
                                .padding(.horizontal, 5)
                                .frame(minHeight: 18)
                                .glassControl(radius: Radius.pill)
                        }
                    }
                    .frame(maxWidth: w * 0.5,
                           alignment: .trailing)
                    .clipped()
                }
            }
            // 行高随标题缩放同步（二轮微差）：标题字
            // 号经 titleFontScale 随 Dynamic Type 放
            // 大，行盒同步 20×scale，防大字号档挤压。
            .frame(height: 20 * titleFontScale)
        }
        .frame(height: 20 * titleFontScale)
    }

    /// meta 行（Web 口径）：文本卡「{ago}␣␣{摘要}」双空
    /// 格同段截断；图文卡「{ago} · {摘要}」；折叠提示附尾。
    private func metaRow(
        _ memo: MemoItem, isImage: Bool,
        expandHint: (Int, () -> Void)?,
        collapseHint: (() -> Void)?
    ) -> some View {
        HStack(spacing: 6) {
            Text(isImage
                 ? "\(memo.ago) · \(memo.summary(isImage: true))"
                 : "\(memo.ago)  \(memo.summary(isImage: false))")
                .lineLimit(1)
            if expandHint != nil || collapseHint != nil {
                Spacer(minLength: 8)
            }
            // 展开/收起钮（C-A6，Web .expand-btn）：恒
            // 居 meta 行右端、glass-control 药丸（11 号、
            // padding 4/10、radius 14、glass-label 色）。
            if let hint = expandHint {
                Button(Lang.tf("list.expand_n",
                               ["n": "\(hint.0)"])) {
                    hint.1()
                }
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .glassControl(radius: Radius.controlS)
                    .buttonStyle(.plain)
            }
            if let collapse = collapseHint {
                Button(Lang.t("list.collapse")) { collapse() }
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .glassControl(radius: Radius.controlS)
                    .buttonStyle(.plain)
            }
        }
        .font(FontFactory.font(size: metaFontSize, weight: .regular))
        // meta 色（H4）：Web .item-meta 由 base.css
        // 后部组规则定为 --glass-label-color（覆盖
        // 同文件先行的 --text-secondary 声明，归档
        // 同构）——此前误用 T.textSecondary，深色下
        // 差最显（#98989D vs #D1D1D6）。
        .foregroundStyle(T.glassLabel)
    }

    /// 空状态三态（Web EmptyState 口径：44 图标 @55% +
    /// 标题 + 说明 + accent 胶囊动作钮）。
    @ViewBuilder
    private var emptyRow: some View {
        let state: (icon: String, title: String, desc: String,
                    action: String, run: () -> Void) = {
            if library.loadFailed {
                return (Icons.exclamationmarkTriangle,
                        Lang.t("empty.load_error_title"),
                        Lang.t("empty.load_error_sub"),
                        Lang.t("empty.retry"),
                        { library.retryLoad() })
            }
            if library.searchHits != nil {
                return (Icons.magnifyingglass,
                        Lang.tf("empty.search_title",
                                ["q": nav.query]),
                        Lang.t("empty.search_sub"),
                        Lang.t("empty.clear_search"), {
                            nav.query = ""
                            library.search("")
                        })
            }
            return (Icons.noteText,
                    Lang.t("empty.library_title"),
                    Lang.t("list.empty_tip"),
                    Lang.t("empty.new_memo"), {
                        createAndOpen()
                    })
        }()
        VStack(spacing: 8) {
            Image(systemName: state.icon)
                .font(FontFactory.font(size: f44, weight: .regular))
                .foregroundStyle(T.textSecondary.opacity(0.55))
            Text(state.title)
                .font(.system(size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(state.desc)
                .font(FontFactory.font(size: f13, weight: .regular))
                // 说明度量（Web .empty-state p：
                // 13 / line-height 1.55 / max-width
                // 280，editor.css:137；与 gridEmpty
                // 同值——B8 登记项，此前窄屏独缺）。
                .lineSpacing(7)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: 280)
                .multilineTextAlignment(.center)
            Button(state.action) { state.run() }
                .font(.system(size: groupFontSize,
                              weight: .bold))
                .foregroundStyle(T.onAccent)
                // 动作钮度量（Web：padding 9/22、
                // margin-top 10，editor.css:138；
                // 与 gridEmpty 同值，B8 登记项）。
                .padding(.horizontal, 22)
                .padding(.vertical, 9)
                .background(T.accent, in: Capsule())
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity)
        // 纵内距 56（Web .empty-state padding
        // 56/24，editor.css:132；B8 登记项）。
        .padding(.vertical, 56)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        // 显式零 insets（同 C-A3 分隔行教训：
        // 未声明即继承系统默认 insets，纵 56
        // 的账面值被静默放大——fix_home_
        // card_spacing.md，F30-13 计数锁守）。
        .listRowInsets(EdgeInsets())
    }
}

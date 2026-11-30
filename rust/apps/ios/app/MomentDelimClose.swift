// ── 定界符内回车自动闭合（feat_delim_autoclose）──
// 用户 2026-11-30 批准立项的增强（原登记见
// docs/reports/fix_inline_math_enter_vanish.md
// §47：定界符内侧切分两半字面 = 双端基线行为、
// 自动闭合/重开属需用户裁定的增强项）。
//
// 行为规格（报告 feat_delim_autoclose.md §0）：
// 段落块编辑中按回车拆块时，若光标严格位于一
// 个公式段内侧（已闭合对 $…$ / $$…$$ 的内容
// 中段，或未闭合开定界符之后），先补闭合/重
// 开定界符再分块，使拆出的两块公式各自成立：
//  · 已闭合对（pair）：前块尾补闭定界符、后块
//    头补开定界符（后块原闭定界符保留）；
//  · 未闭合（open）：前块尾补闭定界符；后块非
//    空时头补开、尾（行内=本行末、块级=块末）
//    补闭，使其独立成式；后块内容不合门控时
//    后块保持原文（公式在光标处收束）。
// 不触发：光标在定界符外 / 段内容边缘 / 代码
// 段内 / 内容不合 core 门控（货币式误判防线
// 与解析器同规）。代码块回车不拆块、本路不达。
//
// 切分口径与 core::mathml::split_math 逐项同
// 规（代码段保护、](…) 保护、转义对、$$ 优
// 先、行内同行闭合 + 内容门控 + 闭后跟 $ 不
// 成式）；内容门控不另造副本——直调首页面同
// 规移植 MemoItem.stripLooksLikeMath（core
// looks_like_math_expression 的既有 Swift
// 移植，三处同规口径的消费方之一）。
// 本文件纯函数无 UIKit：裁定（evaluate）与
// 归因串调整（apply）分离，调整只动 before/
// after 两串的首尾（插入点恒在串界/行界，无
// 需字符↔UTF-16 偏移换算）。

import Foundation

enum DelimAutoclose {

    /// 裁定产出：插入计划（delim 恒同时用于补
    /// 闭与重开，块级为 $$、行内为 $）。
    struct Plan {
        /// pair = 光标在已闭合对内侧；
        /// open = 光标在未闭合开定界符之后。
        let kind: String
        let delim: String
        let display: Bool
        /// 后块头补开定界符（pair 恒真；open 时
        /// 后块非空且内容成立才真）。
        let prependAfter: Bool
        /// 后块尾补闭定界符的位置。
        let appendAfter: Append
        enum Append {
            case none
            case end      // 块末（块级 open）
            case lineEnd  // 本行末（行内 open）
        }
    }

    /// 裁定：plan 非空 = 触发；plan 空时 reason
    /// 给不触发归因（outside / edge / gate /
    /// code），供 Diag 记行（仅文本含 $ 时记）。
    struct Verdict {
        let plan: Plan?
        let reason: String?
    }

    /// 公式段/失败对的源区间（Unicode 标量口
    /// 径，与 core chars() 同位）。
    private struct Span {
        let openStart: Int
        let contentStart: Int
        let contentEnd: Int
        let segEnd: Int
        let display: Bool
    }

    static func evaluate(text: String, caret: Int)
        -> Verdict {
        let s = Array(text.unicodeScalars)
        let n = s.count
        let caret = max(0, min(caret, n))
        var segs: [Span] = []
        var failed: [Span] = []
        var codeRanges: [Range<Int>] = []
        // 未闭合开定界符候选（行走中遇到、未配
        // 对的 $ / $$ 位置，行走序）。
        var candidates: [(pos: Int, display: Bool)] = []
        var prevDollar = false
        var i = 0
        while i < n {
            let c = s[i]
            // 代码段保护：等长反引号串整体作普
            // 通文本（core split_math 同规）。
            if c == "`" {
                var run = 1
                while i + run < n && s[i + run] == "`" {
                    run += 1
                }
                var j = i + run
                var end = i + run
                while j < n {
                    if s[j] == "`" {
                        var r = 0
                        while j + r < n
                                && s[j + r] == "`" {
                            r += 1
                        }
                        if r == run {
                            end = j + r
                            break
                        }
                        j += r
                    } else {
                        j += 1
                    }
                }
                codeRanges.append(i..<end)
                prevDollar = false
                i = end
                continue
            }
            // 链接目标保护：](…) 内 $ 不成式。
            if c == "]", i + 1 < n, s[i + 1] == "(" {
                var j = i
                while j < n && s[j] != ")" { j += 1 }
                i = j < n ? j + 1 : i + 1
                prevDollar = false
                continue
            }
            // 转义对整体作普通文本。
            if c == "\\", i + 1 < n {
                prevDollar = s[i + 1] == "$"
                i += 2
                continue
            }
            if c == "$" {
                // 块级 $$…$$（优先于行内）。
                if i + 1 < n, s[i + 1] == "$" {
                    var j = i + 2
                    var close: Int? = nil
                    while j + 1 < n {
                        if s[j] == "\\", j + 1 < n {
                            j += 2
                            continue
                        }
                        if s[j] == "$",
                           s[j + 1] == "$" {
                            close = j
                            break
                        }
                        j += 1
                    }
                    if let cl = close, cl > i + 2 {
                        segs.append(Span(
                            openStart: i,
                            contentStart: i + 2,
                            contentEnd: cl,
                            segEnd: cl + 2,
                            display: true))
                        prevDollar = false
                        i = cl + 2
                    } else {
                        // 无闭合或空内容：$$ 作普通
                        // 文本、记未闭合候选。
                        candidates.append(
                            (pos: i, display: true))
                        prevDollar = true
                        i += 2
                    }
                    continue
                }
                // 行内开定界符前一字符为未消费的
                // $ 时不开式（core 同规）。
                if prevDollar {
                    i += 1
                    continue
                }
                var j = i + 1
                var close: Int? = nil
                while j < n {
                    if s[j] == "\n" || s[j] == "\r" {
                        break
                    }
                    if s[j] == "\\", j + 1 < n {
                        j += 2
                        continue
                    }
                    if s[j] == "$" {
                        close = j
                        break
                    }
                    j += 1
                }
                if let cl = close, cl > i + 1 {
                    let content = String(
                        String.UnicodeScalarView(
                            s[(i + 1)..<cl]))
                    let afterDollar = cl + 1 < n
                        && s[cl + 1] == "$"
                    if !afterDollar
                        && MemoItem.stripLooksLikeMath(
                            content) {
                        segs.append(Span(
                            openStart: i,
                            contentStart: i + 1,
                            contentEnd: cl,
                            segEnd: cl + 1,
                            display: false))
                        prevDollar = false
                    } else {
                        // 配对但不成式（门控不过 /
                        // 闭后跟 $）：整对作普通文
                        // 本并跳过（core 同规），
                        // 记失败对供归因。
                        failed.append(Span(
                            openStart: i,
                            contentStart: i + 1,
                            contentEnd: cl,
                            segEnd: cl + 1,
                            display: false))
                        prevDollar = true
                    }
                    i = cl + 1
                } else {
                    candidates.append(
                        (pos: i, display: false))
                    prevDollar = true
                    i += 1
                }
                continue
            }
            prevDollar = false
            i += 1
        }

        // ① 已闭合对内侧（内容两侧皆非空由严
        // 格不等式保证——两块各自成立的前提）。
        for seg in segs
        where seg.contentStart < caret
            && caret < seg.contentEnd {
            if seg.display {
                return Verdict(plan: Plan(
                    kind: "pair", delim: "$$",
                    display: true,
                    prependAfter: true,
                    appendAfter: .none), reason: nil)
            }
            let beforeContent = String(
                String.UnicodeScalarView(
                    s[seg.contentStart..<caret]))
            let afterContent = String(
                String.UnicodeScalarView(
                    s[caret..<seg.contentEnd]))
            // 切分后两半各自须仍过门控（原内容
            // 过门控不保证前缀/后缀过：切走唯一
            // 触发字符即落选）——任一落选不触发。
            if MemoItem.stripLooksLikeMath(beforeContent)
                && MemoItem.stripLooksLikeMath(
                    afterContent) {
                return Verdict(plan: Plan(
                    kind: "pair", delim: "$",
                    display: false,
                    prependAfter: true,
                    appendAfter: .none), reason: nil)
            }
            return Verdict(plan: nil, reason: "gate")
        }
        // ② 失败对内容内侧：解析器本就不认此
        // 式，补定界符只会添字面 $，不触发。
        for f in failed
        where f.contentStart < caret
            && caret < f.contentEnd {
            return Verdict(plan: nil, reason: "gate")
        }
        // ③ 段内容边缘（切分任一侧为空、公式
        // 无法两立）。
        for seg in segs
        where caret == seg.contentStart
            || caret == seg.contentEnd {
            return Verdict(plan: nil, reason: "edge")
        }
        // ④ 代码段内（段与失败对皆不会在此出
        // 现，单判归因）。
        if codeRanges.contains(where: {
            $0.contains(caret)
        }) {
            return Verdict(plan: nil, reason: "code")
        }
        // ⑤ 未闭合开定界符之后（取行走序最后
        // 一个在光标前的候选；其后若有成式段/
        // 代码段，光标归属已在 ①–④ 先判）。
        if let cand = candidates.last(where: {
            $0.pos < caret
        }) {
            let start = cand.pos
                + (cand.display ? 2 : 1)
            if caret > start {
                let content = String(
                    String.UnicodeScalarView(
                        s[start..<caret]))
                if cand.display {
                    // 后块以游离单 $ 起头时不触发：
                    // 该 $ 与候选的配对关系暧昧（候
                    // 选的闭合搜索已越过它未取），
                    // 重开会与其缠成 $$$ 垃圾串——
                    // 保持基线切分、数据不丢。
                    if caret < n && s[caret] == "$" {
                        return Verdict(plan: nil,
                                       reason: "outside")
                    }
                    // 块级无内容门控，但纯空白不
                    // 算已起式。
                    if !content.trimmingCharacters(
                        in: .whitespacesAndNewlines)
                        .isEmpty {
                        let afterEmpty = caret >= n
                        return Verdict(plan: Plan(
                            kind: "open", delim: "$$",
                            display: true,
                            prependAfter: !afterEmpty,
                            appendAfter: afterEmpty
                                ? .none : .end),
                            reason: nil)
                    }
                } else {
                    // 行内式不跨行：开定界符与光
                    // 标间有换行 = 该 $ 不达光标。
                    let spanScalars = s[start..<caret]
                    if spanScalars.contains("\n")
                        || spanScalars.contains("\r") {
                        return Verdict(plan: nil,
                                       reason: "outside")
                    }
                    if MemoItem.stripLooksLikeMath(
                        content) {
                        // 后块处理：本行余文非空且
                        // 过门控才重开+补闭；否则
                        // 公式在光标处收束、后块
                        // 保持原文。
                        var lineEnd = caret
                        while lineEnd < n
                                && s[lineEnd] != "\n"
                                && s[lineEnd] != "\r" {
                            lineEnd += 1
                        }
                        let afterLine = String(
                            String.UnicodeScalarView(
                                s[caret..<lineEnd]))
                        let reopen = !afterLine.isEmpty
                            && MemoItem
                                .stripLooksLikeMath(
                                    afterLine)
                        return Verdict(plan: Plan(
                            kind: "open", delim: "$",
                            display: false,
                            prependAfter: reopen,
                            appendAfter: reopen
                                ? .lineEnd : .none),
                            reason: nil)
                    }
                    return Verdict(plan: nil,
                                   reason: "gate")
                }
            }
        }
        return Verdict(plan: nil, reason: "outside")
    }

    /// 把计划落到 before/after 归因串：before
    /// 尾补闭、after 头补开、after 尾/本行末补
    /// 闭。插入文本的属性取相邻字符（与编辑态
    /// 呈现同面），无相邻字符时空属性。
    static func apply(
        _ plan: Plan,
        before: NSAttributedString,
        after: NSAttributedString
    ) -> (NSAttributedString, NSAttributedString) {
        func attrsAtEnd(_ str: NSAttributedString)
            -> [NSAttributedString.Key: Any] {
            guard str.length > 0 else { return [:] }
            return str.attributes(
                at: str.length - 1,
                effectiveRange: nil)
        }
        func attrsAtStart(_ str: NSAttributedString)
            -> [NSAttributedString.Key: Any] {
            guard str.length > 0 else { return [:] }
            return str.attributes(
                at: 0, effectiveRange: nil)
        }
        let nb = NSMutableAttributedString(
            attributedString: before)
        nb.append(NSAttributedString(
            string: plan.delim,
            attributes: before.length > 0
                ? attrsAtEnd(before)
                : attrsAtStart(after)))
        let na = NSMutableAttributedString(
            attributedString: after)
        if plan.prependAfter {
            na.insert(NSAttributedString(
                string: plan.delim,
                attributes: after.length > 0
                    ? attrsAtStart(after)
                    : attrsAtEnd(before)), at: 0)
        }
        switch plan.appendAfter {
        case .none:
            break
        case .end:
            na.append(NSAttributedString(
                string: plan.delim,
                attributes: attrsAtEnd(na)))
        case .lineEnd:
            let str = na.string as NSString
            let nl = str.range(of: "\n")
            if nl.location != NSNotFound {
                na.insert(NSAttributedString(
                    string: plan.delim,
                    attributes: nl.location > 0
                        ? na.attributes(
                            at: nl.location - 1,
                            effectiveRange: nil)
                        : attrsAtStart(na)),
                    at: nl.location)
            } else {
                na.append(NSAttributedString(
                    string: plan.delim,
                    attributes: attrsAtEnd(na)))
            }
        }
        return (nb, na)
    }
}

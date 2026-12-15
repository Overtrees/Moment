// ── 导出行内格式（整链重写）：runs → HTML 的行
// 内渲染单点，语义与 core inlines_to_html 逐项同
// 构（标记 b/i/u/s/code、链接白名单、高亮 == 切
// 段 → mark.moment-highlight），并补原生 runs 独
// 有面：highlight 键（与字面 == 同出 mark）、sup/
// sub 元素、行内公式 $…$ 经编辑页同引擎
// （MathJaxEngine）出 SVG 内嵌、失败回 .math-
// source 原码面（编辑器失败面同形态）。旧
// 旧行内渲染的高亮/上下标/公式全丢
// （审计 S3）由此收口。
import Foundation

/// 公式 SVG 门面：MathJaxEngine 同步转换须在串
/// 行队列上调用（store 线程模型同规）——导出侧
/// 自持引擎实例 + 串行队列，信号量有界等待
/// （3s/式，超时/失败回 nil → 消费面落原码面，
/// 确定性回落不挂死导出）。
enum ExportMath {
    private static let queue = DispatchQueue(
        label: "export.math", qos: .userInitiated)
    private static let engine = MathJaxEngine()

    static func svg(tex: String,
                    display: Bool) -> String? {
        var out: String?
        let sem = DispatchSemaphore(value: 0)
        queue.async {
            if case .success(let m) = engine.convert(
                tex: tex, display: display,
                fontSize: 16) {
                out = m.svg
            }
            sem.signal()
        }
        guard sem.wait(timeout: .now() + 3) == .success
        else { return nil }
        return out
    }

    /// 公式 HTML 面：成功出 SVG（行内/块级两形），
    /// 失败出原码面（$ 分隔符保留，与编辑器失败
    /// 呈现同为可见原码 + mathFail 色）。
    static func html(tex: String,
                     display: Bool) -> String {
        if let svg = svg(tex: tex, display: display) {
            return display
                ? "<span class=\"math-display\">\(svg)</span>"
                : "<span class=\"math-inline\">\(svg)</span>"
        }
        let src = display ? "$$\(tex)$$" : "$\(tex)$"
        return "<span class=\"math-source\">"
            + escapeText(text: src) + "</span>"
    }
}

/// 文本分段：公式与普通文本的切分（导出侧唯一
/// 切分点，HTML 与 MD 共用——MD 侧只借切分、原
/// 样输出）。规则与编辑页公式门（MG167 放宽后）
/// 同向：$$…$$ 块级、$…$ 行内，内容非空即成式；
/// 未闭合的 $ 按普通文本。
enum ExportMathSplit {
    enum Seg {
        case text(String)
        case math(tex: String, display: Bool)
    }

    static func split(_ s: String) -> [Seg] {
        var out: [Seg] = []
        var rest = Substring(s)
        func flush(_ t: Substring) {
            if !t.isEmpty { out.append(.text(String(t))) }
        }
        while let open = rest.firstIndex(of: "$") {
            let isDisplay = rest[open...].hasPrefix("$$")
            let delim = isDisplay ? "$$" : "$"
            let afterOpen = rest.index(open,
                offsetBy: delim.count)
            guard let close = rest.range(
                of: delim, range: afterOpen..<rest.endIndex)
            else { break }
            let tex = rest[afterOpen..<close.lowerBound]
            if tex.isEmpty {
                // 空式不成立：分隔符作普通文本，
                // 从开分隔后一字继续扫。
                let cut = rest.index(afterOpen,
                    offsetBy: 0)
                flush(rest[..<cut])
                rest = rest[cut...]
                continue
            }
            flush(rest[..<open])
            out.append(.math(tex: String(tex),
                             display: isDisplay))
            rest = rest[close.upperBound...]
        }
        flush(rest)
        return out
    }

    /// 整段是否为独占块级公式（mathBlock 落盘形
    /// 态：段落全文 $$ 围栏、core 独占段 Math 分
    /// 支同判）：是则回 tex。
    static func displayTex(of text: String) -> String? {
        let t = text.trimmingCharacters(
            in: .whitespacesAndNewlines)
        guard t.hasPrefix("$$"), t.hasSuffix("$$"),
              t.count >= 5 else { return nil }
        let inner = String(t.dropFirst(2).dropLast(2))
            .trimmingCharacters(
                in: .whitespacesAndNewlines)
        return inner.isEmpty ? nil : inner
    }
}

enum ExportInlines {
    /// runs → HTML（块渲染与卡面文本共用本点）。
    static func html(runs: [[String: Any]]) -> String {
        runs.map { htmlRun($0) }.joined()
    }

    /// 原始 children 递归 → HTML（旧端保真，任务
    /// 32）：文本节点走 htmlRun 同派生，link 节点
    /// 子递归包锚，未知 typed 节点（行内原子）子
    /// 递归压平出行——与 core inlines_to_html 同
    /// 构，原子文本不丢。块渲染文本臂恒经此点取
    /// flushedNode children，不再只读 runs 派生
    /// 面（runs 占位虽已显字，原始树才是真值）。
    static func html(children: [[String: Any]]) -> String {
        children.map { htmlNode($0) }.joined()
    }

    private static func htmlNode(
        _ n: [String: Any]) -> String {
        let kids = n["children"] as? [[String: Any]] ?? []
        if n["type"] as? String == "link" {
            let inner = html(children: kids)
            let url = (n["attrs"] as? [String: Any])?["url"]
                as? String ?? n["url"] as? String ?? ""
            let safe = safeHttpUrl(url: url)
            return safe.isEmpty ? inner
                : "<a href=\"\(escapeAttr(text: safe))\">"
                    + inner + "</a>"
        }
        if BlockState.isInlineAtom(n) {
            // 行内原子真面（一期+二期短代码）：
            // inline-block span 与编辑页同 MdFace
            // （引用玻璃面+引号标、callout 淡色面
            // +标题、短代码代码面+等宽 13），CSS
            // 单点 .mn-atom-*（ExportStyles）。
            if n["type"] as? String == "codeBlock" {
                // 短代码内文是字面量（core
                // inline_html 同构）：包 <code>
                // 转义直出，不递归标记/标签涂装
                // （**/<tag>/# 逐字保真）。
                // 语言 data-lang chip 面（I2，core
                // inline_html 同形）；无语言恒旧形。
                let lang = BlockState.atomLang(n)
                return "<span class=\"mn-atom "
                    + "mn-atom-inline mn-atom-code\" "
                    + "data-moment-atom=\"codeBlock\""
                    + (lang.map {
                        " data-lang=\"\($0)\""
                    } ?? "")
                    + ">"
                    + (lang.map {
                        "<code class=\"language-\($0)\">"
                    } ?? "<code>")
                    + escapeText(
                        text: BlockState
                            .atomPlainText(n))
                    + "</code></span>"
            }
            let inner = html(children: kids)
            if n["type"] as? String == "callout" {
                let v = BlockState.atomVariant(n)
                let title = Lang.t("callout.\(v)")
                return "<span class=\"mn-atom "
                    + "mn-atom-inline mn-atom-callout "
                    + "mn-atom-callout-\(v)\" "
                    + "data-moment-atom=\"callout\" "
                    + "data-callout-type=\"\(v)\" "
                    + "style=\"background:var("
                    + "--callout-\(v)-bg)\">"
                    + "<span class=\"mn-atom-chip\" "
                    + "style=\"color:var("
                    + "--callout-\(v)-icon)\">"
                    + (v == "tip" ? "\u{2713}"
                       : v == "warning" ? "!"
                       : v == "important" ? "\u{2605}"
                       : v == "caution" ? "\u{2715}"
                       : "i")
                    + "</span>"
                    + "<span class=\"mn-atom-title\">"
                    + escapeText(text: title)
                    + "</span> " + inner + "</span>"
            }
            if n["type"] as? String == "quote" {
                return "<span class=\"mn-atom "
                    + "mn-atom-inline mn-atom-quote\" "
                    + "data-moment-atom=\"quote\">"
                    + "<span class=\"mn-atom-mark\">"
                    + "\u{201C}</span>" + inner
                    + "</span>"
            }
            // 全型原子导出（除表格外）：逐型
            // mn-atom-<型> span + 标记前缀（H 级/
            // 勾选框/•/N./∑/ƒx/媒体型名），正文
            // 走 atomBodyText 转义（tex/说明字面
            // 量不递归标记），CSS 单点同族。
            let ty = BlockKind.canonicalAtomType(n)
                ?? "quote"
            let body = escapeText(
                text: BlockState.atomBodyText(n))
            let mark: String
            switch ty {
            case "heading":
                mark = "H\(BlockState.atomLevel(n)) "
            case "todo":
                mark = BlockState.atomChecked(n)
                    ? "\u{2611} " : "\u{2610} "
            case "bulleted-list": mark = "\u{2022} "
            case "numbered-list":
                mark = "\(BlockState.atomStart(n)). "
            case "mathBlock": mark = "\u{2211} "
            case "formula": mark = "\u{0192}x "
            case "divider":
                mark = body.isEmpty
                    ? "\u{2014}\u{2014}\u{2014}"
                    : "\u{2014} "
                return "<span class=\"mn-atom "
                    + "mn-atom-inline mn-atom-divider\" "
                    + "data-moment-atom=\"divider\">"
                    + mark
                    + (body.isEmpty ? ""
                       : body + " \u{2014}")
                    + "</span>"
            case "image", "gallery", "imageTextRow":
                var label = Lang.t(
                    BlockState.atomTitleKey(n))
                let count = BlockState
                    .atomMediaCount(n)
                if ty == "gallery", count > 0 {
                    label += " \u{00B7} \(count)"
                }
                mark = escapeText(text: label)
                    + (body.isEmpty ? "" : " ")
            default: mark = ""
            }
            return "<span class=\"mn-atom "
                + "mn-atom-inline mn-atom-\(ty)\" "
                + "data-moment-atom=\"\(ty)\">"
                + mark + body + "</span>"
        }
        if BlockState.isOpaqueAtom(n) {
            // 未知原子压平：自身 text（若有）+
            // 子递归，不丢字（任务32保真面）。
            let own = n["text"] as? String ?? ""
            return escapeText(text: own)
                .replacingOccurrences(of: "\n", with: "<br>")
                + html(children: kids)
        }
        if n["text"] != nil {
            return htmlRun(n)
        }
        return html(children: kids)
    }

    /// 纯文本（quote/todo 等纯文本臂用）：runs
    /// 文本拼接（与 BlockState.text 同源读法，
    /// 此处供任意 runs 阵列）。
    static func plain(runs: [[String: Any]]) -> String {
        // 原子段展开正文（占位字不入纯文本面）。
        runs.map { r in
            if let a = r["_atom"] as? [String: Any] {
                return BlockState.atomPlainText(a)
            }
            return (r["text"] as? String ?? "")
                .replacingOccurrences(
                    of: BlockState.atomPlaceholder,
                    with: "")
        }.joined()
    }

    private static func htmlRun(
        _ r: [String: Any]) -> String {
        // 原子 run（runs 路消费面）：与 children
        // 路同面，htmlNode 单点渲染。
        if let a = r["_atom"] as? [String: Any] {
            return htmlNode(a)
        }
        // MdRender 产出的 mathTex run（MD 预览链
        // 形态）：直接出公式面。
        if let tex = r["mathTex"] as? String {
            return ExportMath.html(tex: tex,
                                   display: false)
        }
        let text = r["text"] as? String ?? ""
        var inner = ""
        for seg in ExportMathSplit.split(text) {
            switch seg {
            case .text(let t):
                inner += markedText(t, run: r)
            case .math(let tex, let display):
                inner += ExportMath.html(
                    tex: tex, display: display)
            }
        }
        // Wiki 段（MdRender.runs 的 wiki 标记）：
        // 编辑页为虚线下划线 + 链接色（Marks 的
        // wiki 区分），导出无 wiki 跳转面 → 同色
        // 虚线 span 呈现（不伪造 http 链）。
        if r["wiki"] as? Bool == true {
            return "<span class=\"wiki-link\">"
                + inner + "</span>"
        }
        if let link = r["_link"] as? String {
            let safe = safeHttpUrl(url: link)
            if !safe.isEmpty {
                return "<a href=\"\(escapeAttr(text: safe))\">"
                    + inner + "</a>"
            }
        }
        return inner
    }

    /// 正文标签涂装（导出面，audit_export_md_
    /// fidelity_20261205）：与编辑页 HashtagTag-
    /// Paint 同扫描单点（HashtagScan）、同形态
    /// ——`#` 与文字全段 accent 色、无胶囊（2026-
    /// 12-05 21:35 改判后的正文终裁形，与编辑面
    /// 123 线整替同值；卡面胶囊是另一独立面、不
    /// 经本点）。资格由 markedText 的 taggable
    /// 守卫承担（链接/删除线/行内码段不涂，与编
    /// 辑页 eligible 同集）。入参为未转义原文，
    /// 返回已转义 HTML（\n → <br> 与既有面同式；
    /// 标签字不含 \n、切分恒落段外）。
    static func taggedText(_ text: String) -> String {
        let ranges = HashtagScan.ranges(in: text)
        guard !ranges.isEmpty else {
            return escapeText(text: text)
                .replacingOccurrences(of: "\n", with: "<br>")
        }
        var out = ""
        var cursor = text.startIndex
        for nsr in ranges {
            guard let r = Range(nsr, in: text)
            else { continue }
            if r.lowerBound > cursor {
                out += escapeText(text: 
                    String(text[cursor..<r.lowerBound]))
                    .replacingOccurrences(
                        of: "\n", with: "<br>")
            }
            out += "<span class=\"mn-tag\">"
                + escapeText(text: String(text[r]))
                + "</span>"
            cursor = r.upperBound
        }
        if cursor < text.endIndex {
            out += escapeText(text: String(text[cursor...]))
                .replacingOccurrences(of: "\n", with: "<br>")
        }
        return out
    }

    /// 普通文本段：高亮切分（字面 == 与 runs 的
    /// highlight 键同面）→ 标记包裹。包裹序与
    /// core write_node 同序（b/i/u/s/code 开序、
    /// 闭序镜像），mark 在标记外层（core 同构）。
    private static func markedText(
        _ text: String, run r: [String: Any]) -> String {
        var open = ""
        var close = ""
        func wrap(_ tag: String, _ on: Bool) {
            if on {
                open += "<\(tag)>"
                close = "</\(tag)>" + close
            }
        }
        wrap("b", r["bold"] as? Bool == true)
        wrap("i", r["italic"] as? Bool == true)
        wrap("u", r["underline"] as? Bool == true)
        wrap("s", r["strikethrough"] as? Bool == true)
        wrap("code", r["code"] as? Bool == true)
        if r["sup"] as? Bool == true {
            open += "<sup>"
            close = "</sup>" + close
        }
        if r["sub"] as? Bool == true {
            open += "<sub>"
            close = "</sub>" + close
        }
        // 标签涂装资格（编辑页 HashtagTagPaint.
        // eligible 的导出面等价）：链接段/删除线
        // 段/行内码段不涂——三者在编辑页同为不
        // 涂集（公式段在切分面已隔离、不入本点）。
        let taggable = r["code"] as? Bool != true
            && r["strikethrough"] as? Bool != true
            && r["_link"] == nil
            && r["wiki"] == nil
        func body(_ s: String) -> String {
            taggable ? taggedText(s)
                : escapeText(text: s).replacingOccurrences(
                    of: "\n", with: "<br>")
        }
        // 高亮双读取或（I1：core Node.highlight 字段
        // 与 iOS runs 键同名同源）：字段整段与字面
        // == 切分（core split_highlight 单源口径：
        // 未闭合不算高亮、原样保留）任一为真成
        // mark，两者同在不嵌套、定界符不泄漏。
        let fieldHi = r["highlight"] as? Bool == true
        var out = ""
        for (segHi, seg) in highlightSegments(text) {
            let hi = segHi || fieldHi
            if hi { out += "<mark class=\"moment-highlight\">" }
            out += open
            out += body(seg)
            out += close
            if hi { out += "</mark>" }
        }
        return out
    }

    /// ==高亮== 切分适配（Phase 3 A1）：切分规则单
    /// 源在 core split_highlight，经 FFI
    /// splitHighlightJson 解码；解码失败回整串非高亮
    /// 段（文本不丢、仅高亮呈现降级）。空串回空段集
    /// （core 同形）。
    static func highlightSegments(
        _ text: String) -> [(Bool, String)] {
        if text.isEmpty { return [] }
        struct Seg: Decodable {
            var highlight: Bool
            var text: String
        }
        guard let data = splitHighlightJson(text: text)
                .data(using: .utf8),
              let segs = try? JSONDecoder().decode(
                [Seg].self, from: data)
        else { return [(false, text)] }
        return segs.map { ($0.highlight, $0.text) }
    }
}

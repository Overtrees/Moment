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
            + ExportEsc.text(src) + "</span>"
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

    /// 纯文本（quote/todo 等纯文本臂用）：runs
    /// 文本拼接（与 BlockState.text 同源读法，
    /// 此处供任意 runs 阵列）。
    static func plain(runs: [[String: Any]]) -> String {
        runs.compactMap { $0["text"] as? String }
            .joined()
    }

    private static func htmlRun(
        _ r: [String: Any]) -> String {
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
        if let link = r["_link"] as? String {
            let safe = ExportURLGuard.safeHttp(link)
            if !safe.isEmpty {
                return "<a href=\"\(ExportEsc.attr(safe))\">"
                    + inner + "</a>"
            }
        }
        return inner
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
        // 高亮：runs 键为真时整段成 mark；否则按
        // 字面 == 切分（core split_highlight 逐字
        // 口径：未闭合不算高亮、原样保留）。
        if r["highlight"] as? Bool == true {
            return "<mark class=\"moment-highlight\">"
                + open + ExportEsc.text(text)
                    .replacingOccurrences(
                        of: "\n", with: "<br>")
                + close + "</mark>"
        }
        var out = ""
        for (hi, seg) in splitHighlight(text) {
            if hi { out += "<mark class=\"moment-highlight\">" }
            out += open
            out += ExportEsc.text(seg)
                .replacingOccurrences(of: "\n", with: "<br>")
            out += close
            if hi { out += "</mark>" }
        }
        return out
    }

    /// ==高亮== 切分（core split_highlight 逐字
    /// 移植）。
    static func splitHighlight(
        _ text: String) -> [(Bool, String)] {
        var out: [(Bool, String)] = []
        var rest = Substring(text)
        while let start = rest.range(of: "==") {
            let after = start.upperBound
            guard let end = rest.range(
                of: "==", range: after..<rest.endIndex)
            else { break }
            if start.lowerBound > rest.startIndex {
                out.append((false,
                    String(rest[..<start.lowerBound])))
            }
            out.append((true,
                String(rest[after..<end.lowerBound])))
            rest = rest[end.upperBound...]
        }
        if !rest.isEmpty {
            out.append((false, String(rest)))
        }
        return out
    }
}

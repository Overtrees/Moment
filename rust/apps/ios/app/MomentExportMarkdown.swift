// ── 导出 Markdown 出口（整链重写）：语义 MD，
// 逐臂与 Web memo_to_markdown / block_md_str 同
// 构（标题转义、层级直出、列表 start/嵌套、
// callout 变体头、codeBlock 围栏规则、图片
// data:/占位、附件 📎、图文卡说明前缀、链接卡
// http(s) 门）。原生差异的等价落点：rich 块的
// 行内标记存于 runs 键而非源文本——文本臂一律
// 经 mdRuns 把 runs 折回 MD 源形（标记包裹对与
// Web md_wraps 同规），行内格式不丢（审计 S3
// 收口）；MD 无 chrome/背景属形态必然（Web MD
// 同）。
import Foundation

enum ExportMarkdown {
    static func document(ctx: ExportContext) -> String {
        var parts: [String] = []
        let heading = ctx.title.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if !heading.isEmpty {
            let flat = heading.replacingOccurrences(
                of: "\r", with: " ")
                .replacingOccurrences(of: "\n", with: " ")
            var esc = ""
            for c in flat {
                if "\\`*_{}[]()#+.!|>~-".contains(c) {
                    esc.append("\\")
                }
                esc.append(c)
            }
            parts.append("# \(esc)")
        }
        for b in ctx.blocks {
            let s = block(b, ctx: ctx)
            if !s.isEmpty { parts.append(s) }
        }
        var out = parts.joined(separator: "\n\n")
        while out.hasSuffix(" ") || out.hasSuffix("\n")
            || out.hasSuffix("\t") || out.hasSuffix("\r") {
            out.removeLast()
        }
        return out + "\n"
    }

    static func block(_ b: BlockState,
                      ctx: ExportContext) -> String {
        switch b.type {
        case "heading":
            let lv = min(max(b.level, 1), 6)
            return String(repeating: "#", count: lv)
                + " " + mdRuns(b.runs)
        case "todo":
            return "- [\(b.checked ? "x" : " ")] "
                + mdRuns(b.runs)
        case "quote":
            return mdRuns(b.runs)
                .split(separator: "\n",
                       omittingEmptySubsequences: false)
                .map { "> \($0)" }.joined(separator: "\n")
        case "divider":
            return "---"
        case "decorative_divider":
            let attrs = b.node["attrs"] as? [String: Any]
            if let t = attrs?["text"] as? String,
               !t.isEmpty {
                return "---\(t)---"
            }
            return b.text.isEmpty ? "---" : b.text
        case "bulleted-list", "numbered-list":
            var out = ""
            list(b, depth: 0, into: &out)
            while out.hasSuffix("\n") { out.removeLast() }
            return out
        case "image":
            return mdImage(file: ctx.file(for: b),
                fallbackName: b.fileId.flatMap {
                    ctx.fileNames[$0]
                })
        case "gallery":
            return ExportFiles.galleryItems(b).map { item in
                if let fid = item["fileId"] as? String {
                    return mdImage(
                        file: ctx.files[fid],
                        fallbackName: ctx.fileNames[fid])
                }
                if let u = item["url"] as? String {
                    let safe = ExportURLGuard.safeImage(u)
                    return safe.isEmpty
                        ? "[图片：图片]"
                        : "![图片](\(mdURL(safe)))"
                }
                return ""
            }.joined(separator: "\n")
        case "attachment":
            let f = ctx.file(for: b)
            if let f, f.isImage {
                return mdImage(file: f, fallbackName: nil)
            }
            let attrs = b.node["attrs"] as? [String: Any]
            let name = f?.name
                ?? b.fileId.flatMap { ctx.fileNames[$0] }
                ?? (attrs?["name"] as? String)
                ?? Lang.t("media.attachment")
            return "📎 \(name)"
        case "imgTextCard", "imageTextRow":
            let img = mdImage(file: ctx.file(for: b),
                fallbackName: b.fileId.flatMap {
                    ctx.fileNames[$0]
                })
            let caption = b.text.trimmingCharacters(
                in: .whitespacesAndNewlines)
            return caption.isEmpty ? img
                : img + "\n\n"
                    + Lang.t("export.itc_caption_prefix")
                    + caption
        case "link-card", "musicCard":
            let url = (b.node["url"] as? String ?? "")
                .trimmingCharacters(
                    in: .whitespacesAndNewlines)
            guard url.hasPrefix("http://")
                || url.hasPrefix("https://") else {
                return mdRuns(b.runs)
            }
            let meta = b.node["meta"] as? [String: Any]
                ?? [:]
            var label = (meta["title"] as? String) ?? ""
            if label.isEmpty {
                label = (meta["name"] as? String) ?? ""
            }
            if label.isEmpty { label = url }
            label = label
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "[", with: "\\[")
                .replacingOccurrences(of: "]", with: "\\]")
            return "[\(label)](\(mdURL(url)))"
        case "video":
            if let f = ctx.file(for: b) {
                return "[\(mdAlt(f.name))](\(mdURL(f.dataURL)))"
            }
            let raw = (b.node["url"] as? String)
                ?? b.imageURL
            if let raw, !raw.isEmpty {
                return "[\(Lang.t("export.video"))](\(mdURL(raw)))"
            }
            return "[\(Lang.t("export.video"))]"
        case "codeBlock":
            let fence = mdFence(b.text)
            return "\(fence)\n\(b.text)\n\(fence)"
        case "callout":
            let v = b.calloutVariant.uppercased()
            let body = mdRuns(b.runs)
                .split(separator: "\n",
                       omittingEmptySubsequences: false)
                .map { "> \($0)" }.joined(separator: "\n")
            return "> [!\(v)]\n\(body)"
        default:
            // paragraph（含独占 $$ 块级公式段：
            // 原样即 MD 源形）/embedCard/未知块。
            return mdRuns(b.runs)
        }
    }

    /// 列表递归（Web list_md 同构）：编号自本节
    /// 点 attrs.start、嵌套各自 start、深度缩进
    /// 2 空格；项文本经 mdRuns 折回（子列表不入
    /// 项行、单独成行）。
    static func list(_ b: BlockState, depth: Int,
                     into out: inout String) {
        let ordered = b.type == "numbered-list"
        let attrs = b.node["attrs"] as? [String: Any]
        let start = attrs?["start"] as? Int ?? 1
        for (i, item) in b.itemStates.enumerated() {
            let mark = ordered ? "\(start + i)." : "-"
            out += String(repeating: "  ", count: depth)
                + "\(mark) \(mdRuns(item.runs))\n"
            if let nl = item.nestedList {
                list(nl, depth: depth + 1, into: &out)
            }
        }
    }

    /// 图片式（Web md_image 同构）：有文件出
    /// ![名](data:)、无文件出 [图片：名]/[图片]
    /// 占位。
    static func mdImage(file: ExportFileEntry?,
                        fallbackName: String?) -> String {
        if let f = file {
            return "![\(mdAlt(f.name))](\(mdURL(f.dataURL)))"
        }
        if let n = fallbackName, !n.isEmpty {
            return "[图片：\(n)]"
        }
        return "[图片]"
    }

    /// alt 转义（Web md_alt 同构）。
    static func mdAlt(_ v: String) -> String {
        v.replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "[", with: "\\[")
            .replacingOccurrences(of: "]", with: "\\]")
            .trimmingCharacters(in: .whitespaces)
    }

    /// URL 处理（Web md_url 同构：空白与 ()<>
    /// 百分号编码）。
    static func mdURL(_ v: String) -> String {
        var out = ""
        for c in v {
            switch c {
            case " ", "\t", "\n", "\r":
                out += "%20"
            case "(": out += "%28"
            case ")": out += "%29"
            case "<": out += "%3C"
            case ">": out += "%3E"
            default: out.append(c)
            }
        }
        return out
    }

    /// 围栏长度（Web md_fence 同构：正文最长连
    /// 续反引号串 + 1、下限 3）。
    static func mdFence(_ body: String) -> String {
        var longest = 0
        var cur = 0
        for c in body {
            if c == "`" {
                cur += 1
                longest = max(longest, cur)
            } else {
                cur = 0
            }
        }
        return String(repeating: "`",
                      count: max(longest + 1, 3))
    }

    // ── runs → MD 源形折回 ──

    /// 行内折回单点（Web md_wraps / list_item_md
    /// 口径）：包裹序 粗→斜→删→码（闭序镜像）；
    /// 高亮 == 字面（runs 键与字面 == 同面）；
    /// 下划线无字面包裹对、折纯文本（Web 已知口
    /// 径差同式）；链接 [文字](url)（url 含 ) 或
    /// 空白走尖角形、文字转义 \ [ ] 与换行折空
    /// 格）；公式段原样透传。
    static func mdRuns(_ runs: [[String: Any]]) -> String {
        runs.map { mdRun($0) }.joined()
    }

    private static func mdRun(_ r: [String: Any]) -> String {
        if let tex = r["mathTex"] as? String {
            return "$\(tex)$"
        }
        let text = r["text"] as? String ?? ""
        var body = ""
        for seg in ExportMathSplit.split(text) {
            switch seg {
            case .math(let tex, let display):
                body += display ? "$$\(tex)$$" : "$\(tex)$"
            case .text(let t):
                body += mdText(t, run: r)
            }
        }
        if let link = r["_link"] as? String {
            let label = mdLinkText(body)
            if link.contains(")") || link.contains(" ")
                || link.contains("\t") || link.contains("\n") {
                return "[\(label)](<\(link)>)"
            }
            return "[\(label)](\(link))"
        }
        return body
    }

    private static func mdText(_ text: String,
                               run r: [String: Any]) -> String {
        // 高亮：键为真整段包 ==；否则字面 == 切
        // 分后高亮段包 ==（与字面存储同形）。
        var segs: [(Bool, String)]
        if r["highlight"] as? Bool == true {
            segs = [(true, text)]
        } else {
            segs = ExportInlines.splitHighlight(text)
        }
        return segs.map { hi, seg in
            var s = wrapMarks(seg, run: r)
            if hi { s = "==\(s)==" }
            return s
        }.joined()
    }

    private static func wrapMarks(_ text: String,
                                  run r: [String: Any]) -> String {
        if text.isEmpty { return text }
        var open = ""
        var close = ""
        if r["bold"] as? Bool == true {
            open += "**"
            close = "**" + close
        }
        if r["italic"] as? Bool == true {
            open += "*"
            close = "*" + close
        }
        if r["strikethrough"] as? Bool == true {
            open += "~~"
            close = "~~" + close
        }
        if r["code"] as? Bool == true {
            if text.contains("`") {
                let pad = text.hasPrefix("`")
                    || text.hasPrefix(" ")
                    || text.hasSuffix("`")
                    || text.hasSuffix(" ")
                if pad {
                    open += "`` "
                    close = " ``" + close
                } else {
                    open += "``"
                    close = "``" + close
                }
            } else {
                open += "`"
                close = "`" + close
            }
        }
        return open + text + close
    }

    /// 链接文字转义（Web md_link_text 同构）。
    private static func mdLinkText(_ text: String) -> String {
        var out = ""
        for c in text {
            switch c {
            case "\\", "[", "]":
                out.append("\\")
                out.append(c)
            case "\n", "\r":
                out.append(" ")
            default:
                out.append(c)
            }
        }
        return out
    }
}

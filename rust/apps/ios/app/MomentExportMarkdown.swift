// ── 导出 Markdown 出口门面（导出整链下沉批）：
// 文档拼装单源在 core export_md（经 FFI
// exportMarkdownJson 消费，分叉裁定见 core
// 模块头），本面只做平台注入——块 JSON
// （flushedNode 当下真值）/文件表/附件名表/
// 本地化文案/卡块预渲染。卡臂冻结登记：
// imgTextCard/imageTextRow/link-card/musicCard/
// embedCard 五型臂仍在本文件 cardBlock 原样
// 持有、按块下标预渲染注入 core，卡块机制与
// 臂行为本批不动（mdRuns 折回随卡臂保留）。
// MD 无 chrome/背景属形态必然（Web MD 同）。
import Foundation

enum ExportMarkdown {
    static func document(ctx: ExportContext) -> String {
        let doc: [[String: Any]] = ctx.blocks.map {
            $0.flushedNode()
        }
        var files: [String: [String: String]] = [:]
        for (fid, f) in ctx.files {
            files[fid] = [
                "name": f.name,
                "mime": f.mime,
                "dataUrl": f.dataURL,
            ]
        }
        let labels: [String: String] = [
            "imageNamed": Lang.t("export.md_image_named"),
            "imagePlain": Lang.t("export.md_image_plain"),
            "imgAlt": Lang.t("export.img_alt"),
            "attName": Lang.t("export.att_name"),
        ]
        var cardBlocks: [String: String] = [:]
        for (i, b) in ctx.blocks.enumerated()
        where isCardBlock(b.type) {
            cardBlocks[String(i)] = cardBlock(b, ctx: ctx)
        }
        guard let docJson = jsonString(doc),
              let filesJson = jsonString(files),
              let attNamesJson = jsonString(ctx.fileNames),
              let labelsJson = jsonString(labels),
              let cardBlocksJson = jsonString(cardBlocks)
        else {
            // 注入序列化失败即整篇无从导出：决策
            // 记行、以空文档面回落，不静默丢篇。
            DiagLog.shared.log(.error,
                "EXPORT md inject serialize failed")
            return "\n"
        }
        let out = exportMarkdownJson(
            title: ctx.title,
            docJson: docJson,
            filesJson: filesJson,
            attNamesJson: attNamesJson,
            labelsJson: labelsJson,
            cardBlocksJson: cardBlocksJson)
        if out.isEmpty {
            // core 合法文档恒非空（至少一换行）：
            // 空串 = FFI 入参被拒，记行留账。
            DiagLog.shared.log(.error,
                "EXPORT md core rejected inject")
            return "\n"
        }
        return out
    }

    /// 卡块型全集（与 core EXPORT_MD_CARD_TYPES
    /// 同集，冻结登记）。
    private static func isCardBlock(_ ty: String) -> Bool {
        ["imgTextCard", "imageTextRow", "link-card",
         "musicCard", "embedCard"].contains(ty)
    }

    private static func jsonString(_ obj: Any) -> String? {
        guard JSONSerialization.isValidJSONObject(obj),
              let data = try? JSONSerialization.data(
                withJSONObject: obj)
        else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// MD 导出卡臂（冻结登记，见文件头）：五卡型
    /// 臂行为与下沉前逐字一致。
    static func cardBlock(_ b: BlockState,
                          ctx: ExportContext) -> String {
        switch b.type {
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
            return "[\(label)](\(mdUrl(value: url)))"
        default:
            // embedCard：下沉前走默认臂 runs 折回，
            // 冻结保留。
            return mdRuns(b.runs)
        }
    }

    /// 图片式（图文卡臂用；非卡图片臂已下沉
    /// core export_md_image）。
    static func mdImage(file: ExportFileEntry?,
                        fallbackName: String?) -> String {
        if let f = file {
            return "![\(mdAlt(value: f.name))](\(mdUrl(value: f.dataURL)))"
        }
        if let n = fallbackName, !n.isEmpty {
            return "[图片：\(n)]"
        }
        return "[图片]"
    }

    // ── runs → MD 源形折回（随卡臂保留）──

    /// 行内折回单点（卡臂面）：包裹序 粗→斜→删
    /// →码（闭序镜像）；高亮 == 字面（runs 键与
    /// 字面 == 同面）；下划线无字面包裹对、折纯
    /// 文本；链接 [文字](url)（url 含 ) 或空白
    /// 走尖角形、文字转义 \ [ ] 与换行折空格）；
    /// 公式段原样透传。非卡文本臂同规折回已下
    /// 沉 core export_md。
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
            let label = mdLinkText(text: body)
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
            segs = ExportInlines.highlightSegments(text)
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
}

// 导出族（上帝文件拆分 B2 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。PdfMaker（HTML→PDF 离屏
// 生成）与 ExportGen（MD/HTML 导出生成）整段迁出；
// 消费面 = EditorView 导出动作（同模块直呼）。
import Foundation
import WebKit

/// HTML → PDF（离屏 WKWebView + createPDF，原生等价路）。
final class PdfMaker: NSObject, WKNavigationDelegate {
    private var web: WKWebView?
    private var fileName = "export.pdf"
    private var done: ((URL?) -> Void)?

    func make(html: String, fileName: String,
              completion: @escaping (URL?) -> Void) {
        self.fileName = fileName
        done = completion
        let wv = WKWebView(frame: CGRect(
            x: 0, y: 0, width: 612, height: 792))
        wv.navigationDelegate = self
        web = wv
        wv.loadHTMLString(html, baseURL: nil)
    }

    func webView(_ wv: WKWebView,
                 didFinish navigation: WKNavigation!) {
        wv.createPDF(configuration: WKPDFConfiguration()) {
            [weak self] result in
            guard let self else { return }
            var out: URL?
            if case .failure(let e) = result {
                // 失败原因本体记行（AUD-E-05③）：旧
                // 口径只回 nil，上层（exportPDF 的
                // completion 行）只知失败不知因。
                DiagLog.shared.log(.error,
                    "PDF make create failed: \(e)")
            }
            if case .success(let data) = result {
                let url = FileManager.default
                    .temporaryDirectory
                    .appendingPathComponent(self.fileName)
                if (try? data.write(to: url)) != nil {
                    out = url
                }
            }
            self.web = nil
            self.done?(out)
            self.done = nil
        }
    }

    func webView(_ wv: WKWebView, didFail navigation: WKNavigation!,
                 withError error: Error) {
        // 失败原因本体记行（AUD-E-05③），同 create
        // 失败面口径。
        DiagLog.shared.log(.error,
            "PDF make nav failed: \(error)")
        web = nil
        done?(nil)
        done = nil
    }
}

/// 导出生成（MD/HTML）：块集映射，行内标记转对应语法。
enum ExportGen {
    static func esc(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }

    static func mdRuns(_ runs: [[String: Any]]) -> String {
        runs.map { r in
            var t = r["text"] as? String ?? ""
            if r["code"] as? Bool == true { t = "`\(t)`" }
            if r["bold"] as? Bool == true { t = "**\(t)**" }
            if r["italic"] as? Bool == true { t = "*\(t)*" }
            if r["strikethrough"] as? Bool == true {
                t = "~~\(t)~~"
            }
            if let u = r["_link"] as? String {
                t = "[\(t)](\(u))"
            }
            return t
        }.joined()
    }

    static func htmlRuns(_ runs: [[String: Any]]) -> String {
        runs.map { r in
            var t = esc(r["text"] as? String ?? "")
            if r["code"] as? Bool == true {
                t = "<code>\(t)</code>"
            }
            if r["bold"] as? Bool == true {
                t = "<strong>\(t)</strong>"
            }
            if r["italic"] as? Bool == true {
                t = "<em>\(t)</em>"
            }
            if r["underline"] as? Bool == true {
                t = "<u>\(t)</u>"
            }
            if r["strikethrough"] as? Bool == true {
                t = "<s>\(t)</s>"
            }
            if let u = r["_link"] as? String {
                t = "<a href=\"\(esc(u))\">\(t)</a>"
            }
            return t
        }.joined()
    }

    static func markdown(title: String,
                         blocks: [BlockState]) -> String {
        var out: [String] = []
        if !title.isEmpty { out.append("# \(title)") }
        for b in blocks {
            out.append(mdBlock(b))
        }
        return out.joined(separator: "\n\n")
    }

    private static func mdBlock(_ b: BlockState) -> String {
        let attrs = b.node["attrs"] as? [String: Any] ?? [:]
        switch b.type {
        case "heading":
            return String(repeating: "#", count: b.level + 1)
                + " " + mdRuns(b.runs)
        case "todo":
            return "- [\(b.checked ? "x" : " ")] "
                + mdRuns(b.runs)
        case "quote":
            return "> " + mdRuns(b.runs)
        case "callout":
            return "> [!\(b.calloutVariant.uppercased())] "
                + mdRuns(b.runs)
        case "codeBlock":
            return "```\n\(b.text)\n```"
        case "divider":
            return "---"
        case "image":
            if let u = b.imageURL { return "![图片](\(u))" }
            if let f = b.fileId {
                return "![图片](attachment://\(f))"
            }
            return ""
        case "gallery":
            let items = attrs["items"] as? [[String: Any]]
                ?? []
            return items.map {
                if let u = $0["url"] as? String {
                    return "![图片](\(u))"
                }
                if let f = $0["fileId"] as? String {
                    return "![图片](attachment://\(f))"
                }
                return ""
            }.joined(separator: "\n")
        case "musicCard", "link-card":
            let meta = b.node["meta"] as? [String: Any] ?? [:]
            let t = (meta["title"] as? String) ?? b.type
            let u = (b.node["url"] as? String) ?? ""
            return "[\(t)](\(u))"
        case "video":
            let u = b.imageURL ?? ""
            return "[视频](\(u))"
        case "attachment":
            let name = (attrs["name"] as? String) ?? "附件"
            if let f = b.fileId {
                return "[\(name)](attachment://\(f))"
            }
            return name
        case "imgTextCard", "imageTextRow":
            var s = ""
            if let f = b.fileId {
                s = "![图片](attachment://\(f))\n\n"
            } else if let u = b.imageURL {
                s = "![图片](\(u))\n\n"
            }
            return s + b.text
        case "bulleted-list", "numbered-list":
            let kids = b.node["children"] as? [[String: Any]]
                ?? []
            return kids.enumerated().map { i, k in
                let sub = k["children"] as? [[String: Any]]
                    ?? []
                let t = sub.compactMap {
                    $0["text"] as? String
                }.joined()
                return b.type == "numbered-list"
                    ? "\(i + 1). \(t)" : "- \(t)"
            }.joined(separator: "\n")
        default:
            return mdRuns(b.runs)
        }
    }

    static func html(title: String,
                     blocks: [BlockState]) -> String {
        var body: [String] = []
        if !title.isEmpty {
            body.append("<h1>\(esc(title))</h1>")
        }
        for b in blocks {
            body.append(htmlBlock(b))
        }
        return """
        <!doctype html>
        <html lang="zh-CN"><head><meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>\(esc(title))</title>
        <style>body{font-family:-apple-system,'PingFang SC',sans-serif;line-height:1.75;max-width:720px;margin:24px auto;padding:0 16px;color:#1a1a1a}img{max-width:100%}blockquote{border-left:3px solid #005bbb62;margin:0;padding:4px 14px;background:#00000006}code{background:#0000000d;padding:1px 5px;border-radius:5px}pre code{display:block;padding:12px;overflow:auto}</style>
        </head><body>
        \(body.joined(separator: "\n"))
        </body></html>
        """
    }

    private static func htmlBlock(_ b: BlockState) -> String {
        let attrs = b.node["attrs"] as? [String: Any] ?? [:]
        switch b.type {
        case "heading":
            return "<h\(b.level + 1)>"
                + htmlRuns(b.runs) + "</h\(b.level + 1)>"
        case "todo":
            return "<p>\(b.checked ? "☑" : "☐") "
                + htmlRuns(b.runs) + "</p>"
        case "quote":
            return "<blockquote>" + htmlRuns(b.runs)
                + "</blockquote>"
        case "callout":
            return "<blockquote><strong>"
                + b.calloutTitle + "</strong><br>"
                + htmlRuns(b.runs) + "</blockquote>"
        case "codeBlock":
            return "<pre><code>" + esc(b.text)
                + "</code></pre>"
        case "divider":
            return "<hr>"
        case "image":
            if let u = b.imageURL {
                return "<p><img src=\"\(esc(u))\"></p>"
            }
            if let f = b.fileId {
                return "<p><img src=\"attachment://\(f)\"></p>"
            }
            return ""
        case "gallery":
            let items = attrs["items"] as? [[String: Any]]
                ?? []
            return items.map {
                if let u = $0["url"] as? String {
                    return "<p><img src=\"\(esc(u))\"></p>"
                }
                if let f = $0["fileId"] as? String {
                    return "<p><img src=\"attachment://\(f)\"></p>"
                }
                return ""
            }.joined(separator: "\n")
        case "musicCard", "link-card":
            let meta = b.node["meta"] as? [String: Any] ?? [:]
            let t = (meta["title"] as? String) ?? b.type
            let u = (b.node["url"] as? String) ?? ""
            return "<p><a href=\"\(esc(u))\">\(esc(t))</a></p>"
        case "video":
            let u = b.imageURL ?? ""
            return "<p><a href=\"\(esc(u))\">视频</a></p>"
        case "attachment":
            let name = (attrs["name"] as? String) ?? "附件"
            return "<p>📎 \(esc(name))</p>"
        case "imgTextCard", "imageTextRow":
            var s = ""
            if let f = b.fileId {
                s = "<p><img src=\"attachment://\(f)\"></p>"
            } else if let u = b.imageURL {
                s = "<p><img src=\"\(esc(u))\"></p>"
            }
            return s + "<p>" + esc(b.text) + "</p>"
        case "bulleted-list", "numbered-list":
            let kids = b.node["children"] as? [[String: Any]]
                ?? []
            let tag = b.type == "numbered-list" ? "ol" : "ul"
            let lis = kids.map { k in
                let sub = k["children"] as? [[String: Any]]
                    ?? []
                let t = sub.compactMap {
                    $0["text"] as? String
                }.joined()
                return "<li>" + esc(t) + "</li>"
            }.joined()
            return "<\(tag)>\(lis)</\(tag)>"
        default:
            return "<p>" + htmlRuns(b.runs) + "</p>"
        }
    }
}

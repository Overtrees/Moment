// ── 导出块渲染（整链重写）：HTML 全块型臂，逐
// 臂与 Web block_html 同构、字段只读 BlockState
// 派生面（level / checked / calloutVariant /
// calloutTitle / fileId / imageURL / cardFace /
// itemStates），不重读 raw node 另派生（结构面
// children/items/meta 除外，与 Web blocks:: 消
// 费位同位）。卡面构成（U2）逐类同编辑页：画廊
// 网格、图文卡/行、音乐/链接卡（封面/标题/副标
// 题/来源）、附件卡（名/mime·大小/下载链）、视
// 频元素——旧生成器的全降级（审计 S2-b）
// 由此收口。
import Foundation

enum ExportBlocks {
    static func html(_ b: BlockState,
                     ctx: ExportContext) -> String {
        switch b.type {
        case "heading":
            let lv = min(max(b.level, 1), 6)
            return "<div class=\"note-text note-heading\">"
                + "<h\(lv)>\(ExportInlines.html(runs: b.runs))</h\(lv)></div>"
        case "quote":
            let t = ExportEsc.text(b.text)
                .replacingOccurrences(of: "\n", with: "<br>")
            return "<div class=\"note-text\">"
                + "<blockquote>\(t)</blockquote></div>"
        case "callout":
            let v = b.calloutVariant
            return "<div class=\"note-callout\" "
                + "style=\"background:var(--callout-\(v)-bg)\">"
                + "<div class=\"callout-title\" "
                + "style=\"color:var(--callout-\(v)-icon)\">"
                + ExportEsc.text(b.calloutTitle) + "</div>"
                + "<div>\(ExportInlines.html(runs: b.runs))</div></div>"
        case "todo":
            let t = ExportEsc.text(b.text)
                .replacingOccurrences(of: "\n", with: "<br>")
            let c = b.checked
            return "<div class=\"note-text note-todo"
                + (c ? " is-checked" : "")
                + "\"><span class=\"todo-checkbox"
                + (c ? " is-checked" : "")
                + "\" aria-hidden=\"true\">"
                + (c
                    ? "<span class=\"todo-check\">✓</span>"
                    : "")
                + "</span><span class=\"todo-text\">"
                + t + "</span></div>"
        case "codeBlock":
            return "<pre><code>"
                + ExportEsc.text(b.text) + "</code></pre>"
        case "divider":
            return "<div class=\"note-text\"><hr></div>"
        case "decorative_divider":
            let attrs = b.node["attrs"] as? [String: Any]
            var t = attrs?["text"] as? String ?? ""
            if t.isEmpty {
                t = b.text.trimmingCharacters(
                    in: CharacterSet(charactersIn: "-"))
                    .trimmingCharacters(
                        in: .whitespaces)
            }
            return "<div class=\"note-text "
                + "note-decorative-divider\"><hr><span>"
                + ExportEsc.text(t) + "</span></div>"
        case "image":
            var s = "<figure class=\"note-media note-image\">"
            s += imgHTML(file: ctx.file(for: b),
                         url: b.imageURL,
                         cls: "standalone-image")
            return s + "</figure>"
        case "gallery":
            return galleryHTML(b, ctx: ctx)
        case "attachment":
            return attachmentHTML(b, ctx: ctx)
        case "imgTextCard", "imageTextRow":
            return imgTextHTML(b, ctx: ctx)
        case "link-card":
            return linkCardHTML(b, isMusic: false)
        case "musicCard":
            return linkCardHTML(b, isMusic: true)
        case "video":
            return videoHTML(b, ctx: ctx)
        case "bulleted-list", "numbered-list":
            return listHTML(b, ctx: ctx)
        case "embedCard":
            // 编辑页兜底段落（纯文本）同形。
            let t = ExportEsc.text(b.text)
                .replacingOccurrences(of: "\n", with: "<br>")
            return t.isEmpty ? ""
                : "<div class=\"note-text note-paragraph\">\(t)</div>"
        default:
            // paragraph 与未知块：未知块编辑页降级
            // 纯文本呈现——导出保正文出行内渲染
            // （内容不丢、形态降级，与编辑页降级
            // 口径同向）。段落先判独占块级公式
            // （mathBlock 落盘形态）。
            if b.type == "paragraph",
               let tex = ExportMathSplit.displayTex(
                   of: b.text) {
                return "<div class=\"note-text\">"
                    + ExportMath.html(tex: tex,
                                      display: true)
                    + "</div>"
            }
            let inner = ExportInlines.html(runs: b.runs)
            return inner.isEmpty ? ""
                : "<div class=\"note-text note-paragraph\">\(inner)</div>"
        }
    }

    /// 图片元素（Web export_img_html 口径）：有
    /// 文件出 data: 图、无文件出占位；URL 形经
    /// 白名单直出（原生 image 块 attrs.url 面）。
    static func imgHTML(file: ExportFileEntry?,
                        url: String?,
                        cls: String) -> String {
        if let f = file {
            return "<img class=\"\(cls)\" "
                + "src=\"\(f.dataURL)\" "
                + "alt=\"\(ExportEsc.attr(f.name))\">"
        }
        if let u = url {
            let safe = ExportURLGuard.safeImage(u)
            if !safe.isEmpty {
                return "<img class=\"\(cls)\" "
                    + "src=\"\(ExportEsc.attr(safe))\" alt=\"\">"
            }
        }
        return "<div class=\"media-placeholder\">"
            + ExportEsc.text(Lang.t("export.img_failed"))
            + "</div>"
    }

    static func galleryHTML(_ b: BlockState,
                            ctx: ExportContext) -> String {
        let items = ExportFiles.galleryItems(b)
        var s = "<div class=\"note-media gallery-grid\""
            + " aria-label=\""
            + ExportEsc.attr(Lang.t("export.gallery_aria"))
            + "\">"
        if items.isEmpty {
            s += "<div class=\"media-placeholder\">"
                + ExportEsc.text(Lang.t("export.img_failed"))
                + "</div>"
        } else {
            for item in items {
                if let fid = item["fileId"] as? String {
                    s += imgHTML(file: ctx.files[fid],
                                 url: nil,
                                 cls: "gallery-image")
                } else if let u = item["url"] as? String {
                    s += imgHTML(file: nil, url: u,
                                 cls: "gallery-image")
                }
            }
        }
        return s + "</div>"
    }

    static func attachmentHTML(_ b: BlockState,
                               ctx: ExportContext) -> String {
        let f = ctx.file(for: b)
        if let f, f.isImage {
            return "<figure class=\"note-media "
                + "note-attachment-image\">"
                + imgHTML(file: f, url: nil,
                          cls: "standalone-image")
                + "</figure>"
        }
        let attrs = b.node["attrs"] as? [String: Any]
        let name = f?.name
            ?? (attrs?["name"] as? String)
            ?? Lang.t("media.attachment")
        var meta = ""
        if let f {
            meta = "<span class=\"attachment-meta\">"
                + ExportEsc.text(f.mime.isEmpty
                    ? ExportFormat.bytes(f.size)
                    : "\(f.mime) · "
                        + ExportFormat.bytes(f.size))
                + "</span>"
        }
        let card = "<span class=\"attachment-icon\">📎</span>"
            + "<span class=\"attachment-info\">"
            + "<span class=\"attachment-name\">"
            + ExportEsc.text(name) + "</span>" + meta
            + "</span><span class=\"attachment-hint\">"
            + ExportEsc.text(Lang.t("export.att_download"))
            + "</span>"
        var s = "<div class=\"note-media attachment-card\">"
        if let f {
            s += "<a href=\"\(f.dataURL)\" "
                + "download=\"\(ExportEsc.attr(f.name))\">"
                + card + "</a>"
        } else {
            s += "<span class=\"attachment-card-inner\">"
                + card + "</span>"
        }
        return s + "</div>"
    }

    static func imgTextHTML(_ b: BlockState,
                            ctx: ExportContext) -> String {
        let isRow = b.type == "imageTextRow"
        let text = b.text
        let caption = text.isEmpty
            ? "<span class=\"muted\">"
                + ExportEsc.text(Lang.t("export.itc_empty"))
                + "</span>"
            : ExportEsc.text(text)
        if isRow {
            return "<figure class=\"note-media img-text-row\">"
                + "<div class=\"itr-img\">"
                + imgHTML(file: ctx.file(for: b),
                          url: b.imageURL, cls: "itr-image")
                + "</div><figcaption class=\"itr-text\">"
                + caption + "</figcaption></figure>"
        }
        return "<figure class=\"note-media img-text-card\">"
            + imgHTML(file: ctx.file(for: b),
                      url: b.imageURL, cls: "itc-image")
            + "<figcaption class=\"itc-text\">"
            + caption + "</figcaption></figure>"
    }

    /// 链接/音乐卡（Web export_link_card_html 逐
    /// 项同构）：url 过 http(s) 收紧白名单；标题
    /// 链 title→name→url→类型回退（Lang）；封面
    /// 过图片白名单；副标题哔哩哔哩隐（编辑页卡
    /// 面同规）；来源行图标 + 来源（空不强造）。
    static func linkCardHTML(_ b: BlockState,
                             isMusic: Bool) -> String {
        var url = b.node["url"] as? String ?? ""
        url = ExportURLGuard.safeHttp(url)
        let low = url.lowercased()
        if !(low.hasPrefix("http://")
            || low.hasPrefix("https://")) {
            url = ""
        }
        let meta = b.node["meta"] as? [String: Any] ?? [:]
        func mget(_ k: String) -> String {
            meta[k] as? String ?? ""
        }
        var title = mget("title")
        if title.isEmpty { title = mget("name") }
        if title.isEmpty {
            title = url.isEmpty
                ? Lang.t(isMusic ? "export.music_link"
                         : "export.web_link")
                : url
        }
        var subtitle = mget("subtitle")
        let source = mget("source")
        let isBili = source == "哔哩哔哩"
            || (mget("type") == "video"
                && (url.contains("bilibili")
                    || url.contains("b23.tv")))
        if isBili { subtitle = "" }
        let cover = ExportURLGuard.safeImage(mget("cover"))
        var card = "<span class=\"lkc-card\">"
        if !cover.isEmpty {
            card += "<span class=\"lkc-cover\">"
                + "<img class=\"lkc-cover-image\" "
                + "src=\"\(ExportEsc.attr(cover))\" alt=\"\">"
                + "</span>"
        }
        card += "<span class=\"lkc-body\">"
            + "<span class=\"lkc-title\">"
            + ExportEsc.text(title) + "</span>"
        if !subtitle.isEmpty {
            card += "<span class=\"lkc-subtitle\">"
                + ExportEsc.text(subtitle) + "</span>"
        }
        card += "<span class=\"lkc-source\">"
            + "<span class=\"lkc-source-icon\">"
            + (isMusic ? "🎵" : "🔗") + "</span>"
        if !source.isEmpty {
            card += "<span class=\"lkc-source-dot\"></span>"
                + "<span class=\"lkc-source-text\">"
                + ExportEsc.text(source) + "</span>"
        }
        card += "</span></span>"
        let inner = url.isEmpty ? card
            : "<a class=\"lkc-link\" "
                + "href=\"\(ExportEsc.attr(url))\" "
                + "target=\"_blank\" "
                + "rel=\"noopener noreferrer\">"
                + card + "</a>"
        return "<div class=\"note-media note-link-card"
            + (isMusic ? " note-music-card" : "")
            + "\">" + inner + "</div>"
    }

    /// 视频（原生独有块型）：url 形出 video 元素、
    /// fileId 形出 data: 内嵌 video、皆无出无源
    /// 占位（编辑页无源面同文案）——绝不空链接
    /// （审计 S2-b 收口）。
    static func videoHTML(_ b: BlockState,
                          ctx: ExportContext) -> String {
        let raw = (b.node["url"] as? String)
            ?? b.imageURL
        if let raw {
            let safe = ExportURLGuard.safeHttp(raw)
            if !safe.isEmpty {
                return "<div class=\"note-media note-video\">"
                    + "<video controls preload=\"metadata\" "
                    + "src=\"\(ExportEsc.attr(safe))\"></video></div>"
            }
        }
        if let f = ctx.file(for: b) {
            return "<div class=\"note-media note-video\">"
                + "<video controls preload=\"metadata\" "
                + "src=\"\(f.dataURL)\"></video></div>"
        }
        return "<div class=\"media-placeholder\">"
            + ExportEsc.text(Lang.t("media.video_no_src"))
            + "</div>"
    }

    /// 列表（Web block_html 列表臂同构）：ol 的
    /// start>1 出 start 属性；项内容走行内渲染；
    /// 嵌套子列表递归入 li。
    static func listHTML(_ b: BlockState,
                         ctx: ExportContext) -> String {
        let ordered = b.type == "numbered-list"
        let tag = ordered ? "ol" : "ul"
        let attrs = b.node["attrs"] as? [String: Any]
        let start = attrs?["start"] as? Int ?? 1
        var s = (ordered && start > 1)
            ? "<ol start=\"\(start)\">" : "<\(tag)>"
        for item in b.itemStates {
            s += "<li>" + ExportInlines.html(runs: item.runs)
            if let nl = item.nestedList {
                s += listHTML(nl, ctx: ctx)
            }
            s += "</li>"
        }
        return s + "</\(tag)>"
    }
}

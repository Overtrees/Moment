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
    /// 代码块 HTML 单点（I2）：core 模板经 FFI 出
    /// <pre><code> 形，lang 有界注入 data-lang +
    /// language- 类（与 core export_code_block_html
    /// 带 lang 形逐字同构；FFI 加参须 bindgen 重生
    /// bindings，登记待合流批整替本注入）。lang 先
    /// 归一（无引号尖括号）故属性插值安全。
    static func codeHtml(text: String,
                         lang: String?) -> String {
        let base = exportCodeBlockHtml(
            text: text, nestedCode: true)
        guard let l = BlockState.normalizeCodeLang(lang)
        else { return base }
        return base.replacingOccurrences(
            of: "<pre><code>",
            with: "<pre data-lang=\"\(l)\">"
                + "<code class=\"language-\(l)\">")
    }

    /// 文本臂行内 HTML 单点（任务32）：取
    /// flushedNode 原始 children 递归（原子压平
    /// 不丢字），不读 runs 派生面。
    static func innerHtml(_ b: BlockState) -> String {
        let kids = (b.flushedNode()["children"]
            as? [[String: Any]] ?? [])
            .filter { !BlockState.isListNode($0) }
        return ExportInlines.html(children: kids)
    }

    static func html(_ b: BlockState,
                     ctx: ExportContext) -> String {
        switch b.type {
        case "heading":
            return exportHeadingHtml(
                level: Int64(b.level),
                cssClass: "note-text note-heading",
                inner: innerHtml(b))
        case "quote":
            // 行内标记保真（audit_export_md_
            // fidelity_20261205）：旧臂走 b.text 纯
            // 文本、粗/斜/码/高亮全丢，与本文件 MD
            // 臂（mdRuns 保标记）自相矛盾——改走
            // runs 行内渲染单点，与编辑页引用面同
            // 派生。
            return exportQuoteHtml(
                inner: innerHtml(b),
                wrapped: true)
        case "callout":
            let v = b.calloutVariant
            // 标题面改判（同上排查）：编辑页标题 =
            // 15 bold textMain + 变体 accent 图标；
            // 旧臂以 accent 色充标题字色、字号随正
            // 文——字色/字号收归 CSS .callout-title
            // 单点（--font-callout-title + --text-
            // main），图标为 SF 符号无 Web 字形等
            // 价物、与 Web 快照同缺（登记近似）。
            return exportCalloutHtml(
                variant: v, title: b.calloutTitle,
                inner: innerHtml(b))
        case "todo":
            // 行内标记保真（同 quote 臂改判）：待办
            // 文本走 runs 行内渲染；已办删除线/变灰
            // 仍由 .note-todo.is-checked CSS 承担。
            // 勾形分叉：iOS span.todo-check 包裹
            // （Web 裸 ✓），core checkHtml 承接。
            return exportTodoHtml(
                checked: b.checked,
                checkHtml: "<span class=\"todo-check\">✓</span>",
                inner: innerHtml(b))
        case "codeBlock":
            // 分叉：iOS <pre><code>（Web <pre> 直
            // 包），core nestedCode 承接；语言随
            // attrs.lang 出 data-lang chip 面。
            return codeHtml(text: b.expandedText,
                            lang: b.codeLang)
        case "divider":
            // 渐变线类（audit_export_md_fidelity_
            // 20261205）：编辑页分隔线 = 横向渐变
            // （clear→borderSoft→clear）高 1，旧臂
            // 裸 <hr> 落 UA 默认 inset 边框——改走
            // .note-divider 专用类（装饰分隔线的
            // hr 有自有规则、不受此牵连）。
            return exportDividerHtml(
                noteClass: true, wrapped: true)
        case "decorative_divider":
            let attrs = b.node["attrs"] as? [String: Any]
            var t = attrs?["text"] as? String ?? ""
            if t.isEmpty {
                t = b.text.trimmingCharacters(
                    in: CharacterSet(charactersIn: "-"))
                    .trimmingCharacters(
                        in: .whitespaces)
            }
            return exportDecorativeDividerHtml(text: t)
        case "image":
            return exportFigureHtml(
                cssClass: "note-media note-image",
                inner: imgHTML(file: ctx.file(for: b),
                               url: b.imageURL,
                               cls: "standalone-image"))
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
            let t = escapeText(text: b.expandedText)
                .replacingOccurrences(of: "\n", with: "<br>")
            return t.isEmpty ? ""
                : exportParagraphHtml(
                    cssClass: "note-text note-paragraph",
                    inner: t)
        default:
            // paragraph 与未知块：未知块编辑页降级
            // 纯文本呈现——导出保正文出行内渲染
            // （内容不丢、形态降级，与编辑页降级
            // 口径同向）。
            // MD 源段落分发（audit_export_md_
            // fidelity_20261205 根治 F1）：双态 MD
            // 内容的存储形态 = paragraph 块 + MD
            // 源文本，编辑页经 core 解析树呈现
            // （MdBlockView）；旧分发只按 type 走
            // runs、源符号（#/[]/>/围栏）字面入
            // 导出——改与编辑页同门（mdClassify
            // != none）分流 ExportMdTree 同树渲染。
            if ExportMdTree.isMdSource(b) {
                return ExportMdTree.html(block: b,
                                         ctx: ctx)
            }
            // 段落独占块级公式（mathBlock 落盘形
            // 态；classify 未判 MD 的纯公式段落
            // 仍走本路，与旧口径同值）。
            if b.type == "paragraph", !b.hasAtomRun,
               let tex = ExportMathSplit.displayTex(
                   of: b.text) {
                return "<div class=\"note-text\">"
                    + ExportMath.html(tex: tex,
                                      display: true)
                    + "</div>"
            }
            let inner = innerHtml(b)
            return inner.isEmpty ? ""
                : exportParagraphHtml(
                    cssClass: "note-text note-paragraph",
                    inner: inner)
        }
    }

    /// 图片元素（Web export_img_html 口径）：有
    /// 文件出 data: 图、无文件出占位；URL 形经
    /// 白名单直出（原生 image 块 attrs.url 面）。
    static func imgHTML(file: ExportFileEntry?,
                        url: String?,
                        cls: String) -> String {
        if let f = file {
            return exportImgHtml(
                cssClass: cls, src: f.dataURL, alt: f.name)
        }
        if let u = url {
            let safe = safeImageUrl(url: u)
            if !safe.isEmpty {
                return exportImgHtml(
                    cssClass: cls,
                    src: escapeAttr(text: safe), alt: "")
            }
        }
        return exportMediaPlaceholderHtml(
            label: Lang.t("export.img_failed"))
    }

    static func galleryHTML(_ b: BlockState,
                            ctx: ExportContext) -> String {
        let items = ExportFiles.galleryItems(b)
        var s = ""
        if items.isEmpty {
            s += exportMediaPlaceholderHtml(
                label: Lang.t("export.img_failed"))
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
        return exportGalleryHtml(
            ariaLabel: Lang.t("export.gallery_aria"),
            inner: s)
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
                + escapeText(text: f.mime.isEmpty
                    ? ExportFormat.bytes(f.size)
                    : "\(f.mime) · "
                        + ExportFormat.bytes(f.size))
                + "</span>"
        }
        let card = "<span class=\"attachment-icon\">📎</span>"
            + "<span class=\"attachment-info\">"
            + "<span class=\"attachment-name\">"
            + escapeText(text: name) + "</span>" + meta
            + "</span><span class=\"attachment-hint\">"
            + escapeText(text: Lang.t("export.att_download"))
            + "</span>"
        var s = "<div class=\"note-media attachment-card\">"
        if let f {
            s += "<a href=\"\(f.dataURL)\" "
                + "download=\"\(escapeAttr(text: f.name))\">"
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
                + escapeText(text: Lang.t("export.itc_empty"))
                + "</span>"
            : escapeText(text: text)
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
        // 未解析音乐卡（用户 2026-12-09 裁定）：
        // 编辑页呈 loading 骨架、导出此前以 URL
        // 充标题——判定与模板走 core 单源 FFI
        // （musicCardExportIsSkeleton /
        // exportMusicSkeletonHtml），与 Web 模型
        // 导出逐字同构；已解析卡不入本支。
        if isMusic {
            let meta = b.node["meta"]
                as? [String: Any] ?? [:]
            let rawUrl = b.node["url"] as? String ?? ""
            if musicCardExportIsSkeleton(
                status: b.node["status"] as? String ?? "",
                metaTitle: meta["title"] as? String ?? "",
                url: rawUrl,
                hasFile: b.fileId != nil) {
                return exportMusicSkeletonHtml(url: rawUrl)
            }
        }
        // 卡链收紧判定单源在 core safe_http_only_
        // url（A6 下沉）：全集白名单再收紧仅
        // http(s)，相对引用/mailto 不成卡链。
        let url = safeHttpOnlyUrl(
            url: b.node["url"] as? String ?? "")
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
        let cover = safeImageUrl(url: mget("cover"))
        var card = "<span class=\"lkc-card\">"
        if !cover.isEmpty {
            card += "<span class=\"lkc-cover\">"
                + "<img class=\"lkc-cover-image\" "
                + "src=\"\(escapeAttr(text: cover))\" alt=\"\">"
                + "</span>"
        }
        card += "<span class=\"lkc-body\">"
            + "<span class=\"lkc-title\">"
            + escapeText(text: title) + "</span>"
        if !subtitle.isEmpty {
            card += "<span class=\"lkc-subtitle\">"
                + escapeText(text: subtitle) + "</span>"
        }
        card += "<span class=\"lkc-source\">"
            + "<span class=\"lkc-source-icon\">"
            + (isMusic ? "🎵" : "🔗") + "</span>"
        if !source.isEmpty {
            card += "<span class=\"lkc-source-dot\"></span>"
                + "<span class=\"lkc-source-text\">"
                + escapeText(text: source) + "</span>"
        }
        card += "</span></span>"
        let inner = url.isEmpty ? card
            : "<a class=\"lkc-link\" "
                + "href=\"\(escapeAttr(text: url))\" "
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
            let safe = safeHttpUrl(url: raw)
            if !safe.isEmpty {
                return "<div class=\"note-media note-video\">"
                    + "<video controls preload=\"metadata\" "
                    + "src=\"\(escapeAttr(text: safe))\"></video></div>"
            }
        }
        if let f = ctx.file(for: b) {
            return "<div class=\"note-media note-video\">"
                + "<video controls preload=\"metadata\" "
                + "src=\"\(f.dataURL)\"></video></div>"
        }
        return "<div class=\"media-placeholder\">"
            + escapeText(text: Lang.t("media.video_no_src"))
            + "</div>"
    }

    /// 列表（Web block_html 列表臂同构）：ol 的
    /// start>1 出 start 属性；项内容走行内渲染；
    /// 嵌套子列表递归入 li。
    static func listHTML(_ b: BlockState,
                         ctx: ExportContext) -> String {
        let attrs = b.node["attrs"] as? [String: Any]
        let items = b.itemStates.map { item in
            innerHtml(item)
                + (item.nestedList.map {
                    listHTML($0, ctx: ctx)
                } ?? "")
        }
        return exportListHtml(
            ordered: b.type == "numbered-list",
            start: Int64(attrs?["start"] as? Int ?? 1),
            items: items)
    }
}

// ── MD 解析树 → HTML（双态 MD 内容的导出面，
// audit_export_md_fidelity_20261205 根治 F1）──
// 双态 MD 内容的存储形态 = paragraph 块 + MD 源
// 文本，编辑页经 core 解析树呈现（MdBlockView）；
// 本渲染器与编辑页共用同一 FFI 解析点
// （mdParseJson）与同一行内派生（MdRender.runs →
// ExportInlines.html），节点形态逐项对
// MdBlockView：标题梯（h5/h6 的 13/11 由 .md-tree
// 作用域 CSS 承担、H1 下边线由 h1 规则承担）、代
// 码面、块公式、引用递归、标注变体面（自定义标
// 题经解析树保全——typed 臂的 calloutTitle 只回
// Lang 默认值、源形态反而更全）、列表（任务项 =
// 圆形勾选面，与 typed todo、编辑页 MdBlockView
// 同口径；任务项文本无完成态删除线——编辑页
// MdBlockView 同无）、表格、脚注、分隔线。两处
// 登记近似：① 折叠标注（folding）
// 导出恒展开——静态文档无开合交互、内容完整性
// 优先；② 标注图标为 SF 符号、无 Web 字形等价
// 物，与 Web 快照同缺。
enum ExportMdTree {
    /// MD 源段落判据（与编辑页 EditorModel.
    /// mdKind 同门同判据单点 hasAtomRun，F1：
    /// paragraph ∧ 无原子 run ∧ FFI mdClassify
    /// != "none"；旧判据缺原子门，含原子+字面
    /// MD 段走 MD 树、原子正文丢只剩 U+FFFC。
    /// 含原子恒回落 innerHtml 原子真面）。
    static func isMdSource(_ b: BlockState) -> Bool {
        b.type == "paragraph" && !b.hasAtomRun
            && mdClassify(text: b.text) != "none"
    }

    static func html(block b: BlockState,
                     ctx: ExportContext) -> String {
        let json = mdParseJson(text: b.text)
        let arr = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        return arr.map {
            node($0, ctx: ctx, nested: false)
        }.joined()
    }

    /// 解析树节点分发（形态与 MdBlockView.content
    /// 同集；未知节点编辑页出 EmptyView、本面出
    /// 空串，同为不呈现）。
    private static func node(_ raw: Any,
                             ctx: ExportContext,
                             nested: Bool) -> String {
        if let name = raw as? String {
            // 单元变体（serde 外部标签纯字符串）。
            return name == "Divider"
                ? exportDividerHtml(
                    noteClass: true, wrapped: !nested)
                : ""
        }
        guard let d = raw as? [String: Any],
              let k = d.keys.first, let v = d[k]
        else { return "" }
        let lv = v as? [String: Any] ?? [:]
        switch k {
        case "Heading":
            return exportHeadingHtml(
                level: Int64(lv["level"] as? Int ?? 2),
                cssClass: nested
                    ? "md-tree"
                    : "note-text note-heading md-tree",
                inner: segsHTML(
                    lv["segs"] as? [Any] ?? [], ctx: ctx))
        case "Para":
            let inner = segsHTML(
                lv["segs"] as? [Any] ?? [], ctx: ctx)
            if inner.isEmpty { return "" }
            return exportParagraphHtml(
                cssClass: nested
                    ? "md-para"
                    : "note-text note-paragraph",
                inner: inner)
        case "Code":
            return ExportBlocks.codeHtml(
                text: lv["code"] as? String ?? "",
                lang: lv["lang"] as? String)
        case "Math":
            let m = ExportMath.html(
                tex: lv["tex"] as? String ?? "",
                display: true)
            return nested ? m
                : "<div class=\"note-text\">\(m)</div>"
        case "Quote":
            let inner = (lv["blocks"] as? [Any] ?? [])
                .map { node($0, ctx: ctx, nested: true) }
                .joined()
            return exportQuoteHtml(
                inner: inner, wrapped: !nested)
        case "Callout":
            return calloutHTML(lv, ctx: ctx)
        case "List":
            return listHTML(lv, ctx: ctx)
        case "Table":
            return tableHTML(lv)
        case "Footnotes":
            return footnotesHTML(lv, ctx: ctx)
        default:
            return ""
        }
    }

    /// 段内分组（与 MdSegsView.groups 同规）：
    /// Image 段独立成图、display 公式独立成块、
    /// 余者聚成文本组经 MdRender.runs 派生。
    private static func segsHTML(_ segs: [Any],
                                 ctx: ExportContext)
        -> String {
        var out = ""
        var cur: [Any] = []
        func flush() {
            if !cur.isEmpty {
                out += ExportInlines.html(
                    runs: MdRender.runs(cur))
                cur = []
            }
        }
        for s in segs {
            if let d = s as? [String: Any],
               let img = d["Image"] as? [String: Any],
               let src = img["src"] as? String {
                flush()
                out += imageHTML(src: src, ctx: ctx)
            } else if let d = s as? [String: Any],
                      let mv = d["Math"] as? [String: Any],
                      mv["display"] as? Bool == true {
                flush()
                out += ExportMath.html(
                    tex: mv["tex"] as? String ?? "",
                    display: true)
            } else {
                cur.append(s)
            }
        }
        flush()
        return out
    }

    /// 解析树图片（编辑页 MdImageView 同面）：
    /// attachment:// 与裸 fileId 经上下文文件表
    /// 出 data: 内嵌、URL 经图片白名单直出、皆
    /// 无出占位——不留死引用（导出纪律）。
    private static func imageHTML(src: String,
                                  ctx: ExportContext)
        -> String {
        var fid = src
        if src.hasPrefix("attachment://") {
            fid = String(src.dropFirst(
                "attachment://".count))
        }
        if let f = ctx.files[fid] {
            return ExportBlocks.imgHTML(
                file: f, url: nil, cls: "md-image")
        }
        return ExportBlocks.imgHTML(
            file: nil, url: src, cls: "md-image")
    }

    /// 标注（解析树形）：变体集与 typed 臂同
    /// （五变体、越界回 note）；标题优先解析树
    /// 自定义值、空才回 Lang 默认（与 BlockState.
    /// calloutTitle 同键）；子块递归、恒展开。
    private static func calloutHTML(
        _ lv: [String: Any], ctx: ExportContext)
        -> String {
        let raw = (lv["style"] as? String ?? "note")
            .lowercased()
        let v = ["note", "tip", "warning",
                 "important", "caution"].contains(raw)
            ? raw : "note"
        var title = lv["title"] as? String ?? ""
        if title.isEmpty {
            title = Lang.t("callout.\(v)")
        } else if title.hasPrefix("md.callout.") {
            // core P3-3：默认标题以键给出，导出前查包
            // （自定义标题 / 未知类型原文不带前缀、直出）。
            title = Lang.t(title)
        }
        let inner = (lv["blocks"] as? [Any] ?? [])
            .map { node($0, ctx: ctx, nested: true) }
            .joined()
        return exportCalloutHtml(
            variant: v, title: title, inner: inner)
    }

    /// 列表（解析树形）：ordered/start 同 typed
    /// 臂；任务项（checked 在位）出圆形勾选面
    /// （与 MdBlockView / typed todo 同口径：
    /// --todo-d 圆 + 已选填充，勾叠圆上）；子块
    /// （sub）递归入 li。
    private static func listHTML(
        _ lv: [String: Any], ctx: ExportContext)
        -> String {
        let ordered = lv["ordered"] as? Bool ?? false
        let start = lv["start"] as? Int ?? 1
        let tag = ordered ? "ol" : "ul"
        var s = (ordered && start > 1)
            ? "<ol start=\"\(start)\">" : "<\(tag)>"
        for itemAny in lv["items"] as? [Any] ?? [] {
            let item = itemAny as? [String: Any] ?? [:]
            let body = segsHTML(
                item["segs"] as? [Any] ?? [], ctx: ctx)
                + (item["sub"] as? [Any] ?? [])
                    .map { node($0, ctx: ctx,
                                nested: true) }
                    .joined()
            if let checked = item["checked"] as? Bool {
                s += "<li class=\"md-task\">"
                    + "<span class=\"md-checkbox"
                    + (checked ? " is-checked" : "")
                    + "\" aria-hidden=\"true\">"
                    + (checked
                        ? "<span class=\"todo-check\">✓</span>"
                        : "")
                    + "</span><span class=\"md-task-body\">"
                    + body + "</span></li>"
            } else {
                s += "<li>" + body + "</li>"
            }
        }
        return s + "</\(tag)>"
    }

    /// 表格（编辑页 MdBlockView Table 同值）：
    /// 几何全出 T.mdTable* 经 --md-table-* 变量
    /// 由 .md-table 承担（th 13 粗正文色+
    /// fill-subtle、td 14、行高 1.75、pad
    /// 9×12、min 160/max 288、分隔线 1pt
    /// borderSoft、面圆角 18+0.5 边）；列对齐
    /// 按 align（0 左 / 1 中 / 2 右）inline。
    private static func tableHTML(
        _ lv: [String: Any]) -> String {
        func cells(_ arr: [Any]) -> [[Any]] {
            arr.map { $0 as? [Any] ?? [] }
        }
        let head = cells(lv["head"] as? [Any] ?? [])
        let rows = (lv["rows"] as? [Any] ?? [])
            .map { cells($0 as? [Any] ?? []) }
        let aligns = lv["align"] as? [Int] ?? []
        func align(_ ci: Int) -> String {
            switch aligns.indices.contains(ci)
                ? aligns[ci] : 0 {
            case 1: return "center"
            case 2: return "right"
            default: return "left"
            }
        }
        var s = "<div class=\"md-table-wrap\">"
            + "<table class=\"md-table\"><thead><tr>"
        for (ci, cell) in head.enumerated() {
            s += "<th style=\"text-align:"
                + align(ci) + "\">"
                + ExportInlines.html(
                    runs: MdRender.runs(cell))
                + "</th>"
        }
        s += "</tr></thead><tbody>"
        for row in rows {
            s += "<tr>"
            for (ci, cell) in row.enumerated() {
                s += "<td style=\"text-align:"
                    + align(ci) + "\">"
                    + ExportInlines.html(
                        runs: MdRender.runs(cell))
                    + "</td>"
            }
            s += "</tr>"
        }
        return s + "</tbody></table></div>"
    }

    /// 脚注（编辑页 MdBlockView Footnotes 同
    /// 形）：顶边线、序号标签按位序（与正文
    /// FootRef 的 number 同源）、子块递归、
    /// ref_ids 逐个出 ↩ 回链字形。
    private static func footnotesHTML(
        _ lv: [String: Any], ctx: ExportContext)
        -> String {
        var s = "<div class=\"md-footnotes\">"
        for (idx, itemAny) in
            (lv["items"] as? [Any] ?? []).enumerated() {
            let item = itemAny as? [String: Any] ?? [:]
            s += "<div class=\"md-fn\">"
                + "<span class=\"md-fn-num\">"
                + "\(idx + 1).</span>"
                + "<span class=\"md-fn-body\">"
                + (item["blocks"] as? [Any] ?? [])
                    .map { node($0, ctx: ctx,
                                nested: true) }
                    .joined()
                + "</span>"
            let refs = item["ref_ids"] as? [String] ?? []
            if !refs.isEmpty {
                s += " " + refs.map { _ in
                    "<span class=\"md-fn-back\">↩</span>"
                }.joined(separator: " ")
            }
            s += "</div>"
        }
        return s + "</div>"
    }
}

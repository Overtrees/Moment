// ── 桥导出探针（整链重写补红线第 9 条检测路，
// 审计 S5 收口）：export_probe 工具（read 级）
// ——合成全块型夹具经真实 BlockState 构造 → 真
// 链生成 MD/HTML（ExportContext 手工组装：文件
// 表以合成条目喂入、生成器与用户面同一份）→
// PdfMaker 实制 PDF，逐项断言回传。PDF 面除
// 字节数外另有内容级断言（PDFKit 文本层抽取、
// 首页渲染像素采样对账背景落值、CGPDF 图片对
// 象计数），红线第 9 条 PDF 面在此闭合。正文
// 片段另设视觉通道（首页渲染图 Vision OCR）与
// 文本层分立判读：0.9.106 装机实跑 pdf_text_
// body 三片段红、而同文档其余片段与图片对象
// 皆在——文本层缺失与视觉缺失是两个故障域，
// 单靠 doc.string 一红无法定分（量测完整性），
// 双通道同跑后由两红的组合定分。夹具正文不
// 出桥（只回检查名/判定/计数），不写库、不
// 动用户数据。
import Foundation
import PDFKit
import UIKit
import Vision

enum BridgeExportProbe {
    private static var retainedMaker: PdfMaker?
    static let pngDataURL =
        "data:image/png;base64,"
        + "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJ"
        + "AAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5E"
        + "rkJggg=="
    /// 背景夹具图的源色（采样合成期望的输入，
    /// 与 bgPngDataURL 的像素值同源单点）。
    private static let bgImgRGB: (CGFloat, CGFloat,
        CGFloat) = (0x1e / 255, 0x6f / 255, 1.0)

    static func run(
        completion: @escaping ([String: Any]) -> Void) {
        let ctx = makeContext(avatar: nil)
        let md = ExportMarkdown.document(ctx: ctx)
        let html = ExportHtml.document(ctx: ctx)
        var checks: [[String: Any]] = []
        func ck(_ name: String, _ pass: Bool,
                _ detail: String = "") {
            checks.append(["name": name, "pass": pass,
                           "detail": detail])
        }
        // ── HTML 面 ──
        ck("html_chrome_header",
           html.contains("moment-export-header"))
        ck("html_chrome_avatar_dino",
           html.contains("moment-export-avatar-fallback"))
        ck("html_chrome_title_pill",
           html.contains("moment-export-title-pill")
               && html.contains("note-title"))
        ck("html_chrome_meta",
           html.contains("moment-export-meta"))
        ck("html_chrome_buttons",
           html.contains("moment-export-back")
               && html.contains("moment-export-more"))
        ck("html_theme_mode",
           html.contains("data-export-theme=\"\(ctx.dark ? "dark" : "light")\""))
        ck("html_no_dead_ref",
           !html.contains("attachment://"))
        ck("html_bg_color",
           html.contains("background-color:"))
        ck("html_heading_levels",
           html.contains("<h1>") && html.contains("<h3>"))
        ck("html_inline_marks",
           html.contains("<b>") || html.contains("<strong>"))
        ck("html_highlight",
           html.contains("<mark class=\"moment-highlight\">"))
        ck("html_sup_sub",
           html.contains("<sup>") && html.contains("<sub>"))
        ck("html_math",
           html.contains("math-inline")
               || html.contains("math-source"),
           html.contains("math-inline") ? "svg" : "source-fallback")
        ck("html_math_display",
           html.contains("math-display")
               || html.contains("math-source"))
        ck("html_code_pre",
           html.contains("<pre><code>"))
        ck("html_todo",
           html.contains("todo-checkbox"))
        ck("html_callout",
           html.contains("note-callout")
               && html.contains("--callout-warning-bg"))
        ck("html_list_start",
           html.contains("<ol start=\"3\">"))
        ck("html_list_nested",
           html.contains("<ul>") && html.contains("<li>"))
        ck("html_gallery_grid",
           html.contains("gallery-grid"))
        ck("html_img_embedded",
           html.contains("data:image/png;base64,"))
        ck("html_link_card",
           html.contains("lkc-title")
               && html.contains("lkc-source"))
        ck("html_music_card",
           html.contains("note-music-card"))
        ck("html_attachment_card",
           html.contains("attachment-card")
               && html.contains("download="))
        ck("html_video",
           html.contains("<video"))
        ck("html_font_vars",
           html.contains("--font-body:"))
        ck("html_weight_two_grade",
           !html.contains("font-weight:500")
               && !html.contains("font-weight:600"))
        // meta 落位（fix_export_html_style_20261203）：
        // 编辑页真形态 = meta 在胶囊内标题之下；
        // 胶囊外兄弟行形态（初版照 Web 兜底页眉）
        // 即红。
        ck("html_meta_inside_pill",
           metaInsidePill(html))
        // 行距等效值：文档钉入的 --line-body 须与
        // 当场按编辑页字体量得的等效 CSS 值一致
        // （lineHeightMultiple × lineHeight /
        // pointSize），防名义值直写回潮。
        let expectedLine = Double(
            Marks.dynFont(size: 16).lineHeight
                / 16 * 1.75)
        var lineOK = false
        if let r = html.range(of: "--line-body:") {
            let num = html[r.upperBound...]
                .prefix(while: {
                    $0.isNumber || $0 == "."
                })
            if let v = Double(String(num)) {
                lineOK = abs(v - expectedLine) < 0.01
            }
        }
        ck("html_line_body", lineOK,
           "expected="
               + String(format: "%.3f", expectedLine))
        // 段距：段落块下距规则在位（初版 .note-
        // paragraph 零规则、段落全贴死）。
        ck("html_para_margin",
           html.contains(
               ".note-paragraph{margin:0 0 .65em}"))
        // 正文字重钉入（两档）：变量在位、值域
        // {400,700} 由 html_weight_two_grade 与
        // EX217-7 普查共守。
        ck("html_weight_body_var",
           html.contains("--font-weight-body:"))
        // 自定义头像面（第二组装：头像 data URL
        // 入上下文 → 页眉出 img、不出恐龙）。
        let ctxAv = makeContext(avatar: pngDataURL)
        let htmlAv = ExportHtml.document(ctx: ctxAv)
        ck("html_chrome_avatar_custom",
           htmlAv.contains("alt=\"avatar\"")
               && !bodyMarkup(htmlAv).contains(
                   "moment-export-avatar-fallback"))
        // 双栏面（第三组装：columns 在位 → 真双
        // 栏容器；单栏组装恒无）。
        let half = ctx.blocks.count / 2
        let ctxCols = ExportContext(
            title: ctx.title, displayTitle: ctx.displayTitle,
            subtitle: ctx.subtitle,
            avatarDataURL: ctx.avatarDataURL,
            dark: ctx.dark, pageBgCSS: ctx.pageBgCSS,
            bgImageDataURL: ctx.bgImageDataURL,
            bgVeilCSS: ctx.bgVeilCSS,
            bgVeilAlpha: ctx.bgVeilAlpha,
            columns: [Array(ctx.blocks[..<half]),
                      Array(ctx.blocks[half...])],
            blocks: ctx.blocks, files: ctx.files,
            fileNames: ctx.fileNames,
            missingFiles: ctx.missingFiles,
            langCode: ctx.langCode)
        ck("html_columns",
           bodyMarkup(ExportHtml.document(ctx: ctxCols))
               .contains("export-columns")
               && !bodyMarkup(html)
                   .contains("export-columns"))
        // 背景图面（第四组装：bgImage 入上下文 →
        // 背景层 + 面纱在位）。
        let ctxBg = ExportContext(
            title: ctx.title, displayTitle: ctx.displayTitle,
            subtitle: ctx.subtitle,
            avatarDataURL: nil, dark: ctx.dark,
            pageBgCSS: ctx.pageBgCSS,
            bgImageDataURL: pngDataURL,
            bgVeilCSS: ctx.bgVeilCSS, bgVeilAlpha: 0.4,
            columns: nil, blocks: ctx.blocks,
            files: ctx.files, fileNames: ctx.fileNames,
            missingFiles: ctx.missingFiles,
            langCode: ctx.langCode)
        ck("html_bg_image_layer",
           ExportHtml.document(ctx: ctxBg)
               .contains("export-bg"))
        // ── MD 面 ──
        ck("md_title", md.hasPrefix("# 探针标题"))
        // MD 无 meta 属格式形态（Web memo_to_
        // markdown 同式：# 标题 + 块、无副行）——
        // 锁定缺失为设计、防误补。
        ck("md_meta_absent_by_design",
           !md.contains(ctx.subtitle))
        ck("md_heading_levels",
           md.contains("\n# 一级题") && md.contains("\n### 三级题"))
        ck("md_inline_marks",
           md.contains("**粗**") && md.contains("*斜*")
               && md.contains("~~删~~"))
        ck("md_highlight", md.contains("==高亮=="))
        ck("md_todo", md.contains("- [x]") && md.contains("- [ ]"))
        ck("md_callout", md.contains("> [!WARNING]"))
        ck("md_code_fence",
           md.contains("````\n含 ``` 围栏"))
        ck("md_list_start", md.contains("\n3. 甲项"))
        ck("md_list_nested", md.contains("\n  - 子项"))
        ck("md_img_embedded",
           md.contains("](data:image/png;base64,"))
        ck("md_no_dead_ref", !md.contains("attachment://"))
        ck("md_imgtext_caption",
           md.contains(Lang.t("export.itc_caption_prefix")))
        ck("md_attachment", md.contains("📎 报告.pdf"))
        ck("md_link_card",
           md.contains("[示例站](https://example.com)"))
        ck("md_math_kept", md.contains("$x^2$"))
        // ── PDF 面（实制；PdfMaker 须自持到回调
        // ——静态位保留、完成即清） ──
        // 二分对照矩阵（2026-12-04 组版追加）：
        // 短夹具正文三片段（一级题/引言/图文说明）
        // 文本层独缺、八轴普查全轴证伪——同文档
        // 同趟注入八个对照控件（各变一轴：元素/
        // 规格/包裹/嵌套），pdf_text_controls 回
        // 缺失集作二分判读（量测跑首跑不定分、
        // 判读后锁期望集）。注入只及 PDF 制面、
        // HTML/MD 断言面仍取原文档。
        let pdfHtml = injectingControls(html)
        let maker = PdfMaker()
        retainedMaker = maker
        var finished = false
        let finish: ([String: Any]) -> Void = { payload in
            guard !finished else { return }
            finished = true
            retainedMaker = nil
            completion(payload)
        }
        // 渲染几何读数（2026-12-04 可观测性升
        // 级）：格式化器页数/落定拍数经 PdfMaker
        // 回调收集、页高由检查面自 PDFDocument
        // 读回——进 payload 顶层（非检查项），分
        // 页几何判别在探针单趟内自足、不再另查
        // Diag。
        var renderInfo: [String: Int] = [:]
        var renderInfoLong: [String: Int] = [:]
        func payload(pdfBytes: Int) -> [String: Any] {
            ck("pdf_made", pdfBytes > 1000,
               "bytes=\(pdfBytes)")
            let failed = checks.filter {
                ($0["pass"] as? Bool) == false
            }
            DiagLog.shared.log(
                failed.isEmpty ? .info : .error,
                "EXPORT probe checks=\(checks.count) "
                    + "failed=\(failed.count)")
            var out: [String: Any] = [
                "checks": checks,
                "passed": checks.count - failed.count,
                "failed": failed.count,
                "mdBytes": md.utf8.count,
                "htmlBytes": html.utf8.count,
                "pdfBytes": pdfBytes,
            ]
            out["renderInfo"] = renderInfo
            out["renderInfoLong"] = renderInfoLong
            return out
        }
        // 内容级检查只跑一次（实制完成与超时兜底
        // 两路共用此守卫，先到者落检查、后到者只
        // 走 finish 守卫）。
        var pdfChecked = false
        let runPdfChecks: (Data?) -> Void = { data in
            guard !pdfChecked else { return }
            pdfChecked = true
            pdfContentChecks(data: data, ctx: ctx, ck: ck)
        }
        var longChecked = false
        let runLongPdfChecks: (Data?) -> Void = { data in
            guard !longChecked else { return }
            longChecked = true
            pdfLongContentChecks(data: data,
                pageBgCSS: ctx.pageBgCSS, ck: ck)
        }
        var bgTallChecked = false
        let ctxBgTall = makeBgTallContext()
        let runBgTallChecks: (Data?) -> Void = { data in
            guard !bgTallChecked else { return }
            bgTallChecked = true
            pdfBgTallContentChecks(data: data,
                ctx: ctxBgTall, ck: ck)
        }
        maker.onRenderInfo = { pages, ticks in
            renderInfo = ["formatterPages": pages,
                          "settleTicks": ticks]
        }
        DispatchQueue.main.async {
            maker.make(html: pdfHtml,
                       fileName: "export-probe.pdf") { url in
                let data = url.flatMap {
                    try? Data(contentsOf: $0)
                }
                runPdfChecks(data)
                // 长文档面串行续制（2026-12-04 补
                // 面）：短夹具布局在导航完成前已落
                // 定、从未覆盖尺寸落定竞态——长篇
                // 导出装机实报命中 empty content
                // size。同趟第二制以长夹具走同一
                // PdfMaker 链，落定等待与长纸面同
                // 被覆盖，检查落 pdf_long_* 三项。
                let longMaker = PdfMaker()
                retainedMaker = longMaker
                longMaker.onRenderInfo = { pages, ticks in
                    renderInfoLong = ["formatterPages": pages,
                                      "settleTicks": ticks]
                }
                let longHtml = ExportHtml.document(
                    ctx: makeLongContext())
                longMaker.make(html: longHtml,
                    fileName: "export-probe-long.pdf") {
                    lurl in
                    let ldata = lurl.flatMap {
                        try? Data(contentsOf: $0)
                    }
                    runLongPdfChecks(ldata)
                    // 背景覆盖面串行续制（fix_pdf_
                    // bg_fullpage）：背景图 + 高内容
                    // 夹具走同一 PdfMaker 链——旧形
                    // 态下背景层只盖首段高度、右缘
                    // 留平色窄边（0.9.113 真机实
                    // 报），pdf_bgimg_* 以页底与右
                    // 缘像素采样断言全页覆盖；无背
                    // 景的长夹具同趟作负对照。
                    let bgMaker = PdfMaker()
                    retainedMaker = bgMaker
                    let bgHtml = ExportHtml.document(
                        ctx: ctxBgTall)
                    bgMaker.make(html: bgHtml,
                        fileName: "export-probe-bg.pdf") {
                        burl in
                        let bdata = burl.flatMap {
                            try? Data(contentsOf: $0)
                        }
                        runBgTallChecks(bdata)
                        finish(payload(
                            pdfBytes: data?.count ?? 0))
                    }
                }
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 40) {
            runPdfChecks(nil)
            runLongPdfChecks(nil)
            runBgTallChecks(nil)
            finish(payload(pdfBytes: 0))
        }
    }

    // ── 正文标记段（否定断言面收口）──
    // 导出文档恒内联 ExportTheme.css 于 <head>，
    // 类名选择器在样式表段恒在位——「某标记不
    // 出现」类否定断言若对整文档取面永假（0.9.105
    // 装机实测 html_chrome_avatar_custom /
    // html_columns 两红定性）。否定面收口至
    // <body 起的正文标记段：样式表段不入断言面，
    // 判据意图（兜底头像/双栏容器在标记中缺失）
    // 不变。
    private static func bodyMarkup(
        _ doc: String) -> String {
        guard let r = doc.range(of: "<body")
        else { return doc }
        return String(doc[r.lowerBound...])
    }

    // ── meta 落位判据 ──
    // 胶囊开标签与 meta 之间只许标题元素（</h1>
    // > 在位、无 </div> 闭合胶囊）——胶囊外兄
    // 弟行形态在 meta 前必有胶囊的 </div>，据此
    // 判别；meta 另须在更多钮之前（坞内序）。
    private static func metaInsidePill(
        _ doc: String) -> Bool {
        let body = bodyMarkup(doc)
        guard let pill = body.range(
                of: "moment-export-title-pill"),
              let meta = body.range(
                of: "moment-export-meta"),
              let more = body.range(
                of: "moment-export-more")
        else { return false }
        let seg = body[pill.upperBound..<meta.lowerBound]
        return seg.contains("</h1>")
            && !seg.contains("</div>")
            && meta.lowerBound < more.lowerBound
    }

    // ── PDF 内容级断言 ──
    // 文本层（PDFKit）：页数、标题与正文关键片段
    // 在位；视觉面（Vision OCR，同批补）：首页渲
    // 染图识别正文片段，与文本层分立——两面组合
    // 定分「没画出来」（双红，生成/绘制侧缺陷）
    // 与「画了但文本层无此段」（仅文本层红，PDF
    // 文本保真缺陷）；呈现面：首页渲染像素采样
    // 取众数色对账 ctx.pageBgCSS 落值；图片面：
    // CGPDF 页资源 XObject 中 Subtype=Image 计
    // 数（Form 递归）。无 PDF 数据时六项全落
    // no-pdf 红（与 pdf_made 红同向、不掩盖）。
    private static let pdfFragments = ["一级题", "三级题",
        "引言", "已办", "图文说明", "示例站"]

    // ── 二分对照矩阵（(b) 三缺定因，fix_pdf_
    // longdoc_settle §3.2）──
    // 八控件与原三缺同文档同趟、各变一轴：甲 =
    // h1 规格（28px/700）落 p 元素；乙 = h3 承
    // 28px；丙 = h1 落 20px；丁 = blockquote 落
    // 正文 16px；戊 = 裸 div 正文规格；己 = 卡
    // 外 figure>figcaption（脱 img-text-card 包
    // 裹）；庚 = 卡外 span.itc-text（脱 figure
    // 包裹）；辛 = blockquote 内嵌 span（引言的
    // 直文本改嵌套）。判读分流：缺随元素走 →
    // 生成侧标记面；随规格走 → 样式面；控件全
    // 在唯原三段缺 → 块构成/顺序面；控件与原
    // 三段同型缺 → 格式化器内在行为（升级自绘
    // 案待裁）。首跑作量测跑：pdf_text_controls
    // 的 detail 回缺失集供判读、本检查暂以「全
    // 在」为绿（判读后把期望集锁为正式断言）。
    private static let pdfControlTexts = ["对照甲",
        "对照乙", "对照丙", "对照丁", "对照戊",
        "对照己", "对照庚", "对照辛"]

    private static func controlsMarkup() -> String {
        "<p style=\"font-size:28px;font-weight:700\">"
            + "对照甲</p>"
            + "<h3 style=\"font-size:28px\">对照乙</h3>"
            + "<h1 style=\"font-size:20px\">对照丙</h1>"
            + "<blockquote style=\"font-size:16px\">"
            + "对照丁</blockquote>"
            + "<div>对照戊</div>"
            + "<figure><figcaption>对照己"
            + "</figcaption></figure>"
            + "<span class=\"itc-text\">对照庚</span>"
            + "<blockquote><span>对照辛</span>"
            + "</blockquote>"
    }

    // 注入单点：控件置于 shell 内、editor-body
    // 之后（与正文同绘画流、类样式同源）；无
    // </main> 锚则原样返回——控件缺位会由
    // pdf_text_controls 全缺红显形、不掩盖。
    private static func injectingControls(
        _ doc: String) -> String {
        guard let anchor = doc.range(
            of: "</main>", options: .backwards)
        else { return doc }
        return doc.replacingCharacters(
            in: anchor.lowerBound..<anchor.lowerBound,
            with: controlsMarkup())
    }

    private static func pdfContentChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            for name in ["pdf_pages", "pdf_text_title",
                         "pdf_text_body", "pdf_visual_body",
                         "pdf_bg_color", "pdf_images",
                         "pdf_text_controls"] {
                ck(name, false, "no-pdf")
            }
            return
        }
        let pageH = doc.page(at: 0)?.bounds(
            for: .mediaBox).height ?? 0
        ck("pdf_pages", doc.pageCount >= 1,
           "pages=\(doc.pageCount) pageH="
               + "\(Int(pageH.rounded()))")
        let text = doc.string ?? ""
        ck("pdf_text_title",
           text.contains(ctx.displayTitle),
           "chars=\(text.count)")
        let fragments = pdfFragments
        let missing = fragments.filter {
            !text.contains($0)
        }
        ck("pdf_text_body", missing.isEmpty,
           missing.isEmpty
               ? "fragments=\(fragments.count)"
               : "missing="
                   + missing.joined(separator: ","))
        // 二分对照读数（量测跑）：缺失集经
        // detail 回桥侧判读、Diag 只记计数（夹
        // 具正文不入 Diag 的既有口径）。
        let controlMissing = pdfControlTexts.filter {
            !text.contains($0)
        }
        ck("pdf_text_controls", controlMissing.isEmpty,
           controlMissing.isEmpty
               ? "controls=\(pdfControlTexts.count)"
               : "missing="
                   + controlMissing.joined(
                       separator: ","))
        let visual = pdfVisualMissing(doc: doc,
                                      fragments: fragments)
        if let visual {
            ck("pdf_visual_body", visual.isEmpty,
               visual.isEmpty
                   ? "fragments=\(fragments.count)"
                   : "missing="
                       + visual.joined(separator: ","))
        } else {
            ck("pdf_visual_body", false, "ocr-failed")
        }
        // 双通道定分记行（红线第 9 条决策点）：只
        // 记计数——文本层缺 n 段 / 视觉缺 m 段的组
        // 合即断点读数，夹具正文不入 Diag。
        DiagLog.shared.log(
            missing.isEmpty && (visual?.isEmpty ?? false)
                ? .info : .error,
            "EXPORT pdf layers textMissing=\(missing.count) "
                + "visualMissing=\(visual?.count ?? -1) "
                + "controlsMissing=\(controlMissing.count)")
        pdfBgCheck(doc: doc, ctx: ctx, ck: ck)
        let images = pdfImageCount(data: data)
        ck("pdf_images", images >= 1, "images=\(images)")
    }

    // ── PDF 长文档面断言 ──
    // 长夹具第二制的三项：制成（字节量级）、单
    // 页形态（输出页数恰 1——长纸面一页成文的
    // 形态锁）、尾部落盘（尾块 todo 文本入文本
    // 层：todo 文本在短夹具已证可抽，此处只判
    // 「长文档尾部内容真进了产物」、不与正文
    // 文本层保真面（pdf_text_body）混账）。无
    // PDF 数据时三项全落 no-pdf 红（与短面同
    // 式、不掩盖）。
    private static func pdfLongContentChecks(
        data: Data?, pageBgCSS: String,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            for name in ["pdf_long_made",
                         "pdf_long_pages",
                         "pdf_long_tail",
                         "pdf_long_end",
                         "pdf_bgimg_absent_control"] {
                ck(name, false, "no-pdf")
            }
            return
        }
        ck("pdf_long_made", data.count > 1000,
           "bytes=\(data.count)")
        let longPageH = doc.page(at: 0)?.bounds(
            for: .mediaBox).height ?? 0
        ck("pdf_long_pages", doc.pageCount == 1,
           "pages=\(doc.pageCount) pageH="
               + "\(Int(longPageH.rounded()))")
        let text = doc.string ?? ""
        ck("pdf_long_tail", text.contains("长篇尾标"),
           "chars=\(text.count)")
        // 末块锚点（2026-12-04 判别升级）：尾
        // todo 后还有末块 link-card（示例站，短
        // 面已证可抽）——尾/末在缺组合直接分流
        // 尾部截断（两缺）与单块深位丢失（尾缺
        // 末在），不靠 chars 总数推算。
        ck("pdf_long_end", text.contains("示例站"),
           "chars=\(text.count)")
        // 背景覆盖负对照（fix_pdf_bg_fullpage）：
        // 本夹具无背景图——页底采样须为页底色本
        // 色、且不得呈背景合成色（采样器可分性与
        // 「无图不误判覆盖」同证）。期望合成色按
        // 背景夹具同式（图色 ×0.65 + 面纱色
        // ×0.35、面纱色 = 页底根色）在此重构。
        guard let pageBg = parseCSSColor(pageBgCSS)
        else {
            ck("pdf_bgimg_absent_control", false,
               "no-expect")
            return
        }
        let rows: [Double] = [0.90, 0.94, 0.98]
        let cols: [Double] = (0..<12).map {
            0.04 + 0.92 * Double($0) / 11
        }
        let points = rows.flatMap { y in
            cols.map { x in (x, y) }
        }
        let flat = matchRatio(doc: doc, expect: pageBg,
            tol: 0.10, points: points)
        let comp = compositeExpect(veil: pageBg,
                                   alpha: 0.35)
        let tinted = matchRatio(doc: doc, expect: comp,
            tol: 0.10, points: points)
        if let flat, let tinted {
            ck("pdf_bgimg_absent_control",
               flat.0 * 20 >= flat.1 * 13
                   && tinted.0 * 20 <= tinted.1 * 7,
               "flat=\(flat.0)/\(flat.1) tinted="
                   + "\(tinted.0)/\(tinted.1)")
        } else {
            ck("pdf_bgimg_absent_control", false,
               "no-render")
        }
    }

    // ── PDF 背景覆盖面断言（fix_pdf_bg_fullpage）──
    // 背景图 + 高内容夹具第三制：制成/单页 + 页
    // 底三行与右缘一列的像素采样对账合成期望色
    // （图色 ×(1−veil) + 面纱色 ×veil，输入全取
    // 夹具上下文落值）。采样点取 5×5  patch 均
    // 值（字形笔画稀释）、逐点容差 0.10、行列多
    // 数（≥65%）判覆盖——旧形态（fixed 层只盖
    // 首段 + 右缘窄边）下页底/右缘采样恒落在平
    // 色底上、两项必红；修复后背景层贴页面包装
    // 层全幅全高、采样全中。无 PDF 数据时三项
    // 全落 no-pdf 红（不掩盖）。
    private static func pdfBgTallContentChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            for name in ["pdf_bgimg_made",
                         "pdf_bgimg_cover_bottom",
                         "pdf_bgimg_cover_right"] {
                ck(name, false, "no-pdf")
            }
            return
        }
        ck("pdf_bgimg_made",
           data.count > 1000 && doc.pageCount == 1,
           "bytes=\(data.count) pages=\(doc.pageCount)")
        guard let veil = parseCSSColor(ctx.bgVeilCSS)
        else {
            ck("pdf_bgimg_cover_bottom", false,
               "no-expect")
            ck("pdf_bgimg_cover_right", false,
               "no-expect")
            return
        }
        let expect = compositeExpect(veil: veil,
            alpha: ctx.bgVeilAlpha)
        let rows: [Double] = [0.90, 0.94, 0.98]
        let cols: [Double] = (0..<12).map {
            0.04 + 0.92 * Double($0) / 11
        }
        let bottom = matchRatio(doc: doc,
            expect: expect, tol: 0.10,
            points: rows.flatMap { y in
                cols.map { x in (x, y) }
            })
        let right = matchRatio(doc: doc,
            expect: expect, tol: 0.10,
            points: (0..<12).map { i in
                (0.985, 0.15 + 0.80 * Double(i) / 11)
            })
        // 覆盖判读记行（红线第 9 条）：命中比即断
        // 点读数——底/右两面哪面未覆盖靠此分流。
        DiagLog.shared.log(
            (bottom?.0 ?? 0) * 20 >= (bottom?.1 ?? 1) * 13
                && (right?.0 ?? 0) * 20
                    >= (right?.1 ?? 1) * 13
                ? .info : .error,
            "EXPORT pdf bgcover bottom="
                + "\(bottom?.0 ?? -1)/\(bottom?.1 ?? 0)"
                + " right="
                + "\(right?.0 ?? -1)/\(right?.1 ?? 0)")
        if let bottom {
            ck("pdf_bgimg_cover_bottom",
               bottom.0 * 20 >= bottom.1 * 13,
               "match=\(bottom.0)/\(bottom.1)")
        } else {
            ck("pdf_bgimg_cover_bottom", false,
               "no-render")
        }
        if let right {
            ck("pdf_bgimg_cover_right",
               right.0 * 20 >= right.1 * 13,
               "match=\(right.0)/\(right.1)")
        } else {
            ck("pdf_bgimg_cover_right", false,
               "no-render")
        }
    }

    /// 背景合成期望色：图色 ×(1−alpha) + 面纱
    /// 色 ×alpha（探针夹具图为纯色、合成恒定，
    /// 与生成面 veil 匀色层同式）。
    private static func compositeExpect(
        veil: (CGFloat, CGFloat, CGFloat),
        alpha: Double)
        -> (CGFloat, CGFloat, CGFloat) {
        let a = CGFloat(alpha)
        return (bgImgRGB.0 * (1 - a) + veil.0 * a,
                bgImgRGB.1 * (1 - a) + veil.1 * a,
                bgImgRGB.2 * (1 - a) + veil.2 * a)
    }

    /// 采样命中比：首页按媒体框渲染、逐点取
    /// 5×5 patch 均值与期望色逐通道比（容差
    /// tol），回 (命中数, 总点数)；渲染失败回
    /// nil（消费面落 no-render 红、不冒充未覆
    /// 盖）。
    private static func matchRatio(
        doc: PDFDocument,
        expect: (CGFloat, CGFloat, CGFloat),
        tol: CGFloat,
        points: [(Double, Double)]) -> (Int, Int)? {
        guard let page = doc.page(at: 0) else {
            return nil
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size, for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img) else {
            return nil
        }
        var matched = 0
        for (fx, fy) in points {
            guard let s = patchSample(px, w, h,
                                      fx: fx, fy: fy)
            else { continue }
            if abs(s.0 - expect.0) <= tol
                && abs(s.1 - expect.1) <= tol
                && abs(s.2 - expect.2) <= tol {
                matched += 1
            }
        }
        return (matched, points.count)
    }

    /// 单点采样（5×5 patch 均值、归一 0…1）：
    /// 背景为匀色面、字形笔画在 patch 内被稀
    /// 释，采样值仍以背景合成色为主分量。
    private static func patchSample(
        _ px: [UInt8], _ w: Int, _ h: Int,
        fx: Double, fy: Double)
        -> (CGFloat, CGFloat, CGFloat)? {
        let cx = min(w - 1, max(0,
            Int(fx * Double(w))))
        let cy = min(h - 1, max(0,
            Int(fy * Double(h))))
        var r = 0, g = 0, b = 0, n = 0
        for dy in -2...2 {
            for dx in -2...2 {
                let x = cx + dx, y = cy + dy
                guard x >= 0, y >= 0, x < w, y < h
                else { continue }
                let off = (y * w + x) * 4
                r += Int(px[off])
                g += Int(px[off + 1])
                b += Int(px[off + 2])
                n += 1
            }
        }
        guard n > 0 else { return nil }
        return (CGFloat(r) / CGFloat(n) / 255,
                CGFloat(g) / CGFloat(n) / 255,
                CGFloat(b) / CGFloat(n) / 255)
    }

    // ── PDF 视觉通道（Vision OCR）──
    // 首页按媒体框渲染（长边钳 3600px）后识别全
    // 文、归一去空白逐片段判在位；只认「画出来
    // 了没有」，与文本层抽取互不替代。回 nil =
    // 渲染/识别本身失败（消费面落 ocr-failed
    // 红，不冒充视觉缺失）。2026-12-04 判别升
    // 级：整页 + 上下半页三趟取并集——整页长图
    // 被识别器内部分辨率钳制时小字/孤立行易整
    // 段漏识（已办两轮整页恒缺、文本层恒在，即
    // 此型假缺），半页趟像素密度翻倍、仍缺才向
    // 「真未画」加权。
    private static func pdfVisualMissing(
        doc: PDFDocument,
        fragments: [String]) -> [String]? {
        guard let page = doc.page(at: 0) else {
            return nil
        }
        let bounds = page.bounds(for: .mediaBox)
        let longSide = max(bounds.width, bounds.height)
        guard longSide > 0 else { return nil }
        let scale = min(2.0, 3600.0 / longSide)
        let size = CGSize(width: bounds.width * scale,
                          height: bounds.height * scale)
        let img = page.thumbnail(of: size, for: .mediaBox)
        guard let cg = img.cgImage else { return nil }
        var images = [cg]
        let half = cg.height / 2
        if half > 0 {
            let rects = [CGRect(x: 0, y: 0,
                                width: cg.width, height: half),
                         CGRect(x: 0, y: half,
                                width: cg.width,
                                height: cg.height - half)]
            images += rects.compactMap { cg.cropping(to: $0) }
        }
        var flat = ""
        var anyRun = false
        for image in images {
            if let text = ocrText(image) {
                anyRun = true
                flat += text
            }
        }
        guard anyRun else { return nil }
        return fragments.filter { !flat.contains($0) }
    }

    /// 单图 OCR（去空白归一回全文）；识别失败回
    /// nil，与「识别成功但无此片段」分立。
    private static func ocrText(
        _ cg: CGImage) -> String? {
        let req = VNRecognizeTextRequest()
        req.recognitionLevel = .accurate
        req.usesLanguageCorrection = false
        req.recognitionLanguages = ["zh-Hans", "en-US"]
        let handler = VNImageRequestHandler(
            cgImage: cg, options: [:])
        do {
            try handler.perform([req])
        } catch {
            return nil
        }
        guard let results = req.results else {
            return nil
        }
        let joined = results.compactMap {
            $0.topCandidates(1).first?.string
        }.joined(separator: "\n")
        return joined.filter {
            !$0.isWhitespace && !$0.isNewline
        }
    }

    // 首页渲染采样：24×32 网格取样、按 1/16 量
    // 化分桶取众数色（正文/卡面为少数面、页底应
    // 占采样多数），桶中心与期望色逐通道比（容
    // 差 0.09：桶宽 1/16≈0.0625 + 渲染色管偏
    // 移）。期望色自 ctx.pageBgCSS 解析（生成器
    // 落值本体，非探针自算）。
    private static func pdfBgCheck(
        doc: PDFDocument, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let expect = parseCSSColor(ctx.pageBgCSS)
        else {
            ck("pdf_bg_color", false, "no-expect")
            return
        }
        guard let page = doc.page(at: 0) else {
            ck("pdf_bg_color", false, "no-page")
            return
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size, for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img) else {
            ck("pdf_bg_color", false, "no-render")
            return
        }
        var hist: [Int: Int] = [:]
        let gx = 24, gy = 32
        for iy in 0..<gy {
            for ix in 0..<gx {
                let x = (ix * 2 + 1) * w / (gx * 2)
                let y = (iy * 2 + 1) * h / (gy * 2)
                let off = (y * w + x) * 4
                let key = (Int(px[off]) / 16) << 16
                    | (Int(px[off + 1]) / 16) << 8
                    | (Int(px[off + 2]) / 16)
                hist[key, default: 0] += 1
            }
        }
        guard let top = hist.max(by: {
            $0.value < $1.value
        }) else {
            ck("pdf_bg_color", false, "no-samples")
            return
        }
        func bucketRGB(_ key: Int)
            -> (CGFloat, CGFloat, CGFloat) {
            ((CGFloat((key >> 16) & 0xff) + 0.5) / 16,
             (CGFloat((key >> 8) & 0xff) + 0.5) / 16,
             (CGFloat(key & 0xff) + 0.5) / 16)
        }
        let sample = bucketRGB(top.key)
        let tol: CGFloat = 0.09
        let ok = abs(sample.0 - expect.0) <= tol
            && abs(sample.1 - expect.1) <= tol
            && abs(sample.2 - expect.2) <= tol
        // 前三桶回读（2026-12-04 判别升级）：只
        // 回众数时「半页白+半页底色」与「全页未
        // 画」不可分——次桶色/份额即分流证据。
        let top3 = hist.sorted { $0.value > $1.value }
            .prefix(3).map {
                "#\(hexString(bucketRGB($0.key)))"
                    + ":\($0.value)"
            }.joined(separator: ",")
        ck("pdf_bg_color", ok,
           "mode=#\(hexString(sample)) expect="
               + "\(ctx.pageBgCSS) share="
               + "\(top.value)/\(gx * gy) top3=\(top3)")
    }

    private static func rgbaPixels(
        _ img: UIImage) -> (Int, Int, [UInt8])? {
        guard let cg = img.cgImage else { return nil }
        let w = cg.width, h = cg.height
        guard w > 0, h > 0 else { return nil }
        var px = [UInt8](repeating: 0,
                         count: w * h * 4)
        let drawn = px.withUnsafeMutableBytes {
            raw -> Bool in
            guard let base = raw.baseAddress,
                  let cctx = CGContext(
                      data: base, width: w, height: h,
                      bitsPerComponent: 8,
                      bytesPerRow: w * 4,
                      space: CGColorSpaceCreateDeviceRGB(),
                      bitmapInfo:
                          CGImageAlphaInfo
                              .premultipliedLast.rawValue)
            else { return false }
            cctx.draw(cg, in: CGRect(x: 0, y: 0,
                                     width: w,
                                     height: h))
            return true
        }
        return drawn ? (w, h, px) : nil
    }

    // cssColor 出口形态两支：#rrggbb（不透明）与
    // rgba(r,g,b,a)（透明）——取前三通道。
    private static func parseCSSColor(
        _ css: String)
        -> (CGFloat, CGFloat, CGFloat)? {
        let s = css.trimmingCharacters(
            in: .whitespaces)
        if s.hasPrefix("#"), s.count == 7 {
            guard let v = Int(s.dropFirst(), radix: 16)
            else { return nil }
            return (CGFloat((v >> 16) & 0xff) / 255,
                    CGFloat((v >> 8) & 0xff) / 255,
                    CGFloat(v & 0xff) / 255)
        }
        let nums = s.filter {
            "0123456789,".contains($0)
        }.split(separator: ",").compactMap {
            Int($0)
        }
        guard nums.count >= 3 else { return nil }
        return (CGFloat(nums[0]) / 255,
                CGFloat(nums[1]) / 255,
                CGFloat(nums[2]) / 255)
    }

    private static func hexString(
        _ rgb: (CGFloat, CGFloat, CGFloat)) -> String {
        func h(_ v: CGFloat) -> String {
            String(format: "%02x",
                   Int((min(max(v, 0), 1) * 255)
                       .rounded()))
        }
        return h(rgb.0) + h(rgb.1) + h(rgb.2)
    }

    // ── CGPDF 图片对象计数 ──
    private final class ImageCountBox { var n = 0 }

    private static func pdfImageCount(
        data: Data) -> Int {
        guard let provider = CGDataProvider(
                data: data as CFData),
              let doc = CGPDFDocument(provider),
              doc.numberOfPages > 0
        else { return 0 }
        var total = 0
        for i in 1...doc.numberOfPages {
            guard let page = doc.page(at: i),
                  let pageDict = page.dictionary
            else { continue }
            var resources: CGPDFDictionaryRef?
            if CGPDFDictionaryGetDictionary(
                pageDict, "Resources", &resources),
               let resources {
                total += countImages(
                    resources: resources, depth: 0)
            }
        }
        return total
    }

    private static func countImages(
        resources: CGPDFDictionaryRef,
        depth: Int) -> Int {
        var xobjects: CGPDFDictionaryRef?
        guard CGPDFDictionaryGetDictionary(
            resources, "XObject", &xobjects),
              let xobjects else { return 0 }
        let box = ImageCountBox()
        CGPDFDictionaryApplyBlock(
            xobjects,
            { _, object, infoPtr in
                if let infoPtr {
                    let box = Unmanaged<ImageCountBox>
                        .fromOpaque(infoPtr)
                        .takeUnretainedValue()
                    box.n += imageCountInXObject(
                        object, depth: depth)
                }
                return true
            },
            Unmanaged.passUnretained(box).toOpaque())
        return box.n
    }

    // 单个 XObject 流：Subtype=Image 记 1；Form
    // 递归其 Resources（深度上限 3）。
    private static func imageCountInXObject(
        _ object: CGPDFObjectRef, depth: Int) -> Int {
        var stream: CGPDFStreamRef?
        guard CGPDFObjectGetValue(
            object, .stream, &stream),
              let stream,
              let sdict = CGPDFStreamGetDictionary(
                  stream)
        else { return 0 }
        var subtype: UnsafePointer<CChar>?
        guard CGPDFDictionaryGetName(
            sdict, "Subtype", &subtype),
              let subtype else { return 0 }
        let kind = String(cString: subtype)
        if kind == "Image" { return 1 }
        if kind == "Form", depth < 3 {
            var sub: CGPDFDictionaryRef?
            if CGPDFDictionaryGetDictionary(
                sdict, "Resources", &sub),
               let sub {
                return countImages(
                    resources: sub, depth: depth + 1)
            }
        }
        return 0
    }
}

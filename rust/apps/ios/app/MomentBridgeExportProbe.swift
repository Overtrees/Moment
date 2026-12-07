// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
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
import WebKit

enum BridgeExportProbe {
    private static var retainedMaker: PdfMaker?
    private static var retainedDrawMaker: PdfDrawMaker?
    static let pngDataURL =
        "data:image/png;base64,"
        + "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJ"
        + "AAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5E"
        + "rkJggg=="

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
        // ── MD 双态面扩项（audit_export_md_
        // fidelity_20261205）：判读本体迁夹具
        // 文件 mdChecks（本文件体量锁分工）。
        mdChecks(ck: { n, p in ck(n, p) })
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
        var renderInfoBg: [String: Int] = [:]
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
            out["renderInfoBg"] = renderInfoBg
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
        // 自绘小样面（plan_pdf_selfdraw 阶段一）：
        // 第四制走 PdfDrawMaker 自绘链（非打印
        // 面）——T3 普查口径（夹具全部片段期望
        // 集、缺失集为空）+ 末页背景采样。
        var drawChecked = false
        let ctxDraw = makeDrawSliceContext()
        let runDrawChecks: (Data?) -> Void = { data in
            guard !drawChecked else { return }
            drawChecked = true
            pdfDrawContentChecks(data: data,
                ctx: ctxDraw, ck: ck)
        }
        // 自绘内容几何面（fix_export_geo_
        // converge2）：编排归 DrawGeoStage-
        // Runner（ProbePdf 册、与判读同居）——
        // 几何夹具 + 无带对照夹具各直绘一册，
        // 代码带分数判读 + 量测器虚报负对照，
        // 双面守扩展到自绘出口。
        let drawGeoRunner = DrawGeoStageRunner()
        // 短篇背景矩阵面（fix_pdf_bgcanvas）：四
        // 形态短夹具串行续制——同一 PdfMaker
        // 链、页底带采样判读（pdf_bgs_*），用户
        // 实报短篇半白的桥侧检测路（定因 C9）。
        var bgsChecked = Set<String>()
        let runBgShort: (String, Data?) -> Void = {
            variant, data in
            guard !bgsChecked.contains(variant)
            else { return }
            bgsChecked.insert(variant)
            pdfBgShortChecks(data: data,
                ctx: makeBgShortContext(variant),
                variant: variant, ck: ck)
        }
        func runShortStage(
            _ idx: Int,
            done: @escaping () -> Void) {
            guard idx < bgShortVariants.count
            else { done(); return }
            let variant = bgShortVariants[idx]
            let m = PdfMaker()
            retainedMaker = m
            m.make(html: ExportHtml.document(
                       ctx: makeBgShortContext(
                           variant)),
                   fileName: "export-probe-bgs-"
                       + "\(variant).pdf") { url in
                let d = url.flatMap {
                    try? Data(contentsOf: $0)
                }
                runBgShort(variant, d)
                runShortStage(idx + 1, done: done)
            }
        }
        // 纸面框负对照面（fix_pdf_side_white 立、
        // fix_export_geo_converge2 修）：短篇
        // light 夹具文档注入窄化规则另制一册——
        // paperFrame 须量出两侧纸面带（pdf_
        // paper_narrow_control），证纸面框量测
        // 非盲、白边类故障有检测路。原注入只窄
        // 包装层一处：body 内联底色与期望色同
        // 值、其盒满纸宽，两侧带被 body 照画——
        // 对照自始不成立（0.9.115 装机实测
        // l=0.003 r=0.997 满幅读数定因）。修
        // 正注入双管：body 底色以 !important
        // 压白（压过内联色）+ 包装层宽 80% 居
        // 中，两侧各约 10% 纸面带无绘画者。
        var paperNarrowChecked = false
        let runPaperNarrow: (Data?) -> Void = {
            data in
            guard !paperNarrowChecked else { return }
            paperNarrowChecked = true
            pdfPaperNarrowControlChecks(data: data,
                ctx: makeBgShortContext("light"),
                ck: ck)
        }
        func runPaperNarrowStage(
            done: @escaping () -> Void) {
            let m = PdfMaker()
            retainedMaker = m
            let html = ExportHtml.document(
                ctx: makeBgShortContext("light"))
                .replacingOccurrences(
                    of: "</style>",
                    with: "body{background-color:"
                        + "#ffffff !important}"
                        + ".moment-export-page{"
                        + "width:80%;margin-left:auto;"
                        + "margin-right:auto}</style>")
            m.make(html: html,
                   fileName:
                       "export-probe-paper-narrow.pdf") {
                url in
                let d = url.flatMap {
                    try? Data(contentsOf: $0)
                }
                runPaperNarrow(d)
                done()
            }
        }
        // 合并尾部面（fix_pdf_bgcanvas）：两微篇
        // 合并制 PDF（与生产同式 pageBreaks），
        // 页底带对账末篇底色（pdf_merged_*）；
        // 组装面另以字符串级判读（包装层 + 两
        // 分段 + 末篇底色在位）。
        var mergedChecked = false
        let tinyCtxs = [
            makeBgTinyContext(pageBg: nil),
            makeBgTinyContext(pageBg: "#cf6b4f"),
        ]
        let mergedHtml = ExportHtml.mergedDocument(
            ctxs: tinyCtxs, pageBreaks: false)
        ck("html_merged_sections",
           mergedHtml.contains("moment-export-merged")
               && mergedHtml.components(
                   separatedBy:
                       "class=\"moment-export-section\"")
                   .count - 1 == 2
               && mergedHtml.contains(
                   tinyCtxs[1].pageBgCSS),
           "sections=2")
        let runMergedChecks: (Data?) -> Void = {
            data in
            guard !mergedChecked else { return }
            mergedChecked = true
            pdfMergedBgChecks(data: data,
                lastBgCSS: tinyCtxs[1].pageBgCSS,
                ck: ck)
        }
        func runMergedStage(
            done: @escaping () -> Void) {
            let m = PdfMaker()
            retainedMaker = m
            m.make(html: ExportHtml.mergedDocument(
                       ctxs: tinyCtxs,
                       pageBreaks: true),
                   fileName:
                       "export-probe-merged.pdf") {
                url in
                let d = url.flatMap {
                    try? Data(contentsOf: $0)
                }
                runMergedChecks(d)
                done()
            }
        }
        // 内容几何面（fix_pdf_content_inset）：
        // 几何夹具三制串行（单/双栏 PDF + 加
        // 宽内缩负对照 PDF）+ HTML 屏面量测三
        // 读——背景由纸面框守、内容列几何由本
        // 面守（0.9.115 回归全绿出厂的盲区）。
        var geoPdfChecked = Set<String>()
        let runGeoPdf: (String, Data?) -> Void = {
            kind, data in
            guard !geoPdfChecked.contains(kind)
            else { return }
            geoPdfChecked.insert(kind)
            switch kind {
            case "single":
                pdfGeoBandChecks(data: data,
                    ctx: makeGeoContext(),
                    columns: false, ck: ck)
                pdfTodoGeoChecks(data: data,
                    ctx: makeGeoContext(),
                    draw: false, ck: ck)
                pdfTodoPixelChecks(data: data,
                    ctx: makeGeoContext(), ck: ck)
                pdfHeaderGeoChecks(data: data,
                    ctx: makeGeoContext(), ck: ck)
            case "columns":
                pdfGeoBandChecks(data: data,
                    ctx: makeGeoContext(
                        columns: true),
                    columns: true, ck: ck)
            case "notodo":
                pdfTodoGeoControlChecks(
                    data: data,
                    ctx: makeGeoNoTodoContext(),
                    draw: false, ck: ck)
            default:
                pdfGeoNarrowControlChecks(
                    data: data,
                    ctx: makeGeoContext(), ck: ck)
            }
        }
        func geoNarrowHtml(_ gctx: ExportContext)
            -> String {
            ExportHtml.document(ctx: gctx)
                .replacingOccurrences(of: "</style>",
                    with: ".moment-export-shell{"
                        + "padding-left:150px;"
                        + "padding-right:150px}</style>")
        }
        var htmlGeoChecked = false
        let failHtmlGeo: () -> Void = {
            guard !htmlGeoChecked else { return }
            htmlGeoChecked = true
            for n in ["html_geo_band",
                      "html_geo_chrome",
                      "html_geo_columns",
                      "html_geo_narrow_control",
                      "html_todo_geo"] {
                ck(n, false, "no-measure")
            }
        }
        let runHtmlGeoStage: (
            @escaping () -> Void) -> Void = { done in
            guard !htmlGeoChecked else {
                done()
                return
            }
            htmlGeoChecked = true
            htmlGeoChecks(
                htmlSingle: ExportHtml.document(
                    ctx: makeGeoContext()),
                htmlColumns: ExportHtml.document(
                    ctx: makeGeoContext(
                        columns: true)),
                htmlNarrow: geoNarrowHtml(
                    makeGeoContext()),
                ck: ck) {
                done()
            }
        }
        func runGeoStage(
            done: @escaping () -> Void) {
            let m1 = PdfMaker()
            retainedMaker = m1
            m1.make(html: ExportHtml.document(
                        ctx: makeGeoContext()),
                    fileName:
                        "export-probe-geo.pdf") { url in
                runGeoPdf("single", url.flatMap {
                    try? Data(contentsOf: $0)
                })
                let m2 = PdfMaker()
                retainedMaker = m2
                m2.make(html: ExportHtml.document(
                            ctx: makeGeoContext(
                                columns: true)),
                        fileName:
                            "export-probe-geo-cols.pdf") {
                    url in
                    runGeoPdf("columns", url.flatMap {
                        try? Data(contentsOf: $0)
                    })
                    let m3 = PdfMaker()
                    retainedMaker = m3
                    m3.make(html: geoNarrowHtml(
                                makeGeoContext()),
                            fileName:
                                "export-probe-geo-narrow.pdf") {
                        url in
                        runGeoPdf("narrow",
                            url.flatMap {
                                try? Data(
                                    contentsOf: $0)
                            })
                        // 待办负对照续制（fix_
                        // export_todo_inset）：
                        // 无待办几何夹具同链一
                        // 册、待办量测须报无行。
                        let m4 = PdfMaker()
                        retainedMaker = m4
                        m4.make(html:
                            ExportHtml.document(
                                ctx:
                                    makeGeoNoTodoContext()),
                                fileName:
                                    "export-probe-geo-notodo.pdf") {
                            url in
                            runGeoPdf("notodo",
                                url.flatMap {
                                    try? Data(
                                        contentsOf: $0)
                                })
                            runHtmlGeoStage {
                                done()
                            }
                        }
                    }
                }
            }
        }
        // HTML 几何面（fix_pdf_bgcanvas）：导出
        // HTML 在高视口 WebView 中实测包装层/背
        // 景层几何——屏面绘画域 = 视口的桥侧证
        // （字符串级检查够不到的几何面，定因
        // C9）。
        var htmlFillChecked = false
        let runHtmlFillStage: (
            @escaping () -> Void) -> Void = { done in
            guard !htmlFillChecked else {
                done()
                return
            }
            htmlFillChecked = true
            htmlBgFillChecks(
                htmlColor: ExportHtml.document(
                    ctx: makeBgShortContext("light")),
                htmlImage: ExportHtml.document(
                    ctx: makeBgShortContext("image")),
                ck: ck) {
                done()
            }
        }
        let failHtmlFill: () -> Void = {
            guard !htmlFillChecked else { return }
            htmlFillChecked = true
            ck("html_bgfill_color", false,
               "no-measure")
            ck("html_bgfill_image", false,
               "no-measure")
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
                    // 背景制渲染读数（fix_pdf_
                    // bgimg_probe_caliber）：格
                    // 式化器页数进 payload——拼
                    // 接几何（页框高 vs 文档高）
                    // 的判别读数与采样 edge 比
                    // 互证，不再只靠 Diag 行。
                    bgMaker.onRenderInfo = { pages,
                        ticks in
                        renderInfoBg = [
                            "formatterPages": pages,
                            "settleTicks": ticks]
                    }
                    let bgHtml = ExportHtml.document(
                        ctx: ctxBgTall)
                    bgMaker.make(html: bgHtml,
                        fileName: "export-probe-bg.pdf") {
                        burl in
                        let bdata = burl.flatMap {
                            try? Data(contentsOf: $0)
                        }
                        runBgTallChecks(bdata)
                        // 短篇矩阵 → 合并尾部 → 自绘
                        // → HTML 几何，串行续制（fix_
                        // pdf_bgcanvas 补检测路）。
                        runShortStage(0) {
                            runPaperNarrowStage {
                            runMergedStage {
                            runGeoStage {
                                // 自绘小样串行续制
                                // （阶段一）：切片夹
                                // 具经 PdfDrawMaker
                                // 直绘——与打印面分
                                // 立判读。
                                let drawMaker =
                                    PdfDrawMaker()
                                retainedDrawMaker =
                                    drawMaker
                                drawMaker.make(
                                    ctx: ctxDraw,
                                    fileName:
                                        "export-probe-draw.pdf") {
                                    durl in
                                    retainedDrawMaker =
                                        nil
                                    let ddata =
                                        durl.flatMap {
                                            try? Data(
                                                contentsOf: $0)
                                        }
                                    runDrawChecks(ddata)
                                    drawGeoRunner.run(
                                        ck: ck) {
                                        runHtmlFillStage {
                                            finish(payload(
                                                pdfBytes:
                                                    data?.count
                                                        ?? 0))
                                        }
                                    }
                                }
                            }
                            }
                            }
                        }
                    }
                }
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 60) {
            runPdfChecks(nil)
            runLongPdfChecks(nil)
            runBgTallChecks(nil)
            for v in bgShortVariants
            where !bgsChecked.contains(v) {
                runBgShort(v, nil)
            }
            runPaperNarrow(nil)
            runMergedChecks(nil)
            runGeoPdf("single", nil)
            runGeoPdf("columns", nil)
            runGeoPdf("narrow", nil)
            runGeoPdf("notodo", nil)
            failHtmlGeo()
            runDrawChecks(nil)
            drawGeoRunner.failClosed(ck: ck)
            failHtmlFill()
            finish(payload(pdfBytes: 0))
        }
    }

}

extension BridgeExportProbe {
    /// HTML 几何判读（fix_pdf_bgcanvas）：两份
    /// 短篇文档（平色/背景图）在 612×1000 高视
    /// 口 WebView 中实测——包装层高须及视口高
    /// （屏面绘画域 = 视口）、背景层须与包装层
    /// 同盒（贴顶、全高）。量测自带上限、超时
    /// 以空读数落红不挂起（定因 C9）。
    static func htmlBgFillChecks(
        htmlColor: String, htmlImage: String,
        ck: @escaping (String, Bool, String) -> Void,
        done: @escaping () -> Void) {
        let m1 = ProbeHtmlMeasurer()
        m1.measure(html: htmlColor) { v in
            let innerH = v["innerH"] ?? 0
            let pageH = v["pageH"] ?? 0
            let okC = innerH > 0
                && pageH >= innerH - 1
            ck("html_bgfill_color", okC,
               "pageH=\(Int(pageH.rounded()))"
                   + " innerH="
                   + "\(Int(innerH.rounded()))")
            let m2 = ProbeHtmlMeasurer()
            m2.measure(html: htmlImage) { v2 in
                let innerH2 = v2["innerH"] ?? 0
                let pageH2 = v2["pageH"] ?? 0
                let bgH = v2["bgH"] ?? 0
                let bgTop = v2["bgTop"] ?? -1
                let pageTop = v2["pageTop"] ?? 0
                let hasBg = v2["hasBg"] ?? 0
                let okI = hasBg == 1
                    && pageH2 >= innerH2 - 1
                    && bgH >= pageH2 - 1
                    && bgTop <= pageTop + 1
                ck("html_bgfill_image", okI,
                   "bgH=\(Int(bgH.rounded()))"
                       + " pageH="
                       + "\(Int(pageH2.rounded()))")
                DiagLog.shared.log(
                    okC && okI ? .info : .error,
                    "EXPORT html bgfill color="
                        + "\(Int(pageH.rounded()))/"
                        + "\(Int(innerH.rounded()))"
                        + " image="
                        + "\(Int(bgH.rounded()))/"
                        + "\(Int(pageH2.rounded()))")
                done()
            }
        }
    }
}

extension BridgeExportProbe {
    /// HTML 内容几何判读（fix_pdf_content_
    /// inset 立、fix_export_fidelity_full_
    /// 20261205 判据改判）：屏面 JS rect 直
    /// 读——单栏标记带（pre）左缘/宽比对账
    /// 编辑页比例规格（内缩 16/393 ≈ 0.041、
    /// 列宽比 361/393 ≈ 0.919）、页眉返回钮
    /// 左缘同带、双栏左缘/净距分数（28/393
    /// ≈ 0.071）/等宽、负对照须被量出（左
    /// 缘 ≥0.20）。改判血统（R51）：旧带按
    /// 612 量测宽的绝对 px 账推导（内缩
    /// 16/612 ≈ 0.026、列宽 0.948、间隙
    /// 20–28px）——量测宽即分母、与被测面
    /// 同谋，编辑页比例制下同批退役。读数
    /// 入 detail 与 Diag（EXPORT html
    /// geoband）。
    static func htmlGeoChecks(
        htmlSingle: String, htmlColumns: String,
        htmlNarrow: String,
        ck: @escaping (String, Bool, String)
            -> Void,
        done: @escaping () -> Void) {
        let m1 = ProbeGeoMeasurer()
        m1.measure(html: htmlSingle) { v in
            let vw = v["vw"] ?? 0
            let preL = (v["preL"] ?? -1)
            let preW = v["preW"] ?? 0
            let backL = (v["backL"] ?? -1)
            let lFrac = vw > 0 ? preL / vw : -1
            let wFrac = vw > 0 ? preW / vw : 0
            let bFrac = vw > 0 ? backL / vw : -1
            let okBand = lFrac >= 0.031
                && lFrac <= 0.051
                && wFrac >= 0.899 && wFrac <= 0.939
            ck("html_geo_band", okBand,
               String(format: "l=%.3f w=%.3f",
                      lFrac, wFrac))
            let okChrome = bFrac >= 0.031
                && bFrac <= 0.051
            ck("html_geo_chrome", okChrome,
               String(format: "back=%.3f", bFrac))
            DiagLog.shared.log(
                okBand && okChrome ? .info : .error,
                "EXPORT html geoband single "
                    + String(format:
                        "l=%.3f w=%.3f back=%.3f",
                        lFrac, wFrac, bFrac))
            htmlTodoGeoChecks(values: v, ck: ck)
            let m2 = ProbeGeoMeasurer()
            m2.measure(html: htmlColumns) { v2 in
                let vw2 = v2["vw"] ?? 0
                let c1L = (v2["col1L"] ?? -1)
                let c1W = v2["col1W"] ?? 0
                let c2L = (v2["col2L"] ?? -1)
                let c2W = v2["col2W"] ?? 0
                let cFrac = vw2 > 0
                    ? c1L / vw2 : -1
                let gap = c2L - (c1L + c1W)
                let gapFrac = vw2 > 0
                    ? gap / vw2 : -1
                let okCols = cFrac >= 0.031
                    && cFrac <= 0.051
                    && gapFrac >= 0.061
                    && gapFrac <= 0.081
                    && abs(c1W - c2W) <= 3
                ck("html_geo_columns", okCols,
                   String(format:
                       "l=%.3f gap=%.1f w1=%.0f"
                       + " w2=%.0f",
                       cFrac, gap, c1W, c2W))
                DiagLog.shared.log(
                    okCols ? .info : .error,
                    "EXPORT html geoband cols "
                        + String(format:
                            "l=%.3f gap=%.1f",
                            cFrac, gap))
                let m3 = ProbeGeoMeasurer()
                m3.measure(html: htmlNarrow) { v3 in
                    let vw3 = v3["vw"] ?? 0
                    let nL = (v3["preL"] ?? -1)
                    let nFrac = vw3 > 0
                        ? nL / vw3 : -1
                    let seen = nFrac >= 0.20
                    ck("html_geo_narrow_control",
                       seen,
                       String(format:
                           "l=%.3f", nFrac))
                    DiagLog.shared.log(
                        seen ? .info : .error,
                        "EXPORT html geoband narrow "
                            + String(format:
                                "l=%.3f", nFrac))
                    done()
                }
            }
        }
    }
}

/// 探针 HTML 量测器（fix_pdf_bgcanvas）：离屏
/// 高视口 WebView 加载导出文档、导航完成落定
/// 一拍后经 JS 读包装层/背景层几何矩形。自持
/// （current）至回调单点收口；10s 超时以空读
/// 数收口——判读落红、不挂起探针链（红线 8）。
private final class ProbeHtmlMeasurer:
    NSObject, WKNavigationDelegate {
    static var current: ProbeHtmlMeasurer?
    private let webView: WKWebView
    private var onDone: (([String: Double]) -> Void)?
    private var fired = false

    override init() {
        webView = WKWebView(frame: CGRect(
            x: 0, y: 0, width: 612, height: 1000))
        super.init()
        webView.navigationDelegate = self
    }

    func measure(
        html: String,
        done: @escaping ([String: Double]) -> Void) {
        onDone = done
        ProbeHtmlMeasurer.current = self
        webView.loadHTMLString(html, baseURL: nil)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 10) { [weak self] in
            self?.fire([:])
        }
    }

    private func fire(_ v: [String: Double]) {
        guard !fired else { return }
        fired = true
        if ProbeHtmlMeasurer.current === self {
            ProbeHtmlMeasurer.current = nil
        }
        onDone?(v)
        onDone = nil
    }

    func webView(_ wv: WKWebView,
                 didFinish navigation: WKNavigation!) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.3) { [weak self] in
            guard let self else { return }
            self.webView.evaluateJavaScript(
                "(function(){var p=document.querySelector('.moment-export-page');var b=document.querySelector('.export-bg');var pr=p?p.getBoundingClientRect():null;var br=b?b.getBoundingClientRect():null;return {innerH:window.innerHeight,pageTop:pr?pr.top:-1,pageH:pr?pr.height:0,bgTop:br?br.top:-1,bgH:br?br.height:0,hasBg:b?1:0}})()")
            { obj, _ in
                var out: [String: Double] = [:]
                if let d = obj as? [String: Any] {
                    for (k, val) in d {
                        out[k] = (val as? NSNumber)?
                            .doubleValue ?? -1
                    }
                }
                self.fire(out)
            }
        }
    }

    func webView(_ wv: WKWebView,
                 didFail navigation: WKNavigation!,
                 withError error: Error) {
        fire([:])
    }
}

/// 内容几何量测器 ProbeGeoMeasurer 随跨文件
/// 共用面迁 MomentBridgeExportProbeBg.swift
/// （本文件体量锁余量收口，fix_pdf_content_
/// inset）。


// ── PDF 失败支桥路探针（diag-gap S1）：受控注入
// PdfFailInject，经真链失败出口断言三条决策行
// （create / nav / draw）。负对照：未注入时同
// 窗口内不得新出这三条失败前缀。不动 export_
// probe 成功面既有判据与计数。
enum BridgeExportFailProbe {
    private static var retainedMaker: PdfMaker?
    private static var retainedDrawMaker: PdfDrawMaker?

    static func run(
        completion: @escaping ([String: Any]) -> Void) {
        var checks: [[String: Any]] = []
        func ck(_ name: String, _ pass: Bool,
                _ detail: String = "") {
            checks.append(["name": name, "pass": pass,
                           "detail": detail])
        }
        func marker(_ tag: String) -> String {
            let m = "EXPORT failprobe \(tag) "
                + String(Int(Date().timeIntervalSince1970
                    * 1000))
            DiagLog.shared.log(.info, m)
            return m
        }
        func after(_ mark: String,
                   contains needle: String) -> Bool {
            DiagLog.shared.loadIfNeeded()
            let entries = DiagLog.shared.today
            guard let idx = entries.lastIndex(where: {
                $0.text == mark || $0.text.contains(mark)
            }) else { return false }
            let start = entries.index(after: idx)
            return entries[start...].contains {
                $0.text.contains(needle)
            }
        }
        func finish() {
            PdfFailInject.clear()
            retainedMaker = nil
            retainedDrawMaker = nil
            let failed = checks.filter {
                ($0["pass"] as? Bool) == false
            }
            DiagLog.shared.log(
                failed.isEmpty ? .info : .error,
                "EXPORT failprobe checks=\(checks.count) "
                    + "failed=\(failed.count)")
            completion([
                "checks": checks,
                "passed": checks.count - failed.count,
                "failed": failed.count,
            ])
        }

        // ── 负对照：武装后直接 take 消费、不经
        // 导出出口——三条失败前缀不得新出；另验
        // 未武装时 take* 皆空。
        PdfFailInject.clear()
        ck("fail_neg_take_idle_create",
           PdfFailInject.takeCreateReason() == nil)
        ck("fail_neg_take_idle_nav",
           !PdfFailInject.takeNav())
        ck("fail_neg_take_idle_draw",
           !PdfFailInject.takeDraw())
        PdfFailInject.arm(.createZeroPages)
        _ = PdfFailInject.takeCreateReason()
        PdfFailInject.arm(.nav)
        _ = PdfFailInject.takeNav()
        PdfFailInject.arm(.draw)
        _ = PdfFailInject.takeDraw()
        let mNeg = marker("neg")
        ck("fail_neg_create",
           !after(mNeg, contains: "PDF make create failed"),
           "consumed inject must not log create")
        ck("fail_neg_nav",
           !after(mNeg, contains: "PDF make nav failed"),
           "consumed inject must not log nav")
        ck("fail_neg_draw",
           !after(mNeg, contains: "PDF draw failed"),
           "consumed inject must not log draw")

        // ── create failed（zero pages）──
        let mCreate = marker("create")
        PdfFailInject.arm(.createZeroPages)
        let makerCreate = PdfMaker()
        retainedMaker = makerCreate
        makerCreate.make(
            html: "<html><body>x</body></html>",
            fileName: "export-fail-create.pdf") { _ in
            ck("fail_create_zero_pages",
               after(mCreate,
                     contains: "PDF make create failed: zero pages"),
               "expect create failed zero pages")
            PdfFailInject.clear()

            // ── nav failed ──
            let mNav = marker("nav")
            PdfFailInject.arm(.nav)
            let makerNav = PdfMaker()
            retainedMaker = makerNav
            makerNav.make(
                html: "<html><body>y</body></html>",
                fileName: "export-fail-nav.pdf") { _ in
                ck("fail_nav",
                   after(mNav,
                         contains: "PDF make nav failed"),
                   "expect nav failed")
                PdfFailInject.clear()

                // ── draw failed ──
                let mDraw = marker("draw")
                PdfFailInject.arm(.draw)
                let ctx = BridgeExportProbe.makeContext(
                    avatar: nil)
                let drawMaker = PdfDrawMaker()
                retainedDrawMaker = drawMaker
                drawMaker.make(
                    ctx: ctx,
                    fileName: "export-fail-draw.pdf") { url in
                    ck("fail_draw",
                       after(mDraw,
                             contains: "PDF draw failed"),
                       "expect draw failed url=\(String(describing: url))")
                    // 负对照续：注入已清，inject
                    // 原因字面不得再出现。
                    let mPost = marker("post")
                    PdfFailInject.clear()
                    ck("fail_neg_draw_inject_cleared",
                       !after(mPost,
                              contains: "PDF draw failed: inject"),
                       "inject reason must not linger")
                    finish()
                }
            }
        }
    }
}
#endif

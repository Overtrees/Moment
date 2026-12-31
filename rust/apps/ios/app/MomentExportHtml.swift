// ── 导出 HTML 出口（整链重写）：文档壳组装——
// 模式与令牌变量钉入 <html>（Web 快照口径：文
// 档不随打开环境翻转）、背景层 + 页眉 chrome +
// 正文（单栏数据序 / 双栏真双栏容器，U6）装配。
// PDF 出口复用同一份 HTML（PdfMaker）。
// 多选合并出口（impl_list_multiselect 改判）：
// mergedDocument 逐篇分段——每篇一个 section，
// 各带本篇底色/背景层/页眉 chrome，不共用一套
// 底（保真不为合并牺牲）；bodyContent 为单篇与
// 合并共用的正文装配单点。
import Foundation

enum ExportHtml {
    /// imageOptionsJSON 缺省关：PDF 出口复用本
    /// 面恒原图保真（线 AS），HTML 分享面传偏好。
    static func document(
        ctx: ExportContext,
        imageOptionsJSON: String = "{}"
    ) -> String {
        var ctx = ctx
        ctx.imageOptionsJSON = imageOptionsJSON
        let mode = ctx.dark ? "dark" : "light"
        // --page-bg（2026-12-04 背景绘画域定
        // 因，fix_pdf_bgcanvas_20261204 改判）：
        // 背景的唯一绘画者 = .moment-export-
        // page 包装层本体——其盒以画布全域定
        // 义（屏面 min-height:100vh、打印面
        // html/body 高度链 + min-height:100%
        // 取页框高），底色由包装层 background
        // 直画、背景图层（.export-bg absolute
        // inset:0）贴同一盒，色/图同构、与内
        // 容高解耦。此前两代绘画者均已装机证
        // 伪：body 内联色在打印面不做根背景传
        // 播、@media print 壳规则的绘画盒止于
        // 内容高（0.9.112/0.9.113 装机 pdf_bg_
        // color 恒红、短篇色/图同止于内容尾）；
        // 壳规则已删净、变量保留为包装层画源
        // 单点。合并文档不定义此变量（分段底
        // 色各自内联、互不压平）。
        let theme = ExportThemeStore.active
        let pageBg = theme.pageBg(dark: ctx.dark)
            ?? ctx.pageBgCSS
        let root = ExportTheme.rootDecl(
            dark: ctx.dark, theme: theme)
            + ";--page-bg:\(pageBg)"
        return """
        <!doctype html>
        <html lang="\(escapeAttr(text: ctx.langCode))" data-export-theme="\(mode)"\(theme.marginAttr) style="\(escapeAttr(text: root))"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="color-scheme" content="\(mode)"><title>\(escapeText(text: ctx.displayTitle))</title><style>:root{\(root)}
        \(ExportTheme.css)</style></head><body style="background-color:\(pageBg);color:var(--text-main)"><div class="moment-export-page">\(ExportChrome.backgroundLayer(ctx))<main class="moment-export-shell">\(ExportChrome.header(ctx))<div class="editor-body">\(bodyContent(ctx: ctx))</div></main></div></body></html>
        """
    }

    /// 正文装配单点（单篇 document 与合并分段共
    /// 用）：双栏在位出真双栏容器，否则数据序单栏。
    static func bodyContent(ctx: ExportContext) -> String {
        if let cols = ctx.columns {
            let left = cols[0].map {
                ExportBlocks.html($0, ctx: ctx)
            }.joined(separator: "\n")
            let right = cols[1].map {
                ExportBlocks.html($0, ctx: ctx)
            }.joined(separator: "\n")
            return "<div class=\"export-columns\">"
                + "<div class=\"export-col\">\(left)</div>"
                + "<div class=\"export-col\">\(right)</div>"
                + "</div>"
        }
        return ctx.blocks.map {
            ExportBlocks.html($0, ctx: ctx)
        }.joined(separator: "\n")
    }

    /// 合并文档（多选导出「合并为一份」）：逐篇
    /// section 顺序拼接，篇间以分隔线 + 间距断开；
    /// 每 section 内联本篇 pageBgCSS 底色并承载本
    /// 篇背景层（.export-bg 绝对定位贴 section，
    /// 与单篇包装层同一构造）与本篇页眉 chrome——各
    /// 篇主题底互不污染。pageBreaks=true 时（PDF
    /// 出口）第二篇起 section 带 page-break-
    /// before:always，逐篇起新页。文档根的模式/
    /// 语言取首篇（同批构建同刻同源，dark 与语言
    /// 必然一致；逐篇差异只在底色与背景图）。
    static func mergedDocument(
        ctxs: [ExportContext],
        pageBreaks: Bool,
        imageOptionsJSON: String = "{}") -> String {
        let ctxs = ctxs.map { c -> ExportContext in
            var c = c
            c.imageOptionsJSON = imageOptionsJSON
            return c
        }
        guard let first = ctxs.first,
              let last = ctxs.last else { return "" }
        let mode = first.dark ? "dark" : "light"
        // --merged-tail（fix_pdf_bgcanvas 改判）：
        // 合并文档的尾部绘画者 = .moment-export-
        // merged 包装层（仅 @media print 消费、
        // 值 = 末篇有效底色）：section 只盖各自
        // 内容盒、body 色打印面不传播——短篇集
        // 合并时末篇之后到页框底的尾段此前无人
        // 绘画（与单篇 C1 同型）。屏面不给包装
        // 层任何规则，呈现零变化。
        let theme = ExportThemeStore.active
        let root = ExportTheme.rootDecl(
            dark: first.dark, theme: theme)
            + ";--merged-tail:\(theme.pageBg(dark: last.dark) ?? last.pageBgCSS)"
        let sections = ctxs.enumerated().map { (i, ctx) in
            let brk = (pageBreaks && i > 0)
                ? ";page-break-before:always" : ""
            return "<section class=\"moment-export-section\""
                + " style=\"background-color:"
                + "\(theme.pageBg(dark: ctx.dark) ?? ctx.pageBgCSS);color:var(--text-main)"
                + "\(brk)\">"
                + ExportChrome.backgroundLayer(ctx)
                + "<main class=\"moment-export-shell\">"
                + ExportChrome.header(ctx)
                + "<div class=\"editor-body\">"
                + bodyContent(ctx: ctx)
                + "</div></main></section>"
        }.joined(separator: "\n")
        return """
        <!doctype html>
        <html lang="\(escapeAttr(text: first.langCode))" data-export-theme="\(mode)"\(theme.marginAttr) style="\(escapeAttr(text: root))"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="color-scheme" content="\(mode)"><title>\(escapeText(text: first.displayTitle))</title><style>:root{\(root)}
        \(ExportTheme.css)
        \(sectionCSS)</style></head><body style="background-color:\(theme.pageBg(dark: first.dark) ?? first.pageBgCSS);color:var(--text-main)"><div class="moment-export-merged">\(sections)</div></body></html>
        """
    }

    /// 合并分段的定位与分隔口径：section 自成定位
    /// 上下文（背景层 absolute inset:0 贴本篇——与
    /// 单篇页面包装层同一构造，基础样式单点供给、
    /// 此处不再重声明）、篇间分隔线用既有边框令
    /// 牌色，间距与正文同尺。section 另兼 cqw 容
    /// 器（与单篇 .moment-export-page 同责：cqw
    /// 参照分段实宽，fix_export_print_scale_
    /// 20261205）。
    static let sectionCSS =
        ".moment-export-section{position:relative;"
        + "container-type:inline-size;overflow:hidden}"
        + ".moment-export-section"
        + " + .moment-export-section{border-top:1px"
        + " solid var(--border);margin-top:8px}"
        + "@media print{.moment-export-merged{"
        + "min-height:100%;background:"
        + "var(--merged-tail)}}"
}

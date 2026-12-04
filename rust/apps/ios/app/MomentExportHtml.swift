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
    static func document(ctx: ExportContext) -> String {
        let mode = ctx.dark ? "dark" : "light"
        // --page-bg（2026-12-04 PDF 底色定因）：
        // 纯色页底此前只由 body 内联 background-
        // color 承担，而打印面不做根背景传播
        // （0.9.112 装机 pdf_bg_color 红、众数
        // 色为白定层）——底色须有 in-flow 绘画
        // 者：变量钉入根声明、@media print 壳规
        // 则消费（MomentExportStyles）。合并文档
        // 不定义此变量（分段底色各自 in-flow、
        // 壳规则遇未定义变量自动失效、不压平）。
        let root = ExportTheme.rootDecl(dark: ctx.dark)
            + ";--page-bg:\(ctx.pageBgCSS)"
        return """
        <!doctype html>
        <html lang="\(ExportEsc.attr(ctx.langCode))" data-export-theme="\(mode)" style="\(ExportEsc.attr(root))"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="color-scheme" content="\(mode)"><title>\(ExportEsc.text(ctx.displayTitle))</title><style>:root{\(root)}
        \(ExportTheme.css)</style></head><body style="background-color:\(ctx.pageBgCSS);color:var(--text-main)">\(ExportChrome.backgroundLayer(ctx))<main class="moment-export-shell">\(ExportChrome.header(ctx))<div class="editor-body">\(bodyContent(ctx: ctx))</div></main></body></html>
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
    /// 篇背景层（.export-bg 在 section 内改绝对定
    /// 位，见 sectionCSS）与本篇页眉 chrome——各
    /// 篇主题底互不污染。pageBreaks=true 时（PDF
    /// 出口）第二篇起 section 带 page-break-
    /// before:always，逐篇起新页。文档根的模式/
    /// 语言取首篇（同批构建同刻同源，dark 与语言
    /// 必然一致；逐篇差异只在底色与背景图）。
    static func mergedDocument(
        ctxs: [ExportContext],
        pageBreaks: Bool) -> String {
        guard let first = ctxs.first else { return "" }
        let mode = first.dark ? "dark" : "light"
        let root = ExportTheme.rootDecl(dark: first.dark)
        let sections = ctxs.enumerated().map { (i, ctx) in
            let brk = (pageBreaks && i > 0)
                ? ";page-break-before:always" : ""
            return "<section class=\"moment-export-section\""
                + " style=\"background-color:"
                + "\(ctx.pageBgCSS);color:var(--text-main)"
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
        <html lang="\(ExportEsc.attr(first.langCode))" data-export-theme="\(mode)" style="\(ExportEsc.attr(root))"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="color-scheme" content="\(mode)"><title>\(ExportEsc.text(first.displayTitle))</title><style>:root{\(root)}
        \(ExportTheme.css)
        \(sectionCSS)</style></head><body style="background-color:\(first.pageBgCSS);color:var(--text-main)">\(sections)</body></html>
        """
    }

    /// 合并分段的定位与分隔口径：section 自成定位
    /// 上下文（背景层由 fixed 改 absolute 贴本篇）、
    /// 篇间分隔线用既有边框令牌色，间距与正文同尺。
    static let sectionCSS =
        ".moment-export-section{position:relative;"
        + "overflow:hidden}"
        + ".moment-export-section .export-bg{"
        + "position:absolute;inset:0;z-index:0}"
        + ".moment-export-section"
        + " .moment-export-shell{position:relative;"
        + "z-index:1}"
        + ".moment-export-section"
        + " + .moment-export-section{border-top:1px"
        + " solid var(--border);margin-top:8px}"
}

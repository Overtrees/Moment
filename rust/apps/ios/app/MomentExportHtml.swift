// ── 导出 HTML 出口（整链重写）：文档壳组装——
// 模式与令牌变量钉入 <html>（Web 快照口径：文
// 档不随打开环境翻转）、背景层 + 页眉 chrome +
// 正文（单栏数据序 / 双栏真双栏容器，U6）装配。
// PDF 出口复用同一份 HTML（PdfMaker）。
import Foundation

enum ExportHtml {
    static func document(ctx: ExportContext) -> String {
        let mode = ctx.dark ? "dark" : "light"
        let root = ExportTheme.rootDecl(dark: ctx.dark)
        let content: String
        if let cols = ctx.columns {
            let left = cols[0].map {
                ExportBlocks.html($0, ctx: ctx)
            }.joined(separator: "\n")
            let right = cols[1].map {
                ExportBlocks.html($0, ctx: ctx)
            }.joined(separator: "\n")
            content = "<div class=\"export-columns\">"
                + "<div class=\"export-col\">\(left)</div>"
                + "<div class=\"export-col\">\(right)</div>"
                + "</div>"
        } else {
            content = ctx.blocks.map {
                ExportBlocks.html($0, ctx: ctx)
            }.joined(separator: "\n")
        }
        return """
        <!doctype html>
        <html lang="\(ExportEsc.attr(ctx.langCode))" data-export-theme="\(mode)" style="\(ExportEsc.attr(root))"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="color-scheme" content="\(mode)"><title>\(ExportEsc.text(ctx.displayTitle))</title><style>:root{\(root)}
        \(ExportTheme.css)</style></head><body style="background-color:\(ctx.pageBgCSS);color:var(--text-main)">\(ExportChrome.backgroundLayer(ctx))<main class="moment-export-shell">\(ExportChrome.header(ctx))<div class="editor-body">\(content)</div></main></body></html>
        """
    }
}

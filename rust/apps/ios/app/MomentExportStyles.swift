// ── 导出样式（整链重写）：ExportTheme 在导出模式
// 下把 MomentTokens 令牌解析为 CSS 变量字面值钉入
// 文档——导出侧不新写任何色值（防漂移纪律：色/圆
// 角/面纱全走令牌单点，模式变只变解析入参）；结构
// CSS 与 Web 导出 EXPORT_SHELL_CSS / FALLBACK 同
// 构、类名同名（moment-export-* / editor-body /
// note-* / lkc-*），字重只许 400/700 两档（全 App
// 字重定案，U4）。
import Foundation
import UIKit

enum ExportTheme {
    /// 按模式解析的 CSS 变量集（键 → 字面值）。
    static func vars(dark: Bool) -> [(String, String)] {
        let traits = UITraitCollection(
            userInterfaceStyle: dark ? .dark : .light)
        func css(_ c: UIColor) -> String {
            ExportContextBuilder.cssColor(
                c.resolvedColor(with: traits))
        }
        var v: [(String, String)] = [
            ("--text-main", css(T.textMainUI)),
            ("--text-secondary", css(T.textSecondaryUI)),
            ("--text-muted", css(T.quoteTextUI)),
            ("--border-color", css(T.borderSoftUI)),
            ("--glass-control-bg", css(T.glassControlTintUI)),
            ("--glass-control-border", css(T.glassBorderUI)),
            ("--glass-content-bg", css(T.contentBgUI)),
            ("--glass-content-border", css(T.borderSoftUI)),
            ("--fill-highlight", css(T.fillHighlightUI)),
            ("--fill-hover", css(T.fillHoverUI)),
            ("--code-bg", css(T.codeBgUI)),
            ("--color-accent", css(T.linkBlueUI)),
            ("--color-icon-muted", css(T.iconMutedUI)),
            ("--quote-bar", css(T.quoteBarUI)),
            ("--quote-bg", css(T.quoteTextUI)),
            ("--math-fail", css(T.mathFailUI)),
            ("--radius-10", "\(Int(Radius.quote))px"),
            ("--radius-12", "\(Int(Radius.block))px"),
            ("--radius-22", "\(Int(Radius.cardS))px"),
            ("--radius-32", "\(Int(Radius.cardL))px"),
            ("--radius-33", "\(Int(Radius.titleCapsule))px"),
            ("--media-gap", "\(Int(MediaGeom.gap))px"),
        ]
        for variant in ["note", "tip", "warning",
                        "important", "caution"] {
            v.append(("--callout-\(variant)-bg",
                      css(T.calloutBgUI(variant))))
            v.append(("--callout-\(variant)-icon",
                      css(T.calloutAccentUI(variant))))
        }
        return v
    }

    /// :root 变量声明串（钉在 <html style> 与
    /// <style> 首段双面：style 属性保打开端不依
    /// 赖样式表解析序，style 段供类内 var() 引用
    /// ——与 Web 导出钉 vars 于 html style 同式，
    /// 此处合并一段 :root{} 达成同效）。
    static func rootDecl(dark: Bool) -> String {
        vars(dark: dark).map { "\($0.0):\($0.1)" }
            .joined(separator: ";")
    }

    /// 结构 CSS 全文（变量经 var() 引用、零色值字
    /// 面；字体栈为结构字面，与 Web 导出同栈）。
    static let css = """
*{box-sizing:border-box}
html{color-scheme:light}
html[data-export-theme="dark"]{color-scheme:dark}
body{margin:0;color:var(--text-main);font:16px/1.75 -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC",sans-serif;overflow-wrap:anywhere}
.export-bg{position:fixed;inset:0;z-index:-1;overflow:hidden}
.export-bg img{width:100%;height:100%;object-fit:cover;display:block}
.export-bg .veil{position:absolute;inset:0}
.moment-export-shell{box-sizing:border-box;width:min(100%,1120px);margin:0 auto;padding:24px 16px 40px;color:var(--text-main)}
.moment-export-header{position:relative;box-sizing:border-box;display:block;width:100vw;height:185px;margin:0 0 28px calc(50% - 50vw);padding:0}
.moment-export-control{box-sizing:border-box;position:absolute;top:7px;display:grid;place-items:center;width:46px;height:46px;border:0.5px solid var(--glass-control-border);border-radius:50%;background:var(--glass-control-bg);color:var(--text-secondary)}
.moment-export-back{left:16px}
.moment-export-more{right:16px}
.moment-export-dock{position:absolute;top:7px;left:62px;right:62px;display:flex;flex-direction:column;align-items:center;gap:6px}
.moment-export-avatar{box-sizing:border-box;width:72px;height:72px;overflow:hidden;border:0.5px solid var(--glass-control-border);border-radius:50%;background:var(--glass-control-bg);display:flex;align-items:flex-end;justify-content:center}
.moment-export-avatar img{display:block;width:100%;height:100%;object-fit:cover}
.moment-export-avatar-fallback{display:flex;width:100%;height:100%;align-items:flex-end;justify-content:center;overflow:hidden}
.moment-export-title-pill{box-sizing:border-box;display:flex;align-items:center;justify-content:center;min-width:66px;max-width:100%;height:66px;overflow:hidden;padding:0 20px;border:0.5px solid var(--glass-control-border);border-radius:var(--radius-33);background:var(--glass-control-bg)}
.moment-export-title-pill .note-title{box-sizing:border-box;max-width:100%;margin:0;color:var(--text-main);font-weight:700;font-size:14px;line-height:1.3;letter-spacing:-.2px;text-align:center;overflow-wrap:anywhere}
.moment-export-meta{width:100%;color:var(--text-secondary);font-size:10px;line-height:1.2;text-align:center;white-space:nowrap}
@media(max-width:560px){.moment-export-shell{padding:18px 14px 32px}.moment-export-header{margin-bottom:24px}}
.editor-body{box-sizing:border-box;min-height:0;padding:4px 0;color:var(--text-main);font-size:16px;line-height:1.75;overflow-wrap:anywhere}
.editor-body>*:first-child{margin-top:0}
.editor-body>*:last-child{margin-bottom:0}
.editor-body p{margin:0 0 .65em}
.editor-body h1,.editor-body h2,.editor-body h3,.editor-body h4,.editor-body h5,.editor-body h6{line-height:1.28;margin:1.25em 0 .4em;font-weight:700}
.editor-body a{color:var(--color-accent)}
.editor-body blockquote{margin:.75em 0;padding:10px 14px;border-left:3px solid var(--quote-bar);border-radius:var(--radius-10);color:var(--text-muted)}
.note-todo{display:flex;gap:10px;align-items:flex-start;margin:0 0 .65em}
.todo-checkbox{flex:0 0 auto;width:20px;height:20px;margin-top:3px;border:1.5px solid var(--text-secondary);border-radius:50%;display:grid;place-items:center;color:#fff;font-size:13px;line-height:1}
.todo-checkbox.is-checked{background:var(--color-accent);border-color:var(--color-accent)}
.note-todo.is-checked .todo-text{color:var(--text-muted)}
.note-callout{margin:.75em 0;padding:12px 14px;border:1px solid var(--border-color);border-radius:var(--radius-12)}
.note-callout .callout-title{font-weight:700;margin-bottom:4px}
.editor-body pre{max-width:100%;overflow:auto;padding:12px 14px;border:1px solid var(--border-color);border-radius:var(--radius-12);background:var(--code-bg);font:13px/1.6 ui-monospace,Menlo,Consolas,monospace;white-space:pre-wrap;overflow-wrap:anywhere}
.editor-body code{font-family:ui-monospace,Menlo,Consolas,monospace;background:var(--code-bg);padding:1px 5px;border-radius:5px}
.editor-body pre code{background:transparent;padding:0}
mark.moment-highlight{background:var(--fill-highlight);font-weight:700;border-radius:4px;padding:0 2px}
.math-inline{display:inline-block;vertical-align:middle}
.math-inline svg{display:block}
.math-display{display:block;text-align:center;margin:.75em 0;overflow-x:auto}
.math-source{color:var(--math-fail);font-family:ui-monospace,Menlo,Consolas,monospace}
.note-media{margin:8px 0}
.note-image img,.note-attachment-image img{display:block;max-width:100%;height:auto;border-radius:var(--radius-22)}
.gallery-grid{display:grid;grid-template-columns:1fr 1fr;gap:var(--media-gap)}
.gallery-grid img{display:block;width:100%;height:100%;object-fit:cover;border-radius:var(--radius-22)}
.media-placeholder{padding:24px 14px;border:1px dashed var(--border-color);border-radius:var(--radius-22);color:var(--text-secondary);text-align:center}
.img-text-card,.img-text-row{overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-22);background:var(--glass-content-bg)}
.img-text-card img{display:block;width:100%;max-width:100%;height:auto;object-fit:cover}
.itc-text,.itr-text{padding:12px 14px;font-size:14px;white-space:pre-wrap}
.itc-text .muted,.itr-text .muted{color:var(--text-secondary)}
.img-text-row{display:flex;min-height:181px}
.itr-img{flex:0 0 50%;overflow:hidden}
.itr-img img{width:100%;height:100%;object-fit:cover;display:block}
.itr-text{flex:1;overflow:hidden}
.note-link-card{overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-32);background:var(--glass-content-bg)}
.lkc-link{display:block;text-decoration:none;color:inherit}
.lkc-cover{display:block;width:100%;aspect-ratio:2.4/1;overflow:hidden}
.lkc-cover img{display:block;width:100%;height:100%;object-fit:cover}
.lkc-body{display:block;padding:10px 14px 12px}
.lkc-title{display:block;font-size:14px;font-weight:700;line-height:1.4;color:var(--text-main)}
.lkc-subtitle,.lkc-source{display:block;font-size:12px;color:var(--text-secondary)}
.lkc-source{margin-top:2px}
.attachment-card{overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-32);background:var(--glass-content-bg)}
.attachment-card a,.attachment-card-inner{display:flex;align-items:center;gap:10px;padding:16px 20px;text-decoration:none;color:inherit}
.attachment-icon{flex:0 0 auto}
.attachment-info{flex:1;overflow:hidden}
.attachment-name{display:block;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.attachment-meta{display:block;font-size:12px;color:var(--text-secondary)}
.attachment-hint{flex:0 0 auto;font-size:12px;color:var(--text-secondary)}
.note-video video{display:block;width:100%;max-width:100%;border-radius:var(--radius-22)}
.note-decorative-divider{display:flex;align-items:center;gap:12px;color:var(--text-secondary)}
.note-decorative-divider hr{flex:1;border:0;border-top:1px solid var(--border-color)}
.export-columns{display:flex;gap:24px;align-items:flex-start}
.export-col{flex:1 1 0;min-width:0}
.export-col>*:first-child{margin-top:0}
@page{size:auto;margin:16mm}
@media print{html,body{print-color-adjust:exact;-webkit-print-color-adjust:exact}body{padding:0}.moment-export-shell{width:100%;max-width:none;margin:0;padding:0}.moment-export-header{width:100%;height:185px;margin:0 0 22px;break-inside:avoid}.note-title{break-after:avoid}}
"""
}

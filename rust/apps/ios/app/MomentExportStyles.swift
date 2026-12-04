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
        // 字号变量（U7）：全部经 FontFactory/Marks
        // 梯度在导出当刻量得实际渲染 pointSize——
        // FontHub 有效类别（跟随系统解析档或用户
        // 自选档）变，导出字号随之变；CSS 正文零
        // 写死字号。梯度与编辑页 baseFont 同点：
        // 正文 16、标题梯 28/23/20/17（title1/2/3
        // 样式缩放）、引用/提示 14 subheadline、
        // 代码 13 mono、胶囊 = fieldFont、meta =
        // 10 caption2、小字 12 caption1。
        func px(_ f: UIFont) -> String {
            let n = f.pointSize
            return n == n.rounded()
                ? "\(Int(n))px"
                : String(format: "%.1fpx", n)
        }
        v.append(contentsOf: [
            ("--font-body", px(Marks.dynFont(size: 16))),
            ("--font-title", px(TitleTextField.fieldFont())),
            ("--font-meta", px(Marks.dynFont(
                size: 10, style: .caption2))),
            ("--font-h1", px(Marks.dynFont(
                size: Marks.headingPointSize(level: 1),
                weight: .bold, style: .title1))),
            ("--font-h2", px(Marks.dynFont(
                size: Marks.headingPointSize(level: 2),
                weight: .bold, style: .title2))),
            ("--font-h3", px(Marks.dynFont(
                size: Marks.headingPointSize(level: 3),
                weight: .bold, style: .title3))),
            ("--font-h4", px(Marks.dynFont(
                size: Marks.headingPointSize(level: 4),
                weight: .bold, style: .title3))),
            ("--font-quote", px(Marks.dynFont(
                size: 14, style: .subheadline))),
            ("--font-code", px(Marks.dynFont(
                size: 13, mono: true))),
            ("--font-small", px(Marks.dynFont(
                size: 12, style: .caption1))),
        ])
        // 待办圆径（fix_export_todo_inset_
        // 20261204）：编辑页勾选字形口径单点——
        // title2 派生基准 22、封顶 30（Moment-
        // EditorBlockRow 的 min(f22, 30) 同式）；
        // 导出两面共用本派生（CSS ::before 圆径
        // 引用 var(--todo-d)、自绘经 PdfDraw-
        // Theme 解析同值），禁任一面另抄数字。
        let todoD = min(Marks.dynFont(
            size: 22, style: .title2).pointSize, 30)
        v.append(("--todo-d",
                  todoD == todoD.rounded()
                    ? "\(Int(todoD))px"
                    : String(format: "%.1fpx", todoD)))
        // 行距变量（fix_export_html_style_20261203）：
        // 编辑页行距口径是 lineHeightMultiple（乘字
        // 体自然行高，Marks.withRhythm），CSS 的
        // line-height 数值乘的是字号——同名 1.75 在
        // 两侧不等值（编辑页 ≈2.09、CSS 直写 1.75
        // 每行紧约 16%，用户实报行距不一致）。导出
        // 侧按同一字体对象量得等效 CSS 值：倍数 ×
        // (lineHeight / pointSize)，倍数与 withRhythm
        // 逐面同值（正文 1.75 / H1 1.2 / 余标题 1.28
        // / 引用 1.6 / 提示 1.65 / 代码 1.6）。
        func lh(_ f: UIFont, _ multiple: CGFloat)
            -> String {
            let v = Double(f.lineHeight
                / f.pointSize * multiple)
            return String(format: "%.3f", v)
        }
        let bodyF = Marks.dynFont(size: 16)
        let quoteF = Marks.dynFont(
            size: 14, style: .subheadline)
        v.append(contentsOf: [
            ("--line-body", lh(bodyF, 1.75)),
            ("--line-h1", lh(Marks.dynFont(
                size: Marks.headingPointSize(level: 1),
                weight: .bold, style: .title1), 1.2)),
            ("--line-h", lh(Marks.dynFont(
                size: Marks.headingPointSize(level: 2),
                weight: .bold, style: .title2), 1.28)),
            ("--line-quote", lh(quoteF, 1.6)),
            ("--line-callout", lh(quoteF, 1.65)),
            ("--line-code", lh(Marks.dynFont(
                size: 13, mono: true), 1.6)),
        ])
        // 正文字重钉入（两档定案）：编辑页正文经
        // FontFactory.effectiveWeight 在系统「粗体
        // 文本」开启时直取粗体档；导出 CSS 不钉字
        // 重则打开端恒常规、与编辑页分叉。按导出
        // 当刻 legibility 钉 400/700（与 EX217-7
        // 两档普查同集）。
        v.append(("--font-weight-body",
                  FontHub.shared.legibility == .bold
                    ? "700" : "400"))
        // 胶囊高与页眉高（编辑页 capsuleHeight 同
        // 式：66 + 标题行与 meta 行相对默认档的行
        // 高增量和，正增才计；页眉总账 = top 7 +
        // 头像 72 + gap 6 + 胶囊高 + 留白 16）。
        let titleF = TitleTextField.fieldFont()
        let metaF = Marks.dynFont(
            size: 10, style: .caption2)
        let delta = (titleF.lineHeight
            - FontFactory.baseFont(size: 14,
                weight: .bold).lineHeight)
            + (metaF.lineHeight
                - FontFactory.baseFont(size: 10)
                    .lineHeight)
        let pillH = 66 + max(0, delta)
        func pxn(_ n: CGFloat) -> String {
            n == n.rounded() ? "\(Int(n))px"
                : String(format: "%.1fpx", n)
        }
        v.append(contentsOf: [
            ("--pill-h", pxn(pillH)),
            ("--header-h", pxn(101 + pillH)),
        ])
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
    /// 尾段 @media print 的几何口径（2026-12-04
    /// 整链重构 + fix_pdf_content_inset_20261204
    /// 收敛改判）：页眉宽与下距仍与屏面同值；
    /// shell 横向内距改判为收敛单点——内容总内
    /// 缩 = 纸面边距量 16mm + 壳内距 16px，由
    /// @media print 的 shell padding 一处提供
    /// （calc(16mm + 16px)），纵向两面同值
    /// 24/40 不变（纵向在 0.9.114 即由高度链锚
    /// 定纸框、@page 纵向边距从未作用于内容位
    /// 置）。沿革：16mm 原由 @page margin 兼供
    /// ——它同时是背景绘画者 .moment-export-
    /// page 布局盒的边距输入（一职二用），
    /// fix_pdf_side_white 只按背景环一职将其
    /// 归零，内容总内缩随之由 61.35 跌至 16px
    /// （0.9.115 装机实报：内容列贴左缘、列宽
    /// 仍旧盒宽、右侧空带）。@page margin 恒
    /// 0 保背景全出血（纸面即文档本身、Pdf-
    /// Maker 纸面 = 内容实测框），内缩量改由
    /// 只内缩内容盒的 shell padding 承接——
    /// 总量守恒、提供者唯一。
    /// 待办行口径（fix_export_todo_inset_
    /// 20261204 改判）：旧形（勾选 20 见方贴列
    /// 左、文 +30、顶对齐）系导出壳早期自带近
    /// 似值、从未对过编辑页——0.9.116 装机用
    /// 户实报文起点显著左偏。改判收敛编辑页单
    /// 点：行内距 8 / 勾选槽 44 / 间隙 10（文
    /// 起点 = 列左 +62、文宽 = 列宽 −70）、圆
    /// 径 var(--todo-d) 槽内居中、行内垂直居
    /// 中（多行待办勾选居中于文块）、已办 =
    /// 删除线 + 变灰（编辑面 applyDoneStyle
    /// 全量；变灰色 --text-muted 与 doneText
    /// 逐值同源）。自绘面 drawTodo 同式同值。
    static let css = """
*{box-sizing:border-box}
html{color-scheme:light}
html[data-export-theme="dark"]{color-scheme:dark}
body{margin:0;color:var(--text-main);font-size:var(--font-body);font-weight:var(--font-weight-body);line-height:var(--line-body);font-family:-apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC",sans-serif;overflow-wrap:anywhere}
.moment-export-page{position:relative;min-height:100vh;background:var(--page-bg)}
.export-bg{position:absolute;inset:0;z-index:0;overflow:hidden}
.export-bg img{width:100%;height:100%;object-fit:cover;display:block}
.export-bg .veil{position:absolute;inset:0}
.moment-export-shell{position:relative;z-index:1;box-sizing:border-box;width:min(100%,1120px);margin:0 auto;padding:24px 16px 40px;color:var(--text-main)}
.moment-export-header{position:relative;box-sizing:border-box;display:block;width:100vw;height:var(--header-h);margin:0 0 28px calc(50% - 50vw);padding:0}
.moment-export-control{box-sizing:border-box;position:absolute;top:7px;display:grid;place-items:center;width:46px;height:46px;border:0.5px solid var(--glass-control-border);border-radius:50%;background:var(--glass-control-bg);color:var(--text-secondary)}
.moment-export-back{left:16px}
.moment-export-more{right:16px}
.moment-export-dock{position:absolute;top:7px;left:62px;right:62px;display:flex;flex-direction:column;align-items:center;gap:6px}
.moment-export-avatar{box-sizing:border-box;width:72px;height:72px;overflow:hidden;border:0.5px solid var(--glass-control-border);border-radius:50%;background:var(--glass-control-bg);display:flex;align-items:flex-end;justify-content:center}
.moment-export-avatar img{display:block;width:100%;height:100%;object-fit:cover}
.moment-export-avatar-fallback{display:flex;width:100%;height:100%;align-items:flex-end;justify-content:center;overflow:hidden}
.moment-export-title-pill{box-sizing:border-box;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;min-width:66px;max-width:100%;height:var(--pill-h);overflow:hidden;padding:0 20px;border:0.5px solid var(--glass-control-border);border-radius:var(--radius-33);background:var(--glass-control-bg)}
.moment-export-title-pill .note-title{box-sizing:border-box;max-width:100%;margin:0;color:var(--text-main);font-weight:700;font-size:var(--font-title);line-height:1.3;letter-spacing:-.2px;text-align:center;overflow-wrap:anywhere}
.moment-export-meta{width:100%;color:var(--text-secondary);font-size:var(--font-meta);line-height:1.2;text-align:center;white-space:nowrap}
@media(max-width:560px){.moment-export-shell{padding:18px 14px 32px}.moment-export-header{margin-bottom:24px}}
.editor-body{box-sizing:border-box;min-height:0;padding:4px 0;color:var(--text-main);font-size:var(--font-body);line-height:var(--line-body);overflow-wrap:anywhere}
.editor-body>*:first-child{margin-top:0}
.editor-body>*:last-child{margin-bottom:0}
.editor-body p{margin:0 0 .65em}
.note-paragraph{margin:0 0 .65em}
.editor-body ul{margin:.4em 0;padding-left:1.2em}
.editor-body ol{margin:.4em 0;padding-left:1.4em}
.editor-body li{padding:2px 0}
.editor-body h1,.editor-body h2,.editor-body h3,.editor-body h4,.editor-body h5,.editor-body h6{line-height:var(--line-h);margin:1.25em 0 .4em;font-weight:700}
.editor-body h1{font-size:var(--font-h1);line-height:var(--line-h1)}
.editor-body h2{font-size:var(--font-h2)}
.editor-body h3{font-size:var(--font-h3)}
.editor-body h4,.editor-body h5,.editor-body h6{font-size:var(--font-h4)}
.editor-body a{color:var(--color-accent)}
.editor-body blockquote{margin:.75em 0;padding:10px 14px;font-size:var(--font-quote);line-height:var(--line-quote);border-left:3px solid var(--quote-bar);border-radius:var(--radius-10);color:var(--text-muted)}
.note-todo{display:flex;gap:10px;align-items:center;margin:0 0 .65em;padding:0 8px}
.todo-checkbox{flex:0 0 auto;position:relative;width:44px;height:44px;display:grid;place-items:center;color:#fff;font-size:calc(var(--todo-d)*.55);line-height:1}
.todo-checkbox::before{content:"";position:absolute;left:50%;top:50%;width:var(--todo-d);height:var(--todo-d);transform:translate(-50%,-50%);box-sizing:border-box;border:1.5px solid var(--text-secondary);border-radius:50%}
.todo-checkbox.is-checked::before{background:var(--color-accent);border-color:var(--color-accent)}
.note-todo.is-checked .todo-text{color:var(--text-muted);text-decoration:line-through}
.note-callout{margin:.75em 0;padding:12px 14px;font-size:var(--font-quote);line-height:var(--line-callout);border:1px solid var(--border-color);border-radius:var(--radius-12)}
.note-callout .callout-title{font-weight:700;margin-bottom:4px}
.editor-body pre{max-width:100%;overflow:auto;padding:12px 14px;border:1px solid var(--border-color);border-radius:var(--radius-12);background:var(--code-bg);font-size:var(--font-code);line-height:var(--line-code);font-family:ui-monospace,Menlo,Consolas,monospace;white-space:pre-wrap;overflow-wrap:anywhere}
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
.itc-text,.itr-text{padding:12px 14px;font-size:var(--font-quote);white-space:pre-wrap}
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
.lkc-title{display:block;font-size:var(--font-quote);font-weight:700;line-height:1.4;color:var(--text-main)}
.lkc-subtitle,.lkc-source{display:block;font-size:var(--font-small);color:var(--text-secondary)}
.lkc-source{margin-top:2px}
.attachment-card{overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-32);background:var(--glass-content-bg)}
.attachment-card a,.attachment-card-inner{display:flex;align-items:center;gap:10px;padding:16px 20px;text-decoration:none;color:inherit}
.attachment-icon{flex:0 0 auto}
.attachment-info{flex:1;overflow:hidden}
.attachment-name{display:block;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.attachment-meta{display:block;font-size:var(--font-small);color:var(--text-secondary)}
.attachment-hint{flex:0 0 auto;font-size:var(--font-small);color:var(--text-secondary)}
.note-video video{display:block;width:100%;max-width:100%;border-radius:var(--radius-22)}
.note-decorative-divider{display:flex;align-items:center;gap:12px;margin:0 0 .65em;color:var(--text-secondary)}
.note-decorative-divider hr{flex:1;border:0;border-top:1px solid var(--border-color)}
.export-columns{display:flex;gap:24px;align-items:flex-start}
.export-col{flex:1 1 0;min-width:0}
.export-col>*:first-child{margin-top:0}
@page{size:auto;margin:0}
@media print{html,body{height:100%;print-color-adjust:exact;-webkit-print-color-adjust:exact}body{padding:0}.moment-export-page{min-height:100%}.moment-export-shell{width:100%;max-width:none;margin:0;padding:24px calc(16mm + 16px) 40px}.moment-export-header{width:100vw;margin:0 0 28px calc(50% - 50vw);break-inside:avoid}.note-title{break-after:avoid}.note-media,.note-callout,.note-link-card,.attachment-card,.img-text-card,.img-text-row{break-inside:avoid}}
"""
}

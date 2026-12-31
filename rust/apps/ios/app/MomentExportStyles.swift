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
    static func vars(
        dark: Bool,
        theme: ExportThemeTokens = ExportThemeStore.active
    ) -> [(String, String)] {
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
            ("--fill-highlight", css(T.mdFaceHighlightUI)),
            ("--fill-hover", css(T.fillHoverUI)),
            // 面令牌与编辑面共引单源（内容层
            // 玻璃默认终态，导出同账）。
            ("--code-bg", css(T.mdFaceCodeBgUI)),
            ("--md-face-bg", css(T.mdFaceBgUI)),
            ("--md-face-border", css(T.mdFaceBorderUI)),
            ("--md-face-math-bg",
             css(T.mdFaceMathBgUI)),
            ("--md-face-inline-code-bg",
             css(T.mdFaceInlineCodeBgUI)),
            ("--md-face-tag-bg",
             css(T.mdFaceTagBgUI)),
            ("--fill-subtle",
             css(T.mdFaceInlineCodeBgUI)),
            ("--color-accent", css(T.linkBlueUI)),
            ("--color-icon-muted", css(T.iconMutedUI)),
            // --quote-bg 改判（audit_export_md_
            // fidelity_20261205）：旧值误绑
            // quoteTextUI（文字色令牌充背景值）且
            // CSS 从未消费——改绑编辑页引用面底
            // 色单点 quoteBgUI 并由 blockquote 规
            // 则消费（见 CSS 段）。
            ("--quote-bg", css(T.mdFaceBgUI)),
            ("--label-accent", css(T.glassLabelAccentUI)),
            ("--check-border", css(T.checkBorderUI)),
            ("--check-checked", css(T.checkCheckedUI)),
            ("--math-fail", css(T.mathFailUI)),
            // 圆角族比例制（fix_pdf_card_
            // corners_20261219）：块/卡面半径是
            // 宽比例几何量，同 --media-gap/
            // --todo-d 改判以 cqw 发出（值/393）
            // ——px 字面在 765 打印布局面相对
            // 缩水至约 51%（765 处应为 42.8
            // 却恒 22），PDF 在手机预览按页宽
            // 缩放后圆角明显偏尖、与编辑页不
            // 一致（用户 2026-12-19 真机实报
            // 图片卡右上近直角、全块型同病）。
            // 表格面几何为 px 族（格垫/最小宽
            // 皆 px、宽 fit-content 不随列宽
            // 缩放），其半径单列 --radius-md-
            // table 保持 px、与表格族同账；行
            // 内半径（inline/highlight）随字
            // 体族保持 px。393 宽处各值与编辑
            // 页令牌逐值相等。
            ("--radius-10", String(format:
                "%.4fcqw", Radius.mdImage / 393 * 100)),
            ("--radius-md-face", String(format:
                "%.4fcqw", T.mdFaceRadius / 393 * 100)),
            ("--radius-md-table",
             "\(Int(T.mdFaceRadius))px"),
            // 表格令牌族（fix/table-style-parity：
            // Web --md-table-* 同名同值，值出
            // T.mdTable* 单点不另抄）。
            ("--md-table-line-height",
             "\(T.mdTableLineHeight)"),
            ("--md-table-cell-pad-v",
             "\(Int(T.mdTableCellPadV))px"),
            ("--md-table-cell-pad-h",
             "\(Int(T.mdTableCellPadH))px"),
            ("--md-table-min-w",
             "\(Int(T.mdTableMinWidth))px"),
            ("--md-table-cell-max-w",
             "\(Int(T.mdTableCellMaxWidth))px"),
            ("--md-table-margin-v",
             "\(T.mdTableMarginV)px"),
            ("--md-table-separator-w",
             "\(Int(T.mdTableSeparatorWidth))px"),
            ("--md-table-separator",
             css(T.mdTableSeparatorUI)),
            ("--radius-md-inline",
             "\(Int(T.mdFaceInlineRadius))px"),
            ("--radius-md-inline-face",
             "\(Int(T.mdFaceInlineFaceRadius))px"),
            ("--radius-md-highlight",
             "\(Int(T.mdFaceHighlightRadius))px"),
            ("--radius-22", String(format:
                "%.4fcqw", Radius.cardS / 393 * 100)),
            ("--radius-32", String(format:
                "%.4fcqw", Radius.cardL / 393 * 100)),
            ("--radius-33", String(format:
                "%.4fcqw", Radius.titleCapsule / 393 * 100)),
            // 媒体间隙（fix_export_fidelity_full_
            // 20261205 比例制改判）：导出几何按编
            // 辑页宽 393 的比例复刻——间隙以 cqw
            // 发出（4/393），393 宽处与编辑页 4pt
            // 逐值相等、任意渲染宽自动同构；旧
            // px 字面在宽渲染面相对缩水（612 处
            // 应为 6.2 却恒 4），同 --todo-d 改判。
            // 单位 vw→cqw 改判（fix_export_print_
            // scale_20261205）：打印格式化器布局
            // 视口（≈765 CSS px）与 vw 参照（离
            // 屏 WebView 框 612）分家、vw 量在打
            // 印面恒按 612/765≈0.80 缩水（用户
            // 2026-12-05 同篇实测：待办圆径/页眉
            // 钮径 ×0.807、页眉带居中窄化）；cqw
            // 参照页面包装层实宽（.moment-export-
            // page / 合并分段 section 的 container
            // 单点），两面同构、构造上无第二量尺。
            ("--media-gap", String(format: "%.4fcqw",
                MediaGeom.gap / 393 * 100)),
        ]
        for variant in ["note", "tip", "warning",
                        "important", "caution"] {
            v.append(("--callout-\(variant)-bg",
                      css(T.mdFaceCalloutBgUI(
                          variant))))
            v.append(("--callout-\(variant)-icon",
                      css(T.calloutAccentUI(variant))))
        }
        // 字号变量（U7）：全部经 FontFactory/Marks
        // 梯度在导出当刻量得实际渲染 pointSize——
        // FontHub 有效类别（跟随系统解析档或用户
        // 自选档）变，导出字号随之变；CSS 正文零
        // 写死字号。梯度与编辑页 baseFont 同点：
        // 正文 16、标题梯 26/21/18/17（title1/2/3
        // 样式缩放）、引用/提示 14 subheadline、
        // 代码 13 mono、胶囊 = fieldFont、meta =
        // 10 caption2、小字 12 caption1。
        func px(_ f: UIFont) -> String {
            // 字阶倍率（exportTheme typeScale）：
            // 字号变量族同乘，胶囊 cqw 字号不入。
            let n = f.pointSize * theme.typeFactor
            return n == n.rounded()
                ? "\(Int(n))px"
                : String(format: "%.1fpx", n)
        }
        v.append(contentsOf: [
            ("--font-body", px(Marks.dynFont(size: 16))),
            // 胶囊内字体比例制（fix_pdf_pill_
            // scale_20261225）：标题/meta 只供标题
            // 胶囊消费，胶囊几何（钮/头像/内距/
            // 最小宽）全按页宽比例缩放，此二字号
            // 若保持 px 绝对，612 纸面相对缩水至
            // 393/612≈64%（用户真机实报 PDF 胶囊
            // 明显偏小、HTML 手机宽正常）。改 cqw
            // 发出（值/393），393 宽处与编辑页逐
            // 值相等、任意渲染宽同构；正文字号族
            // 不入比例制不变。
            ("--font-title", String(format: "%.4fcqw",
                TitleTextField.fieldFont().pointSize
                    / 393 * 100)),
            ("--font-meta", String(format: "%.4fcqw",
                Marks.dynFont(size: 10,
                    style: .caption2).pointSize
                    / 393 * 100)),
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
            // MD 解析树标题梯尾两级（MdBlockView
            // 硬梯 13/11，与 typed 标题的
            // headingPointSize（≥4 恒 17）是编辑
            // 页既有双口径、各自同形）：仅
            // .md-tree 作用域消费。
            ("--font-h5", px(Marks.dynFont(
                size: 13, weight: .bold,
                style: .subheadline))),
            ("--font-h6", px(Marks.dynFont(
                size: 11, weight: .bold,
                style: .footnote))),
            // 标注标题（编辑页 MdCalloutView /
            // BlockRow 同值 15 bold subheadline）。
            ("--font-quote-mark", px(Marks.dynFont(
                size: 18, weight: .bold,
                style: .body))),
            ("--font-table-head", px(Marks.dynFont(
                size: T.mdTableHeadSize, weight: .bold,
                style: .subheadline))),
            ("--font-table", px(Marks.dynFont(
                size: T.mdTableFontSize,
                style: .subheadline))),
            ("--font-callout-title", px(Marks.dynFont(
                size: 15, weight: .bold,
                style: .subheadline))),
            // 脚注字号（MdBlockView Footnotes 13）。
            ("--font-foot", px(Marks.dynFont(
                size: 13, style: .footnote))),
            ("--font-quote", px(Marks.dynFont(
                size: T.mdFaceQuoteSize,
                style: .subheadline))),
            ("--font-callout", px(Marks.dynFont(
                size: 14, style: .subheadline))),
            ("--font-code", px(Marks.dynFont(
                size: 13, mono: true))),
            ("--font-small", px(Marks.dynFont(
                size: 12, style: .caption1))),
        ])
        // 待办圆径（fix_export_todo_inset_
        // 20261204 立、fix_export_fidelity_
        // full_20261205 比例制改判）：编辑页勾
        // 选字形口径单点——title2 派生基准 22、
        // 封顶 30（MomentEditorBlockRow 的
        // min(f22, 30) 同式）；导出两面共用本
        // 派生（CSS ::before 圆径引用 var(--
        // todo-d)、自绘经 PdfDrawTheme 解析同
        // 值），禁任一面另抄数字。发出单位改
        // cqw（值/393）：圆径是宽比例量（编辑
        // 页 22/393），px 字面在 612 渲染面只
        // 占 3.6% 而编辑页占 5.6%——用户
        // 2026-12-05 裁导出几何一律按编辑页
        // 宽比例复刻，px 形态同批退役。cqw 口
        // 径见 --media-gap 注（fix_export_
        // print_scale_20261205：vw 在打印面
        // 参照错位、圆径实测 ×0.807）。
        let todoD = min(Marks.dynFont(
            size: 22, style: .title2).pointSize, 30)
        v.append(("--todo-d", String(format:
            "%.4fcqw", todoD / 393 * 100)))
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
            size: T.mdFaceQuoteSize,
            style: .subheadline)
        let calloutF = Marks.dynFont(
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
            ("--line-callout", lh(calloutF, 1.65)),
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
        // 高增量和，正增才计）。页眉总账改判
        // （fix_export_fidelity_full_20261205）：
        // 坞栈 (top 7 + 头像 72 + gap 6 = 85) 是
        // 宽比例量、按编辑页宽 393 以 vw 发出
        // （85/393 = 21.6285cqw），胶囊高为字体
        // 派生量保持 px——--header-h = calc(vw
        // 栈 + px 胶囊)，393 宽处 = 85 + pillH
        // 与编辑页逐值相等、宽面自动同构；旧
        // 账 (101 + pillH) 的 +16「留白」系静态
        // 总账虚构量（编辑页坞底 151 后首块仅
        // 隔正文顶 padding 4），同批退役，首块
        // 顶改由 shell 顶 padding 0 + 页眉下距
        // 0 + 正文顶 padding 4 组成 155 全账
        // （CSS 结构段）。自绘面不解析本变量，
        // 由 PdfDrawTheme 以同式自组（85k +
        // pillH）。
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
        // 胶囊高比例制（fix_pdf_pill_scale_
        // 20261225）：胶囊是页眉 chrome 几何面，
        // 与坞栈/钮/头像同按页宽比例缩放——旧
        // px 绝对在 612 纸面相对缩水至约 64%
        // （66/612 对编辑页 66/393），用户真机
        // 实报 PDF 胶囊偏小。改 cqw 发出（值/
        // 393），393 宽处逐值相等；字体增量
        // delta 同入比例（字号档放大随胶囊同
        // 缩）。页眉总账随之纯 cqw 单式。
        v.append(contentsOf: [
            ("--pill-h", String(format: "%.4fcqw",
                pillH / 393 * 100)),
            ("--header-h", String(format: "%.4fcqw",
                (85 + pillH) / 393 * 100)),
        ])
        // 色板覆写（exportTheme palette）：变量
        // 生成单点换值，paper 空表逐像素不变；
        // 边距基准认现行 shell 横向内距 4.0712%。
        for (k, value) in theme.paletteVars(dark: dark) {
            if let i = v.firstIndex(
                where: { $0.0 == k }) {
                v[i].1 = value
            } else {
                v.append((k, value))
            }
        }
        if theme.margin != "regular" {
            v.append(("--export-margin-base", "4.0712%"))
        }
        return v
    }

    /// :root 变量声明串（钉在 <html style> 与
    /// <style> 首段双面：style 属性保打开端不依
    /// 赖样式表解析序，style 段供类内 var() 引用
    /// ——与 Web 导出钉 vars 于 html style 同式，
    /// 此处合并一段 :root{} 达成同效）。
    static func rootDecl(
        dark: Bool,
        theme: ExportThemeTokens = ExportThemeStore.active
    ) -> String {
        vars(dark: dark, theme: theme)
            .map { "\($0.0):\($0.1)" }
            .joined(separator: ";")
    }

    /// 结构 CSS 全文（变量经 var() 引用、零色值字
    /// 面；字体栈为结构字面，与 Web 导出同栈）。
    /// 几何总判据（fix_export_fidelity_full_
    /// 20261205，用户 2026-12-05 裁）：导出几何
    /// 一律按编辑页宽比例复刻——编辑页基准宽
    /// 393，全部横向量（列内缩/各块行内量/页眉
    /// chrome 尺寸与位移）以 %（对包含块）或
    /// cqw（对页面包装层实宽）发出，393 宽处与
    /// 编辑页 pt 值逐值相等、任意渲染宽（屏面
    /// /612 量测面/765 打印布局）自动同构；字
    /// 体派生量
    /// （字号/行高/胶囊高）保持绝对（字号跟随
    /// App 当前档定案）；纵向量除首块顶外沿
    /// 字体流（em/px）不入比例制。旧判据（打印
    /// 管线推导：总内缩 61.35 = 16mm + 16px、
    /// 屏面 16px 绝对）同批退役——其在编辑页
    /// 上的等值仅在 393 屏面成立，纸面把内缩
    /// 放大到编辑页的 3.8 倍、列宽压到 80%
    /// （编辑页 91.9%），0.9.117 装机用户以编
    /// 辑页同位对比判仍不足、量尺之争以编辑
    /// 页比例结案。提供者仍唯一：横向总内缩
    /// = shell padding-inline 单点（屏面/打印
    /// 面同值 4.0712%），@page margin 恒 0 保
    /// 背景全出血（背景绘画域口径不变）。
    /// 首块顶纵向改判（同批）：编辑页坞底 151
    /// + 正文顶 padding 4 = 首块 155；旧形
    /// shell 顶 24 + 页眉账 167（含虚构留白
    /// 16）+ 页眉下距 28 + 4 = 223（窄屏面
    /// 213），多出 58–68 的死白同批清零——
    /// shell 顶 padding 0、页眉下距 0、窄屏
    /// @media 覆写（14px 横向偏编辑页 16、
    /// 18/32 纵向）整段退役。
    /// 待办行口径（fix_export_todo_inset_
    /// 20261204 立、20261205 比例化）：行内距
    /// 8 / 勾选槽 44 / 间隙 10（文起点 = 列左
    /// +62、文宽 = 列宽 −70）收敛编辑页单点
    /// 不变，三量改按列宽 361 比例发出（%）、
    /// 圆径 var(--todo-d) 已改 cqw（变量段），
    /// 槽内居中、行内垂直居中、已办 = 删除线
    /// + 变灰不变。自绘面 drawTodo 同式同值
    /// （k = 页宽/393 缩放）。
    /// 待办圆绘画序（fix_export_todo_check_
    /// 20261205）：圆与勾同格叠放——::before
    /// 与 .todo-check 同置 grid-area 1/1、圆为
    /// 非定位网格项先画、勾为 position:
    /// relative 内层元素后画，绘制次序由构造
    /// 保证（旧形 ::before 绝对定位 + 勾为裸
    /// 文本节点：定位伪元素恒压非定位文本、
    /// 已办蓝圆把白勾整幅盖住，118 装机用户
    /// 实报 PDF/HTML 双面同病）。
    /// 双栏中分隔线（2026-12-28 与编辑面栏界
    /// 只认中线对齐）：.export-columns 等宽两
    /// 栏 + gap 对称围绕容器中线，唯一区分 =
    /// 居中 1px 渐变线（--border-color，与
    /// Web 导出 flow 画法同式），栏自身零内距
    /// 零边框、不再单侧堆叠。PDF 打印主路复用
    /// 本 CSS、自绘回落 PdfDrawFlow.emitDual-
    /// Lane 同画法（页心中线 + 两侧等距）。
    /// 文档面内距基准（shell 4.0712%）是文档
    /// 几何、不随编辑面横屏形态改（不认 852
    /// 横屏缘距 70/内距 11）。
    /// 结构 CSS + cardLayout 变体 CSS（core 单
    /// 源 exportCardLayoutCss，只认非默认令牌
    /// 类、无声明逐像素不变）。
    static var css: String { baseCss + "\n"
        + exportCardLayoutCss() + "\n"
        + exportThemeCss }
    /// 页边距档 CSS（core EXPORT_THEME_CSS
    /// 同文，锁对账）：只认非默认档属性，
    /// 基准认 --export-margin-base。
    static let exportThemeCss =
        "html[data-export-theme-margin=\"narrow\"] "
        + ".moment-export-shell{padding-inline:"
        + "calc(var(--export-margin-base,4.0712%)*0.6)}"
        + "html[data-export-theme-margin=\"wide\"] "
        + ".moment-export-shell{padding-inline:"
        + "calc(var(--export-margin-base,4.0712%)*1.6)}"

    private static let baseCss = """
*{box-sizing:border-box}
html{color-scheme:light}
html[data-export-theme="dark"]{color-scheme:dark}
body{margin:0;color:var(--text-main);font-size:var(--font-body);font-weight:var(--font-weight-body);line-height:var(--line-body);font-family:-apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC",sans-serif;overflow-wrap:anywhere}
.moment-export-page{position:relative;container-type:inline-size;min-height:100vh;background:var(--page-bg)}
.export-bg{position:absolute;inset:0;z-index:0;overflow:hidden}
.export-bg img{width:100%;height:100%;object-fit:cover;display:block}
.export-bg .veil{position:absolute;inset:0}
.moment-export-shell{position:relative;z-index:1;box-sizing:border-box;width:min(100%,1120px);margin:0 auto;padding:0 4.0712% 40px;color:var(--text-main)}
.moment-export-header{position:relative;box-sizing:border-box;display:block;width:100cqw;height:var(--header-h);margin:0 0 0 calc(50% - 50cqw);padding:0}
.moment-export-control{box-sizing:border-box;position:absolute;top:1.7812cqw;display:grid;place-items:center;width:11.7048%;aspect-ratio:1/1;border:0.5px solid var(--glass-control-border);border-radius:50%;background:var(--glass-control-bg);color:var(--text-secondary)}
.moment-export-back{left:4.0712%}
.moment-export-more{right:4.0712%}
.moment-export-dock{position:absolute;top:1.7812cqw;left:15.7751%;right:15.7751%;display:flex;flex-direction:column;align-items:center;gap:1.5267cqw}
.moment-export-avatar{box-sizing:border-box;width:26.7658%;aspect-ratio:1/1;overflow:hidden;border:0.5px solid var(--glass-control-border);border-radius:50%;background:var(--glass-control-bg);display:flex;align-items:flex-end;justify-content:center}
.moment-export-avatar img{display:block;width:100%;height:100%;object-fit:cover}
.moment-export-avatar-fallback{display:flex;width:100%;height:100%;align-items:flex-end;justify-content:center;overflow:hidden}
.moment-export-title-pill{box-sizing:border-box;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.7634cqw;min-width:24.5353%;max-width:100%;height:var(--pill-h);overflow:hidden;padding:0 7.4349%;border:0.5px solid var(--glass-control-border);border-radius:var(--radius-33);background:var(--glass-control-bg)}
.moment-export-title-pill .note-title{box-sizing:border-box;max-width:100%;margin:0;color:var(--text-main);font-weight:700;font-size:var(--font-title);line-height:1.3;letter-spacing:-.2px;text-align:center;overflow-wrap:anywhere}
.moment-export-meta{width:100%;color:var(--text-secondary);font-size:var(--font-meta);line-height:1.2;text-align:center;white-space:nowrap}
.editor-body{box-sizing:border-box;min-height:0;padding:4px 0;color:var(--text-main);font-size:var(--font-body);line-height:var(--line-body);overflow-wrap:anywhere}
.editor-body>*:first-child{margin-top:0}
.editor-body>*:last-child{margin-bottom:0}
.editor-body p{margin:0 0 .5em}
.note-paragraph{margin:0 0 .5em}
.editor-body ul{margin:.4em 0;padding-left:7.1247cqw}
.editor-body ol{margin:.4em 0;padding-left:7.1247cqw}
.editor-body ul ul,.editor-body ol ul{padding-left:4.8346cqw}
.editor-body ul ol,.editor-body ol ol{padding-left:5.5979cqw}
.editor-body li{padding:2px 0}
.editor-body h1,.editor-body h2,.editor-body h3,.editor-body h4,.editor-body h5,.editor-body h6{line-height:var(--line-h);margin:.65em 0 .3em;font-weight:700}
.editor-body h1{font-size:var(--font-h1);line-height:var(--line-h1)}
.editor-body h2{font-size:var(--font-h2)}
.editor-body h3{font-size:var(--font-h3)}
.editor-body h4,.editor-body h5,.editor-body h6{font-size:var(--font-h4)}
.editor-body a{color:var(--color-accent);text-decoration:underline;text-decoration-thickness:.08em;text-underline-offset:.16em;text-decoration-color:color-mix(in srgb,var(--color-accent) 35%,transparent)}
.editor-body blockquote{position:relative;margin:.75em 0;padding:10px 3.8781% 10px 5.3435%;font-size:var(--font-quote);line-height:var(--line-quote);background:var(--md-face-bg);border:.5px solid var(--md-face-border);border-radius:var(--radius-md-face);color:var(--text-main)}
.editor-body blockquote::before{content:"“";position:absolute;left:1.5267%;top:7px;font-size:var(--font-quote-mark);font-weight:700;color:var(--label-accent)}
.note-todo{display:flex;gap:2.7701%;align-items:center;margin:0 0 .65em;padding:0 2.2161%}
.todo-checkbox{flex:0 0 auto;width:12.1884%;aspect-ratio:1/1;display:grid;place-items:center;color:#fff;font-size:calc(var(--todo-d)*.55);line-height:1}
.todo-checkbox::before{content:"";grid-area:1/1;width:var(--todo-d);height:var(--todo-d);box-sizing:border-box;border:1.5px solid var(--check-border);border-radius:50%}
.todo-checkbox.is-checked::before{background:var(--check-checked);border-color:var(--check-checked)}
.todo-check{grid-area:1/1;position:relative}
.note-todo.is-checked .todo-text{color:var(--text-muted);text-decoration:line-through}
.note-callout{margin:.75em 0;padding:12px 3.8781%;font-size:var(--font-callout);line-height:var(--line-callout);border-radius:var(--radius-md-face)}
.callout-header{display:flex;align-items:center;gap:8px;margin-bottom:4px}
.callout-icon{display:inline-flex;flex:0 0 auto;width:24px;height:24px;align-items:center;justify-content:center;border-radius:999px;background:var(--glass-control-bg);border:.5px solid var(--glass-control-border);font-weight:700;font-size:var(--font-small);line-height:1}
.note-callout .callout-title{font-weight:700;font-size:var(--font-callout-title);color:var(--text-main);line-height:1.2}
.editor-body pre{max-width:100%;overflow:auto;padding:12px 3.8781%;border:.5px solid var(--md-face-border);border-radius:var(--radius-md-face);background:var(--code-bg);font-size:var(--font-code);line-height:var(--line-code);font-family:ui-monospace,Menlo,Consolas,monospace;white-space:pre-wrap;overflow-wrap:anywhere}
.editor-body code{font-family:ui-monospace,Menlo,Consolas,monospace;font-size:.88em;background:var(--md-face-inline-code-bg);padding:1px 5px;border-radius:var(--radius-md-inline)}
.editor-body pre{margin:.65em 0}.editor-body pre code{background:transparent;padding:0;font-size:inherit}
mark.moment-highlight{background:var(--fill-highlight);color:var(--text-main);border-radius:var(--radius-md-highlight);padding:1px 3px}
.editor-body s,.editor-body del{background:var(--fill-hover);padding:0 2px}
.math-inline{display:inline-block;vertical-align:middle;background:var(--md-face-math-bg);border-radius:var(--radius-md-inline);padding:1px 4px}
.math-inline svg{display:block}
.math-display{display:block;width:fit-content;max-width:100%;text-align:center;margin:.75em auto;padding:12px 14px;overflow-x:auto;background:var(--md-face-math-bg);border:.5px solid var(--md-face-border);border-radius:var(--radius-md-face)}
.math-source{color:var(--math-fail);font-family:ui-monospace,Menlo,Consolas,monospace}
.note-media{margin:8px 0}
.note-image img,.note-attachment-image img{display:block;max-width:100%;height:auto;border-radius:var(--radius-22)}
.gallery-grid{display:grid;grid-template-columns:1fr 1fr;gap:var(--media-gap)}
.gallery-grid img{display:block;width:100%;height:100%;object-fit:cover;border-radius:var(--radius-22)}
.media-placeholder{padding:24px 3.8781%;border:1px dashed var(--border-color);border-radius:var(--radius-22);color:var(--text-secondary);text-align:center}
.img-text-card,.img-text-row{overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-22);background:var(--glass-content-bg)}
.img-text-card img{display:block;width:100%;max-width:100%;height:auto;object-fit:cover}
.itc-text,.itr-text{padding:12px 3.8781%;font-size:var(--font-quote);white-space:pre-wrap}
.itc-text .muted,.itr-text .muted{color:var(--text-secondary)}
.img-text-row{display:flex;min-height:181px}
.itr-img{flex:0 0 50%;overflow:hidden}
.itr-img img{width:100%;height:100%;object-fit:cover;display:block}
.itr-text{flex:1;overflow:hidden}
.note-link-card{overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-32);background:var(--glass-content-bg)}
.editor-body .lkc-link{display:block;text-decoration:none;color:inherit}
.lkc-cover{display:block;width:100%;aspect-ratio:2.4/1;overflow:hidden}
.lkc-cover img{display:block;width:100%;height:100%;object-fit:cover}
.lkc-body{display:block;padding:10px 3.8781% 12px}
.lkc-title{display:block;font-size:var(--font-quote);font-weight:700;line-height:1.4;color:var(--text-main)}
.lkc-subtitle,.lkc-source{display:block;font-size:var(--font-small);color:var(--text-secondary)}
.lkc-source{margin-top:2px}
.link-card-skeleton{display:block}
.link-card-skeleton-cover{display:block;width:100%;aspect-ratio:2.4/1;background:var(--glass-content-bg);box-shadow:inset 0 -1px var(--border-color)}
.link-card-skeleton-body{display:flex;flex-direction:column;gap:8px;padding:10px 3.8781% 12px}
.link-card-skeleton-line{display:block;height:12px;border-radius:6px;background:var(--border-color)}
.attachment-card{overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-32);background:var(--glass-content-bg)}
.attachment-card a,.attachment-card-inner{display:flex;align-items:center;gap:2.7701%;padding:16px 5.5399%;text-decoration:none;color:inherit}
.attachment-icon{flex:0 0 auto}
.attachment-info{flex:1;overflow:hidden}
.attachment-name{display:block;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.attachment-meta{display:block;font-size:var(--font-small);color:var(--text-secondary)}
.attachment-hint{flex:0 0 auto;font-size:var(--font-small);color:var(--text-secondary)}
.note-video video{display:block;width:100%;max-width:100%;border-radius:var(--radius-22)}
.note-decorative-divider{display:flex;align-items:center;gap:3.3241%;margin:0 0 .65em;color:var(--text-secondary)}
.note-decorative-divider hr{flex:1;border:0;border-top:1px solid var(--border-color)}
.note-divider{border:0;height:1px;background:linear-gradient(to right,transparent,var(--border-color),transparent);margin:6px 0}
.mn-tag{color:var(--label-accent);background:var(--md-face-tag-bg);border-radius:999px;padding:1px 7px}
.mn-atom{display:inline-block;margin:0 4px;max-width:100%;vertical-align:baseline;padding:3px 10px;border-radius:var(--radius-md-inline-face);overflow-wrap:anywhere}
.mn-atom-quote{background:var(--md-face-bg);border:.5px solid var(--md-face-border);font-size:var(--font-quote);line-height:var(--line-quote);color:var(--text-main)}
.mn-atom-mark{font-weight:700;color:var(--label-accent);margin-right:2px}
.mn-atom-callout{position:relative;padding-left:34px;font-size:var(--font-callout);line-height:var(--line-callout);color:var(--text-main)}
.mn-atom-chip{position:absolute;left:10px;top:50%;transform:translateY(-50%);display:inline-flex;align-items:center;justify-content:center;width:18px;height:18px;border-radius:999px;background:var(--glass-control-bg);border:.5px solid var(--glass-control-border);font-weight:700;font-size:var(--font-small);line-height:1}
.mn-atom-title{font-weight:700;font-size:var(--font-callout-title)}
.mn-atom-code{background:var(--code-bg);border:.5px solid var(--md-face-border);border-radius:var(--radius-md-inline);font-family:ui-monospace,Menlo,Consolas,monospace;font-size:var(--font-code);color:var(--text-main);white-space:pre-wrap}
.mn-atom-code code{background:none;padding:0;font-size:inherit}
.editor-body pre[data-lang]{position:relative;padding-right:76px}
.editor-body pre[data-lang]::after{content:attr(data-lang);position:absolute;top:8px;right:10px;padding:1px 8px;border-radius:999px;color:var(--text-secondary);font-size:var(--font-small);pointer-events:none}
.mn-atom-code[data-lang]::after{content:attr(data-lang);margin-left:6px;padding:0 6px;border-radius:999px;color:var(--text-secondary);font-size:var(--font-small);pointer-events:none}
.mn-atom-heading{background:var(--md-face-bg);border:.5px solid var(--md-face-border);font-weight:700;color:var(--text-main)}
.mn-atom-todo,.mn-atom-bulleted-list,.mn-atom-numbered-list{background:var(--md-face-bg);border:.5px solid var(--md-face-border);color:var(--text-main)}
.mn-atom-mathBlock,.mn-atom-formula{background:var(--md-face-math-bg);border:.5px solid var(--md-face-border);font-family:ui-monospace,Menlo,Consolas,monospace;color:var(--text-main)}
.mn-atom-divider{background:var(--md-face-bg);border:.5px solid var(--md-face-border);color:var(--text-secondary)}
.mn-atom-image,.mn-atom-gallery,.mn-atom-imageTextRow{background:var(--md-face-bg);border:.5px solid var(--md-face-border);border-radius:999px;font-size:var(--font-small);font-weight:700;color:var(--text-main)}
.wiki-link{color:var(--color-accent);text-decoration:underline dotted}
.md-tree h5{font-size:var(--font-h5)}
.md-tree h6{font-size:var(--font-h6)}
.md-para{margin:0}
.md-image{display:block;max-width:100%;height:auto;border-radius:var(--radius-10);margin:6px 0}
.md-task{display:flex;gap:2.7701%;align-items:center}
.md-checkbox{flex:0 0 auto;width:12.1884%;aspect-ratio:1/1;display:grid;place-items:center;color:#fff;font-size:calc(var(--todo-d)*.55);line-height:1}
.md-checkbox::before{content:"";grid-area:1/1;width:var(--todo-d);height:var(--todo-d);box-sizing:border-box;border:1.5px solid var(--check-border);border-radius:50%}
.md-checkbox.is-checked::before{background:var(--check-checked);border-color:var(--check-checked)}
.md-task-body{flex:1;min-width:0}.md-task:has(.md-checkbox.is-checked) .md-task-body{color:var(--text-muted);text-decoration:line-through}.editor-body sup{color:var(--color-accent);text-decoration:underline}
.md-table-wrap{width:fit-content;max-width:100%;overflow-x:auto;overscroll-behavior-x:contain;margin:var(--md-table-margin-v) 0;background:var(--md-face-bg);border:.5px solid var(--md-face-border);border-radius:var(--radius-md-table);font-size:var(--font-table);line-height:var(--md-table-line-height)}
.md-table{width:max-content;min-width:var(--md-table-min-w);border-collapse:separate;border-spacing:0;font-size:var(--font-table);line-height:var(--md-table-line-height)}
.md-table thead tr th:first-child{border-top-left-radius:var(--radius-md-table)}
.md-table thead tr th:last-child{border-top-right-radius:var(--radius-md-table)}
.md-table tbody tr:last-child td:first-child{border-bottom-left-radius:var(--radius-md-table)}
.md-table tbody tr:last-child td:last-child{border-bottom-right-radius:var(--radius-md-table)}
.md-table th{font-size:var(--font-table-head);font-weight:700;color:var(--text-main);background:var(--fill-subtle);padding:var(--md-table-cell-pad-v) var(--md-table-cell-pad-h);border-bottom:var(--md-table-separator-w) solid var(--md-table-separator);vertical-align:middle;overflow-wrap:anywhere;max-width:var(--md-table-cell-max-w)}
.md-table td{font-size:var(--font-table);padding:var(--md-table-cell-pad-v) var(--md-table-cell-pad-h);vertical-align:middle;overflow-wrap:anywhere;max-width:var(--md-table-cell-max-w)}
.md-table tbody tr:not(:last-child) td{border-bottom:var(--md-table-separator-w) solid var(--md-table-separator)}
.md-footnotes{border-top:1px solid var(--border-color);margin-top:1em;padding-top:8px;font-size:var(--font-foot);color:var(--text-secondary)}
.md-fn{margin:3px 0}
.md-fn-num{margin-right:6px}
.md-fn-back{color:var(--color-accent);margin-left:5px}
.export-columns{display:flex;gap:7.7562%;align-items:flex-start;background-image:linear-gradient(to right,transparent calc(50% - .5px),var(--border-color) calc(50% - .5px),var(--border-color) calc(50% + .5px),transparent calc(50% + .5px));background-repeat:no-repeat}
.export-col{flex:1 1 0;min-width:0}
.export-col>*:first-child{margin-top:0}
@page{size:auto;margin:0}
@media print{html,body{height:100%;print-color-adjust:exact;-webkit-print-color-adjust:exact}body{padding:0}.moment-export-page{min-height:100%}.moment-export-shell{width:100%;max-width:none;margin:0;padding:0 4.0712% 40px}.moment-export-header{width:100cqw;margin:0 0 0 calc(50% - 50cqw);break-inside:avoid}.note-title{break-after:avoid}.note-media,.note-callout,.note-link-card,.attachment-card,.img-text-card,.img-text-row{break-inside:avoid}}
"""
}

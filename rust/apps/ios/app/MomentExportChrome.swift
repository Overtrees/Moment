// ── 导出页眉 chrome 与背景层（整链重写）：与
// Web 导出手工页眉同构——返回字形 / 72 头像圆 /
// 66 标题胶囊（内含 meta 副行）/ ••• 字形，静态
// 呈现（aria-hidden 于钮面、页眉带 aria-label）。
// meta 落位从编辑页真形态（fix_export_html_
// style_20261203）：双端编辑页 meta 恒在胶囊内
// （原生胶囊 VStack 标题+meta 同一玻璃面、Web
// .editor-title-meta 是 .editor-title-capsule 子
// 节点、快照克隆同然）；初版照 Web 兜底页眉把
// meta 排成胶囊外兄弟行，用户实报「副标题跑出
// 来了」，本批收口入胶囊。
// 字形 SVG 与 Web icons 的 export_back_markup /
// export_dots_markup 逐字同源；恐龙路径读
// DinoView.paths 单源（与应用内头像同一份 path
// 数据）；标题呈现走编辑页非编辑态口径（超 10
// 标量截断前 10 +「…」，全文入 title 属性——与
// Web chrome 快照的文本/title 分工同式）。
import Foundation

enum ExportChrome {
    /// 返回字形（Web export_back_markup 同源
    /// path；尺寸改判 fix_export_fidelity_
    /// full_20261205：字形 = 钮面 46 的 22 =
    /// 47.826%，随钮面比例缩放——px 定值在宽
    /// 渲染面相对缩水，与 chrome 比例制同批）。
    static let backMarkup =
        "<svg viewBox=\"0 0 24 24\" width=\"47.826%\" height=\"47.826%\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><polyline points=\"15 18 9 12 15 6\"></polyline></svg>"

    /// ••• 字形（Web export_dots_markup 同源，
    /// 尺寸改判同 backMarkup）。
    static let dotsMarkup =
        "<svg viewBox=\"0 0 24 24\" width=\"47.826%\" height=\"47.826%\" fill=\"currentColor\"><circle cx=\"5\" cy=\"12\" r=\"2\"></circle><circle cx=\"12\" cy=\"12\" r=\"2\"></circle><circle cx=\"19\" cy=\"12\" r=\"2\"></circle></svg>"

    /// 恐龙兜底（Web export_avatar_fallback 同
    /// 形：线稿 = 头像 72 的 60 = 83.333%、
    /// 下移 = 线稿高 16.667%（原 10px 同值）、
    /// 描边 icon-muted 令牌色；比例改判同
    /// backMarkup）。
    static func dinoFallback(dark: Bool) -> String {
        let paths = DinoView.paths.map {
            "<path d=\"\($0)\"></path>"
        }.joined()
        // 线宽/白边读 DinoView 令牌单源（深12/
        // 浅22+白边4），与头像面/PDF 同形，勿
        // 硬编码。白边层白线 30 先画、原色覆上。
        let line = Int(DinoView.strokeWidth(dark: dark))
        let outline = Int(
            DinoView.whiteOutlineWidth(dark: dark))
        let under = outline > 0
            ? "<g stroke=\"#ffffff\" stroke-width=\""
                + "\(line + 2 * outline)\">" + paths
                + "</g>"
            : ""
        return "<span class=\"moment-export-avatar-fallback\""
            + " aria-hidden=\"true\">"
            + "<svg viewBox=\"0 0 512 512\""
            + " width=\"83.333%\" fill=\"none\""
            + " stroke=\"var(--color-icon-muted)\""
            + " stroke-width=\"\(line)\""
            + " stroke-linecap=\"round\""
            + " stroke-linejoin=\"round\""
            + " style=\"transform:translateY(16.667%)\">"
            + under + paths + "</svg></span>"
    }

    /// 头像面：自定义头像过图片白名单（Web 页眉
    /// 头像同走 safeImageUrl 口径，被拦回落恐龙）；
    /// 无自定义头像恒恐龙。
    static func avatarMarkup(
        _ ctx: ExportContext) -> String {
        if let u = ctx.avatarDataURL {
            let safe = safeImageUrl(url: u)
            if !safe.isEmpty {
                return "<img src=\"\(escapeAttr(text: safe))\""
                    + " alt=\"avatar\">"
            }
        }
        return dinoFallback(dark: ctx.dark)
    }

    /// 页眉全量（高 = --header-h 变量：坞栈
    /// top 7 + 头像 72 + gap 6 按编辑页宽 393
    /// 比例化为 cqw + 胶囊 --pill-h（默认档 66、
    /// 内含 meta，字体派生保持 px）的 calc 总
    /// 账——fix_export_fidelity_full_20261205
    /// 改判，旧账的 +16 留白系虚构量已退役；
    /// 随字号档由 ExportTheme 按编辑页
    /// capsuleHeight 同式量得；更旧 185 定值含
    /// 胶囊外 meta 的重复计账，随 meta 入胶囊
    /// 退役）。
    static func header(_ ctx: ExportContext) -> String {
        // 呈现标题：编辑页非编辑态截断口径（超
        // 10 标量 → 前 10 +「…」），全文入 title
        // 属性；空标题回退未命名（displayTitle
        // 已在上下文侧落定）。
        let full = ctx.displayTitle
        let shown = full.unicodeScalars.count > 10
            ? scalarPrefix(full, 10) + "…" : full
        return """
        <header class="moment-export-header" aria-label="\(escapeAttr(text: Lang.t("export.header_aria")))" style="height:var(--header-h)"><span class="moment-export-control moment-export-back" aria-hidden="true">\(backMarkup)</span><div class="moment-export-dock"><div class="moment-export-avatar">\(avatarMarkup(ctx))</div><div class="moment-export-title-pill"><h1 class="note-title" title="\(escapeAttr(text: full))">\(escapeText(text: shown))</h1><div class="moment-export-meta">\(escapeText(text: ctx.subtitle))</div></div></div><span class="moment-export-control moment-export-more" aria-hidden="true">\(dotsMarkup)</span></header>
        """
    }

    /// 背景层：有背景图时出背景层（绝对定位贴
    /// 页面包装层全幅全高、图 cover + 面纱匀色
    /// 层，alpha 经 BgVeilPolicy 在上下文侧派
    /// 生）；无图回空串（底色由 body 的
    /// background-color 承担）。编辑页背景的模
    /// 糊本体不可静态复刻——以面纱层等价其视觉
    /// 语义（报告 §3 登记近似）。
    static func backgroundLayer(
        _ ctx: ExportContext) -> String {
        guard let bg = ctx.bgImageDataURL else {
            return ""
        }
        let alpha = String(format: "%.3f",
                           ctx.bgVeilAlpha)
        return "<div class=\"export-bg\">"
            + "<img src=\"\(bg)\" alt=\"\">"
            + "<div class=\"veil\" style=\"background:"
            + "\(ctx.bgVeilCSS);opacity:\(alpha)\">"
            + "</div></div>"
    }
}

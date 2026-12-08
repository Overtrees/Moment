// 行内标记（上帝文件拆分 B5 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。Marks（行内标记 ⇄
// NSAttributedString 双向转换 + 动态字体/高亮
// 渲染）整段迁出（含原节注释头）。
import Foundation
import UIKit

// ── 行内标记 ⇄ NSAttributedString ─────────────────
enum Marks {
    /// 文字大小跟随系统（Dynamic Type）：Web 的 14/16/19
    /// 分级是接不到系统设置时的替代口径；原生有系统 API
    /// 则走更优路——UIFontMetrics 按文本样式缩放基准字。
    /// 实现已收口单源工厂（fix_dynamic_type_follow）：
    /// 缩放以 FontHub 类别的显式 trait 计算，不依赖调
    /// 用点当时的环境 trait；本体只作编辑器/MD 链的
    /// 具名入口，勿在此再造 metrics。
    static func dynFont(size: CGFloat,
                        weight: UIFont.Weight = .regular,
                        style: UIFont.TextStyle = .body,
                        mono: Bool = false) -> UIFont {
        FontFactory.uiFont(size: size, weight: weight,
                           style: style, mono: mono)
    }

    /// 双栏（spread）视口宽：>0 时标题字号走 Web 的
    /// vw clamp（editor.css @media spread 段）；由
    /// EditorView.syncWide 喂入，非双栏置 0。
    static var spreadWidth: CGFloat = 0

    /// 标题字号梯度单点（Web --md-heading 同源）：非双栏
    /// 基准梯 28 / 23 / 20 / 17（level 1/2/3/4+）。编辑
    /// 器标题块字号（baseFont）与斜杠菜单标题图标的成
    /// 比例映射共用此梯，不另立第二份数字。
    static func headingPointSize(level: Int) -> CGFloat {
        level <= 1 ? 28 : level == 2 ? 23
            : level == 3 ? 20 : 17
    }

    static func baseFont(for block: BlockState) -> UIFont {
        switch block.type {
        case "heading":
            // Web --md-heading 尺度：28 / 23 / 20，字重 750；
            // 双栏时按 vw clamp 收窄（h1: clamp(23, 2.4vw,
            // 28)、h2: clamp(20, 2vw, 23)、h3: clamp(17,
            // 1.7vw, 20)）。
            let vw = Marks.spreadWidth
            let size: CGFloat
            if vw > 0 {
                size = block.level <= 1
                    ? min(28, max(23, vw * 0.024))
                    : block.level == 2
                    ? min(23, max(20, vw * 0.020))
                    : min(20, max(17, vw * 0.017))
            } else {
                size = headingPointSize(level: block.level)
            }
            let style: UIFont.TextStyle = block.level <= 1
                ? .title1 : block.level == 2 ? .title2 : .title3
            // 字重：原 750 以 .heavy 近似（线 1
            // #3）；2026-11-29 两档改判后标题恒
            // 系统粗体（.bold 700），heavy 退役。
            return dynFont(size: size, weight: .bold,
                           style: style)
        case "quote", "callout":
            return dynFont(size: 14, style: .subheadline)
        case "codeBlock":
            return dynFont(size: 13, mono: true)
        default:
            return dynFont(size: 16)
        }
    }

    /// 节奏段落样式单点（行高倍数）：单块面
    /// withRhythm 与游程面 RunStyle 共用本表，不另
    /// 立第二份数字（文本层原生化重构 S1 提取，行
    /// 为等价——withRhythm 本体改走本单点）。
    /// 行高倍数单点（rhythmStyle 与列表标记纵
    /// 向对齐共读，不另立第二份数字）。
    static func rhythmMultiple(for block: BlockState)
        -> CGFloat {
        switch block.type {
        case "heading":
            // H1 行高 1.2、余 1.28（线 1 #5）。
            return block.level <= 1 ? 1.2 : 1.28
        case "quote": return 1.6
        case "callout": return 1.65
        case "codeBlock": return 1.6
        default: return 1.75
        }
    }

    static func rhythmStyle(for block: BlockState)
        -> NSMutableParagraphStyle {
        let ps = NSMutableParagraphStyle()
        ps.lineHeightMultiple = rhythmMultiple(for: block)
        return ps
    }

    /// 列表标记（• / N.）纵向偏移单点：正文行
    /// 盒经 lineHeightMultiple 放大、基线随
    /// ascender 等比下移，标记 Text/绘制按自然
    /// 行高顶对齐恒偏高（模拟器观察错位）——
    /// 偏移 = ascender ×（倍数 − 1）使标记基
    /// 线与首行正文基线同高；承载 inset 由消
    /// 费面另加。预览/单块列表/游程面饰三面
    /// 共读本式，旧定值（0/3/3）退役。
    static func listMarkerTopOffset(
        font: UIFont, block: BlockState) -> CGFloat {
        font.ascender
            * (rhythmMultiple(for: block) - 1)
    }

    /// 阅读节奏（Web .editor-body 口径）：正文行高 1.75、
    /// 引用/提示 1.6、标题 1.28——以段落样式覆到整串。
    static func withRhythm(_ attr: NSAttributedString,
                           block: BlockState)
        -> NSAttributedString {
        let ps = rhythmStyle(for: block)
        let out = NSMutableAttributedString(attributedString: attr)
        let full = NSRange(location: 0, length: out.length)
        out.addAttribute(.paragraphStyle, value: ps, range: full)
        if block.type == "heading", out.length > 0 {
            // 标题字距 −0.02em（线 1 #4）。
            let f = out.attribute(.font, at: 0,
                effectiveRange: nil) as? UIFont
            out.addAttribute(.kern,
                value: -(f?.pointSize ?? 16) * 0.02,
                range: full)
        }
        applyHighlightTint(out)
        return out
    }

    /// 高亮口径（Web 定案）：==…== 是字面文本（编辑态保
    /// 留字面、渲染侧切 <mark>）；编辑面只给字面段加底色
    /// 反馈（--fill-highlight rgba(255,204,0,.25)），不改
    /// 字体——避免回读把高亮误判成加粗。不入 runs 模型。
    static func applyHighlightTint(
        _ out: NSMutableAttributedString) {
        let s = out.string
        guard s.contains("==") else { return }
        let bg = T.fillHighlightUI
        var searchStart = s.startIndex
        while let open = s.range(
            of: "==", range: searchStart..<s.endIndex) {
            let afterOpen = open.upperBound
            guard let close = s.range(
                of: "==", range: afterOpen..<s.endIndex),
                close.lowerBound > afterOpen else {
                searchStart = afterOpen
                continue
            }
            let ns = NSRange(open.lowerBound..<close.upperBound,
                             in: s)
            out.addAttribute(.backgroundColor, value: bg,
                             range: ns)
            searchStart = close.upperBound
        }
    }

    /// 行内代码底（Web --code-bg 实色，动态明暗）：
    /// 值单源在 T.codeBgUI（与 codeBg 同账），此处
    /// 只作 Marks 内的具名入口（fix_dark_mode_full
    /// 归令，此前自持 trait 闭包散写同值）。
    static var inlineCodeBg: UIColor { T.codeBgUI }

    static func font(base: UIFont, bold: Bool, italic: Bool,
                     code: Bool) -> UIFont {
        if code {
            // 行内代码 0.85em（线 1 #9）。字重经工厂
            // derivedMono 单点（audit_full_20261129
            // G-7）：旧形态直造 monospacedSystemFont
            // 绕 effectiveWeight——系统粗体开启时正
            // 文 regular 档经工厂变粗、行内代码不响
            // 应，同行两态分叉（.bold 支恒等不受
            // 影响）。
            return FontFactory.derivedMono(
                pointSize: base.pointSize * 0.85,
                weight: bold ? .bold : .regular)
        }
        var traits = base.fontDescriptor.symbolicTraits
        if bold { traits.insert(.traitBold) }
        if italic { traits.insert(.traitItalic) }
        if let d = base.fontDescriptor.withSymbolicTraits(traits) {
            return UIFont(descriptor: d, size: base.pointSize)
        }
        return base
    }

    /// 正文基准色单点（fix_dark_mode_full 定案）：
    /// 普通 run 必须显式带动态前景色。旧形态 run
    /// 无前景色、只靠承载视图的 textColor 兜底——
    /// TextKit 2 承载下 textColor 不达已设置
    /// attributedText 的渲染，深色外观时正文恒渲
    /// 默黑（浅色下默黑恰与正色同值、不可见）；
    /// 同页 applyDoneStyle 的显式动态色却随外观
    /// 翻转，构成对照实证。链接/公式失败 run 在
    /// 下方分支后赋值覆写本基准，口径不变。
    /// 行内公式点按序号键（公式源区间线
    /// 2026-12-05）：mathTex run 在本串内按出现
    /// 序打序号（值 Int），承载（MdTextGroupView）
    /// 点按时以序号回查 MdSegsView 的组公式区间
    /// 表落点。仅预览面 MdRender 产生 mathTex；
    /// 编辑面 runs 无此键、恒不打标，runs(from:)
    /// 回读不消费此键、数据零侵入。
    static let mathTapIndexKey =
        NSAttributedString.Key("moment.mathTapIndex")

    /// 脚注引用键（P1 双端对齐 2026-12-07）：值 = 引用
    /// 序号 ref_id（"fn-x-ref-1"）。承载（MdTextGroupView）
    /// 据它在串内反查字符区间，回链点按由
    /// MdAnchorRegistry 定位——与 Web 的 `<a id="{ref_id}">`
    /// 同语义（href="#ref_id" 可落点）。
    static let footRefKey =
        NSAttributedString.Key("moment.footRef")

    /// 脚注定义键：值 = 定义锚点 id（"fn-x"，对应 Web
    /// `<li id="{item.id}">`）。正文 [^n] 点按时据它查
    /// 脚注定义块落点。
    static let footDefKey =
        NSAttributedString.Key("moment.footDef")

    static func attributed(runs: [[String: Any]],
                           base: UIFont,
                           baseColor: UIColor = T.textMainUI)
        -> NSAttributedString {
        let out = NSMutableAttributedString()
        var mathOrdinal = 0
        for r in runs {
            let t = r["text"] as? String ?? ""
            if t.isEmpty { continue }
            var attrs: [NSAttributedString.Key: Any] = [
                .font: font(base: base,
                            bold: r["bold"] as? Bool ?? false,
                            italic: r["italic"] as? Bool ?? false,
                            code: r["code"] as? Bool ?? false),
                .foregroundColor: baseColor,
            ]
            if r["code"] as? Bool ?? false {
                // 行内代码底色（Web --code-bg；padding/
                // radius 在属性串无对应面，登记近似）。
                attrs[.backgroundColor] = inlineCodeBg
            }
            if r["highlight"] as? Bool ?? false {
                // 高亮（Web .moment-highlight）：底
                // --fill-highlight + 字重 600。padding
                // 0.28em/radius 4 在 NSAttributedString
                // 无对应面（行内代码同例，登记近似）；
                // 字重以 weight trait 重建（与 bold
                // 叠加时 bold 轨优先，不再覆写）。
                attrs[.backgroundColor] = T.fillHighlightUI
                if !(r["bold"] as? Bool ?? false) {
                    // 粗体变体构造经工厂单点
                    // （refactor_bold_single_source：
                    // 原 descriptor 直造迁
                    // FontFactory.boldVariant）。
                    let f = attrs[.font] as? UIFont ?? base
                    attrs[.font] = FontFactory
                        .boldVariant(of: f)
                }
            }
            if r["underline"] as? Bool ?? false {
                attrs[.underlineStyle] = NSUnderlineStyle
                    .single.rawValue
            }
            if r["strikethrough"] as? Bool ?? false {
                attrs[.strikethroughStyle] = NSUnderlineStyle
                    .single.rawValue
                // 删除线底（Web .moment-strikethrough，
                // J2-M03）：--fill-hover 底；横 2px
                // padding 在 NSAttributedString 无对
                // 应面，沿行内标记近似口径登记。
                attrs[.backgroundColor] = T.fillHoverUI
            }
            if let link = r["_link"] as? String, !link.isEmpty,
               let u = URL(string: link) {
                attrs[.link] = u
                // 链接色/线型（Web editor.css:116-118、
                // 294-295，J2-M01）：--md-link-color
                // 前景 + 单线；Wiki 另加虚线 pattern。
                // 线厚 0.08em / offset 0.16em（Wiki
                // 0.18em）在 NSAttributedString 无对
                // 应面，登记近似。
                attrs[.foregroundColor] = T.linkBlueUI
                attrs[.underlineStyle] =
                    (r["wiki"] as? Bool ?? false)
                    ? NSUnderlineStyle.single.rawValue
                        | NSUnderlineStyle.patternDash.rawValue
                    : NSUnderlineStyle.single.rawValue
            }
            // 上下标（MD 预览 Sup/Sub 与脚注序号）：字号
            // 0.75 + 基线 ±0.35em（Web sup/sub 口径）。
            let sup = r["sup"] as? Bool ?? false
            let sub = r["sub"] as? Bool ?? false
            if sup || sub {
                let f = attrs[.font] as? UIFont ?? base
                attrs[.font] = UIFont(
                    descriptor: f.fontDescriptor,
                    size: f.pointSize * 0.75)
                attrs[.baselineOffset] =
                    (sup ? 1 : -1) * base.pointSize * 0.35
            }
            // 脚注双锚点（P1 双端对齐）：ref_id 供回链在
            // 串内反查字符区间、def id 供正文点按查定义
            // 块落点。两键只由 MdRender 产生（编辑面
            // runs 无此键），runs(from:) 回读不消费。
            if let refId = r["footRef"] as? String {
                attrs[footRefKey] = refId
            }
            if let defId = r["footDef"] as? String {
                attrs[footDefKey] = defId
            }
            // 行内公式（J1/E5，Web .math-inline）：快照
            // 就绪 → NSTextAttachment 随文排（bounds 以
            // 基线下沉量对齐）；失败 → 红色原码（Web
            // .math-source #CC0000）；未就绪 → 原码占位
            // （mono、正文色），MathImageStore 就绪发
            // 布后预览面重渲换图。mathTex 只由 MdRender
            // 产生，编辑面 runs 无此键、不受影响。
            var text = t
            if let tex = r["mathTex"] as? String {
                attrs[mathTapIndexKey] = mathOrdinal
                mathOrdinal += 1
                switch MathImageStore.shared.entry(
                    tex: tex, fontSize: base.pointSize) {
                case .ready(let img, let descent):
                    let att = NSTextAttachment()
                    att.image = img
                    att.bounds = CGRect(
                        x: 0, y: -descent,
                        width: img.size.width,
                        height: img.size.height)
                    attrs[.attachment] = att
                    attrs[.font] = base
                    text = "\u{FFFC}"
                case .failed:
                    attrs[.font] = FontFactory.derivedMono(
                        pointSize: base.pointSize * 0.85,
                        weight: .regular)
                    attrs[.foregroundColor] = T.mathFailUI
                case .pending:
                    attrs[.font] = FontFactory.derivedMono(
                        pointSize: base.pointSize * 0.85,
                        weight: .regular)
                }
            }
            out.append(NSAttributedString(string: text,
                                          attributes: attrs))
        }
        if out.length == 0 {
            return NSAttributedString(
                string: "", attributes: [.font: base])
        }
        return out
    }

    static func runs(from attr: NSAttributedString,
                     base: UIFont,
                     suppressStrikethrough: Bool = false)
        -> [[String: Any]] {
        // 标记判定须扣除块基础字重：标题块 base 本身 bold，
        // 不扣会把全段误标 bold 写回数据（样式层≠标记层）。
        let baseTraits = base.fontDescriptor.symbolicTraits
        var out: [[String: Any]] = []
        let full = NSRange(location: 0, length: attr.length)
        attr.enumerateAttributes(in: full) { attrs, range, _ in
            let t = (attr.string as NSString)
                .substring(with: range)
            if t.isEmpty { return }
            var r: [String: Any] = ["text": t]
            if let f = attrs[.font] as? UIFont {
                let traits = f.fontDescriptor.symbolicTraits
                // MD 正文涂装粗体扣除（混合渲染）：
                // 标题正文显示粗体由 InlineDerive
                // 涂装、标记值带原粗体位——回读认
                // 原位，涂装不入数据、真粗体不丢
                // （与标题块 base 粗体扣除同理）。
                if let tag = attrs[.momentMdBody]
                    as? String {
                    if tag.hasSuffix("|1") {
                        r["bold"] = true
                    }
                } else if traits.contains(.traitBold)
                    && !baseTraits.contains(.traitBold) {
                    r["bold"] = true
                }
                if traits.contains(.traitItalic)
                    && !baseTraits.contains(.traitItalic) {
                    r["italic"] = true
                }
                if traits.contains(.traitMonoSpace) {
                    r["code"] = true
                }
            }
            if let u = attrs[.underlineStyle] as? Int, u != 0 {
                r["underline"] = true
            }
            if !suppressStrikethrough,
               let s = attrs[.strikethroughStyle] as? Int,
               s != 0 {
                r["strikethrough"] = true
            }
            if let link = attrs[.link] {
                if let u = link as? URL {
                    r["_link"] = u.absoluteString
                } else if let s = link as? String {
                    r["_link"] = s
                }
            }
            out.append(r)
        }
        return out
    }
}

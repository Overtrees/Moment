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

    /// 标题字号梯度单点（任务39 融合梯
    /// 26/21/18/17，值单源 T.mdFaceHeading-
    /// Size）：编辑器标题块与斜杠图标共用。
    static func headingPointSize(level: Int) -> CGFloat {
        T.mdFaceHeadingSize(level: min(level, 4))
    }

    static func baseFont(for block: BlockState) -> UIFont {
        switch block.type {
        case "heading":
            // 融合梯 26/21/18；双栏 vw clamp 等比
            // 收窄（h1 clamp(21,2.4vw,26) 等）。
            let vw = Marks.spreadWidth
            let size: CGFloat
            if vw > 0 {
                size = block.level <= 1
                    ? min(26, max(21, vw * 0.024))
                    : block.level == 2
                    ? min(21, max(18, vw * 0.020))
                    : min(18, max(15, vw * 0.017))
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
        case "quote":
            return dynFont(size: T.mdFaceQuoteSize,
                           style: .subheadline)
        case "callout":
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
        if block.type == "heading" {
            // Web line-height 乘字号（26×1.2=31.2）；
            // lineHeightMultiple 乘字体自然行高
            // （约31×1.2=37）双重放大，标题上下
            // 留白过大根因（2026-12-10 严格27截图
            // 量测三档顶距74/66pt）。标题行高定值
            // = 字号×倍数，与 Web 同口径。
            let h = baseFont(for: block).pointSize
                * rhythmMultiple(for: block)
            ps.minimumLineHeight = h
            ps.maximumLineHeight = h
        } else {
            ps.lineHeightMultiple =
                rhythmMultiple(for: block)
        }
        return ps
    }

    /// 输入属性单点（fix_ios_caret_enter_20261208）：
    /// 字体+基准色+段落样式三件恒同投——旧形态只投
    /// 字体/色，空段键入的文字无节奏段落样式（行高
    /// 倍数缺席=1.0），回车拆块整游程重建补上 1.75
    /// 后原文整体下移（真机/模拟器量测 +14pt）；空
    /// 行光标亦因样式后补忽小忽大。段落样式由调用
    /// 面按面给（游程 RunStyle/单块 rhythmStyle）。
    static func typingAttributes(
        for block: BlockState,
        paragraphStyle: NSParagraphStyle
    ) -> [NSAttributedString.Key: Any] {
        doneOverlay([
            .font: RunStyle.editFont(block),
            .foregroundColor:
                BlockTextView.baseColorUI(for: block),
            .paragraphStyle: paragraphStyle,
        ], block: block)
    }

    /// 已勾选待办键入属性完成态覆写
    /// （fix_ios_todo_done_20261209）：新键入
    /// 字与整段同灰同删除线，不待重建收敛；
    /// 回读 suppressStrikethrough 扣除不落盘。
    static func doneOverlay(
        _ attrs: [NSAttributedString.Key: Any],
        block: BlockState
    ) -> [NSAttributedString.Key: Any] {
        guard block.type == "todo", block.checked
        else { return attrs }
        var out = attrs
        out[.foregroundColor] = T.doneTextUI
        out[.strikethroughStyle] = 1
        return out
    }

    /// 列表标记（• / N.）纵向偏移单点：正文行
    /// 盒经 lineHeightMultiple 放大，TextKit 把
    /// 放大出的整行高差（lineHeight ×（倍数 −
    /// 1））全量加在基线之上，标记 Text/绘制按
    /// 自然行高顶对齐恒偏高——偏移取该行高差
    /// 使标记基线与首行正文基线同高。旧式以
    /// ascender 代 lineHeight 推导量不足：Revyl
    /// 复测（0.9.129-fix1）标记 y235 h19 vs
    /// 文字 y224 h33、底部差 3pt，恰为
    /// (lineHeight − ascender) × 0.75 的量级；
    /// 改 lineHeight 后三面同增约 3pt 对齐。
    /// 承载 inset 由消费面另加。预览/单块列表/
    /// 游程面饰三面共读本式，旧定值（0/3/3）
    /// 与 ascender 式退役。
    static func listMarkerTopOffset(
        font: UIFont, block: BlockState) -> CGFloat {
        font.lineHeight
            * (rhythmMultiple(for: block) - 1)
    }

    /// 阅读节奏（Web .editor-body 口径）：正文行高 1.75、
    /// 引用/提示 1.6、标题 1.28——以段落样式覆到整串。
    static func withRhythm(_ attr: NSAttributedString,
                           block: BlockState)
        -> NSAttributedString {
        let ps = rhythmStyle(for: block)
        // 同行原子面高入行高下限：面高>节奏行高
        // 时下行胶囊盖上行下缘（真机图），行盒
        // 随最高面+6 行间留白撑开。
        var maxFace: CGFloat = 0
        attr.enumerateAttribute(
            .attachment,
            in: NSRange(location: 0,
                        length: attr.length)) { v, _, _ in
            if let a = v as? NSTextAttachment {
                maxFace = max(maxFace, a.bounds.height)
            }
        }
        if maxFace > 0 {
            ps.minimumLineHeight = max(
                ps.minimumLineHeight, maxFace + 6)
            if ps.maximumLineHeight > 0 {
                ps.maximumLineHeight = max(
                    ps.maximumLineHeight, maxFace + 6)
            }
        }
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
    /// 字体——避免回读把高亮误判成加粗。字面 ==
    /// 不入 runs 模型；runs highlight 键另经
    /// momentRunMarks 专用键回读（F1），本字面
    /// 底不打该键、回读不误认。
    static func applyHighlightTint(
        _ out: NSMutableAttributedString) {
        let s = out.string
        guard s.contains("==") else { return }
        let bg = T.mdFaceHighlightUI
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

    /// 行内代码底（任务39 fill-subtle、去描
    /// 边）：值单源 T.mdFaceInlineCodeBgUI。
    static var inlineCodeBg: UIColor {
        T.mdFaceInlineCodeBgUI
    }

    static func font(base: UIFont, bold: Bool, italic: Bool,
                     code: Bool) -> UIFont {
        if code {
            // 行内代码 0.88em（任务39 融合）。字重经工厂
            // derivedMono 单点（audit_full_20261129
            // G-7）：旧形态直造 monospacedSystemFont
            // 绕 effectiveWeight——系统粗体开启时正
            // 文 regular 档经工厂变粗、行内代码不响
            // 应，同行两态分叉（.bold 支恒等不受
            // 影响）。
            return FontFactory.derivedMono(
                pointSize: base.pointSize * 0.88,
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

    /// CJK 斜体倾斜单点（fix_ios_bold_italic
    /// 2026-12-09 用户报粗斜体无效，Revyl 量测
    /// 定因）：traitItalic 只换 SF 斜体面，中文
    /// 字形回落苹方无斜体面、TextKit 不合成倾
    /// 斜——中文斜体与普通逐像素相同（竖笔宽
    /// 0.7pt/墨迹 15px 两组全等）；中文粗体同
    /// 测笔画 0.7→1.3pt、墨迹 15→25px，粗体
    /// 本就生效（苹方 Semibold 映射）。Web 浏
    /// 览器对无斜体面字形合成 oblique；原生
    /// obliqueness 属性在 TextKit 2 承载下不
    /// 生效（模拟器实测零倾斜），等价机制是字
    /// 体描述符矩阵倾斜——只施于 CJK 字形段
    /// （拉丁已有真斜体面、叠加会双倾），倾斜
    /// 量 0.2 ≈ 11° 与 SF 斜体角同量级。消费
    /// 面：attributed runs 构建 + 编辑面
    /// paintInlineInner 涂装，清涂摘矩阵同点；
    /// runs(from:) 回读认 traitItalic 或倾斜矩
    /// 阵（CJK trait 不保留，308 定因），数据
    /// 零侵入。
    static let italicSkew: CGFloat = 0.2

    static func skewedFont(_ f: UIFont) -> UIFont {
        let d = f.fontDescriptor.addingAttributes([
            .matrix: NSValue(cgAffineTransform:
                CGAffineTransform(a: 1, b: 0,
                                  c: italicSkew, d: 1,
                                  tx: 0, ty: 0)),
        ])
        return UIFont(descriptor: d, size: f.pointSize)
    }

    /// CJK 字形段遍历单点（斜体倾斜/粗体描边
    /// 共用分段口径，不另立第二份范围表）。
    static func forEachCJKRange(
        text: String, offset: Int,
        _ body: (NSRange) -> Void) {
        var runStart: Int? = nil
        var pos = 0
        func flush(end: Int) {
            guard let s = runStart, end > s else { return }
            body(NSRange(location: offset + s,
                         length: end - s))
            runStart = nil
        }
        for scalar in text.unicodeScalars {
            let v = scalar.value
            let isCJK = (0x2E80...0x9FFF).contains(v)
                || (0xF900...0xFAFF).contains(v)
                || (0xFF00...0xFFEF).contains(v)
                || v >= 0x20000
            if isCJK {
                if runStart == nil { runStart = pos }
            } else {
                flush(end: pos)
            }
            pos += scalar.utf16.count
        }
        flush(end: pos)
    }

    static func applyCJKItalicSkew(
        _ m: NSMutableAttributedString,
        text: String, offset: Int) {
        forEachCJKRange(text: text, offset: offset) { r in
            var fonts: [(UIFont, NSRange)] = []
            m.enumerateAttribute(.font, in: r) { v, sub, _ in
                if let f = v as? UIFont {
                    fonts.append((f, sub))
                }
            }
            for (f, sub) in fonts {
                m.addAttribute(.font,
                               value: skewedFont(f),
                               range: sub)
            }
        }
    }

    /// CJK 粗体加档单点（2026-12-09 用户真机
    /// 判读：中文粗体看着与常规体一样）。苹方
    /// 最重只有 Semibold，traitBold 映射即封顶
    /// （量测笔画 0.7→1.3pt，观感增幅不足）；
    /// 无更重字面可映射，等价机制是负描边宽
    /// 合成加粗（fill+stroke，Web faux-bold 同
    /// 理）——只施 CJK 段，拉丁 SF Bold 本就
    /// 够重、不双重加粗。描边宽为字号百分比，
    /// 随 Dynamic Type 等比。消费面与斜体同：
    /// attributed runs 构建 + 编辑面涂装，清涂
    /// 摘描边；runs(from:) 回读认 traitBold 不
    /// 消费描边，数据零侵入。
    static let cjkBoldStroke: CGFloat = -3.0

    static func applyCJKHeavyBold(
        _ m: NSMutableAttributedString,
        text: String, offset: Int) {
        forEachCJKRange(text: text, offset: offset) { r in
            m.addAttribute(.strokeWidth,
                           value: cjkBoldStroke,
                           range: r)
        }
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
    /// 点按时以序号回查编译面的组公式区间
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

    /// 不透明原子占位键（旧端保真，任务32）：值 =
    /// 原节点 JSON 串。attributed(runs:) 给 _atom
    /// 占位段打标，runs(from:) 回读还原 _atom——
    /// 编辑穿过占位文本时节点身份不丢；键入属性
    /// 继承恒剥此键（新字不擅自并入原子）。
    static let atomKey =
        NSAttributedString.Key("moment.atom")

    /// 属性串内容键缓存（287 W13 滚动根治
    /// ③）：键 = runs 全字段规范哈希（逐 run
    /// 键序无关、_atom 节点递归入哈希，替代逐
    /// run JSON 序列化）+ 基准字体（名/字号/
    /// traits）+ 明暗 + 基准色分量 + 文宽 +
    /// 语言码。任一呈现输入变即异键重建，失效
    /// 正确性认键全集（verify [415] 负对照）。
    /// mathTex run 旁路不缓存：公式就绪态
    /// （pending→ready）不在键内，缓存会冻结
    /// 占位原码。命中回拷贝串，调用方涂装不
    /// 污染缓存本体。计数入滚动量测桶
    /// attrHit/attrMiss（未起臂零增负同口径）。
    private static let attrCache:
        NSCache<NSString, NSAttributedString> = {
        let c = NSCache<NSString,
            NSAttributedString>()
        c.countLimit = 256
        c.totalCostLimit = 2_000_000
        return c
    }()

    static func attrCacheKey(
        runs: [[String: Any]], base: UIFont,
        dark: Bool, baseColor: UIColor,
        textWidth: CGFloat) -> String {
        var h: UInt64 = 1469598103934665603
        func mix(_ str: String) {
            for u in str.utf8 {
                h = (h ^ UInt64(u)) &* 1099511628211
            }
            h = (h ^ 0xff) &* 1099511628211
        }
        func mixValue(_ v: Any) {
            switch v {
            case let str as String:
                mix("s:" + str)
            case let num as NSNumber:
                // Bool 与数值同走 NSNumber 串，
                // 类型位以 objCType 区分防 true/1
                // 撞键。
                mix("n:\(String(cString: num.objCType))"
                    + ":\(num.stringValue)")
            case let dict as [String: Any]:
                mix("d{")
                for k in dict.keys.sorted() {
                    mix(k)
                    if let val = dict[k] {
                        mixValue(val)
                    }
                }
                mix("}")
            case let arr as [Any]:
                mix("a[")
                for el in arr { mixValue(el) }
                mix("]")
            default:
                mix("o:\(type(of: v))")
            }
        }
        for r in runs { mixValue(r) }
        var cr: CGFloat = 0, cg: CGFloat = 0
        var cb: CGFloat = 0, ca: CGFloat = 0
        baseColor.getRed(&cr, green: &cg,
                         blue: &cb, alpha: &ca)
        let comps = [cr, cg, cb, ca]
        return "\(h)|\(base.fontName)"
            + "|\(base.pointSize)"
            + "|\(base.fontDescriptor.symbolicTraits.rawValue)"
            + "|\(dark ? 1 : 0)"
            + "|\(comps.map { Int($0 * 4096) })"
            + "|\(Int((textWidth * 2).rounded()))"
            + "|\(LangStore.shared.code)"
    }

    /// textWidth = 宿主文宽（0 未知）：同行
    /// 原子封顶 min(320,文宽−8)、行内公式超
    /// 宽等比缩放不裁，两面共用本通道。
    static func attributed(runs: [[String: Any]],
                           base: UIFont,
                           dark: Bool,
                           baseColor: UIColor = T.textMainUI,
                           textWidth: CGFloat = 0)
        -> NSAttributedString {
        let cacheable = !runs.contains {
            $0["mathTex"] != nil
        }
        let key = cacheable
            ? attrCacheKey(runs: runs, base: base,
                           dark: dark,
                           baseColor: baseColor,
                           textWidth: textWidth)
            : nil
        if let key,
           let hit = attrCache.object(
               forKey: key as NSString) {
            ScrollPerfBuckets.count("attrHit")
            return NSAttributedString(
                attributedString: hit)
        }
        if cacheable {
            ScrollPerfBuckets.count("attrMiss")
        }
        let built = attributedUncached(
            runs: runs, base: base, dark: dark,
            baseColor: baseColor,
            textWidth: textWidth)
        if let key {
            attrCache.setObject(
                built, forKey: key as NSString,
                cost: built.length)
        }
        return NSAttributedString(
            attributedString: built)
    }

    private static func attributedUncached(
        runs: [[String: Any]],
        base: UIFont,
        dark: Bool,
        baseColor: UIColor = T.textMainUI,
        textWidth: CGFloat = 0)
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
            // 三替身面（core::substitute 判定，Web
            // .mn-runin/.mn-kv-chip 同口径）：run-in
            // accent 领起；键值 chip 面底（padding/
            // radius 属性串无对应面，登记近似）。
            if r["runin"] as? Bool ?? false {
                attrs[.foregroundColor]
                    = T.glassLabelAccentUI
                attrs[.kern] = base.pointSize * 0.02
            }
            if r["kvChip"] as? Bool ?? false {
                attrs[.backgroundColor] = T.mdFaceBgUI
                attrs[.foregroundColor]
                    = T.glassLabelAccentUI
            }
            if r["highlight"] as? Bool ?? false {
                // 高亮：只加 --fill-highlight 底、不
                // 改字重（2026-12-08 模拟器清单裁定：
                // 渲染后被加粗为缺陷——旧形态以
                // boldVariant 兑现 Web .moment-
                // highlight 的 font-weight:bold，
                // 且回读 runs(from:) 会把涂装粗体
                // 误判 bold 入数据；现字重恒随正文/
                // 真 bold 标记，高亮本身零字重）。
                // padding 0.28em/radius 4 在
                // NSAttributedString 无对应面（行内
                // 代码同例，登记近似）。
                attrs[.backgroundColor] = T.mdFaceHighlightUI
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
                // 下划线淡色（任务39：0.08em 线厚
                // 无属性通道、淡色兑现）。
                attrs[.underlineColor] =
                    T.mdFaceLinkUnderlineUI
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
            // 无可逆属性通道的 runs 标记打专用键
            // 回读（F1）：highlight/wiki/sup/sub
            // 底色/线型/字号基线皆与他标记同键冲
            // 突或不可逆，runs(from:) 只认本键，
            // 打字同步/种子替换 typingAttributes
            // 采样（runs→attributed 重建）同路保。
            // italic 同入专用键：CJK 斜体 trait/
            // 倾斜矩阵在存储归一后双失（308
            // mix-head-bold skew=0 trait=0 实证），
            // 无可逆通道与四标记同列。
            let runMarks = ["highlight", "wiki",
                            "sup", "sub",
                            "italic"].filter {
                r[$0] as? Bool ?? false
            }
            if !runMarks.isEmpty {
                attrs[.momentRunMarks] =
                    runMarks.joined(separator: ",")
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
            // 原子占位（任务32保真 + 一期真面）：
            // 原节点 JSON 随属性串往返（atomKey
            // 回读单点）；quote/callout 升 attach-
            // ment 真渲染面（InlineAtomFace 同
            // MdFace，一格占位字承载、光标整格跨
            // 越/删除整删），其余 typed 节点维持
            // 纯文本占位+面底色降级显字。
            var atomFace: InlineAtomFace.Render?
            if let atom = r["_atom"] as? [String: Any],
               let data = try? JSONSerialization.data(
                withJSONObject: atom),
               let json = String(data: data,
                                 encoding: .utf8) {
                attrs[atomKey] = json
                if BlockState.isInlineAtom(atom) {
                    atomFace = InlineAtomFace.render(
                        node: atom, baseFont: base,
                        dark: dark,
                        textWidth: textWidth)
                } else {
                    attrs[.backgroundColor]
                        = T.fillHoverUI
                }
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
                // 行内公式加面（Web .mn-formula-face）：
                // 面底只随就绪附件呈现（pending/failed
                // 原码不上面，防提交渲染期胶囊条闪现，
                // fix_ios_formula_trait_flash）。
                attrs[mathTapIndexKey] = mathOrdinal
                mathOrdinal += 1
                switch MathImageStore.shared.entry(
                    tex: tex, fontSize: base.pointSize,
                    dark: dark) {
                case .ready(let img, let descent):
                    attrs[.backgroundColor]
                        = T.mdFaceMathBgUI
                    let att = NSTextAttachment()
                    att.image = img
                    // 超宽等比缩放不裁：附件宽超
                    // 文宽时整图缩至文宽、高与基
                    // 线下沉同因子（图本身不重渲、
                    // bounds 缩放）；文宽未知不缩。
                    let k = textWidth > 0
                        && img.size.width > textWidth
                        ? textWidth / img.size.width
                        : 1
                    att.bounds = CGRect(
                        x: 0, y: -descent * k,
                        width: img.size.width * k,
                        height: img.size.height * k)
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
            if let face = atomFace {
                // attachment 面：一格占位字 + 面图
                // （bounds 基线账见 InlineAtomFace
                // descent 定义，首行基线对齐正文）。
                let att = NSTextAttachment()
                att.image = face.image
                att.bounds = CGRect(
                    x: 0, y: -face.descent,
                    width: face.size.width,
                    height: face.size.height)
                attrs[.attachment] = att
                attrs[.font] = base
                text = BlockState.atomPlaceholder
            }
            let piece = NSMutableAttributedString(
                string: text, attributes: attrs)
            if text == t {
                if r["italic"] as? Bool ?? false {
                    applyCJKItalicSkew(piece, text: t,
                                           offset: 0)
                }
                if r["bold"] as? Bool ?? false,
                   !(r["code"] as? Bool ?? false) {
                    applyCJKHeavyBold(piece, text: t,
                                          offset: 0)
                }
            }
            out.append(piece)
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
                // CJK 斜体只编码在合成倾斜矩阵
                // （traitItalic 对苹方回落不保留，
                // 308 mix-head-bold 实证：剥星后
                // runItalic=0、skew=0）：回读同认
                // 矩阵 c≈italicSkew，基准自带倾斜
                // 时扣除（与 trait 基准扣除同理）。
                let skewC = (f.fontDescriptor
                    .object(forKey: .matrix)
                    as? NSValue)?
                    .cgAffineTransformValue.c ?? 0
                let baseSkewC = (base.fontDescriptor
                    .object(forKey: .matrix)
                    as? NSValue)?
                    .cgAffineTransformValue.c ?? 0
                if (traits.contains(.traitItalic)
                    && !baseTraits.contains(.traitItalic))
                    || (skewC > Self.italicSkew / 2
                        && baseSkewC
                            <= Self.italicSkew / 2) {
                    r["italic"] = true
                }
                if traits.contains(.traitMonoSpace) {
                    r["code"] = true
                }
            }
            // 专用键回读（F1）：highlight/wiki/
            // sup/sub 只认 momentRunMarks，不从
            // 底色/线型/基线反推（code/strike 底
            // 与高亮底同键、wiki 虚线是呈现非下
            // 划线标记——wiki 在位时下划线样式不
            // 入 underline，防回读凭空增标记）。
            let runMarks = (attrs[.momentRunMarks]
                as? String ?? "")
                .split(separator: ",").map(String.init)
            for k in runMarks
            where ["highlight", "wiki", "sup", "sub",
                   "italic"]
                .contains(k) {
                r[k] = true
            }
            if !runMarks.contains("wiki"),
               let u = attrs[.underlineStyle] as? Int,
               u != 0 {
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
            if let json = attrs[atomKey] as? String,
               let data = json.data(using: .utf8),
               let atom = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any] {
                r["_atom"] = atom
            }
            out.append(r)
        }
        return out
    }

    /// 键入属性派生单点（行内标记继承，轮3根
    /// 治）：新键入/替换文字的标记恒继承被替换
    /// 选区（种子选中打字替换）或光标前字符
    /// （替换后续打）的 runs 标记——Web 普通段
    /// 以元素包裹种子（<b>文字</b> 选中），打
    /// 字在元素内替换天然继承；原生等价物是
    /// typingAttributes 携标记。旧形态各面在选
    /// 区变更/重载/重涂后把 typingAttributes
    /// 复位为段基准（普通字重），种子一替换
    /// Bold/Italic/Strikethrough/Code 标记全
    /// 丢、渲染皆普通（Revyl 复测实证）；MD
    /// 源码态与 Formula 走字面标记不经本面；
    /// 原子段 Highlight 已落 runs 标记，经
    /// momentRunMarks 回读同路继承（F1 种子
    /// 选中打字替换保高亮）。
    /// 采样：非空选区取选区首字（种子本体），
    /// 折叠光标取段内前一字、段首取首字，空段
    /// 回段基准；采样钳在 segment 内（游程面
    /// 传段区间、单块面传整串），跨段基准字体
    /// 不串。标记判定与回读同源：采样字经
    /// runs(from:) 解标记（标题基准粗体扣除、
    /// MD 正文涂装原粗体位、完成态删除线抑制
    /// 同规），再经 attributed(runs:) 重建属
    /// 性——派生涂装（骨架弱化色/字号、hashtag
    /// 蓝、字面高亮底）不入键入属性，字面派生族由
    /// repaint 按新文本重涂。代码块整段等宽是
    /// 段基准而非行内 code 标记，恒回基准防
    /// 0.85em 二次缩小。继承到标记时记行
    /// EDIT typing inherit（每块每标记集一次，
    /// 种子替换断点可读：缺行 = 选区未达/采样
    /// 无标记）。
    // paragraphStyle 合并并集（caret 根治）：标记
    // 继承派生恒同投段落样式，缺省节奏样式、游程
    // 面传 RunStyle——否则空段键入行高倍数缺席、
    // 回车重建后原文下移（RD253-37）。
    static func typingAttributes(
        in attr: NSAttributedString,
        selection: NSRange, segment: NSRange,
        block: BlockState,
        baseColor: UIColor,
        dark: Bool,
        paragraphStyle: NSParagraphStyle? = nil
    ) -> [NSAttributedString.Key: Any] {
        // typing 字体单源（光标手感线）：继承版
        // 与基准版同认 editFont，MD 围栏 13 等宽
        // 不再误判 code 标记出 14.08+底色。
        let base = RunStyle.editFont(block)
        let ps = paragraphStyle
            ?? rhythmStyle(for: block)
        let plain = doneOverlay([
            .font: base, .foregroundColor: baseColor,
            .paragraphStyle: ps,
        ], block: block)
        let scope = NSIntersectionRange(
            segment,
            NSRange(location: 0, length: attr.length))
        guard block.type != "codeBlock",
              scope.length > 0 else { return plain }
        let scopeEnd = scope.location + scope.length
        let selLoc = min(max(selection.location,
                             scope.location), scopeEnd)
        let sample: Int
        if selection.length > 0 {
            sample = min(selLoc, scopeEnd - 1)
        } else if selLoc > scope.location {
            sample = selLoc - 1
        } else {
            sample = scope.location
        }
        let one = attr.attributedSubstring(
            from: NSRange(location: sample, length: 1))
        guard var run = runs(
            from: one, base: base,
            suppressStrikethrough: block.type == "todo"
                && block.checked).first
        else { return plain }
        // 原子身份不继承（任务32）：占位边界/内部
        // 键入的新字是普通文本，不擅自并入原子；
        // childrenFrom 预合并负责拆段回收。
        run.removeValue(forKey: "_atom")
        let marks = run.keys
            .filter { $0 != "text" }.sorted()
        if !marks.isEmpty {
            DiagLog.shared.logOnce(
                "typing-inherit-\(block.id)-"
                    + marks.joined(separator: ","),
                .info,
                "EDIT typing inherit \(block.id) "
                    + "marks=\(marks.joined(separator: ",")) "
                    + "sel=\(selection.length > 0 ? 1 : 0) src=md-mark")
        }
        let built = attributed(runs: [run], base: base,
                               dark: dark,
                               baseColor: baseColor)
        guard built.length > 0 else { return plain }
        var out = built.attributes(
            at: 0, effectiveRange: nil)
        // 原子面不继承：采样字为原子占位时新字
        // 不得带 attachment/atomKey（否则键入
        // 每字复制一枚原子面）。
        out.removeValue(forKey: .attachment)
        out.removeValue(forKey: atomKey)
        out[.paragraphStyle] = ps
        return doneOverlay(out, block: block)
    }
}

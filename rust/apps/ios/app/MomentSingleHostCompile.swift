// MomentSingleHostCompile.swift：波0 单宿主
// 判别原型整篇编译（方案 §10/波0）。整篇
// 正文编译为一份属性串入单 UITextView：
// Heading/Para 原生串（MdRender.attributed
// 同串）、普通/原子段 InlineDerive.buildBlock
// 同串、List/待办原生串标记+悬挂缩进、
// Quote/Callout/Code/Table/Math/Divider
// 栅格附件（MomentSingleHostFace）。
// 整篇回退（不分型半入）：任一型别资格不
// 过整篇回退现行并记 Diag SINGLEHOST
// fallback reason——代码/表格/公式自然宽
// 超文宽（原型不带面内横滚）、Image 段、
// Footnotes、未知型、非 paragraph 块。
// folding callout 按面降级入栅格附件（295
// 真机判读红根治：studio 含 folding 致整篇
// 回退、原型臂无面可滚）：认 MdCalloutView
// 默认开合态（"-" 收起只标题、"+" 展开含
// 正文，均带 chevron），只读原型不承开合
// 点按（同待办勾选栅格口径），foldingN 入
// 会话行证面降级非整篇跳过。math pending
// 占位 28 记 mathPending、不计回退门（就绪后认
// MathImageStore 版本重编译换真面）。
// 段距：块间段前距 6、MD 子块间 6、标题
// 额外顶距同现行 headingExtraTop（11/8/6/
// 5/3，首子块不补）；附件段行高锁面高。
import Foundation
import UIKit

enum SingleHostCompile {
    struct Result {
        var attr: NSAttributedString
        var faceN: Int
        var mathPending: Int
        var foldingN: Int
        var needsMath: Bool
        /// 非 nil = 整篇回退原因（attr 为空）。
        var fallback: String?
    }

    /// 编译上下文（递归共享账面）。
    private final class Ctx {
        let editor: EditorModel
        let textWidth: CGFloat
        let dark: Bool
        var faceN = 0
        var mathPending = 0
        var foldingN = 0
        var needsMath = false
        init(editor: EditorModel,
             textWidth: CGFloat, dark: Bool) {
            self.editor = editor
            self.textWidth = textWidth
            self.dark = dark
        }
    }

    /// 回退信号（递归深处抛出、整篇收口）。
    private struct Fallback: Error {
        var reason: String
    }

    // ── 签名缓存 ──────────────────────────
    /// 单份缓存：签名 = 块集（id/型/文哈希/
    /// 勾选/nodeVersion）+ 文宽 + 明暗。body
    /// 资格判与承载更新同读本缓存，命中零重
    /// 编译；公式未就绪时另认 store 版本，
    /// 版本推进即重编译（pending 换真面）。
    /// rebuilds = 真编译次数（量帧会话行
    /// 入账，判编译成本是否搬进滚动期）。
    private static var cachedSig = ""
    private static var cachedResult: Result?
    private static var cachedMathVersion = -1
    static private(set) var rebuilds = 0

    static func compile(
        editor: EditorModel, textWidth: CGFloat,
        dark: Bool) -> Result {
        let sig = signature(editor: editor,
                            textWidth: textWidth,
                            dark: dark)
        let mv = MathImageStore.shared.version
        if sig == cachedSig, let hit = cachedResult,
           !hit.needsMath || mv == cachedMathVersion {
            return hit
        }
        rebuilds += 1
        let result = build(editor: editor,
                           textWidth: textWidth,
                           dark: dark)
        cachedSig = sig
        cachedResult = result
        cachedMathVersion = mv
        if let reason = result.fallback {
            DiagLog.shared.logOnce(
                "single-host-fallback-" + sig, .info,
                "SINGLEHOST fallback reason=\(reason) "
                + "seedKind="
                + "\(Library.seedKind(for: editor.item.id)) "
                + "src=single-host-proto")
        }
        return result
    }

    private static func signature(
        editor: EditorModel, textWidth: CGFloat,
        dark: Bool) -> String {
        var s = "\(editor.item.id)|"
            + "\(Int(textWidth.rounded()))|"
            + "\(dark ? 1 : 0)"
        for b in editor.blocks {
            s += ";\(b.id)|\(b.type)"
                + "|\(b.text.hashValue)"
                + "|\(b.checked ? 1 : 0)"
                + "|\(b.nodeVersion)"
        }
        return s
    }

    /// 单块纯编译入口（A 线面段整替消费）：
    /// MD 预览段认本面属性串/纯绘制附件，
    /// 禁活 SwiftUI 视图栅格；资格不过回
    /// nil 由调用方整篇回退。
    static func pureSegment(
        editor: EditorModel, block: BlockState,
        textWidth: CGFloat, dark: Bool)
        -> NSAttributedString? {
        let ctx = Ctx(editor: editor,
                      textWidth: textWidth,
                      dark: dark)
        return try? compileBlock(block, ctx: ctx)
    }

    // ── 整篇编译 ──────────────────────────
    private static func build(
        editor: EditorModel, textWidth: CGFloat,
        dark: Bool) -> Result {
        let ctx = Ctx(editor: editor,
                      textWidth: textWidth,
                      dark: dark)
        let out = NSMutableAttributedString()
        do {
            for (idx, block) in
                editor.blocks.enumerated() {
                let seg = try compileBlock(
                    block, ctx: ctx)
                appendSegment(out, seg,
                              spacingBefore:
                                  idx == 0 ? 0 : 6)
            }
        } catch let f as Fallback {
            return Result(
                attr: NSAttributedString(),
                faceN: ctx.faceN,
                mathPending: ctx.mathPending,
                foldingN: ctx.foldingN,
                needsMath: ctx.needsMath,
                fallback: f.reason)
        } catch {
            return Result(
                attr: NSAttributedString(),
                faceN: ctx.faceN,
                mathPending: ctx.mathPending,
                foldingN: ctx.foldingN,
                needsMath: ctx.needsMath,
                fallback: "unknown-error")
        }
        if out.length == 0 {
            out.append(blankSegment())
        }
        return Result(attr: out, faceN: ctx.faceN,
                      mathPending: ctx.mathPending,
                      foldingN: ctx.foldingN,
                      needsMath: ctx.needsMath,
                      fallback: nil)
    }

    /// 单块编译：非 paragraph 整篇回退；
    /// 含原子段/普通段认 InlineDerive 同串
    /// （原子面随串、与游程面同构）；MD 段
    /// 认解析树逐子块分发。
    private static func compileBlock(
        _ block: BlockState, ctx: Ctx) throws
        -> NSAttributedString {
        guard block.type == "paragraph" else {
            throw Fallback(
                reason: "non-paragraph:\(block.type)")
        }
        if block.hasAtomRun
            || ctx.editor.mdKind(for: block)
                == "none" {
            // 原子封顶认文宽：buildBlock 内认
            // block.rowW 量测，编译期临时喂文
            // 宽、毕恢复，不污染现行量测账。
            let savedRowW = block.rowW
            block.rowW = ctx.textWidth
            let built = InlineDerive.buildBlock(
                block, dark: ctx.dark)
            block.rowW = savedRowW
            return built.attr.length > 0
                ? built.attr : blankSegment()
        }
        let raws = ctx.editor.mdBlocks(for: block)
        guard !raws.isEmpty else {
            throw Fallback(reason: "md-empty")
        }
        return try compileRaws(
            raws, block: block, baseSize: 16,
            quoteDepth: 0, ctx: ctx)
    }

    /// MD 子块列编译（顶层/引用/callout 内
    /// 共用）：子块间段前距 6、标题额外顶距
    /// 同 headingExtraTop。baseSize 认容器字
    /// 号（顶层 16/引用 mdFaceQuoteSize/
    /// callout 14，MdBlockView 同账）。
    private static func compileRaws(
        _ raws: [Any], block: BlockState,
        baseSize: CGFloat, quoteDepth: Int,
        ctx: Ctx) throws -> NSAttributedString {
        let out = NSMutableAttributedString()
        for (idx, raw) in raws.enumerated() {
            let seg = try compileRaw(
                raw, block: block,
                baseSize: baseSize,
                quoteDepth: quoteDepth, ctx: ctx)
            var spacing: CGFloat = idx == 0 ? 0 : 6
            if idx > 0,
               let d = raw as? [String: Any],
               let hv = d["Heading"]
                   as? [String: Any] {
                let level = hv["level"] as? Int ?? 2
                spacing += level <= 1 ? 11
                    : level == 2 ? 8
                    : level == 3 ? 6
                    : level == 4 ? 5 : 3
            }
            appendSegment(out, seg,
                          spacingBefore: spacing)
        }
        return out.length > 0 ? out : blankSegment()
    }

    /// 单个 MD 子块分发（逐型齐：Heading/
    /// Para/List 原生串，Quote/Callout/Code/
    /// Table/Math/Divider 栅格附件，
    /// Footnotes/未知整篇回退）。
    private static func compileRaw(
        _ raw: Any, block: BlockState,
        baseSize: CGFloat, quoteDepth: Int,
        indent: CGFloat = 0,
        ctx: Ctx) throws -> NSAttributedString {
        if let name = raw as? String {
            guard name == "Divider" else {
                throw Fallback(
                    reason: "unknown:\(name)")
            }
            ctx.faceN += 1
            return faceSegment(
                SingleHostFace.divider(
                    textWidth: ctx.textWidth,
                    dark: ctx.dark),
                alignment: .left)
        }
        guard let d = raw as? [String: Any],
              let k = d.keys.first,
              let lv = d[k] as? [String: Any]
        else {
            throw Fallback(reason: "unknown:raw")
        }
        switch k {
        case "Heading":
            let level = lv["level"] as? Int ?? 2
            let style: UIFont.TextStyle =
                level <= 1 ? .title1
                : level == 2 ? .title2
                : level == 3 ? .title3
                : level == 4 ? .headline
                : level == 5 ? .subheadline
                : .footnote
            let base = Marks.dynFont(
                size: T.mdFaceHeadingSize(level: level)
                    * baseSize / 16,
                weight: .bold, style: style)
            return try nativeSegs(
                lv["segs"] as? [Any] ?? [],
                base: base, block: block, ctx: ctx)
        case "Para":
            return try nativeSegs(
                lv["segs"] as? [Any] ?? [],
                base: Marks.dynFont(size: baseSize),
                block: block, ctx: ctx)
        case "List":
            return try compileList(
                lv, block: block, baseSize: baseSize,
                indent: indent, ctx: ctx)
        case "Quote":
            let inner = try compileRaws(
                lv["blocks"] as? [Any] ?? [],
                block: block,
                baseSize: T.mdFaceQuoteSize,
                quoteDepth: quoteDepth + 1, ctx: ctx)
            ctx.faceN += 1
            return faceSegment(
                SingleHostFace.quote(
                    inner: inner, depth: quoteDepth,
                    textWidth: ctx.textWidth,
                    dark: ctx.dark),
                alignment: .left)
        case "Callout":
            // folding 按面降级入附件：默认开合
            // 态认 MdCalloutView.isOpen 初值
            // （folding != "-" 展开），收起态
            // 正文不编译不入面（与现行收起呈
            // 现同账），展开态正文全入；开合
            // 点按只读原型不承。整篇回退旧门
            // 已删——单面交互缺口不得否决整篇
            // 单宿主判别（295 studio 实证）。
            let folding = lv["folding"] as? String
            if folding != nil { ctx.foldingN += 1 }
            let rawTitle = lv["title"] as? String
                ?? ""
            let title = rawTitle.hasPrefix(
                "md.callout.")
                ? Lang.t(rawTitle) : rawTitle
            let inner = folding == "-"
                ? NSAttributedString()
                : try compileRaws(
                    lv["blocks"] as? [Any] ?? [],
                    block: block, baseSize: 14,
                    quoteDepth: quoteDepth, ctx: ctx)
            ctx.faceN += 1
            return faceSegment(
                SingleHostFace.callout(
                    style: lv["style"] as? String
                        ?? "note",
                    title: title, inner: inner,
                    folding: folding,
                    textWidth: ctx.textWidth,
                    dark: ctx.dark),
                alignment: .left)
        case "Code":
            let code = lv["code"] as? String ?? ""
            let lang = lv["lang"] as? String
            guard SingleHostFace.codeNaturalWidth(
                code: code, lang: lang)
                <= ctx.textWidth else {
                throw Fallback(reason: "code-wide")
            }
            ctx.faceN += 1
            return faceSegment(
                SingleHostFace.code(
                    code: code, lang: lang,
                    textWidth: ctx.textWidth,
                    dark: ctx.dark),
                alignment: .left)
        case "Math":
            return try mathSegment(
                tex: lv["tex"] as? String ?? "",
                ctx: ctx)
        case "Table":
            return try tableSegment(
                lv, block: block, ctx: ctx)
        case "Footnotes":
            throw Fallback(reason: "footnotes")
        default:
            throw Fallback(reason: "unknown:\(k)")
        }
    }

    /// 原生段串：MdRender.attributed 同串；
    /// Image 段整篇回退；display 公式段拆为
    /// 公式面段（MdSegsView 分段同口径）；
    /// 行内公式 pending 入账不回退。
    private static func nativeSegs(
        _ segs: [Any], base: UIFont,
        block: BlockState, ctx: Ctx) throws
        -> NSAttributedString {
        var groups: [[Any]] = [[]]
        var maths: [String] = []
        for s in segs {
            let d = s as? [String: Any]
            let k = d?.keys.first
            if k == "Image" {
                throw Fallback(reason: "image")
            }
            if k == "Math",
               let mv = d?["Math"] as? [String: Any] {
                let tex = mv["tex"] as? String ?? ""
                if (mv["display"] as? Bool) == true {
                    maths.append(tex)
                    groups.append([])
                    continue
                }
                noteInlineMath(tex: tex, base: base,
                               ctx: ctx)
            }
            groups[groups.count - 1].append(s)
        }
        if maths.isEmpty {
            let attr = MdRender.attributed(
                segs, base: base, block: block,
                dark: ctx.dark,
                textWidth: ctx.textWidth)
            return attr.length > 0
                ? attr : blankSegment(base: base)
        }
        let out = NSMutableAttributedString()
        for (i, group) in groups.enumerated() {
            if i > 0 {
                let seg = try mathSegment(
                    tex: maths[i - 1], ctx: ctx)
                appendSegment(out, seg,
                              spacingBefore: 6)
            }
            if !group.isEmpty {
                let attr = MdRender.attributed(
                    group, base: base, block: block,
                    dark: ctx.dark,
                    textWidth: ctx.textWidth)
                appendSegment(
                    out,
                    attr.length > 0
                        ? attr : blankSegment(base: base),
                    spacingBefore: i == 0 ? 0 : 6)
            }
        }
        return out
    }

    private static func noteInlineMath(
        tex: String, base: UIFont, ctx: Ctx) {
        ctx.needsMath = true
        if case .pending = MathImageStore.shared
            .entry(tex: tex,
                   fontSize: base.pointSize,
                   display: false, dark: ctx.dark) {
            ctx.mathPending += 1
        }
    }

    /// 块公式面段：ready 图入面、failed 红码
    /// 面、pending 占位 28 记账；面自然宽超
    /// 文宽整篇回退（原型不带横滚）。
    private static func mathSegment(
        tex: String, ctx: Ctx) throws
        -> NSAttributedString {
        ctx.needsMath = true
        ctx.faceN += 1
        switch MathImageStore.shared.entry(
            tex: tex, fontSize: 16, display: true,
            dark: ctx.dark) {
        case .ready(let img, _):
            guard img.size.width + T.mdFacePadH * 2
                <= ctx.textWidth else {
                throw Fallback(reason: "math-wide")
            }
            return faceSegment(
                SingleHostFace.math(
                    image: img, dark: ctx.dark),
                alignment: .center)
        case .failed:
            return faceSegment(
                SingleHostFace.mathFailed(
                    tex: tex,
                    textWidth: ctx.textWidth,
                    dark: ctx.dark),
                alignment: .center)
        case .pending:
            ctx.mathPending += 1
            return faceSegment(
                SingleHostFace.math(
                    image: nil, dark: ctx.dark),
                alignment: .center)
        }
    }

    /// 表格面段：cell 串认 MdTableCellView
    /// 同构成（字阶/行高因子/对齐/cell 文
    /// 宽），自然宽超文宽整篇回退；cell 内
    /// Image/display 公式整篇回退。
    private static func tableSegment(
        _ lv: [String: Any], block: BlockState,
        ctx: Ctx) throws -> NSAttributedString {
        let head = lv["head"] as? [[Any]] ?? []
        let rows = lv["rows"] as? [[[Any]]] ?? []
        let aligns = lv["align"] as? [Int] ?? []
        var cells: [[NSAttributedString]] = []
        for (ri, row) in ([head] + rows)
            .enumerated() {
            var outRow: [NSAttributedString] = []
            for (ci, cell) in row.enumerated() {
                for s in cell {
                    let d = s as? [String: Any]
                    if d?.keys.first == "Image" {
                        throw Fallback(
                            reason: "image")
                    }
                    if let mv = d?["Math"]
                        as? [String: Any] {
                        if (mv["display"] as? Bool)
                            == true {
                            throw Fallback(
                                reason: "table-math")
                        }
                        noteInlineMath(
                            tex: mv["tex"] as? String
                                ?? "",
                            base: Marks.dynFont(
                                size: T.mdTableFontSize),
                            ctx: ctx)
                    }
                }
                let isHead = ri == 0
                let font = Marks.dynFont(
                    size: isHead
                        ? T.mdTableHeadSize
                        : T.mdTableFontSize,
                    weight: isHead ? .bold : .regular,
                    style: .subheadline)
                let align: NSTextAlignment =
                    aligns.indices.contains(ci)
                    ? (aligns[ci] == 1 ? .center
                       : aligns[ci] == 2
                           ? .right : .left)
                    : .left
                outRow.append(MdRender.attributed(
                    cell, base: font, block: block,
                    dark: ctx.dark,
                    baseColor: T.textMainUI,
                    lineHeightFactor:
                        T.mdTableLineHeight,
                    textAlignment: align,
                    textWidth: T.mdTableCellMaxWidth
                        - T.mdTableCellPadH * 2))
            }
            cells.append(outRow)
        }
        let widths = SingleHostFace
            .tableColumnWidths(cells: cells)
        guard widths.reduce(0, +) <= ctx.textWidth
        else {
            throw Fallback(reason: "table-wide")
        }
        ctx.faceN += 1
        return faceSegment(
            SingleHostFace.table(
                cells: cells, aligns: aligns,
                dark: ctx.dark),
            alignment: .left)
    }

    // ── List / 待办原生串 ─────────────────
    /// 列表原生串：标记（•/N. 文本或待办勾
    /// 选附件）+ tab + 正文，悬挂缩进认文起
    /// 点（待办 TodoGeom.textStart、项目符号
    /// 1.2em、编号 1.4em，MdBlockView List
    /// 支同账）；项间段前距 2、子块 4 递归
    /// 缩进一档。完成态认 applyDoneStyle。
    private static func compileList(
        _ lv: [String: Any], block: BlockState,
        baseSize: CGFloat, indent: CGFloat,
        ctx: Ctx) throws -> NSAttributedString {
        let ordered = lv["ordered"] as? Bool
            ?? false
        let start = lv["start"] as? Int ?? 1
        let items = (lv["items"] as? [Any] ?? [])
            .map { $0 as? [String: Any] ?? [:] }
        let scaledBase = FontFactory.scaledSize(
            baseSize, style: .body)
        let base = Marks.dynFont(size: baseSize)
        let out = NSMutableAttributedString()
        for (idx, item) in items.enumerated() {
            let checked = item["checked"] as? Bool
            let textStart: CGFloat = checked != nil
                ? TodoGeom.textStart
                : (ordered ? 1.4 : 1.2) * scaledBase
            let seg = NSMutableAttributedString()
            if let checked {
                let marker = SingleHostFace
                    .todoMarker(checked: checked,
                                dark: ctx.dark)
                let att = NSTextAttachment()
                att.image = marker.image
                // 基线账：附件底沉至字形下伸，
                // 圆心近首行字形中心（预览面
                // firstLineCenterOffset 同意）。
                att.bounds = CGRect(
                    x: 0, y: -base.descender,
                    width: marker.size.width,
                    height: marker.size.height)
                seg.append(NSAttributedString(
                    attachment: att))
            } else {
                seg.append(NSAttributedString(
                    string: ordered
                        ? "\(start + idx)." : "•",
                    attributes: [
                        .font: base,
                        .foregroundColor: T.textMainUI,
                    ]))
            }
            // 待办标记附件宽恒 = textStart，
            // 后随 tab 跳过文起点吞正文（开
            // 态截图实证），只非任务加 tab。
            if checked == nil {
                seg.append(NSAttributedString(
                    string: "\t",
                    attributes: [.font: base]))
            }
            let body = try nativeSegs(
                item["segs"] as? [Any] ?? [],
                base: base, block: block, ctx: ctx)
            let bodyStart = seg.length
            seg.append(body)
            if checked == true {
                InlineDerive.applyDoneStyle(
                    seg, done: true,
                    range: NSRange(
                        location: bodyStart,
                        length: seg.length - bodyStart))
            }
            // 悬挂缩进覆首段样式：保留节奏行
            // 高，只改缩进与 tab 位。
            applyHanging(
                seg, indent: indent,
                textStart: textStart)
            appendSegment(out, seg,
                          spacingBefore: idx == 0
                              ? 0 : 2)
            for sub in item["sub"] as? [Any] ?? [] {
                let subSeg = try compileRaw(
                    sub, block: block,
                    baseSize: baseSize,
                    quoteDepth: 0,
                    indent: indent + textStart,
                    ctx: ctx)
                appendSegment(out, subSeg,
                              spacingBefore: 4)
            }
        }
        return out.length > 0 ? out : blankSegment()
    }

    private static func applyHanging(
        _ seg: NSMutableAttributedString,
        indent: CGFloat, textStart: CGFloat) {
        guard seg.length > 0 else { return }
        let firstEnd = (seg.string as NSString)
            .range(of: "\n").location
        let range = NSRange(
            location: 0,
            length: firstEnd == NSNotFound
                ? seg.length : firstEnd)
        let old = seg.attribute(
            .paragraphStyle, at: 0,
            effectiveRange: nil)
            as? NSParagraphStyle
        let ps = (old?.mutableCopy()
            as? NSMutableParagraphStyle)
            ?? NSMutableParagraphStyle()
        ps.firstLineHeadIndent = indent
        ps.headIndent = indent + textStart
        ps.tabStops = [NSTextTab(
            textAlignment: .left,
            location: indent + textStart)]
        seg.addAttribute(.paragraphStyle,
                         value: ps, range: range)
    }

    // ── 段装配 ────────────────────────────
    /// 附件面段：单附件字符成段，行高锁面
    /// 高（min=max=面高，面不被节奏行高撑
    /// 开或裁切），对齐认面型。
    private static func faceSegment(
        _ render: SingleHostFace.Render,
        alignment: NSTextAlignment)
        -> NSAttributedString {
        let att = NSTextAttachment()
        att.image = render.image
        att.bounds = CGRect(
            x: 0, y: 0,
            width: render.size.width,
            height: render.size.height)
        let ps = NSMutableParagraphStyle()
        ps.alignment = alignment
        ps.minimumLineHeight = render.size.height
        ps.maximumLineHeight = render.size.height
        let seg = NSMutableAttributedString(
            attachment: att)
        seg.addAttributes(
            [.paragraphStyle: ps,
             .font: Marks.dynFont(size: 16)],
            range: NSRange(location: 0,
                           length: seg.length))
        return seg
    }

    /// 段拼接：段间单换行，段前距写进本段
    /// 首段样式 paragraphSpacingBefore（不写
    /// 换行符段——末段段后距不入高、段前距
    /// 认本段首行，61ca9244 同教训）。
    private static func appendSegment(
        _ out: NSMutableAttributedString,
        _ seg: NSAttributedString,
        spacingBefore: CGFloat) {
        let piece = NSMutableAttributedString(
            attributedString: seg)
        if piece.length == 0 {
            piece.append(blankSegment())
        }
        if spacingBefore > 0 {
            let firstEnd = (piece.string as NSString)
                .range(of: "\n").location
            let range = NSRange(
                location: 0,
                length: firstEnd == NSNotFound
                    ? piece.length : firstEnd)
            let old = piece.attribute(
                .paragraphStyle, at: 0,
                effectiveRange: nil)
                as? NSParagraphStyle
            let ps = (old?.mutableCopy()
                as? NSMutableParagraphStyle)
                ?? NSMutableParagraphStyle()
            ps.paragraphSpacingBefore = spacingBefore
            piece.addAttribute(
                .paragraphStyle, value: ps,
                range: range)
        }
        if out.length > 0 {
            out.append(NSAttributedString(
                string: "\n",
                attributes: [
                    .font: Marks.dynFont(size: 16),
                ]))
        }
        out.append(piece)
    }

    private static func blankSegment(
        base: UIFont = Marks.dynFont(size: 16))
        -> NSAttributedString {
        NSAttributedString(
            string: " ",
            attributes: [
                .font: base,
                .foregroundColor: T.textMainUI,
            ])
    }
}

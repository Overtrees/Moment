// MomentMdSingleHost.swift：MD 预览单宿主
// 编译面（308 B 件整替，用户 2026-12-31
// 裁定 B 整替补齐全型、旧逐子块子树全
// 删）。一块一个 MdTextGroupView 承载：
// Heading/Para/List/Footnotes 原生串
// （MdRender.attributed 同串），Quote/
// Callout/Code/Table/Math/Divider/Image
// 栅格附件面（SingleHostFace 同面语言）。
// 全型在宿主内补齐、无分型回退：folding
// callout 认开合状态+标题点按，超宽代码/
// 表格/公式认自然宽栅格+承载 overlay 横
// 滚，Image 段认异步图仓占位→真面，
// Footnotes 认原生串+回链点按+定义锚，
// 未知型认空段+Diag 分责（旧 EmptyView
// 同口径）。面内交互经 FaceInfo 几何账回
// 路由（内文字符/待办勾选/公式区间/cell
// 字符/代码行列），不恒整块进编辑。数据
// 零迁移：只换预览承载，块模型/源文本/
// 锚格式全不动。
import Combine
import Foundation
import UIKit

enum MdSingleHost {
    /// 面附件字符标记：值 = Result.faces
    /// 下标，承载点按据此回面路由。
    static let faceIndexKey =
        NSAttributedString.Key("moment.mdFaceIndex")

    enum TapKind {
        case segs([Any])
        /// 脚注体段：链接打开/锚点滚动，
        /// 余整块进编辑（旧脚注体无编辑宿
        /// 主口径）。
        case openSegs([Any])
        case task(Int)
        case math(Int, Int, String)
        case fold(Int, String)
        case footBack(String)
    }
    struct TapSeg {
        var range: NSRange
        var kind: TapKind
    }
    /// 面内文账：内串+绘制原点/文宽+内点
    /// 按段/嵌套面/行内公式表，面内点按经
    /// 内串布局折算字符位同路路由。
    struct InnerFace {
        var attr: NSAttributedString
        var origin: CGPoint
        var width: CGFloat
        var taps: [TapSeg]
        var faces: [Face]
        var mathTaps: [(start: Int, openLen: Int,
                        tex: String)]
    }
    struct CellFace {
        var rect: CGRect
        var segs: [Any]
        var ordinal: Int
        var attr: NSAttributedString
        var mathTaps: [(start: Int, openLen: Int,
                        tex: String)]
    }
    enum FaceKind {
        case plain
        case inner(InnerFace)
        case callout(ordinal: Int, folding: String?,
                     titleRect: CGRect,
                     inner: InnerFace?)
        case table(cells: [CellFace],
                   raw: [String: Any])
        case code(code: String, padV: CGFloat,
                  padH: CGFloat, natural: CGSize)
        case math(tex: String)
    }
    struct Face {
        var range: NSRange
        var kind: FaceKind
    }
    /// 承载 overlay 账：超宽面横滚/动图活
    /// 帧。range = 顶层附件字符，rectInFace
    /// = overlay 在顶层面内的矩形（嵌套面
    /// 经内文原点平移入账），natural = 内
    /// 容自然尺寸（横滚 contentSize）。
    struct Overlay {
        var range: NSRange
        var rectInFace: CGRect
        var image: UIImage
        var natural: CGSize
        var animated: Bool
        var faceIdx: Int = -1
    }
    struct Result {
        var attr: NSAttributedString =
            NSAttributedString()
        var taps: [TapSeg] = []
        var faces: [Face] = []
        var overlays: [Overlay] = []
        var mathTaps: [(start: Int, openLen: Int,
                        tex: String)] = []
        /// 脚注定义锚：id → 承载串字符区间。
        var defs: [(String, NSRange)] = []
        var faceN = 0
        var needsMath = false
        var interactive = false
        /// 墨迹宽（行片段 usedRect 最大右
        /// 缘）：点按判据/拾起留白认此账。
        var inkWidth: CGFloat = 0
    }
    struct Piece {
        var attr: NSMutableAttributedString
        var taps: [TapSeg] = []
        var faces: [Face] = []
        var overlays: [Overlay] = []
        var mathTaps: [(start: Int, openLen: Int,
                        tex: String)] = []
        var defs: [(String, NSRange)] = []
    }
    /// 点按模式：route = 编辑宿主在位（面
    /// 板/勾选/公式区间），open = 脚注体
    /// （链接打开/锚点，余整块进编辑）。
    enum TapMode { case route, open }
    final class Ctx {
        let block: BlockState
        let dark: Bool
        let wide: Bool
        let library: Library
        /// 当前容器文宽（嵌套面入内时收窄，
        /// 出内恢复；面附件界认此宽封顶）。
        var textWidth: CGFloat
        var faceN = 0
        var needsMath = false
        /// 待办先序序号（面内/隐藏子树亦推
        /// 进，与源文本行序扫描同序）。
        var taskNext = 0
        /// callout 先序序号（folding 状态键）。
        var calloutNext = 0
        init(block: BlockState, dark: Bool,
             textWidth: CGFloat, wide: Bool,
             library: Library) {
            self.block = block
            self.dark = dark
            self.textWidth = textWidth
            self.wide = wide
            self.library = library
        }
    }

    // ── folding callout 开合状态 ──────────
    // 会话内状态（旧 @StateObject 同寿命档，
    // 块 id+callout 先序序号键）；version
    // 入编译签名，开合即重编该块面。
    private static var foldOpen: [String: Bool] = [:]
    private(set) static var foldVersion = 0
    static func foldIsOpen(
        blockId: String, ordinal: Int,
        folding: String) -> Bool {
        foldOpen["\(blockId)|\(ordinal)"]
            ?? (folding != "-")
    }
    static func toggleFold(
        blockId: String, ordinal: Int,
        folding: String) {
        let next = !foldIsOpen(
            blockId: blockId, ordinal: ordinal,
            folding: folding)
        foldOpen["\(blockId)|\(ordinal)"] = next
        foldVersion += 1
        DiagLog.shared.log(.info,
            "MD preview callout fold \(blockId)"
            + " ordinal=\(ordinal)"
            + " open=\(next ? 1 : 0) src=md-preview")
    }

    // ── 编译入口 ──────────────────────────
    // 签名缓存：块 id/文哈希/文宽/明暗/双
    // 栏/字体类别/语言/公式版本/图版本/
    // fold 版本；上限整清防无界。
    private static var cache: [String: Result] = [:]
    private static var cacheMathVersion = -1
    static func compile(
        raws: [Any], block: BlockState,
        baseSize: CGFloat = 16,
        dark: Bool, textWidth: CGFloat,
        wide: Bool, library: Library) -> Result {
        let w = max(textWidth, 80)
        let mv = MathImageStore.shared.version
        if mv != cacheMathVersion {
            cache.removeAll()
            cacheMathVersion = mv
        }
        let sig = "\(block.id)|\(block.text.hashValue)"
            + "|\(Int(w.rounded()))|\(dark ? 1 : 0)"
            + "|\(wide ? 1 : 0)|\(foldVersion)"
            + "|\(Int(baseSize.rounded()))"
            + "|\(MdImageStore.shared.version)"
            + "|" + UIApplication.shared
                .preferredContentSizeCategory.rawValue
            + "|" + LangStore.shared.code
        if let hit = cache[sig] { return hit }
        let ctx = Ctx(block: block, dark: dark,
                      textWidth: w, wide: wide,
                      library: library)
        var piece: Piece
        if raws.isEmpty {
            // 解析为空（如全文是未被引用的定
            // 义行）：原文兜底呈现，避免空白
            // 块被误认内容丢失（审计 D-R1）。
            piece = Piece(attr: NSMutableAttributedString(
                string: block.text.isEmpty
                    ? " " : block.text,
                attributes: [
                    .font: Marks.dynFont(size: baseSize),
                    .foregroundColor: T.textMainUI,
                ]))
        } else {
            piece = compileRaws(
                raws, baseSize: baseSize,
                quoteDepth: 0,
                indent: 0, spacing: 6, mode: .route,
                topLevel: true, ctx: ctx)
        }
        var result = Result(
            attr: piece.attr, taps: piece.taps,
            faces: piece.faces,
            overlays: piece.overlays,
            mathTaps: piece.mathTaps,
            defs: piece.defs, faceN: ctx.faceN,
            needsMath: ctx.needsMath)
        renumberMath(&result)
        // 面下标入串（承载点按回面路由）+
        // overlay 认面下标（tap 转发同路）。
        let m = NSMutableAttributedString(
            attributedString: result.attr)
        for (i, f) in result.faces.enumerated()
        where f.range.location < m.length {
            m.addAttribute(faceIndexKey, value: i,
                           range: f.range)
        }
        result.attr = m
        for i in result.overlays.indices {
            let loc = result.overlays[i].range.location
            result.overlays[i].faceIdx =
                result.faces.firstIndex {
                    $0.range.location == loc
                } ?? -1
        }
        result.interactive = hasLink(result.attr)
            || !result.mathTaps.isEmpty
        result.inkWidth = inkWidth(
            result.attr, width: w)
        if cache.count > 96 { cache.removeAll() }
        cache[sig] = result
        return result
    }

    /// 行内公式序号重编：串内 mathTapIndex
    /// 逐处按出现序改 0..n，与 mathTaps 同
    /// 序；计数对不上（构造漂移）剥序号、
    /// 字符点按仍经 segs 映射走公式区间，
    /// 不串段。顶层串与面内串/cell 串同认。
    /// 呈现构建留痕（MD180-5）：含公式编译
    /// 落 MD build 行，桥 diag 可达。
    static func logBuildIfMath(_ needs: Bool) {
        if needs {
            DiagLog.shared.log(.info, "MD build math")
        }
    }

    static func renumberMath(
        _ result: inout Result) {
        let (attr, taps) = renumberMath(
            result.attr, mathTaps: result.mathTaps)
        result.attr = attr
        result.mathTaps = taps
    }

    static func renumberMath(
        _ attr: NSAttributedString,
        mathTaps: [(start: Int, openLen: Int,
                    tex: String)])
        -> (NSAttributedString,
            [(start: Int, openLen: Int,
              tex: String)]) {
        let m = NSMutableAttributedString(
            attributedString: attr)
        var ranges: [NSRange] = []
        m.enumerateAttribute(
            Marks.mathTapIndexKey,
            in: NSRange(location: 0, length: m.length),
            options: []) { v, r, _ in
            if v != nil { ranges.append(r) }
        }
        guard ranges.count == mathTaps.count else {
            for r in ranges {
                m.removeAttribute(
                    Marks.mathTapIndexKey, range: r)
            }
            if !ranges.isEmpty || !mathTaps.isEmpty {
                DiagLog.shared.log(.warn,
                    "MD preview math-index mismatch"
                    + " ranges=\(ranges.count)"
                    + " taps=\(mathTaps.count)"
                    + " src=md-preview")
            }
            return (m, [])
        }
        for (i, r) in ranges.enumerated() {
            m.addAttribute(Marks.mathTapIndexKey,
                           value: i, range: r)
        }
        return (m, mathTaps)
    }
    private static func hasLink(
        _ attr: NSAttributedString) -> Bool {
        var found = false
        attr.enumerateAttribute(
            .link,
            in: NSRange(location: 0,
                        length: attr.length),
            options: []) { v, _, stop in
            if v != nil {
                found = true
                stop.pointee = true
            }
        }
        return found
    }
    private static func inkWidth(
        _ attr: NSAttributedString,
        width: CGFloat) -> CGFloat {
        guard attr.length > 0 else { return 0 }
        let storage = NSTextStorage(
            attributedString: attr)
        let layout = NSLayoutManager()
        let container = NSTextContainer(
            size: CGSize(width: width,
                         height: .greatestFiniteMagnitude))
        container.lineFragmentPadding = 0
        storage.addLayoutManager(layout)
        layout.addTextContainer(container)
        layout.ensureLayout(for: container)
        var maxX: CGFloat = 0
        layout.enumerateLineFragments(
            forGlyphRange: NSRange(
                location: 0,
                length: layout.numberOfGlyphs)
        ) { _, used, _, _, _ in
            maxX = max(maxX, used.maxX)
        }
        return ceil(maxX)
    }

    /// 解析树子树任务项数（先序）：List 项
    /// 自身（带 checked 键）+ 一切嵌套子块
    /// 递归。隐藏（folding 收起）子树序号
    /// 推进认此账。
    static func taskCount(in raw: Any) -> Int {
        if let d = raw as? [String: Any] {
            if let lv = d["List"] as? [String: Any],
               let items = lv["items"] as? [Any] {
                var n = 0
                for it in items {
                    let id = it as? [String: Any]
                        ?? [:]
                    if id["checked"] != nil { n += 1 }
                    for sub in id["sub"] as? [Any]
                        ?? [] {
                        n += taskCount(in: sub)
                    }
                }
                return n
            }
            var n = 0
            for v in d.values {
                if let vd = v as? [String: Any],
                   let blocks = vd["blocks"]
                    as? [Any] {
                    for sub in blocks {
                        n += taskCount(in: sub)
                    }
                }
            }
            if let fn = d["Footnotes"]
                as? [String: Any] {
                for it in fn["items"] as? [Any]
                    ?? [] {
                    let id = it as? [String: Any]
                        ?? [:]
                    for sub in id["blocks"]
                        as? [Any] ?? [] {
                        n += taskCount(in: sub)
                    }
                }
            }
            return n
        }
        if let a = raw as? [Any] {
            return a.reduce(0) {
                $0 + taskCount(in: $1)
            }
        }
        return 0
    }
    /// 解析树子树 callout 数（先序，含自
    /// 身）：folding 收起子树序号推进认此。
    private static func calloutCount(
        in raw: Any) -> Int {
        if let d = raw as? [String: Any] {
            var n = d["Callout"] != nil ? 1 : 0
            for v in d.values {
                if let vd = v as? [String: Any] {
                    for sub in vd["blocks"]
                        as? [Any] ?? [] {
                        n += calloutCount(in: sub)
                    }
                    for it in vd["items"] as? [Any]
                        ?? [] {
                        let id = it as? [String: Any]
                            ?? [:]
                        for sub in (id["sub"]
                            as? [Any] ?? [])
                            + (id["blocks"]
                                as? [Any] ?? []) {
                            n += calloutCount(in: sub)
                        }
                    }
                }
            }
            return n
        }
        if let a = raw as? [Any] {
            return a.reduce(0) {
                $0 + calloutCount(in: $1)
            }
        }
        return 0
    }
}

extension MdSingleHost {
    // ── 子块编译 ──────────────────────────
    static func compileRaws(
        _ raws: [Any], baseSize: CGFloat,
        quoteDepth: Int, indent: CGFloat,
        spacing: CGFloat, mode: TapMode,
        topLevel: Bool, ctx: Ctx) -> Piece {
        var out = Piece(
            attr: NSMutableAttributedString())
        for (idx, raw) in raws.enumerated() {
            // 滚动分桶（288）：子块编译按型入
            // mdBody-<kind> 桶，未起臂零税。
            let k = (raw as? [String: Any])?
                .keys.first ?? "unit"
            let piece = ScrollPerfBuckets.measure(
                "mdBody-\(k)") {
                compileRaw(
                raw, baseSize: baseSize,
                quoteDepth: quoteDepth,
                indent: indent, mode: mode,
                    topLevel: topLevel, ctx: ctx)
            }
            var before: CGFloat = idx == 0
                ? 0 : spacing
            if idx > 0, let d = raw as? [String: Any],
               let hv = d["Heading"]
                   as? [String: Any] {
                let level = hv["level"] as? Int ?? 2
                before += level <= 1 ? 11
                    : level == 2 ? 8
                    : level == 3 ? 6
                    : level == 4 ? 5 : 3
            }
            append(&out, piece, spacingBefore: before)
        }
        if out.attr.length == 0 {
            out.attr.append(blankSegment())
        }
        return out
    }

    static func compileRaw(
        _ raw: Any, baseSize: CGFloat,
        quoteDepth: Int, indent: CGFloat,
        mode: TapMode, topLevel: Bool,
        ctx: Ctx) -> Piece {
        if let name = raw as? String {
            guard name == "Divider" else {
                return unknownPiece(name, ctx: ctx)
            }
            ctx.faceN += 1
            return facePiece(
                SingleHostFace.divider(
                    textWidth: ctx.textWidth,
                    dark: ctx.dark),
                alignment: .left, kind: .plain,
                ctx: ctx)
        }
        guard let d = raw as? [String: Any],
              let k = d.keys.first,
              let lv = d[k] as? [String: Any]
        else {
            return unknownPiece("raw", ctx: ctx)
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
                size: T.mdFaceHeadingSize(
                    level: level) * baseSize / 16,
                weight: .bold, style: style)
            return nativeSegs(
                lv["segs"] as? [Any] ?? [],
                base: base, mode: mode, ctx: ctx)
        case "Para":
            return nativeSegs(
                lv["segs"] as? [Any] ?? [],
                base: Marks.dynFont(size: baseSize),
                mode: mode, ctx: ctx)
        case "List":
            return compileList(
                lv, baseSize: baseSize,
                indent: indent, mode: mode, ctx: ctx)
        case "Quote":
            let fill = topLevel && ctx.wide
            let lead = fill
                ? T.mdFaceQuoteTextXWide
                : T.mdFaceQuoteTextX
            let trail: CGFloat = fill ? 12 : T.mdFacePadH
            let saved = ctx.textWidth
            ctx.textWidth = max(
                60, saved - lead - trail)
            let inner = compileRaws(
                lv["blocks"] as? [Any] ?? [],
                baseSize: T.mdFaceQuoteSize,
                quoteDepth: quoteDepth + 1,
                indent: 0, spacing: 3, mode: mode,
                topLevel: false, ctx: ctx)
            ctx.textWidth = saved
            ctx.faceN += 1
            let render = SingleHostFace.quote(
                inner: inner.attr, depth: quoteDepth,
                textWidth: saved, dark: ctx.dark,
                fillWidth: fill)
            return facePiece(
                render, alignment: .left,
                kind: .inner(innerFace(
                    inner, render: render)),
                inner: inner, ctx: ctx)
        case "Callout":
            return calloutPiece(
                lv, mode: mode, topLevel: topLevel,
                ctx: ctx)
        case "Code":
            let code = lv["code"] as? String ?? ""
            let lang = lv["lang"] as? String
            let wide = topLevel && ctx.wide
            ctx.faceN += 1
            let render = SingleHostFace.code(
                code: code, lang: lang,
                textWidth: ctx.textWidth,
                dark: ctx.dark, wide: wide)
            return facePiece(
                render, alignment: .left,
                kind: .code(
                    code: code,
                    padV: wide ? 10 : T.mdFacePadV,
                    padH: wide ? 12 : T.mdFacePadH,
                    natural: render.size),
                ctx: ctx)
        case "Math":
            return mathPiece(
                tex: lv["tex"] as? String ?? "",
                start: lv["start"] as? Int,
                mode: mode, ctx: ctx)
        case "Table":
            return tablePiece(
                lv, topLevel: topLevel, ctx: ctx)
        case "Footnotes":
            return footnotesPiece(lv, ctx: ctx)
        default:
            return unknownPiece(k, ctx: ctx)
        }
    }

    static func unknownPiece(
        _ kind: String, ctx: Ctx) -> Piece {
        DiagLog.shared.logOnce(
            "md-preview-unknown-\(kind)-\(ctx.block.id)",
            .warn,
            "MD preview unknown type=\(kind)"
            + " block=\(ctx.block.id) src=md-preview")
        return Piece(attr: NSMutableAttributedString(
            attributedString: blankSegment()))
    }

    /// callout 面：folding 认开合状态（收起
    /// 只标题+chevron，隐藏子树待办/callout
    /// 序号照推进），标题点按开合、内文点
    /// 按同路路由。
    static func calloutPiece(
        _ lv: [String: Any], mode: TapMode,
        topLevel: Bool, ctx: Ctx) -> Piece {
        let ordinal = ctx.calloutNext
        ctx.calloutNext += 1
        let folding = lv["folding"] as? String
        let open = folding.map {
            foldIsOpen(blockId: ctx.block.id,
                       ordinal: ordinal, folding: $0)
        } ?? true
        let blocks = lv["blocks"] as? [Any] ?? []
        var inner: Piece? = nil
        if open {
            let saved = ctx.textWidth
            ctx.textWidth = max(
                60, saved - T.mdFacePadH * 2)
            inner = compileRaws(
                blocks, baseSize: 14, quoteDepth: 0,
                indent: 0, spacing: 5, mode: mode,
                topLevel: false, ctx: ctx)
            ctx.textWidth = saved
        } else {
            ctx.taskNext += taskCount(in: blocks)
            ctx.calloutNext += calloutCount(
                in: blocks)
        }
        let rawTitle = lv["title"] as? String ?? ""
        let title = rawTitle.hasPrefix("md.callout.")
            ? Lang.t(rawTitle) : rawTitle
        ctx.faceN += 1
        let render = SingleHostFace.callout(
            style: lv["style"] as? String ?? "note",
            title: title,
            inner: inner?.attr
                ?? NSAttributedString(),
            textWidth: ctx.textWidth,
            dark: ctx.dark,
            folding: folding != nil, open: open,
            fillWidth: topLevel && ctx.wide)
        return facePiece(
            render, alignment: .left,
            kind: .callout(
                ordinal: ordinal, folding: folding,
                titleRect: render.titleRect,
                inner: inner.map {
                    innerFace($0, render: render)
                }),
            inner: inner, ctx: ctx)
    }

    /// 面内文账组装：内串行内公式序号本地
    /// 重编（面内点按认本地序），内点按段/
    /// 嵌套面原样入账。
    static func innerFace(
        _ inner: Piece,
        render: SingleHostFace.Render)
        -> InnerFace {
        let (attr, taps) = renumberMath(
            inner.attr, mathTaps: inner.mathTaps)
        return InnerFace(
            attr: attr, origin: render.innerOrigin,
            width: render.innerWidth,
            taps: inner.taps, faces: inner.faces,
            mathTaps: taps)
    }

    /// 原生段串：MdRender.attributed 同串；
    /// Image 段拆图面、display 公式段拆公
    /// 式面（旧分组同口径）；点按段与行内
    /// 公式区间按 mode 登记。
    static func nativeSegs(
        _ segs: [Any], base: UIFont,
        mode: TapMode, ctx: Ctx) -> Piece {
        enum Group {
            case text([Any])
            case image(String)
            case math(String, Int)
        }
        var groups: [Group] = []
        var cur: [Any] = []
        func flush() {
            if !cur.isEmpty {
                groups.append(.text(cur))
                cur = []
            }
        }
        for s in segs {
            let d = s as? [String: Any]
            if let src = (d?["Image"]
                as? [String: Any])?["src"]
                as? String {
                flush()
                groups.append(.image(src))
                continue
            }
            if let mv = d?["Math"]
                as? [String: Any],
               (mv["display"] as? Bool) == true {
                flush()
                groups.append(.math(
                    mv["tex"] as? String ?? "",
                    mv["start"] as? Int ?? 0))
                continue
            }
            if d?["Math"] != nil {
                ctx.needsMath = true
            }
            cur.append(s)
        }
        flush()
        var out = Piece(
            attr: NSMutableAttributedString())
        for (i, group) in groups.enumerated() {
            let piece: Piece
            switch group {
            case .image(let src):
                piece = imagePiece(src: src, ctx: ctx)
            case .math(let tex, let start):
                piece = mathPiece(
                    tex: tex, start: start,
                    mode: mode, ctx: ctx)
            case .text(let groupSegs):
                let attr = MdRender.attributed(
                    groupSegs, base: base,
                    block: ctx.block, dark: ctx.dark,
                    textWidth: ctx.textWidth)
                var p = Piece(
                    attr: NSMutableAttributedString(
                        attributedString:
                            attr.length > 0
                            ? attr
                            : blankSegment(base: base)))
                p.taps.append(TapSeg(
                    range: NSRange(
                        location: 0,
                        length: p.attr.length),
                    kind: mode == .route
                        ? .segs(groupSegs)
                        : .openSegs(groupSegs)))
                if mode == .route {
                    // 嵌套行内公式同递归序收集
                    // （inlineMathRanges 单源，
                    // display 面另账）。
                    p.mathTaps += MdSegsMath
                        .inlineMathRanges(groupSegs)
                        .filter { $0.openLen == 1 }
                }
                piece = p
            }
            append(&out, piece,
                   spacingBefore: i == 0 ? 0 : 6)
        }
        if out.attr.length == 0 {
            out.attr.append(blankSegment(base: base))
        }
        return out
    }

    /// 图面：图仓占位→真面（版本入编译签
    /// 名），动图活帧 overlay 承接。
    static func imagePiece(
        src: String, ctx: Ctx) -> Piece {
        ctx.faceN += 1
        let (image, failed) = MdImageStore.shared
            .state(src: src, library: ctx.library)
        guard let image else {
            return facePiece(
                SingleHostFace.imagePlaceholder(
                    textWidth: ctx.textWidth,
                    failed: failed, dark: ctx.dark),
                alignment: .left, kind: .plain,
                ctx: ctx)
        }
        let render = SingleHostFace.image(
            image, textWidth: ctx.textWidth,
            dark: ctx.dark)
        var piece = facePiece(
            render, alignment: .left, kind: .plain,
            ctx: ctx)
        if image.images != nil {
            piece.overlays.append(Overlay(
                range: NSRange(location: 0, length: 1),
                rectInFace: CGRect(
                    origin: .zero, size: render.size),
                image: image, natural: render.size,
                animated: true))
        }
        return piece
    }

    /// 块公式面：ready 图/failed 红码/
    /// pending 占位（store 版本推进重编换
    /// 真面）；超宽自然宽 overlay 横滚。源
    /// 起点在位认区间点按段，块级公式认面
    /// tex 扫描入口。
    static func mathPiece(
        tex: String, start: Int?,
        mode: TapMode, ctx: Ctx) -> Piece {
        ctx.needsMath = true
        ctx.faceN += 1
        var piece: Piece
        switch MathImageStore.shared.entry(
            tex: tex, fontSize: 16, display: true,
            dark: ctx.dark) {
        case .ready(let img, _):
            piece = facePiece(
                SingleHostFace.math(
                    image: img, dark: ctx.dark),
                alignment: .center,
                kind: .math(tex: tex), ctx: ctx)
        case .failed:
            piece = facePiece(
                SingleHostFace.mathFailed(
                    tex: tex, textWidth: ctx.textWidth,
                    dark: ctx.dark),
                alignment: .center,
                kind: .math(tex: tex), ctx: ctx)
        case .pending:
            piece = facePiece(
                SingleHostFace.math(
                    image: nil, dark: ctx.dark),
                alignment: .center,
                kind: .math(tex: tex), ctx: ctx)
        }
        if mode == .route, let start {
            piece.taps.append(TapSeg(
                range: NSRange(
                    location: 0,
                    length: piece.attr.length),
                kind: .math(start, 2, tex)))
        }
        return piece
    }
}

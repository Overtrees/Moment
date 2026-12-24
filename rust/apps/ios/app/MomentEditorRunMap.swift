// ── 游程映射与段落样式账（文本层原生化重构 S1）──
// RunMap 是游程串（成员块文本以单 \n 拼接）与块
// 模型之间的唯一换算单点：消费方禁止自算块偏
// 移（verify [248] 锁）。分隔符不属任何块；空块
// = 零长段（其段落由分隔符 \n 或串尾空段承载，
// 与 iOS 备忘录原生文本视图同构——跨行/跨空行
// 选择与复制由系统在单视图内原生提供，段间单
// \n 即复制真值，主线裁定 D-1）。
//
// RunStyle 是游程内段落样式的单点账：把现行逐
// 块行盒的几何（VStack spacing 6 + 型别纵向
// padding + 横向缩进 + 标题顶距）逐值换算为段
// 落样式（paragraphSpacingBefore/paragraph-
// Spacing/headIndent/tailIndent），对表见设计稿
// §三.4 与报告 impl_editor_native_text_run_
// 20261205.md。

import Foundation
import UIKit

/// 游程成员段：块 + 其在游程串中的文本区间
/// （不含分隔符）。
struct RunSegment {
    let block: BlockState
    var range: NSRange
}

/// 游程映射：成员块序与游程串区间的双向换算。
struct RunMap {
    private(set) var segments: [RunSegment] = []

    /// 游程串全长（含分隔符）。
    var length: Int {
        guard let last = segments.last else { return 0 }
        return last.range.location + last.range.length
    }

    var isEmpty: Bool { segments.isEmpty }

    func segment(forBlockId id: String) -> RunSegment? {
        segments.first { $0.block.id == id }
    }

    func contains(blockId id: String) -> Bool {
        segment(forBlockId: id) != nil
    }

    /// 由成员块序整表重建（结构 op 后 / 重载门
    /// 触发面）：段长恒取块当前 text 的 UTF-16
    /// 长，段间恰一分隔符位。
    static func build(blocks: [BlockState]) -> RunMap {
        var map = RunMap()
        var loc = 0
        for b in blocks {
            let len = (b.text as NSString).length
            map.segments.append(RunSegment(
                block: b,
                range: NSRange(location: loc, length: len)))
            loc += len + 1
        }
        return map
    }

    /// 增量平移（didChange 块内编辑收口面）：某
    /// 块段长变化 delta 后，其后各段起点同拍平
    /// 移、本段段长更新——与整表重建等价（段长
    /// 恒由 text 派生），供高频键入面免整表扫。
    mutating func shift(afterBlockId id: String,
                        delta: Int) {
        guard delta != 0,
              let idx = segments.firstIndex(
                where: { $0.block.id == id })
        else { return }
        segments[idx].range.length += delta
        for j in (idx + 1)..<segments.count {
            segments[j].range.location += delta
        }
    }

    /// 偏移 → (块, 块内 UTF-16 偏移)：分隔符位
    /// 归前块末（光标停在段末行的原生落点）；串
    /// 尾归末块末；越界钳制。
    func locate(_ offset: Int)
        -> (block: BlockState, local: Int)? {
        guard !segments.isEmpty else { return nil }
        let pos = max(0, min(offset, length))
        for seg in segments {
            if pos <= seg.range.location + seg.range.length {
                return (seg.block,
                        pos - seg.range.location)
            }
        }
        let last = segments[segments.count - 1]
        return (last.block, last.range.length)
    }

    /// (块, 块内偏移) → 游程偏移（钳制到段内）。
    func offset(blockId id: String, local: Int) -> Int? {
        guard let seg = segment(forBlockId: id)
        else { return nil }
        return seg.range.location
            + max(0, min(local, seg.range.length))
    }

    /// 游程区间 → 覆盖的成员段下标区间（与区间
    /// 相交或被其端点触及的段；纯分隔符区间归
    /// 相邻两段）。
    func segmentIndices(intersecting range: NSRange)
        -> Range<Int> {
        guard !segments.isEmpty else { return 0..<0 }
        let start = range.location
        let end = range.location + range.length
        var lo: Int? = nil
        var hi: Int? = nil
        for (i, seg) in segments.enumerated() {
            let s = seg.range.location
            let e = s + seg.range.length
            // 段与 [start, end] 相交，或零长段落在
            // 区间内/界上，或区间端点落在段内。
            let hit = (s <= end && start <= e)
                && (range.length > 0
                    || (start >= s && start <= e))
            if hit {
                if lo == nil { lo = i }
                hi = i
            }
        }
        guard let lo, let hi else {
            // 区间落在两段之间的分隔符上：归后段。
            for (i, seg) in segments.enumerated() {
                if seg.range.location > start {
                    return i..<i + 1
                }
            }
            let last = segments.count - 1
            return last..<last + 1
        }
        return lo..<hi + 1
    }
}

/// 游程段落样式账（间距/缩进逐值对表现行行盒）：
/// 块间净距 = 前段 paragraphSpacing（型别下附
/// 加） + 6（VStack spacing 等值） + 本段
/// paragraphSpacingBefore 内的型别上附加；首段
/// 无 6（行盒自身在 VStack 中与邻行相距 6、段
/// 内首段只有型别上附加）。
enum RunStyle {

    /// 整段块公式源码（编辑面判定，与 Web
    /// is_math_edit_source 同口径）：段落以 $$
    /// 开头且整段以 $$ 收尾（多行围栏/单行
    /// $$…$$），或尚未闭合的骨架（开 $$ 后无
    /// 第二个 $$，打字中途面不跳变）；$$…$$
    /// 后拖正文的混合段不算。
    static func isMathBlockSource(
        _ b: BlockState) -> Bool {
        guard b.type == "paragraph" else {
            return false
        }
        let t = b.text.trimmingCharacters(
            in: .whitespacesAndNewlines)
        guard t.hasPrefix("$$") else { return false }
        if t.count > 4 && t.hasSuffix("$$") {
            return true
        }
        return !t.dropFirst(2).contains("$$")
    }

    /// 编辑面分类单点（fix_ios_formula_edit_
    /// box）：真型引用/callout 与 MD 源码段
    /// （公式/代码围栏/引用/callout）共用同一
    /// MdFace 面语言——旧形态只有公式与真型
    /// 有面，MD 代码/引用/callout 编辑态裸源码
    /// 无框（模拟器逐型实证）、公式面逐片段绘
    /// 制被片段帧裁切。MD 判定按源码前缀（与
    /// Web md_edit_cls 呈现兜底同口径：空骨架
    /// 打字中途面不跳变；data-mdkind 回车判定
    /// 不动）。面几何/内距/缩进/行高/填充全
    /// 经本规格单源，布局面整段一层绘制。
    enum EditFaceKind {
        case math, code, quote, callout
    }

    struct EditFace {
        var kind: EditFaceKind
        var variant: String = "note"
        var padV: CGFloat {
            kind == .quote
                ? T.mdFaceQuotePadV : T.mdFacePadV
        }
        /// 文起点（面左缘→文）：引用 17（含引
        /// 号标带）、余 mdFacePadH。
        var textX: CGFloat {
            kind == .quote
                ? T.mdFaceQuoteTextX : T.mdFacePadH
        }
        var rightPad: CGFloat { T.mdFacePadH }
        var lineMultiple: CGFloat { 1.6 }
        var stroke: Bool { kind != .callout }
        func fill(_ traits: UITraitCollection)
            -> UIColor {
            switch kind {
            case .math:
                return T.mdFaceMathBgUI
                    .resolvedColor(with: traits)
            case .code:
                return T.mdFaceCodeBgUI
                    .resolvedColor(with: traits)
            case .quote:
                return T.mdFaceBgUI
                    .resolvedColor(with: traits)
            case .callout:
                return T.mdFaceCalloutBgUI(variant)
                    .resolvedColor(with: traits)
            }
        }
    }

    static func editFace(_ b: BlockState)
        -> EditFace? {
        switch b.type {
        case "quote":
            return EditFace(kind: .quote)
        case "callout":
            return EditFace(kind: .callout,
                            variant: b.calloutVariant)
        case "paragraph":
            if isMathBlockSource(b) {
                return EditFace(kind: .math)
            }
            let t = b.text.drop(while: {
                $0 == " " || $0 == "\t"
            })
            if t.hasPrefix("```")
                || t.hasPrefix("~~~") {
                return EditFace(kind: .code)
            }
            if t.hasPrefix("> [!") {
                let v = t.dropFirst(4)
                    .prefix(while: { $0 != "]" })
                    .lowercased()
                let known = ["note", "warning",
                             "tip", "important",
                             "caution"]
                return EditFace(
                    kind: .callout,
                    variant: known.contains(v)
                        ? v : "note")
            }
            if t.hasPrefix(">") {
                return EditFace(kind: .quote)
            }
            return nil
        default:
            return nil
        }
    }

    /// 编辑面字体单点：MD 代码段与预览/Web
    /// md-edit-code 同 13 等宽（旧走段落 16 比例
    /// 字、首次插入骨架与预览面跳变）；余型基字。
    static func editFont(_ b: BlockState) -> UIFont {
        editFace(b)?.kind == .code
            ? Marks.dynFont(size: 13, mono: true)
            : Marks.baseFont(for: b)
    }

    /// 空段落钳制行高单点：段内有字符时经
    /// paragraphStyle maximumLineHeight 落地；
    /// 整游程零长（MD 预览块间尾随空段独占一
    /// 游程）时无字符承载样式，UITextView
    /// sizeThatFits 按字体行高回报约 37.7pt，
    /// 钳制失效（2026-12-10 真机标题三档间距
    /// 巨大实证）——量测面共读本单点回钳制高。
    static let emptyParagraphLineHeight: CGFloat = 10
    static let faceRowGapExtra: CGFloat = 9

    /// 型别上附加（现行行盒 padding.top）：标题
    /// 11/8/6/5（+段间 gap 6 = 净顶距 17/14/12/11，
    /// 与 Web 标题 margin-top .65em 折值同档；2026-12-10
    /// 用户真机判读旧 1.1em 档留行过大收紧）、有面型别走面纵内距、
    /// MD 标题段级（空骨架 "# " 亦认）：编辑态
    /// 行高/顶距与预览标题同账，首次插入不跳变
    /// （旧走正文 1.75/顶距 0，提交才收标题距）。
    static func mdHeadingLevel(
        _ b: BlockState) -> Int? {
        guard b.type == "paragraph" else { return nil }
        let t = b.text.drop(while: {
            $0 == " " || $0 == "\t"
        })
        let n = t.prefix(while: { $0 == "#" }).count
        guard (1...6).contains(n),
              t.dropFirst(n).first == " "
        else { return nil }
        return n
    }

    static func topPad(_ b: BlockState) -> CGFloat {
        if let f = editFace(b) { return f.padV }
        if let lv = mdHeadingLevel(b) {
            return lv <= 1 ? 11 : lv == 2 ? 8
                : lv == 3 ? 6 : 5
        }
        switch b.type {
        case "heading":
            return b.level <= 1 ? 11
                : b.level == 2 ? 8
                : b.level == 3 ? 6 : 5
        default: return 0
        }
    }

    /// 型别下附加（现行行盒 padding.bottom）：
    /// 有面型别 = 面纵内距；H1 底线带随任务39
    /// 融合退役、标题下附加归 0。
    static func bottomPad(_ b: BlockState) -> CGFloat {
        editFace(b)?.padV ?? 0
    }

    /// 提示块标题行高（标题缘饰子视图的预留
    /// 带）：图标 chip 24/标题 15（ScaledMetric
    /// 同表 FontFactory 缩放）行高取大 + 行距 5。
    /// 与 BlockRow 的 callout 标题行构成逐值同
    /// 账（VStack spacing 5 + HStack 内容高）。
    static func calloutTitleHeight() -> CGFloat {
        let icon = FontFactory.scaledSize(
            T.mdFaceCalloutChip, style: .body)
        let title = FontFactory.scaledSize(
            15, style: .subheadline)
        return ceil(max(icon, title)) + 5
    }

    /// 段落样式单点：行高倍数走 Marks.rhythm-
    /// Style 同表；间距/缩进按本账覆写。callout
    /// 的标题带并入 spacingBefore（标题缘饰子
    /// 视图绘于此带内）。gap = 段间基距（顶层
    /// 游程 6 = VStack spacing、列表游程 2 = 列
    /// 表项间 VStack spacing，逐值对表）。
    static func paragraphStyle(
        for b: BlockState, isFirst: Bool,
        gap: CGFloat = 6, clampEmpty: Bool = true,
        hasPrev: Bool = false
    ) -> NSParagraphStyle {
        let ps = Marks.rhythmStyle(for: b)
        // 有面段行高统一面内节奏 1.6（Web
        // md-edit-* 同值；公式旧走正文 1.75、
        // 面内上下留白虚胖）。
        if let f = editFace(b) {
            ps.lineHeightMultiple = f.lineMultiple
        } else if let lv = mdHeadingLevel(b) {
            ps.lineHeightMultiple = lv <= 1 ? 1.2 : 1.28
        }
        // 空段落行高钳制（2026-12-10 标题留白定因）：
        // MD 预览块后物化的尾随空段在 Web 空 <p> 高
        // ≈0（仅段距），iOS 空段行高 1.75 倍撑 37.7pt
        // 成整空行，标题上下各叠一空行。空段钳至
        // 10pt（段间 gap 另计），首字落入后 b.text
        // 非空、didChange 同步即恢复正常行高。
        // 钳制只归空段呈现/量测，恒不入 typing-
        // Attributes（clampEmpty=false，fix_
        // plain_text_enter_sync）：键入/组字字符
        // 携 10pt maximumLineHeight + 倍数 1，
        // 新行行距贴死、组字行高塌陷，didChange
        // 迟到或同步认错段时不自愈。typing 面
        // 恒取未钳节奏样式，首字即正常行高。
        if clampEmpty, b.type == "paragraph",
           b.text.isEmpty {
            ps.lineHeightMultiple = 1
            ps.maximumLineHeight =
                Self.emptyParagraphLineHeight
        }
        // 有面段顶距账（fix/slash-insert-atom-mix
        // 胶囊首插盖上行）：游程首段但文档有上行
        // （上行预览胶囊/卡块断游程）时，段间 gap
        // 与 faceRowGapExtra 无人补、面顶距上行只
        // 剩容器热区约 8pt 甚至盖行——hasPrev 时
        // 与非首段同账补齐；文档真首段不补、预览
        // 态不动。
        let facePrev = editFace(b) != nil
            && (!isFirst || hasPrev)
        var before = topPad(b)
            + ((isFirst && !facePrev)
                || (b.type == "paragraph"
                && b.text.isEmpty) ? 0 : gap)
        if facePrev {
            before += Self.faceRowGapExtra
        }
        if b.type == "callout" {
            before += calloutTitleHeight()
        }
        // 同行原子面高入行高下限（与预览
        // withRhythm 同账）：面高>节奏行高时
        // 下行胶囊盖上行，行盒随最高面+6。
        var maxFace: CGFloat = 0
        for r in b.runs {
            if let atom = r["_atom"] as? [String: Any],
               BlockState.isInlineAtom(atom) {
                maxFace = max(maxFace, InlineAtomFace
                    .render(node: atom,
                            baseFont: Marks.baseFont(for: b),
                            dark: false).size.height)
            }
        }
        if maxFace > 0 {
            ps.minimumLineHeight = max(
                ps.minimumLineHeight, maxFace + 6)
            if ps.maximumLineHeight > 0,
               !(clampEmpty && b.type == "paragraph"
                 && b.text.isEmpty) {
                ps.maximumLineHeight = max(
                    ps.maximumLineHeight, maxFace + 6)
            }
        }
        ps.paragraphSpacingBefore = before
        ps.paragraphSpacing = bottomPad(b)
        applyIndents(ps, for: b)
        return ps
    }

    /// 横向缩进单点（两样式变体共用）：数值口径
    /// 见各 case 注（逐值对表现行行盒几何）。
    private static func applyIndents(
        _ ps: NSMutableParagraphStyle, for b: BlockState
    ) {
        // 编辑面横内距（文起点/右尾距经面规格
        // 单源，与预览面内距逐值一致；面收宽左
        // 锚、公式预览居中——源码宽≠公式宽，
        // 面语言同值）。
        if let f = editFace(b) {
            ps.headIndent = f.textX
            ps.firstLineHeadIndent = f.textX
            ps.tailIndent = -f.rightPad
            return
        }
        switch b.type {
        case "todo":
            // 行盒口径：行 leading 8 + 勾选钮 44 +
            // 文侧 leading 10 = 文起点 62；trail 8。
            ps.headIndent = TodoGeom.textStart
            ps.firstLineHeadIndent = TodoGeom.textStart
            ps.tailIndent = -8
        case "list-item":
            // 标记带 20（.callout 缩放，与 List-
            // BlockView 的 markerW 同源）+ 间距
            // 8 = 文起点（标记由段面饰绘制于标记
            // 带内右对齐）。
            let start = FontFactory.scaledSize(
                20, style: .callout) + 8
            ps.headIndent = start
            ps.firstLineHeadIndent = start
        default:
            break
        }
    }

    /// 段样式落存储单点（建串与活存储同步共
    /// 用）：基样式覆段首子段、首个软换行之后
    /// 子段覆 styleWithoutBefore。空段无字符承
    /// 载样式，首批键入字符若只靠 typing-
    /// Attributes，spacingBefore（段间 6）不落
    /// 地、新行步长 33，下次回车整游程重建补齐
    /// 时下移 6（模拟器量测）——didChange 同步
    /// 点以本单点把段样式写回活存储，使活串与
    /// 重建串逐属性等价。
    static func applySegmentStyle(
        to storage: NSMutableAttributedString,
        range: NSRange, for b: BlockState,
        isFirst: Bool, gap: CGFloat = 6,
        hasPrev: Bool = false,
        clampEmpty: Bool = true
    ) {
        guard range.length > 0,
              range.location + range.length
                <= storage.length else { return }
        // 子段逐段落样式：spacingBefore 只首子段、
        // paragraphSpacing（面底内距）只末子段——
        // 旧形全段同式使代码/公式每内行叠 bottomPad
        // 12pt 行间虚胖（首次插入空骨架三行尤显，
        // 模拟器 faces 图实证），面内只应 1.6 行高。
        let text = (storage.string as NSString)
            .substring(with: range) as NSString
        var starts = [0]
        for i in 0..<text.length
        where text.character(at: i) == 10 {
            starts.append(i + 1)
        }
        // 末非空子段承 paragraphSpacing：文本尾
        // 换行时尾子段零长被跳，旧账把底距清在
        // 前子段、面底内距整段丢失（各面型同病）。
        let spans: [(Int, Int)] = starts.enumerated()
            .compactMap { idx, st in
                let en = idx + 1 < starts.count
                    ? starts[idx + 1] : text.length
                return en > st ? (st, en) : nil
            }
        for (idx, span) in spans.enumerated() {
            let (st, en) = span
            let ps = idx == 0
                ? paragraphStyle(for: b,
                                 isFirst: isFirst,
                                 gap: gap,
                                 clampEmpty: clampEmpty,
                                 hasPrev: hasPrev)
                : styleWithoutBefore(for: b)
            if idx + 1 < spans.count,
               let m = ps.mutableCopy()
                as? NSMutableParagraphStyle {
                m.paragraphSpacing = 0
                storage.addAttribute(
                    .paragraphStyle, value: m,
                    range: NSRange(
                        location: range.location + st,
                        length: en - st))
            } else {
                storage.addAttribute(
                    .paragraphStyle, value: ps,
                    range: NSRange(
                        location: range.location + st,
                        length: en - st))
            }
        }
    }

    /// spacingBefore 的首子段限定覆写：块内软
    /// 换行（\n）产生的后续子段不得重复 spacing-
    /// Before——基样式覆全段后，对首子段之后的
    /// 区间以「同式但 spacingBefore=0」覆写。
    static func styleWithoutBefore(
        for b: BlockState) -> NSParagraphStyle {
        let ps = Marks.rhythmStyle(for: b)
        if let f = editFace(b) {
            ps.lineHeightMultiple = f.lineMultiple
        } else if let lv = mdHeadingLevel(b) {
            ps.lineHeightMultiple = lv <= 1 ? 1.2 : 1.28
        }
        ps.paragraphSpacingBefore = 0
        ps.paragraphSpacing = bottomPad(b)
        applyIndents(ps, for: b)
        return ps
    }
}

/// 游程分型（行单元装配单点，EditorView 内容面
/// 消费）：顶层块序 → 行单元。入游程型 = para-
/// graph/heading/todo/quote/callout（R-1 改判：
/// MD 段落恒断游程、保持逐块 mdBranch）；列表
/// 块自成列表游程；余（codeBlock/原子/MD 段）
/// 为单块行。
enum RunFormation {

    enum Unit {
        case run([BlockState])
        case listRun(BlockState)
        case single(BlockState)

        /// 行身份（ForEach 键）：恒为锚块 id
        /// （游程首成员/列表宿主/单块自身），不
        /// 带宿主型别前缀——MD 段编辑会话收口时
        /// 分型由 run 切 single（宿主 RunRow →
        /// BlockRow 预览），锚块不变则行身份不
        /// 变，SwiftUI 在同一身份槽内同拍换宿主，
        /// 不走插入/移除转场（旧 run-<id> →
        /// <id> 换键使标题行与新物化尾随行两行
        /// 同走淡入转场、原处闪两行白条，用户
        /// 2026-12-09 实报 H3 完成渲染期）。
        /// 锚块 id 全篇唯一（每块恰属一单元），
        /// 三型共用一键空间无碰撞；成员集变化
        /// （拆/并/插）锚块仍在则身份保留、行
        /// 内成员集更新（与结构 op 同拍）。
        var key: String {
            switch self {
            case .run(let blocks):
                return blocks.first?.id ?? ""
            case .listRun(let host):
                return host.id
            case .single(let block):
                return block.id
            }
        }

        /// 行末块：块间空白落点的锚（点行下缘 → 以本块
        /// 调 focusBelowMd，与该块自身下缘点按同体）。
        var lastBlock: BlockState? {
            switch self {
            case .run(let blocks):
                return blocks.last
            case .listRun(let host):
                return host
            case .single(let block):
                return block
            }
        }

        /// 宽屏钳宽口径（blockColumn 现行判据）：
        /// 文本类（游程恒全员文本）/单块 isText 或
        /// quote 才钳 640；列表不钳。
        var textualClamp: Bool {
            switch self {
            case .run:
                return true
            case .listRun:
                return false
            case .single(let block):
                return block.isText
                    || block.type == "quote"
            }
        }
    }

    static func isRunType(_ b: BlockState) -> Bool {
        switch b.type {
        case "paragraph", "heading", "todo",
             "quote", "callout":
            return true
        default:
            return false
        }
    }

    /// 分型本体：mdKind 判定经 EditorModel 单点
    /// （缓存面在模型侧、与 mdBranch 同源）。相邻
    /// 入游程块合并为一游程；MD 段落（paragraph
    /// ∧ mdKind≠none）断游程走单块行（R-1）——
    /// 例外（I1 宿主稳定化）：正编辑/聚焦中的段
    /// 落编辑中跨界成 MD 时不换宿主（游程→单块
    /// 行重建会塌键盘），会话收口后下一轮分型自
    /// 然断游程回预览宿主。
    static func units(
        for blocks: [BlockState], editor: EditorModel
    ) -> [Unit] {
        var out: [Unit] = []
        var cur: [BlockState] = []
        func flush() {
            if !cur.isEmpty {
                out.append(.run(cur))
                cur = []
            }
        }
        for b in blocks {
            if b.isList {
                flush()
                out.append(.listRun(b))
            } else if isRunType(b),
                      !(b.type == "paragraph"
                        && editor.mdKind(for: b)
                            != "none"
                        && editor.editingBlockId != b.id
                        && editor.focusBlockId != b.id) {
                cur.append(b)
            } else {
                flush()
                out.append(.single(b))
            }
        }
        flush()
        return out
    }

    /// 列表游程切片单点（fix_run_present_
    /// residuals_20261205 F-1）：宿主 itemStates
    /// 按嵌套断游程——携嵌套列表的项收束当前
    /// 片（该项为片末项）、其后项续新片。消费
    /// 面恰二：RunRow.listPieces（呈现切分、嵌
    /// 套项另行成行交其拼装）与 RunCoordinator
    /// 的成员解析（presentFromModel 自模型真
    /// 值取含锚切片）——切片规则只此一处，杜
    /// 绝呈现面与呈现单点的成员集分叉。
    static func listSlices(
        host: BlockState) -> [[BlockState]] {
        var out: [[BlockState]] = []
        var cur: [BlockState] = []
        for item in host.itemStates {
            cur.append(item)
            if item.nestedList != nil {
                out.append(cur)
                cur = []
            }
        }
        if !cur.isEmpty { out.append(cur) }
        return out
    }
}

// ── 全选范围单点（卡隔断一致性）──
extension RunCoordinator {
    /// 全选范围单点（卡隔断一致性，246 真机：
    /// 上文本+卡段+下文本同游程，系统全选整
    /// 宿主致复制含卡上文本、手柄视觉只在卡
    /// 下区）：焦点文本区 = 光标段向两侧扩至
    /// 卡面段（callout/math/code 编辑面，quote
    /// 文本面不隔断）为界；光标在卡面段内只
    /// 选本段。段内卡型原子占位再切界。回范
    /// 围即选区真值，复制/剪切/删除/粘贴覆
    /// 打同认 selectedRange 不另扩。
    func selectAllScope(
        tv: UITextView) -> NSRange? {
        let segs = runMap.segments
        guard !segs.isEmpty else { return nil }
        let caret = tv.selectedRange.location
        func isCardFace(_ b: BlockState) -> Bool {
            guard let f = RunStyle.editFace(b)
            else { return false }
            return f.kind != .quote
        }
        var idx = segs.firstIndex {
            caret <= $0.range.location
                + $0.range.length
        } ?? segs.count - 1
        if isCardFace(segs[idx].block) {
            return segs[idx].range
        }
        var lo = idx
        while lo > 0,
              !isCardFace(segs[lo - 1].block) {
            lo -= 1
        }
        var hi = idx
        while hi + 1 < segs.count,
              !isCardFace(segs[hi + 1].block) {
            hi += 1
        }
        idx = lo
        var start = segs[lo].range.location
        var end = segs[hi].range.location
            + segs[hi].range.length
        // 段内卡型原子占位切界（图文/音乐/链接
        // 卡等行内卡面与卡段同口径隔断）。
        let cardAtoms: Set<String> = [
            "imgTextCard", "musicCard",
            "link-card", "embedCard", "table",
            "mathBlock", "attachment", "video",
            "audio",
        ]
        if end > start {
            tv.textStorage.enumerateAttribute(
                Marks.atomKey,
                in: NSRange(location: start,
                            length: end - start)
            ) { value, range, _ in
                guard let json = value as? String,
                      let data = json.data(
                          using: .utf8),
                      let atom = try? JSONSerialization
                          .jsonObject(with: data)
                          as? [String: Any],
                      let t = atom["type"] as? String,
                      cardAtoms.contains(t)
                else { return }
                if range.location
                    + range.length <= caret {
                    start = max(start,
                                range.location
                                    + range.length)
                } else if range.location >= caret {
                    end = min(end, range.location)
                }
            }
        }
        guard end > start else { return nil }
        DiagLog.shared.log(.info,
            "EDIT sel select-all scope loc=\(start)"
            + " len=\(end - start) caret=\(caret)"
            + " segs=\(lo)-\(hi)/\(segs.count)"
            + " src=editor-selection")
        return NSRange(location: start,
                       length: end - start)
    }

}

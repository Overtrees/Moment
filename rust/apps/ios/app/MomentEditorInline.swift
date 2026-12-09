// ── 行内渲染单一派生单点（文本层原生化重构，
// 主线裁定 4 + 行内渲染收敛普查的落点）──
// 全部行内形态由「文本 + runs 标记」在同一派生
// 遍内产出，编辑面（单块 BlockTextView 与游程
// RunView）共用本单点，斜杠插入与直打两臂只写
// 文本/标记、渲染一律经此：
//   · 属性派生族（runs 标记 → Marks.attributed）：
//     粗/斜/行内代码/高亮旗/下划线/删除线/链接/
//     上下标——建串遍内由 runs 派生；
//   · 字面派生族（纯文本扫描，恒涂不分编辑
//     态，轮4统一）：行内标记内文样式（**/*
//     /~~/` 经 inlineMarkSpans 扫描涂装，行内
//     插入恒落字面标记、种子替换后标记仍在、
//     样式由本单点重涂，不依赖 typingAttri-
//     butes 字体继承——该路 bold/italic/code
//     traits 替换后丢失、strike 独立属性独
//     存，Revyl 复测实证）、== 高亮字面与
//     hashtag 蓝字（编辑中抑制 F-2 退役，
//     #ZZ 键入即蓝）——建串遍涂装，活存储经
//     repaint 同遍重涂，不依赖提交事件链；
//   · MD 骨架弱化族（fix_md_skeleton_run_
//     reachable）：编辑中 MD 段落的骨架区间
//     （EditorModel.mdSkeletonRanges 逐行派生）
//     次级色 + 字号 0.85——旧涂装只在块面
//     BlockTextView.reloadContent，而 MD 编辑
//     恒在游程面（预览点按置 focus 后分型把编
//     辑中 MD 段留在游程、单块行只承预览），
//     弱化主路径不可达、骨架与正文同色同号。
//     现下沉本单点：建串遍（游程/块面共用）
//     与活存储 repaint（键入后骨架增删同拍对
//     账）同体涂装，块面旧尾巴退役零残留。
// 标签呈现 = 纯属性涂装（标记 + 前景蓝），无
// 定制片段绘制面（胶囊形态 2026-12-05 改判退
// 役、只余卡面 SwiftUI 路径，见 MomentEditor-
// Hashtag.swift 文件头）。
// 数据零侵入不变：派生产物只落显示层属性
// （.momentHashtag/前景覆写/高亮底），Marks.
// runs(from:) 回读不消费（前景逐键已核），
// text/runs/落盘逐字不变。

import Foundation
import UIKit

extension NSAttributedString.Key {
    /// MD 骨架段的显示层标记键：只供骨架涂装
    /// 对账（repaint 清旧/防字号重复缩放）与判
    /// 读，任何回读/落盘路径不得消费（与
    /// .momentHashtag 同规；Marks.runs(from:)
    /// 只读 traits/下划线/删除线/链接，前景、
    /// 字号与本键皆不消费，数据零侵入）。
    static let momentMdSkeleton =
        NSAttributedString.Key("momentMdSkeleton")
    /// MD 编辑态正文样式标记键（混合渲染同步
    /// 点）：标题/引用正文按预览字号字重涂装时
    /// 打标，值 = "缩放因子|原行高倍数|原粗体
    /// 0/1"——清涂按值精确还原，Marks.runs 回
    /// 读按原粗体位判 bold（涂装粗体不入数据、
    /// 真粗体不丢失）。显示层专用、落盘不消费。
    static let momentMdBody =
        NSAttributedString.Key("momentMdBody")
    /// 行内标记记账键：值 = kind，打在全跨度
    /// 供 repaint 对账清旧；显示层专用。
    static let momentInlineMark = NSAttributedString.Key("momentInlineMark")
}

enum InlineDerive {

    /// 整块建串派生遍（单块面与游程段共用本体）：
    /// paragraphStyle 由调用面给（单块面 =
    /// Marks.rhythmStyle、游程面 = RunStyle 含间
    /// 距账与缩进账）；返回 (派生串, 标签段数)。
    static func build(
        block: BlockState,
        paragraphStyle: NSParagraphStyle?
    ) -> (attr: NSAttributedString, tags: Int) {
        let base = Marks.baseFont(for: block)
        let baseColor = BlockTextView.baseColorUI(
            for: block)
        let m = NSMutableAttributedString(
            attributedString: Marks.attributed(
                runs: block.runs, base: base,
                baseColor: baseColor))
        // 字面派生（高亮）：与 withRhythm 建串遍同
        // 位同遍——== 字面在派生遍内涂底。
        Marks.applyHighlightTint(m)
        // 行内标记内文涂装（字面派生恒涂）。
        if block.type != "codeBlock" {
            paintInlineMarks(m, text: block.text,
                             offset: 0)
        }
        if block.type == "heading", m.length > 0 {
            // 标题字距 −0.02em（withRhythm 同值）。
            let f = m.attribute(.font, at: 0,
                effectiveRange: nil) as? UIFont
            m.addAttribute(.kern,
                value: -(f?.pointSize ?? 16) * 0.02,
                range: NSRange(location: 0,
                               length: m.length))
        }
        if let paragraphStyle {
            m.addAttribute(.paragraphStyle,
                value: paragraphStyle,
                range: NSRange(location: 0,
                               length: m.length))
        }
        var tags = 0
        if block.type != "codeBlock" {
            tags = HashtagTagPaint.apply(
                to: m, baseColor: baseColor)
        }
        // 完成态覆写在涂装之后（与胶囊时代同序）：
        // 已办待办整串灰字覆写含标签段——标签在
        // 完成态随正文同灰（`#` 字面在位、无抑制
        // 需重申，改判后本面收尾无附加动作）。
        applyDoneStyle(m, block: block)
        // MD 骨架弱化收尾（叠序与块面旧涂装同
        // 序：旧面在 build 全遍之后涂骨架，故骨
        // 架前景覆 hashtag 蓝字/高亮段前景、高
        // 亮底色不触；完成态与 MD 段落型互斥、
        // 先后无交叠）。正文区间零触。
        applyMdSkeleton(m, block: block)
        return (m, tags)
    }

    /// MD 分类判据：缓存命中直读 mdCacheKind（有
    /// 效分类），未命中 FFI 现算同过 effectiveMd-
    /// Kind 单点（只读不回写缓存，分类与 mdKind
    /// 同源不分叉）。
    private static func mdKindIsMd(
        _ block: BlockState) -> Bool {
        mdKindString(block) != "none"
    }

    private static func mdKindString(
        _ block: BlockState) -> String {
        if block.mdCacheText == block.text {
            return block.mdCacheKind
        }
        return EditorModel.effectiveMdKind(
            ffiKind: mdClassify(text: block.text), text: block.text).kind
    }

    /// 建串遍骨架涂装：段落 ∧ MD 分类非 none
    /// ∧ 骨架区间非空才涂。会话半边（editing/
    /// focus 命中）不在此重判——本单点的消费
    /// 面只有编辑面建串（游程段/单块面）与回
    /// 车分发的派生串切分：非编辑 MD 段落恒走
    /// 预览分支、且分型断游程，构造上不到达
    /// 本遍；派生串切分面涂装只落显示属性、
    /// runs 回读不消费，拆块数据逐字不变。区
    /// 间自显示串文本逐行重算（派生保护
    /// §5.4：删改骨架字符后随文本收敛）。组字
    /// 安全：建串是整串替换、两面重载门恒以
    /// markedTextRange == nil 为前提，组字区
    /// 间不在本遍射程。返回实涂区间数，判读
    /// 行入 EDIT 族（与 EDIT hashtag form 同
    /// 面成对：form 定标签段数、本行定骨架区
    /// 间数，缺行 = 非 MD/无骨架/涂装未达）。
    @discardableResult
    static func applyMdSkeleton(
        _ m: NSMutableAttributedString,
        block: BlockState) -> Int {
        guard block.type == "paragraph",
              m.length > 0 else { return 0 }
        let ranges = EditorModel
            .mdSkeletonRanges(m.string)
            .filter {
                $0.location >= 0 && $0.length > 0
                    && $0.location + $0.length
                        <= m.length
            }
        let kind = mdKindString(block)
        guard kind != "none",
              !ranges.isEmpty
                || !mdBodyPaints(m.string,
                                 kind: kind).isEmpty
        else { return 0 }
        // 混合渲染正文面（Web md-edit-heading/
        // quote 同步点）：标题/引用正文按预览字
        // 号字重涂装、骨架标记弱化保留——旧形态
        // 只弱化标记、正文与普通段同号，提交前
        // 后几何跳变（模拟器实测）。涂序正文先、
        // 骨架后：行内标记定界符落在正文区间内
        // （③），骨架弱化须覆在正文涂装之上才
        // 不被标题字重/字号覆回；行首骨架在正
        // 文区间外、两序等价。清涂序（repaint）
        // 骨架先、正文后与之逆序对账。
        let body = mdBodyPaints(m.string, kind: kind)
        paintBody(m, paints: body)
        paintSkeleton(m, ranges: ranges)
        DiagLog.shared.log(.info,
            "EDIT md skeleton \(block.id) "
            + "n=\(ranges.count) body=\(body.count)")
        return ranges.count
    }

    /// 正文样式涂装单（区间 + 相对基准字号的
    /// 缩放因子 + 是否加粗 + 行高倍数）。
    struct MdBodyPaint: Equatable {
        var range: NSRange
        var factor: CGFloat
        var bold: Bool
        var lineMultiple: CGFloat
    }

    /// 标题/引用正文区间派生：逐行骨架前缀之
    /// 后为正文（前缀规则单源 skeletonPrefix-
    /// Len）；字号梯与预览 MdBlockView Heading
    /// 同值（28/23/20/17/13/11、粗体、行高
    /// 1.2/1.28），引用正文 14/行高 1.6（预览
    /// baseSize 14 同值）。kind 非 heading/
    /// quote 恒空（列表/代码骨架保持可见原号，
    /// Web md-edit-list/code 口径）。
    static func mdBodyPaints(_ text: String,
                             kind: String)
        -> [MdBodyPaint] {
        guard kind == "heading" || kind == "quote"
        else { return [] }
        var out: [MdBodyPaint] = []
        var offset = 0
        for line in text.components(
            separatedBy: "\n") {
            let len = (line as NSString).length
            if let pre = EditorModel
                .skeletonPrefixLen(line),
               pre > 0, pre < len {
                let r = NSRange(
                    location: offset + pre,
                    length: len - pre)
                if kind == "heading",
                   line.hasPrefix("#") {
                    let level = line.prefix(
                        while: { $0 == "#" }).count
                    let size: CGFloat = level <= 4
                        ? Marks.headingPointSize(
                            level: level)
                        : level == 5 ? 13 : 11
                    out.append(MdBodyPaint(
                        range: r, factor: size / 16,
                        bold: true,
                        lineMultiple: level <= 1
                            ? 1.2 : 1.28))
                } else if kind == "quote",
                          line.hasPrefix(">") {
                    out.append(MdBodyPaint(
                        range: r, factor: 14.0 / 16,
                        bold: false,
                        lineMultiple: 1.6))
                }
            }
            offset += len + 1
        }
        return out
    }

    /// 正文涂装本体：逐字体子段等比缩放（行内
    /// 代码/sup/sub 相对比例保留）+ 标题加粗
    /// + 行高倍数覆写（间距/缩进账保留原段落
    /// 样式副本）；原粗体位与原倍数入标记值供
    /// 清涂/回读精确还原（见 momentMdBody 注）。
    private static func paintBody(
        _ m: NSMutableAttributedString,
        paints: [MdBodyPaint]) {
        for p in paints {
            var subs: [(UIFont, NSRange, CGFloat)] = []
            m.enumerateAttributes(in: p.range) {
                attrs, sub, _ in
                guard let f = attrs[.font] as? UIFont
                else { return }
                let mult = (attrs[.paragraphStyle]
                    as? NSParagraphStyle)?
                    .lineHeightMultiple ?? 0
                subs.append((f, sub, mult))
            }
            for (f, sub, mult) in subs {
                let genuineBold = f.fontDescriptor
                    .symbolicTraits.contains(.traitBold)
                var traits = f.fontDescriptor
                    .symbolicTraits
                if p.bold { traits.insert(.traitBold) }
                let desc = f.fontDescriptor
                    .withSymbolicTraits(traits)
                    ?? f.fontDescriptor
                m.addAttribute(
                    .font,
                    value: UIFont(
                        descriptor: desc,
                        size: f.pointSize * p.factor),
                    range: sub)
                m.addAttribute(
                    .momentMdBody,
                    value: "\(p.factor)|\(mult)|"
                        + (genuineBold ? "1" : "0"),
                    range: sub)
                if let ps = m.attribute(
                    .paragraphStyle, at: sub.location,
                    effectiveRange: nil)
                    as? NSParagraphStyle {
                    let copy = ps.mutableCopy()
                        as! NSMutableParagraphStyle
                    copy.lineHeightMultiple
                        = p.lineMultiple
                    m.addAttribute(.paragraphStyle,
                                   value: copy,
                                   range: sub)
                }
            }
        }
    }

    /// 正文清涂：按标记值除因子还原字号、非原
    /// 粗体摘粗体 trait、行高倍数还原、去标记。
    private static func clearBody(
        _ m: NSMutableAttributedString,
        ranges: [(NSRange, String)]) {
        for (r, tag) in ranges {
            let parts = tag.split(separator: "|")
            guard parts.count == 3,
                  let factor = Double(parts[0]),
                  factor > 0,
                  let mult = Double(parts[1])
            else { continue }
            let genuineBold = parts[2] == "1"
            var fonts: [(UIFont, NSRange)] = []
            m.enumerateAttribute(.font, in: r) {
                v, sub, _ in
                if let f = v as? UIFont {
                    fonts.append((f, sub))
                }
            }
            m.removeAttribute(.momentMdBody, range: r)
            for (f, sub) in fonts {
                var traits = f.fontDescriptor
                    .symbolicTraits
                if !genuineBold {
                    traits.remove(.traitBold)
                }
                let desc = f.fontDescriptor
                    .withSymbolicTraits(traits)
                    ?? f.fontDescriptor
                m.addAttribute(
                    .font,
                    value: UIFont(
                        descriptor: desc,
                        size: f.pointSize
                            / CGFloat(factor)),
                    range: sub)
            }
            if mult > 0,
               let ps = m.attribute(
                   .paragraphStyle, at: r.location,
                   effectiveRange: nil)
                   as? NSParagraphStyle {
                let copy = ps.mutableCopy()
                    as! NSMutableParagraphStyle
                copy.lineHeightMultiple = CGFloat(mult)
                m.addAttribute(.paragraphStyle,
                               value: copy, range: r)
            }
        }
    }

    /// 骨架涂装本体（建串/repaint 共用）：标
    /// 记键 + 次级色 + 字号 0.85（块面旧口径
    /// 逐值对齐；字号自区间内各字体子段逐段
    /// 派生、traits 保留，旧面以区间首字体整
    /// 段覆写的粗斜抹平不再发生）。
    private static func paintSkeleton(
        _ m: NSMutableAttributedString,
        ranges: [NSRange]) {
        for r in ranges {
            var fonts: [(UIFont, NSRange)] = []
            m.enumerateAttribute(.font, in: r) {
                v, sub, _ in
                if let f = v as? UIFont {
                    fonts.append((f, sub))
                }
            }
            m.addAttribute(.momentMdSkeleton,
                           value: true, range: r)
            m.addAttribute(.foregroundColor,
                           value: T.textSecondaryUI,
                           range: r)
            for (f, sub) in fonts {
                m.addAttribute(
                    .font,
                    value: UIFont(
                        descriptor: f.fontDescriptor,
                        size: f.pointSize * 0.85),
                    range: sub)
            }
        }
    }

    /// 骨架清涂（repaint 对账半边）：去标记、
    /// 字号除 0.85 还原、前景只还原仍为次级
    /// 色的子段（hashtag 蓝/链接蓝等异色前景
    /// 不触；曾被骨架覆色的标签段按标记键恢
    /// 复标签蓝、余恢复基准色）。
    private static func clearSkeleton(
        _ m: NSMutableAttributedString,
        ranges: [NSRange], baseColor: UIColor) {
        for r in ranges {
            var fonts: [(UIFont, NSRange)] = []
            m.enumerateAttribute(.font, in: r) {
                v, sub, _ in
                if let f = v as? UIFont {
                    fonts.append((f, sub))
                }
            }
            var fgs: [(UIColor, NSRange)] = []
            m.enumerateAttribute(
                .foregroundColor, in: r) { v, sub, _ in
                if let c = v as? UIColor,
                   c.isEqual(T.textSecondaryUI) {
                    let isTag = m.attribute(
                        .momentHashtag,
                        at: sub.location,
                        effectiveRange: nil) != nil
                    fgs.append((
                        isTag
                            ? T.glassLabelAccentUI
                            : baseColor, sub))
                }
            }
            m.removeAttribute(.momentMdSkeleton,
                              range: r)
            for (c, sub) in fgs {
                m.addAttribute(.foregroundColor,
                               value: c, range: sub)
            }
            for (f, sub) in fonts {
                m.addAttribute(
                    .font,
                    value: UIFont(
                        descriptor: f.fontDescriptor,
                        size: f.pointSize / 0.85),
                    range: sub)
            }
        }
    }

    /// 区间减法（组字 marked 区间扣除）：cut
    /// 与 r 相交时回左右余段，marked 内字符
    /// 既不涂也不清、组字呈现不被骨架覆写。
    private static func subtracting(
        _ r: NSRange, _ cut: NSRange?
    ) -> [NSRange] {
        guard let cut,
              NSIntersectionRange(r, cut).length > 0
        else { return [r] }
        var out: [NSRange] = []
        if cut.location > r.location {
            out.append(NSRange(
                location: r.location,
                length: cut.location - r.location))
        }
        let rEnd = r.location + r.length
        let cutEnd = cut.location + cut.length
        if cutEnd < rEnd {
            out.append(NSRange(
                location: cutEnd,
                length: rEnd - cutEnd))
        }
        return out
    }

    /// 单块面口径：段落样式 = Marks.rhythmStyle
    /// （BlockTextView.reloadContent 的现行构成
    /// 逐项等价——attributed + 节奏 + 字距 + 高
    /// 亮 + 标签 + 完成态）。
    static func buildBlock(
        _ block: BlockState
    ) -> (attr: NSAttributedString, tags: Int) {
        build(block: block,
              paragraphStyle: Marks.rhythmStyle(
                for: block))
    }

    /// 待办完成态（Web 口径）：文字删除线 + 变
    /// 灰——仅显示层，回写由 suppressStrikethrough
    /// 扣除、不落盘（与 BlockTextView.applyDone-
    /// Style 同体，迁为派生遍尾段共用）。
    static func applyDoneStyle(
        _ m: NSMutableAttributedString,
        block: BlockState) {
        applyDoneStyle(m, done: block.type == "todo"
            && block.checked)
    }

    /// 完成态涂装本体（真型 todo 与 MD 任务预览
    /// 共用单点，fix_ios_todo_done_20261209：
    /// MD 预览任务项此前只画勾选钮、文字无删除
    /// 线/灰字，与 Web .todo-row.done 口径分叉）。
    static func applyDoneStyle(
        _ m: NSMutableAttributedString, done: Bool,
        range: NSRange? = nil) {
        guard done, m.length > 0 else { return }
        let full = range ?? NSRange(
            location: 0, length: m.length)
        guard full.location >= 0,
              full.length > 0,
              full.location + full.length <= m.length
        else { return }
        m.addAttribute(.strikethroughStyle, value: 1,
                       range: full)
        m.addAttribute(.foregroundColor,
                       value: T.doneTextUI, range: full)
    }

    /// 重涂账目（两派生族分账，fix_run_decor_
    /// todo_hashtag）：tags = hashtag 标记段变
    /// 化后的段数（未变 nil）；highlight = ==
    /// 高亮底是否有写。旧形态合并为单一 Int? —
    /// 仅高亮变化时也回「现行标记数」冒充 hashtag
    /// 派生记行（EDIT hashtag derive n= 可在标记
    /// 零变化时打出、甚至 n=0），使装机 Diag 的
    /// derive 行无法判读成形/溶解真值——分账后
    /// derive 行恒等价于标记段真实变更。
    struct RepaintResult {
        var tags: Int? = nil
        var highlight = false
        /// MD 骨架区间集变化后区间数（未变 nil，
        /// 与 tags 同分账；恒写面另记 Wrote）。
        var skeleton: Int? = nil
        var skeletonWrote = false
        /// 行内标记段集变化后段数（未变 nil，
        /// 与 tags/skeleton 同分账）。
        var inlineMarks: Int? = nil
        /// 任一派生有写（变更才复位键入属性）。
        var changed: Bool {
            tags != nil || highlight || skeletonWrote
                || inlineMarks != nil
        }
    }

    /// 活存储派生重涂：对 range 覆盖的段落范围
    /// 按当前文本重涂字面派生族（行内标记内文
    /// + hashtag 标签 + == 高亮字面底 + MD 骨
    /// 架弱化）——文本变更后由协调器对受影响
    /// 块段调用。字面派生恒涂、不分编辑态（轮
    /// 4 统一，F-2 编辑中标签抑制退役）：种子
    /// 替换/键入同拍对账，不等回车/提交/失焦
    /// 事件链。叠序与建串遍同：高亮底 → 行内
    /// 标记 → hashtag → 骨架收尾。
    /// markedRange = 组字区间（存储坐标）：骨
    /// 架清/涂双双扣除该区间；现行调用面在组
    /// 字期恒不入本函数（didChange 组字早退、
    /// 非编辑刷新以 markedTextRange == nil 为
    /// 前提），参数为组字期调用的构造防线。
    /// 属性派生族（runs 标记）
    /// 在活存储上即存储属性本身（键入属性由
    /// Marks.typingAttributes 按选区/光标前字
    /// 标记继承派生、协调器各面同点消费）、不
    /// 在此重涂；其派生面是 build。
    @discardableResult
    static func repaint(
        storage: NSTextStorage, range: NSRange,
        block: BlockState,
        markedRange: NSRange? = nil) -> RepaintResult {
        var res = RepaintResult()
        guard block.type != "codeBlock",
              storage.length > 0 else { return res }
        let baseColor = BlockTextView.baseColorUI(
            for: block)
        // == 高亮字面重涂：先清本范围内已失效的
        // 高亮底（值 == fillHighlight 的背景段且不
        // 在现行 == 对内），再补现行对的底——行内
        // 代码底（codeBg 值不同）不触。
        if repaintHighlightTint(storage: storage,
                                range: range) {
            res.highlight = true
        }
        // 行内标记内文对账（段集变化记行）。
        res.inlineMarks = repaintInlineMarks(
            storage: storage, range: range,
            block: block, markedRange: markedRange)
        if let n = res.inlineMarks {
            DiagLog.shared.log(.info,
                "EDIT inline mark \(block.id) n=\(n)")
        }
        res.tags = HashtagTagPaint.refresh(
            storage: storage, range: range,
            baseColor: baseColor)
        // MD 骨架对账收尾（叠序同建串遍：骨架
        // 前景覆 hashtag/高亮前景、底色不触；
        // hashtag 清涂把前景恢复基准色时可能抹
        // 过骨架段，本遍在其后重涂即收敛）。
        let skel = repaintMdSkeleton(
            storage: storage, range: range,
            block: block, baseColor: baseColor,
            markedRange: markedRange)
        res.skeleton = skel.count
        res.skeletonWrote = skel.wrote
        // 完成态收尾重申（fix_ios_todo_done_
        // 20261209）：键入新字 typingAttributes
        // 基准色/无删除线、行内 ~~ 清涂摘删除线
        // 都会使已勾选段局部脱离完成态——与建
        // 串遍同序在派生族之后整段覆写收敛。
        if block.type == "todo", block.checked {
            storage.beginEditing()
            applyDoneStyle(storage, done: true,
                           range: range)
            storage.endEditing()
        }
        return res
    }

    /// 行内标记涂装本体（建串/repaint 共用）：
    /// 内文按 kind 涂样式（与 Marks.attributed
    /// runs 标记同值），全跨度打记账键；字体
    /// 自现行子段派生保字号/traits，code 已等
    /// 宽不二次缩小；highlight/formula 不入。
    @discardableResult
    static func paintInlineMarks(
        _ m: NSMutableAttributedString,
        text: String, offset: Int) -> Int {
        var n = 0
        for span in EditorModel.inlineMarkSpans(text)
        where ["bold", "italic", "strikethrough",
               "code"].contains(span.kind) {
            let full = NSRange(
                location: span.full.location + offset,
                length: span.full.length)
            let inner = NSRange(
                location: span.inner.location + offset,
                length: span.inner.length)
            guard full.location >= 0,
                  full.location + full.length <= m.length
            else { continue }
            m.addAttribute(.momentInlineMark,
                           value: span.kind, range: full)
            paintInlineInner(m, kind: span.kind,
                             range: inner)
            n += 1
        }
        return n
    }

    private static func paintInlineInner(
        _ m: NSMutableAttributedString,
        kind: String, range: NSRange) {
        var fonts: [(UIFont, NSRange)] = []
        m.enumerateAttribute(.font, in: range) {
            v, sub, _ in
            if let f = v as? UIFont {
                fonts.append((f, sub))
            }
        }
        for (f, sub) in fonts {
            let traits = f.fontDescriptor.symbolicTraits
            switch kind {
            case "bold", "italic":
                var t = traits
                t.insert(kind == "bold"
                    ? .traitBold : .traitItalic)
                if let d = f.fontDescriptor
                    .withSymbolicTraits(t) {
                    m.addAttribute(.font, value: UIFont(
                        descriptor: d,
                        size: f.pointSize), range: sub)
                }
            case "code":
                if !traits.contains(.traitMonoSpace) {
                    m.addAttribute(.font, value:
                        FontFactory.derivedMono(
                            pointSize: f.pointSize * 0.85,
                            weight: traits.contains(
                                .traitBold)
                                ? .bold : .regular),
                        range: sub)
                }
            default:
                break
            }
        }
        if kind == "italic" {
            // CJK 无斜体面合成倾斜（Marks 单点）。
            Marks.applyCJKItalicSkew(m, text: (m.string as NSString).substring(with: range), offset: range.location)
        } else if kind == "bold" { // CJK 粗体描边加档（Marks 单点）
            Marks.applyCJKHeavyBold(m, text: (m.string as NSString).substring(with: range), offset: range.location)
        } else if kind == "code" {
            m.addAttribute(.backgroundColor, value: Marks.inlineCodeBg, range: range)
        } else if kind == "strikethrough" {
            m.addAttribute(.strikethroughStyle, value: NSUnderlineStyle.single.rawValue, range: range)
            m.addAttribute(.backgroundColor, value: T.fillHoverUI, range: range)
        }
    }

    /// 行内标记清涂：按旧段 kind 还原内文样式
    /// （摘 trait / code 除 0.85 还原非等宽 /
    /// 清删除线与同值底，异值背景不触）。
    private static func clearInlineMarks(
        _ m: NSMutableAttributedString,
        old: [(NSRange, String)],
        block: BlockState) {
        let base = Marks.baseFont(for: block)
        for (r, kind) in old {
            m.removeAttribute(.momentInlineMark,
                              range: r)
            var fonts: [(UIFont, NSRange)] = []
            m.enumerateAttribute(.font, in: r) {
                v, sub, _ in
                if let f = v as? UIFont {
                    fonts.append((f, sub))
                }
            }
            for (f, sub) in fonts {
                var t = f.fontDescriptor.symbolicTraits
                var size = f.pointSize
                switch kind {
                case "bold": t.remove(.traitBold)
                case "italic": t.remove(.traitItalic)
                case "code"
                    where t.contains(.traitMonoSpace):
                    t.remove(.traitMonoSpace)
                    size = f.pointSize / 0.85
                default: break
                }
                // code 还原走基准 descriptor（等宽摘 trait 不可靠）。
                let src = kind == "code" ? base.fontDescriptor : kind == "italic" ? f.fontDescriptor.addingAttributes([.matrix: NSValue(cgAffineTransform: .identity)]) : f.fontDescriptor
                if let d = src.withSymbolicTraits(t) {
                    m.addAttribute(.font, value: UIFont(
                        descriptor: d, size: size),
                        range: sub)
                }
            }
            if kind == "strikethrough" {
                m.removeAttribute(.strikethroughStyle,
                                  range: r)
            }
            if kind == "bold" { m.removeAttribute(.strokeWidth, range: r) }
            let bg = kind == "code"
                ? Marks.inlineCodeBg
                : kind == "strikethrough"
                    ? T.fillHoverUI : nil
            if let bg {
                var stale: [NSRange] = []
                m.enumerateAttribute(
                    .backgroundColor, in: r) {
                    v, sub, _ in
                    if let c = v as? UIColor,
                       c.isEqual(bg) {
                        stale.append(sub)
                    }
                }
                for sub in stale {
                    m.removeAttribute(.backgroundColor,
                                      range: sub)
                }
            }
        }
    }

    /// 活存储行内标记对账：旧段集与派生段集
    /// 一致零写回 nil，变化清旧涂新回段数。
    /// 种子替换时旧段断成定界符两截（新字无
    /// 记账键）≠ 派生全跨度 → 同拍重涂内文。
    private static func repaintInlineMarks(
        storage: NSTextStorage, range: NSRange,
        block: BlockState,
        markedRange: NSRange?) -> Int? {
        let full = NSRange(location: 0,
                           length: storage.length)
        var scope = NSIntersectionRange(range, full)
        guard scope.length > 0 else { return nil }
        func marked(
            in r: NSRange) -> [(NSRange, String)] {
            var out: [(NSRange, String)] = []
            storage.enumerateAttribute(
                .momentInlineMark, in: r) {
                v, sub, _ in
                if let k = v as? String {
                    out.append((sub, k))
                }
            }
            return out
        }
        for (r, _) in marked(in: scope) {
            scope = NSUnionRange(scope, r)
        }
        let old = marked(in: scope).flatMap { pair in
            subtracting(pair.0, markedRange)
                .map { ($0, pair.1) }
        }
        let want = EditorModel
            .inlineMarkSpans(block.text)
            .filter {
                ["bold", "italic", "strikethrough",
                 "code"].contains($0.kind)
            }
            .map {
                (NSRange(
                    location: $0.full.location
                        + range.location,
                    length: $0.full.length), $0.kind)
            }
            .filter {
                NSIntersectionRange($0.0, scope)
                    .length > 0
            }
        let wantCut = want.flatMap { pair in
            subtracting(pair.0, markedRange)
                .map { ($0, pair.1) }
        }
        let same = old.count == wantCut.count
            && zip(old, wantCut).allSatisfy {
                $0.0 == $1.0 && $0.1 == $1.1
            }
        guard !same else { return nil }
        storage.beginEditing()
        clearInlineMarks(storage, old: old,
                         block: block)
        paintInlineMarks(storage, text: block.text,
                         offset: range.location)
        storage.endEditing()
        return want.count
    }

    /// 活存储骨架对账：现存标记段与文本派生区
    /// 间集对账——清旧（字号/前景还原）再涂新，
    /// 区间集变化才回 count 并记 EDIT md
    /// skeleton 判读行。range 须段对齐（现行
    /// 调用面恒传整段区间：didChange 新段区间
    /// /非编辑刷新段区间），派生区间以
    /// range.location 为段起点偏移；与段界相
    /// 交的旧标记段扩界纳入（防半段残留，与
    /// hashtag 范围刷新同规）。非段落/无骨架
    /// 且无旧标记恒零写（非编辑刷新每轮调用
    /// 不扰布局）；分类转为 none 后旧标记仍
    /// 清（want 置空、溶解收敛）。
    private static func repaintMdSkeleton(
        storage: NSTextStorage, range: NSRange,
        block: BlockState, baseColor: UIColor,
        markedRange: NSRange?
    ) -> (count: Int?, wrote: Bool) {
        guard block.type == "paragraph",
              storage.length > 0 else {
            return (nil, false)
        }
        let full = NSRange(location: 0,
                           length: storage.length)
        var scope = NSIntersectionRange(range, full)
        guard scope.length > 0 else {
            return (nil, false)
        }
        func marked(in r: NSRange) -> [NSRange] {
            var out: [NSRange] = []
            storage.enumerateAttribute(
                .momentMdSkeleton, in: r) { v, sub, _ in
                if v != nil { out.append(sub) }
            }
            return out
        }
        for r in marked(in: scope) {
            scope = NSUnionRange(scope, r)
        }
        // 正文涂装标记同扩界（标题/引用正文段
        // 与骨架段同账对账、清涂同拍）。
        storage.enumerateAttribute(
            .momentMdBody, in: scope) { v, sub, _ in
            if v != nil {
                scope = NSUnionRange(scope, sub)
            }
        }
        let old = marked(in: scope)
            .flatMap { subtracting($0, markedRange) }
        var oldBody: [(NSRange, String)] = []
        storage.enumerateAttribute(
            .momentMdBody, in: scope) { v, sub, _ in
            if let tag = v as? String {
                for r in subtracting(sub, markedRange) {
                    oldBody.append((r, tag))
                }
            }
        }
        var want = EditorModel
            .mdSkeletonRanges(block.text)
            .map {
                NSRange(
                    location: $0.location
                        + range.location,
                    length: $0.length)
            }
            .map { NSIntersectionRange($0, scope) }
            .filter { $0.length > 0 }
        let kind = mdKindString(block)
        if kind == "none" {
            want = []
        }
        want = want.flatMap {
            subtracting($0, markedRange)
        }
        var wantBody = mdBodyPaints(
            block.text, kind: kind).map {
            MdBodyPaint(
                range: NSRange(
                    location: $0.range.location
                        + range.location,
                    length: $0.range.length),
                factor: $0.factor, bold: $0.bold,
                lineMultiple: $0.lineMultiple)
        }.filter {
            NSIntersectionRange($0.range, scope)
                .length > 0
        }
        wantBody = wantBody.flatMap { p in
            subtracting(p.range, markedRange).map {
                MdBodyPaint(range: $0,
                            factor: p.factor,
                            bold: p.bold,
                            lineMultiple: p.lineMultiple)
            }
        }
        guard !old.isEmpty || !want.isEmpty
                || !oldBody.isEmpty
                || !wantBody.isEmpty else {
            return (nil, false)
        }
        storage.beginEditing()
        clearSkeleton(storage, ranges: old,
                      baseColor: baseColor)
        clearBody(storage, ranges: oldBody)
        // 涂序与建串遍同（正文先、骨架后，行内
        // 标记弱化覆正文涂装，见 applyMdSkeleton）。
        paintBody(storage, paints: wantBody)
        paintSkeleton(storage, ranges: want)
        storage.endEditing()
        let bodyChanged = oldBody.map { $0.0 }
            != wantBody.map { $0.range }
        guard old != want || bodyChanged else {
            return (nil, true)
        }
        DiagLog.shared.log(.info,
            "EDIT md skeleton \(block.id) "
            + "n=\(want.count) body=\(wantBody.count)")
        return (want.count, true)
    }

    /// == 高亮字面底的按范围重涂（Marks.apply-
    /// HighlightTint 的范围版，同一派生口径）：
    /// 现行 == 对由文本扫描得出；范围内的高亮底
    /// 与之对账，增删皆属性层写。返回是否有写。
    private static func repaintHighlightTint(
        storage: NSTextStorage, range: NSRange
    ) -> Bool {
        let full = NSRange(location: 0,
                           length: storage.length)
        let scope = NSIntersectionRange(range, full)
        guard scope.length > 0 else { return false }
        let s = storage.string
        guard s.contains("==") else {
            // 无 == 字面：范围内残留高亮底（删字后
            // 的失效底）须清，仍属重涂面。
            return clearStaleHighlight(
                storage: storage, scope: scope,
                want: [])
        }
        // 现行 == 对（与 applyHighlightTint 同扫描
        // 口径：成对、非空）。
        var want: [NSRange] = []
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
            want.append(NSRange(
                open.lowerBound..<close.upperBound,
                in: s))
            searchStart = close.upperBound
        }
        return clearStaleHighlight(
            storage: storage, scope: scope, want: want)
    }

    /// 高亮底对账本体：scope 内现存 fillHigh-
    /// light 背景段与 want 对集比对——缺补、多
    /// 清（仅清值 == fillHighlightUI 的段，行内
    /// 代码底等异值背景不触）。
    private static func clearStaleHighlight(
        storage: NSTextStorage, scope: NSRange,
        want: [NSRange]) -> Bool {
        let tint = T.fillHighlightUI
        var have: [NSRange] = []
        storage.enumerateAttribute(
            .backgroundColor, in: scope, options: []
        ) { v, r, _ in
            if let c = v as? UIColor, c.isEqual(tint) {
                have.append(r)
            }
        }
        let wantInScope = want.filter {
            NSIntersectionRange($0, scope).length > 0
        }
        // want 段可能跨 scope 界：只对账 scope 内
        // 的交集部分（补底按交集写、清底按现存
        // 段全段——现存段是上次整段写的，界外延
        // 伸由相邻块段的重涂面覆盖）。
        var wrote = false
        storage.beginEditing()
        for r in have where !want.contains(r) {
            storage.removeAttribute(.backgroundColor,
                                    range: r)
            wrote = true
        }
        for w in wantInScope {
            let inter = NSIntersectionRange(w, scope)
            guard inter.length > 0 else { continue }
            let cur = storage.attribute(
                .backgroundColor, at: inter.location,
                effectiveRange: nil) as? UIColor
            if cur?.isEqual(tint) != true {
                storage.addAttribute(.backgroundColor,
                    value: tint, range: inter)
                wrote = true
            }
        }
        storage.endEditing()
        return wrote
    }
}

// ── 正文行内标签胶囊（HT236，用户 2026-12-04
// 钉死形态）──
// 定因（源码实证，报告 fix_editor_hashtag_pill_
// 20261204）：编辑面行内渲染的唯一通道是 runs
// 模型（Marks.attributed 构建、Marks.runs(from:)
// 回读字体特征），`#标题` 纯文本不产生任何标记；
// 字面语法 acts 的既有呈现机制是「显示层涂装、
// 不入 runs」（==高亮== 经 Marks.applyHighlightTint
// 在建串时涂底）。hashtag 在两层皆缺：无解析、
// 无涂装——本文件补齐两层，形态按用户裁定：
// 输入成形、回车后即时渲染成胶囊包裹文本（与
// 卡面 .glass-tag 同语义：glassLabelAccent 字色
// + glassControl 底/边），非仅变色。
//
// 成形时机（与 Web 编辑器 Enter 臂同点）：涂装
// 只在建串（reloadContent）与「非编辑态刷新」
// 两面发生——编辑中（第一响应者）的块不刷新，
// 键入期恒字面；回车拆块后源块 nodeVersion 变
// 更触发整串重建、涂装同拍落位。编辑/退格的收
// 敛同走非编辑态刷新（与 applyHighlightTint 的
// 边界重形成口径一致）。
//
// 数据面零侵入：胶囊是显示层属性（自定义键
// .momentHashtag + 前景覆写），Marks.runs(from:)
// 不读此二者（逐键已核），正文 text/runs/落盘
// 与无胶囊时逐字一致。
//
// 渲染态去 #（2026-12-05 改判，推翻原「# 字
// 面保留在胶囊内」口径——原口径与 Web 旧锁定
// 形同值、经裁定双端同步改判）：胶囊内不绘制
// `#` 字形——涂装面以首字前景透明消墨 + kern
// 补偿其进宽（字形不可见且不留空缺，胶囊视
// 觉 = 底衬 + 纯文字），与 MD 双态「渲染态不
// 露源符号」同构；存储文本 `#文字` 逐字不动、
// 编辑态回显字面全显（清除面逐值还原抑制属
// 性、含标题全串 kern 的既有值）。

import Foundation
import UIKit

extension NSAttributedString.Key {
    /// 行内标签胶囊的显示层标记键：只供布局片段
    /// 绘制与涂装对账，任何回读/落盘路径不得消费。
    static let momentHashtag = NSAttributedString.Key(
        "momentHashtag")
}

/// 标签扫描单点：与 Web scan_tags / is_tag_char
/// （list.rs）及原生卡面派生 MomentHomeDerive.tags
/// 逐字同口径——`#` 起始、其后 1 个以上标签字
/// （alphanumerics ∪ '_' ∪ '-'，CJK 已含于
/// alphanumerics）即成段，任意位置、无前置边界
/// 要求；段含 `#` 本体。返回 UTF-16 偏移段。
/// 纯 Foundation、无 UIKit 依赖（宿主 harness
/// 可直跑，见报告实跑账）。
enum HashtagScan {
    static func isTagChar(_ ch: Character) -> Bool {
        if ch == "_" || ch == "-" { return true }
        return ch.unicodeScalars.allSatisfy {
            CharacterSet.alphanumerics.contains($0)
        }
    }

    static func ranges(in text: String) -> [NSRange] {
        let chars = Array(text)
        guard !chars.isEmpty else { return [] }
        var offsets = [Int](repeating: 0,
                            count: chars.count + 1)
        for i in chars.indices {
            offsets[i + 1] = offsets[i]
                + chars[i].utf16.count
        }
        var out: [NSRange] = []
        var i = 0
        while i < chars.count {
            if chars[i] == "#" {
                var j = i + 1
                while j < chars.count,
                      isTagChar(chars[j]) {
                    j += 1
                }
                if j > i + 1 {
                    out.append(NSRange(
                        location: offsets[i],
                        length: offsets[j] - offsets[i]))
                    i = j
                    continue
                }
            }
            i += 1
        }
        return out
    }
}

/// 涂装 pass（显示层单点）：建串面（reloadContent
/// 的可变副本）与刷新面（在席 textStorage）共用
/// 本体。涂前先清旧标记段并恢复其前景为基准色
/// （带删除线的段不恢复——完成态待办的整串灰字
/// 由 applyDoneStyle 后置覆写、不归本面管）。
/// 资格守卫：段首带 attachment（公式图位）/link
/// （链接段）/等宽字体（行内代码）/删除线（完成
/// 态）的段不涂——胶囊只落普通正文段。
enum HashtagPillPaint {

    static func markedRanges(
        in attr: NSAttributedString) -> [NSRange] {
        markedRanges(in: attr, range: NSRange(
            location: 0, length: attr.length))
    }

    /// 范围版标记枚举（fix_run_decor_todo_
    /// hashtag）：热路径（每键 didChange 重涂）
    /// 只许在目标段范围内枚举——旧形态 refresh
    /// (range:) 内部仍走全存储枚举（markedRanges
    /// (in:) 全长），游程越长每键成本越高（块时
    /// 代同码以单块为域、游程化后域放大为整游
    /// 程，成本随域放大）。标记恒不跨段（# 扫描
    /// 以段文本为域、分隔符非标签字），范围枚举
    /// 与全长枚举在段域上逐值等价。
    static func markedRanges(
        in attr: NSAttributedString,
        range: NSRange) -> [NSRange] {
        let scope = NSIntersectionRange(
            range, NSRange(location: 0,
                           length: attr.length))
        guard scope.length > 0 else { return [] }
        var out: [NSRange] = []
        attr.enumerateAttribute(
            .momentHashtag, in: scope
        ) { v, r, _ in
            if v != nil { out.append(r) }
        }
        return out
    }

    private static func eligible(
        _ attr: NSAttributedString, at loc: Int) -> Bool {
        let a = attr.attributes(
            at: loc, effectiveRange: nil)
        if a[.attachment] != nil { return false }
        if a[.link] != nil { return false }
        if a[.strikethroughStyle] != nil { return false }
        if let f = a[.font] as? UIFont,
           f.fontDescriptor.symbolicTraits
            .contains(.traitMonoSpace) {
            return false
        }
        return true
    }

    /// `#` 在该段字体下的进宽：字形抑制的 kern
    /// 补偿量——进宽随段字体/字号现取、无定值。
    private static func hashAdvance(
        in attr: NSAttributedString, at loc: Int
    ) -> CGFloat {
        guard let f = attr.attribute(
            .font, at: loc, effectiveRange: nil)
            as? UIFont else { return 0 }
        return ("#" as NSString).size(
            withAttributes: [.font: f]).width
    }

    /// 渲染态去 # 的字形抑制（本文件头改判）：
    /// 标记段首字 `#` 前景透明（墨迹消除）+ kern
    /// 以其进宽为补偿量叠加于既有值（标题全串
    /// kern 等既有字距不覆写、只叠加）——字形不
    /// 可见且不留空缺，后随文字自 `#` 原位起排，
    /// 段矩形派生即纯文字宽（绘制面几何不另算）。
    /// 只落显示层属性：Marks.runs(from:) 不读
    /// 前景与 kern（逐键已核）、存储逐字不动。
    private static func suppressHashGlyph(
        in attr: NSMutableAttributedString,
        range r: NSRange) {
        guard r.length > 0 else { return }
        let first = NSRange(
            location: r.location, length: 1)
        let adv = hashAdvance(in: attr,
                              at: r.location)
        if adv > 0 {
            let cur = (attr.attribute(
                .kern, at: r.location,
                effectiveRange: nil)
                as? NSNumber)?.doubleValue ?? 0
            attr.addAttribute(
                .kern, value: cur - Double(adv),
                range: first)
        }
        attr.addAttribute(.foregroundColor,
                          value: UIColor.clear,
                          range: first)
    }

    /// 抑制的逐值还原（清除面与 suppressHash-
    /// Glyph 成对）：kern 按同字体进宽加回——还
    /// 原值 ≈ 0（原无 kern）摘属性、否则写回原
    /// 值（标题字距等既有 kern 逐值复归）。前景
    /// 由清除面既有整段恢复口径管（baseColor /
    /// 删除线守卫）、不在此重入。
    private static func restoreHashGlyph(
        in attr: NSMutableAttributedString,
        range r: NSRange) {
        guard r.length > 0 else { return }
        let first = NSRange(
            location: r.location, length: 1)
        let adv = hashAdvance(in: attr,
                              at: r.location)
        guard adv > 0,
              let cur = attr.attribute(
                .kern, at: r.location,
                effectiveRange: nil) as? NSNumber
        else { return }
        let restored = cur.doubleValue
            + Double(adv)
        if abs(restored) < 0.0001 {
            attr.removeAttribute(.kern,
                                 range: first)
        } else {
            attr.addAttribute(
                .kern, value: restored,
                range: first)
        }
    }

    /// 完成态覆写后的去 # 重申（InlineDerive.
    /// build 尾段专用）：applyDoneStyle 以全串
    /// 前景覆写收尾、会把抑制的透明前景盖回已办
    /// 色（# 字形将与文字首字同位重叠显形）——
    /// 建串面按现行标记段重申首字透明。kern 补
    /// 偿不被 done 面触、不在此重入；无标记段
    /// 恒空转。
    static func reassertHashSuppression(
        in attr: NSMutableAttributedString) {
        for r in markedRanges(in: attr)
        where r.length > 0 {
            attr.addAttribute(
                .foregroundColor,
                value: UIColor.clear,
                range: NSRange(
                    location: r.location, length: 1))
        }
    }

    /// 全量涂装（清旧 → 按现行文本重扫）：返回实
    /// 涂段数。建串面与刷新面同体，段集恒由文本
    /// 当前真值派生（准确性：标记范围与字面严格
    /// 对应，不留陈旧段）。
    @discardableResult
    static func apply(
        to attr: NSMutableAttributedString,
        baseColor: UIColor) -> Int {
        for r in markedRanges(in: attr) {
            attr.removeAttribute(.momentHashtag,
                                 range: r)
            restoreHashGlyph(in: attr, range: r)
            let a = attr.attributes(
                at: r.location, effectiveRange: nil)
            if a[.strikethroughStyle] == nil {
                attr.addAttribute(.foregroundColor,
                                  value: baseColor,
                                  range: r)
            }
        }
        var n = 0
        for r in HashtagScan.ranges(in: attr.string)
        where eligible(attr, at: r.location) {
            attr.addAttribute(.momentHashtag,
                              value: true, range: r)
            attr.addAttribute(.foregroundColor,
                              value: T.glassLabelAccentUI,
                              range: r)
            suppressHashGlyph(in: attr, range: r)
            n += 1
        }
        return n
    }

    /// 非编辑态刷新（updateUIView 面）：现存段集
    /// 与文本派生段集（含资格过滤）逐值一致则不
    /// 写（返回 nil，防每轮更新白扰布局）；变化
    /// 才整段重涂并返回新段数（供 Diag 记账）。
    static func refresh(
        storage: NSTextStorage,
        baseColor: UIColor) -> Int? {
        let want = HashtagScan.ranges(in: storage.string)
            .filter { eligible(storage, at: $0.location) }
        if markedRanges(in: storage) == want {
            return nil
        }
        storage.beginEditing()
        let n = apply(to: storage, baseColor: baseColor)
        storage.endEditing()
        return n
    }

    /// 范围版派生刷新（文本层原生化重构的派生主
    /// 路径，InlineDerive.repaint 调用）：只对
    /// range 覆盖的段落范围按当前文本重扫派生——
    /// 现存标记段与派生段集逐值一致则不写（返回
    /// nil）；变化才在该范围内清旧涂新并返回新
    /// 段数。属性层写（文本零触），与全量 refresh
    /// 同口径收敛到同一派生真值；range 与既有标
    /// 记段相交时自动扩到段界，防半段残留。
    static func refresh(
        storage: NSTextStorage, range: NSRange,
        baseColor: UIColor,
        forming: Bool = true) -> Int? {
        guard storage.length > 0 else { return nil }
        var scope = NSIntersectionRange(
            range, NSRange(location: 0,
                           length: storage.length))
        guard scope.length > 0 || range.length == 0
        else { return nil }
        if scope.length == 0 {
            scope = NSRange(
                location: min(range.location,
                              storage.length), length: 0)
        }
        // 扩界：与 scope 相交的既有标记段整段纳入
        // （范围枚举：与 scope 相交的标记必在 scope
        // 内有交段、枚举按交集回段——标记不跨段
        // 边界，与旧全长枚举逐值等价）。
        for r in markedRanges(in: storage, range: scope) {
            scope = NSUnionRange(scope, r)
        }
        let sub = (storage.string as NSString)
            .substring(with: scope)
        // forming = false（编辑中块，fix_run_
        // present_residuals_20261205 F-2）：派
        // 生集恒空——既有标记同路清除、新标记
        // 不成形，编辑块恒字面（与本文件头
        // HT236 口径及双态模型同规）；成形归
        // 建串与非编辑态刷新两面。
        let want = forming
            ? HashtagScan.ranges(in: sub)
                .map { NSRange(
                    location: $0.location
                        + scope.location,
                    length: $0.length) }
                .filter {
                    eligible(storage, at: $0.location)
                }
            : []
        let have = markedRanges(in: storage, range: scope)
        if have == want { return nil }
        storage.beginEditing()
        for r in have {
            storage.removeAttribute(.momentHashtag,
                                    range: r)
            // kern 补偿是度量属性、无条件逐值还
            // 原（不随删除线前景守卫分叉）。
            restoreHashGlyph(in: storage, range: r)
            let a = storage.attributes(
                at: r.location, effectiveRange: nil)
            if a[.strikethroughStyle] == nil {
                storage.addAttribute(.foregroundColor,
                    value: baseColor, range: r)
            }
        }
        for r in want {
            storage.addAttribute(.momentHashtag,
                                 value: true, range: r)
            storage.addAttribute(.foregroundColor,
                value: T.glassLabelAccentUI, range: r)
            suppressHashGlyph(in: storage, range: r)
        }
        storage.endEditing()
        return want.count
    }
}

/// 胶囊绘制片段（TextKit 2 定制布局片段）：draw
/// 先于正文绘制标记段的胶囊底（glassControlTint
/// 填充 + glassControlBorder 描边、半径 = 高/2
/// 的真胶囊形，非 .backgroundColor 的方角涂底），再
/// super.draw 绘字形——字色由涂装面的前景覆写
/// 承担。段矩形经 enumerateTextSegments 求（与
/// 选区/高亮同源的段几何面），坐标按片段原点
/// 换算到绘制上下文。
// 非 final（文本层原生化重构改判）：游程片段
// RunDecorFragment 继承本类、先绘段面饰再
// super.draw——胶囊绘制仍以本类为单点。
class HashtagPillLayoutFragment:
    NSTextLayoutFragment {

    override func draw(at point: CGPoint,
                       in context: CGContext) {
        drawPills(at: point, in: context)
        super.draw(at: point, in: context)
    }

    private func drawPills(at point: CGPoint,
                           in context: CGContext) {
        guard let lm = textLayoutManager,
              let storage = lm.textContentManager
                  as? NSTextContentStorage
        else { return }
        let docStart = lm.documentRange.location
        let fragStart = lm.offset(
            from: docStart, to: rangeInElement.location)
        let fragEnd = lm.offset(
            from: docStart, to: rangeInElement.endLocation)
        guard fragEnd > fragStart else { return }
        let fragRange = NSRange(
            location: fragStart,
            length: fragEnd - fragStart)
        let traits = UITraitCollection.current
        let fill = T.glassControlTintUI
            .resolvedColor(with: traits)
        let stroke = T.glassControlBorderUI
            .resolvedColor(with: traits)
        guard let full = storage.attributedString
        else { return }
        // 绘制决策记行（fix_run_decor_todo_
        // hashtag，红线 9）：片段 draw 首达时记一
        // 行（全程一次）——marks>0 而装机无胶囊
        // 即把断点锁在本函数之后的段几何面；本行
        // 缺失即片段工厂未达（归工厂记行判读）。
        DiagLog.shared.logOnce(
            "edit-pill-draw", .info,
            "EDIT hashtag pilldraw marks="
            + "\(HashtagPillPaint.markedRanges(in: full).count)")
        for r in HashtagPillPaint.markedRanges(
            in: full) {
            let hit = NSIntersectionRange(r, fragRange)
            guard hit.length > 0 else { continue }
            let segFont = full.attribute(
                .font, at: hit.location,
                effectiveRange: nil) as? UIFont
            guard let segStart = lm.location(
                    docStart, offsetBy: hit.location),
                  let segEnd = lm.location(
                    segStart, offsetBy: hit.length),
                  let segRange = NSTextRange(
                    location: segStart, end: segEnd)
            else { continue }
            lm.enumerateTextSegments(
                in: segRange, type: .standard,
                options: []) { _, rect, _, _ in
                var pill = rect.offsetBy(
                    dx: point.x
                        - layoutFragmentFrame.origin.x,
                    dy: point.y
                        - layoutFragmentFrame.origin.y)
                // 几何逐值对 Web .mn-tag
                // （editor.css:431，fix_run_
                // present_residuals_20261205
                // F-3）：横向内距 = padding
                // 0 7px 的 7pt 定值（旧字号比
                // 例派生 0.34 为异面串值）；
                // 高 = span 行内盒——段字体
                // 自然行盒（lineHeight =
                // ascender − descender +
                // leading）派生、段矩形内居
                // 中（旧 1.62 钳制为卡面 chip
                // 行高比串入、非编辑面口径）。
                // 去 # 后段矩形即纯文字宽（涂装
                // 面 kern 补偿已把 `#` 进宽归
                // 零、文字自段首起排）——本面几
                // 何不另算、底衬恒 = 段矩形 ±
                // pad（fix_pill_no_hash）。
                let pad: CGFloat = 7
                pill.origin.x -= pad
                pill.size.width += pad * 2
                let h = min(pill.height,
                            segFont?.lineHeight
                                ?? pill.height)
                pill.origin.y += (pill.height - h) / 2
                pill.size.height = h
                let path = UIBezierPath(
                    roundedRect: pill,
                    cornerRadius: h / 2)
                fill.setFill()
                path.fill()
                stroke.setStroke()
                path.lineWidth = 1
                path.stroke()
                return true
            }
        }
    }
}

/// 布局委托（片段工厂）：全部元素回胶囊片段类
/// （无标记段时 drawPills 零命中、与系统片段等
/// 价）。安装面见 HashtagPillLayout.install。
final class HashtagPillLayoutDelegate: NSObject,
    NSTextLayoutManagerDelegate {

    static let shared = HashtagPillLayoutDelegate()

    func textLayoutManager(
        _ textLayoutManager: NSTextLayoutManager,
        textLayoutFragmentFor location: NSTextLocation,
        in textElement: NSTextElement
    ) -> NSTextLayoutFragment {
        // 工厂达记行（fix_run_decor_todo_hashtag）：
        // 委托赋值在位（delegate=1）不等于工厂被
        // 布局管理器实际调用——首达记一行，装机
        // 判读以此行在/不在定工厂面真值。签名定
        // 案见 RunDecor 侧同法注（F-1：旧两参形
        // 非协议选择子、永不派发，本形为契约确
        // 切形、element 协议直喂）。
        DiagLog.shared.logOnce(
            "edit-frag-factory-single", .info,
            "EDIT run frag factory=single")
        return HashtagPillLayoutFragment(
            textElement: textElement, range: nil)
    }
}

/// 布局委托安装单点（BlockTextView.makeUIView
/// 调用）：委托位空才装、已被占用（UIKit 或他
/// 面）绝不覆盖——两态各记一次性 Diag 行，装机
/// 判读以此行定安装真值（decision 记行，红线 9）。
enum HashtagPillLayout {
    static func install(into tv: UITextView) {
        guard let lm = tv.textLayoutManager
        else { return }
        if lm.delegate
            === HashtagPillLayoutDelegate.shared {
            return
        }
        if lm.delegate == nil {
            lm.delegate = HashtagPillLayoutDelegate
                .shared
            DiagLog.shared.logOnce(
                "edit-hashtag-layout-ok", .info,
                "EDIT hashtag layout delegate=1")
        } else {
            DiagLog.shared.logOnce(
                "edit-hashtag-layout-blocked", .warn,
                "EDIT hashtag layout delegate=0")
        }
    }
}

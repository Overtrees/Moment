// ── 行内渲染单一派生单点（文本层原生化重构，
// 主线裁定 4 + 行内渲染收敛普查的落点）──
// 全部行内形态由「文本 + runs 标记」在同一派生
// 遍内产出，编辑面（单块 BlockTextView 与游程
// RunView）共用本单点，斜杠插入与直打两臂只写
// 文本/标记、渲染一律经此：
//   · 属性派生族（runs 标记 → Marks.attributed）：
//     粗/斜/行内代码/高亮旗/下划线/删除线/链接/
//     上下标——建串遍内由 runs 派生；
//   · 字面派生族（纯文本扫描）：==…== 高亮字面
//     （Marks.applyHighlightTint）与 hashtag 胶
//     囊（HashtagScan + HashtagPillPaint）——同
//     在建串遍内涂装；活存储上经 repaint 按受
//     影响段落范围同遍重涂（成形主路径，文本变
//     更后派生、不依赖回车事件链单环）。
// 胶囊的原子性（真胶囊形 + 横向外扩 + 描边）无
// 法由 .backgroundColor 纯属性表达，绘制仍由
// HashtagPillLayoutFragment 承担，但其标记段的
// 产生与托管统一归本派生遍（普查节举证见报告
// impl_editor_native_text_run_20261205.md）。
// 数据零侵入不变：派生产物只落显示层属性
// （.momentHashtag/前景覆写/高亮底/胶囊去 #
// 的 kern 进宽补偿——fix_pill_no_hash），
// Marks.runs(from:) 回读不消费（前景/kern 逐
// 键已核），text/runs/落盘逐字不变。

import Foundation
import UIKit

enum InlineDerive {

    /// 整块建串派生遍（单块面与游程段共用本体）：
    /// paragraphStyle 由调用面给（单块面 =
    /// Marks.rhythmStyle、游程面 = RunStyle 含间
    /// 距账与缩进账）；返回 (派生串, 胶囊段数)。
    static func build(
        block: BlockState,
        paragraphStyle: NSParagraphStyle?
    ) -> (attr: NSAttributedString, pills: Int) {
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
        var pills = 0
        if block.type != "codeBlock" {
            pills = HashtagPillPaint.apply(
                to: m, baseColor: baseColor)
        }
        applyDoneStyle(m, block: block)
        // 去 # 重申（fix_pill_no_hash_20261205）：
        // done 全串前景覆写会盖回抑制的透明前景
        // ——收尾按标记段重申首字透明（机制单点
        // 在 HashtagPillPaint、本处只调用）。
        if pills > 0 {
            HashtagPillPaint
                .reassertHashSuppression(in: m)
        }
        return (m, pills)
    }

    /// 单块面口径：段落样式 = Marks.rhythmStyle
    /// （BlockTextView.reloadContent 的现行构成
    /// 逐项等价——attributed + 节奏 + 字距 + 高
    /// 亮 + 胶囊 + 完成态）。
    static func buildBlock(
        _ block: BlockState
    ) -> (attr: NSAttributedString, pills: Int) {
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
        guard block.type == "todo", block.checked,
              m.length > 0 else { return }
        let full = NSRange(location: 0, length: m.length)
        m.addAttribute(.strikethroughStyle, value: 1,
                       range: full)
        m.addAttribute(.foregroundColor,
                       value: T.doneTextUI, range: full)
    }

    /// 重涂账目（两派生族分账，fix_run_decor_
    /// todo_hashtag）：pills = hashtag 标记段变
    /// 化后的段数（未变 nil）；highlight = ==
    /// 高亮底是否有写。旧形态合并为单一 Int? —
    /// 仅高亮变化时也回「现行标记数」冒充 hashtag
    /// 派生记行（EDIT hashtag derive n= 可在标记
    /// 零变化时打出、甚至 n=0），使装机 Diag 的
    /// derive 行无法判读成形/溶解真值——分账后
    /// derive 行恒等价于标记段真实变更。
    struct RepaintResult {
        var pills: Int? = nil
        var highlight = false
        /// 任一派生有写（键入属性复位面的触发口
        /// 径与旧形态同值：变更才复位）。
        var changed: Bool {
            pills != nil || highlight
        }
    }

    /// 活存储派生重涂：对 range 覆盖的段落范围
    /// 按当前文本重涂字面派生族（hashtag 胶囊
    /// + == 高亮字面底）——文本变更后由协调器
    /// 对受影响块段调用。胶囊成形面分工（fix_
    /// run_present_residuals_20261205 F-2）：
    /// 非编辑态调用成形（formPills 默认真）；
    /// 编辑中块由协调器传 formPills = false 收
    /// 敛为字面（成形归建串/非编辑态刷新）。
    /// 属性派生族（runs 标记）
    /// 在活存储上即存储属性本身（键入属性由协
    /// 调器按段基准维护）、不在此重涂；其派生面
    /// 是 build。
    @discardableResult
    static func repaint(
        storage: NSTextStorage, range: NSRange,
        block: BlockState,
        formPills: Bool = true) -> RepaintResult {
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
        // formPills = false = 编辑中块的字面收敛
        // （fix_run_present_residuals_20261205
        // F-2）：胶囊派生集恒空、高亮重涂不受
        // 影响（高亮为字面底涂装、无成形语义）。
        res.pills = HashtagPillPaint.refresh(
            storage: storage, range: range,
            baseColor: baseColor, forming: formPills)
        return res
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

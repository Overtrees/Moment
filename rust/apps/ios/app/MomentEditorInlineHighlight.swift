// MomentEditorInlineHighlight.swift：InlineDerive 作用域拆分（== 高亮字面底重涂面）
// 体量锁 [216] 合流拆分·纯搬移、行为等价；自 MomentEditorInline.swift 迁出。
import Foundation
import UIKit
extension InlineDerive {
    /// == 高亮字面底的按范围重涂（Marks.apply-
    /// HighlightTint 的范围版，同一派生口径）：
    /// 现行 == 对由文本扫描得出；范围内的高亮底
    /// 与之对账，增删皆属性层写。返回是否有写。
    static func repaintHighlightTint(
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
    /// 清（仅清值 == mdFaceHighlightUI 的段，行内
    /// 代码底等异值背景不触）。
    static func clearStaleHighlight(
        storage: NSTextStorage, scope: NSRange,
        want: [NSRange]) -> Bool {
        let tint = T.mdFaceHighlightUI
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

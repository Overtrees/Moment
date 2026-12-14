// MomentEditorInlineHighlight.swift：InlineDerive 作用域拆分（== 高亮字面底重涂面）
// 体量锁 [216] 合流拆分·纯搬移、行为等价；自 MomentEditorInline.swift 迁出。
import Foundation
import UIKit
extension InlineDerive {
    /// 高亮底按范围重涂：want = 现行 == 对（与
    /// applyHighlightTint 同扫描口径：成对、非
    /// 空）∪ runs highlight 段（momentRunMarks
    /// 专用键，混排扩大 F1：物化/斜杠落 runs
    /// 高亮无 == 字面，旧对账恒清其底、活存储
    /// 高亮打字即消失）。范围内高亮底与 want
    /// 对账，增删皆属性层写。返回是否有写。
    static func repaintHighlightTint(
        storage: NSTextStorage, range: NSRange
    ) -> Bool {
        let full = NSRange(location: 0,
                           length: storage.length)
        let scope = NSIntersectionRange(range, full)
        guard scope.length > 0 else { return false }
        let s = storage.string
        var want: [NSRange] = []
        storage.enumerateAttribute(
            .momentRunMarks, in: scope, options: []
        ) { v, r, _ in
            if let marks = v as? String,
               marks.split(separator: ",")
                   .contains("highlight") {
                want.append(r)
            }
        }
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
    /// light 背景段与 want 集比对——缺补、多清
    /// （仅清值 == mdFaceHighlightUI 的段，行内
    /// 代码底等异值背景不触；清按区间差，want
    /// 与现存段部分重叠时只清差集不误伤）。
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
        let wantInScope = want.map {
            NSIntersectionRange($0, scope)
        }.filter { $0.length > 0 }
        var wrote = false
        storage.beginEditing()
        for r in have {
            // 差集：r 减全部 wantInScope。
            var parts = [r]
            for w in wantInScope {
                parts = parts.flatMap { p in
                    let inter = NSIntersectionRange(p, w)
                    guard inter.length > 0 else {
                        return [p]
                    }
                    var out: [NSRange] = []
                    if inter.location > p.location {
                        out.append(NSRange(
                            location: p.location,
                            length: inter.location
                                - p.location))
                    }
                    let pEnd = p.location + p.length
                    let iEnd = inter.location
                        + inter.length
                    if iEnd < pEnd {
                        out.append(NSRange(
                            location: iEnd,
                            length: pEnd - iEnd))
                    }
                    return out
                }
            }
            for p in parts {
                storage.removeAttribute(
                    .backgroundColor, range: p)
                wrote = true
            }
        }
        for inter in wantInScope {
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

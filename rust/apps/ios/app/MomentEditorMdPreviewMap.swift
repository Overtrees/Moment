// MomentEditorMdPreviewMap.swift：MD 预览点按映射面（自 MomentEditorHashtag.swift 按作用拆出，线 X 项5 体量锁；预览面板对账/映射单点/块级映射同族）。
import Foundation
import SwiftUI
import UIKit
// ── 纯标记 MD 预览段统一面板保源码（线 E 续作，用户
// 2026-12-14 16:03 裁定）：点按以 mark_grammar 跨度
// +渲染 runs 对账派生源码 span 身份，开同一面板；
// 提交按 span 回写字面不物化。普通文进编辑，对账
// 失败回落进源码；wiki 保跳转，脚注草稿=定义文。
struct MdSrcSpan {
    var kind: String
    var fullStart: Int; var fullLen: Int
    var innerStart: Int; var innerLen: Int
    var href: String?; var label: String? }
/// 预览点按映射产物（线 X 项5 映射单点）：
/// caret = 被点簇位（块全文簇偏移，面板面亦
/// 记账供判读）；face = 面板身份（标记面）；
/// formula = 公式区间入口参数（mathStart 标
/// 量口径、openLen 定界符长）；三者皆空 =
/// 对账失败、调用方回落。
struct MdPreviewTapMap {
    var caret: Int? = nil
    var face: (kind: String, span: MdSrcSpan,
               draft: String, url: String)? = nil
    var formula: (mathStart: Int, openLen: Int,
                  tex: String)? = nil
}
extension EditorModel {
    /// mark_grammar 跨度折字符口径（full/inner
    /// UTF16 → 字符偏移，与 markStart 同口径）。
    static func mdSrcSpans(
        _ text: String) -> [MdSrcSpan] {
        let chars = Array(text)
        var u16ToChar: [Int: Int] = [0: 0]
        var acc = 0
        for (i, c) in chars.enumerated() {
            acc += String(c).utf16.count
            u16ToChar[acc] = i + 1
        }
        func ch(_ u: Int) -> Int { u16ToChar[u] ?? chars.count }
        return inlineMarkSpans(text).map { s in
            let fs = ch(s.full.location)
            let fe = ch(s.full.location
                + s.full.length)
            let is_ = ch(s.inner.location)
            let ie = ch(s.inner.location
                + s.inner.length)
            return MdSrcSpan(
                kind: s.kind, fullStart: fs,
                fullLen: fe - fs, innerStart: is_,
                innerLen: ie - is_, href: s.href,
                label: s.label)
        }
    }
    /// 组渲染串 UTF16 下标 → 被点 run 与 run 内
    /// UTF16 偏移（文本组/表格 cell 共用单点）：
    /// 公式附件在串内占 1 格、未就绪原码占 tex
    /// 长，按 attr 实态折算；落空回 nil。
    static func mdRunTarget(
        runs: [[String: Any]], charIdx: Int,
        attr: NSAttributedString)
        -> (target: Int, tapInRun: Int)? {
        var off = 0
        for (i, r) in runs.enumerated() {
            let t = r["text"] as? String ?? ""
            var len = (t as NSString).length
            if r["mathTex"] != nil, off < attr.length,
               attr.attribute(.attachment, at: off,
                              effectiveRange: nil)
                   != nil {
                len = 1
            }
            if charIdx >= off, charIdx < off + len {
                return (i, charIdx - off)
            }
            off += len
        }
        return nil
    }

    /// 预览映射结果路由（文本组/cell 共用）：
    /// 面板面开面板、公式走区间入口、普通面落
    /// 被点簇位进编辑、对账失败回落（调用方给
    /// 回落落点：文本组恒段尾、cell 为 cell 首）。
    func routeMdPreviewTap(
        _ block: BlockState,
        map: MdPreviewTapMap, run: Int,
        caretSrc: String, fallback: () -> Void) {
        if let face = map.face {
            DiagLog.shared.log(.info,
                "EDIT md preview map \(block.id) "
                + "run=\(run) caret=\(map.caret ?? -1) "
                + "src=mark type=\(face.kind)")
            openMdMarkEdit(block, face: face)
        } else if let f = map.formula {
            beginMdEdit(block, mathStart: f.mathStart,
                        openLen: f.openLen, tex: f.tex)
        } else if let caret = map.caret {
            beginMdEdit(block, caretChar: caret,
                        src: caretSrc)
        } else {
            DiagLog.shared.log(.info,
                "EDIT md mark tap fallback "
                + "\(block.id) run=\(run) src=editor-hashtag")
            fallback()
        }
    }

    /// 预览组字符点按分流：标记面开面板、普通
    /// 文本落被点簇位进编辑（线 X 项5，旧恒段
    /// 尾退役）、公式走区间入口、对账失败回落
    /// 恒段尾。charIdx 为组渲染串 UTF16 下标
    /// （承载 TextKit 折算），attr 供公式附件
    /// 长对账。
    func handleMdPreviewCharTap(
        _ block: BlockState, segs: [Any],
        charIdx: Int, attr: NSAttributedString) {
        let runs = MdRender.runs(segs)
        guard let hit = Self.mdRunTarget(
            runs: runs, charIdx: charIdx, attr: attr)
        else {
            beginMdEdit(block); return
        }
        let map = mdPreviewSourceCaret(
            block, runs: runs, target: hit.target,
            tapInRun: hit.tapInRun)
        routeMdPreviewTap(
            block, map: map, run: hit.target,
            caretSrc: "char") {
            self.beginMdEdit(block)
        }
    }

    /// 表格 cell 字符点按（线 X 项5）：cell 源起
    /// 点作对账种子（序位扫描单点），余与文本
    /// 组同路；对账失败回落 cell 首、不恒段尾。
    func handleMdTableCellTap(
        _ block: BlockState, table: [String: Any],
        ordinal: Int, segs: [Any],
        charIdx: Int, attr: NSAttributedString) {
        let cellStart = Self.mdTableCellSourceStart(
            block, table: table, ordinal: ordinal)
        let runs = MdRender.runs(segs)
        guard let hit = Self.mdRunTarget(
            runs: runs, charIdx: charIdx, attr: attr)
        else {
            beginMdEdit(block, caretChar: cellStart,
                        src: "table")
            return
        }
        let map = mdPreviewSourceCaret(
            block, runs: runs, target: hit.target,
            tapInRun: hit.tapInRun,
            cursorSeed: cellStart)
        routeMdPreviewTap(
            block, map: map, run: hit.target,
            caretSrc: "table") {
            self.beginMdEdit(block,
                             caretChar: cellStart,
                             src: "table")
        }
    }
    /// 预览点按映射单点（线 X 项5，mdPreview-
    /// Face 对账扩展整替）：渲染 runs 顺序对账
    /// 源码 span（cursor 随 run 推进：普通文找
    /// 字面、标记认 span 内文前缀），被点 run
    /// 同趟派生面板身份与源码落点簇位——普通
    /// run 落 at+簇偏移(tapInRun)、标记 run 落
    /// 匹配位+簇偏移钳内文界、公式回区间入口
    /// 参数；tapInRun 为 run 内 UTF16 偏移，经
    /// 折算单点转簇（向下吸附簇界）。任一环对
    /// 不上回空映射（调用方回落）。cursorSeed
    /// 供表格 cell 以 cell 源起点起账。
    func mdPreviewSourceCaret(
        _ block: BlockState,
        runs: [[String: Any]], target: Int,
        tapInRun: Int, cursorSeed: Int = 0)
        -> MdPreviewTapMap {
        func tapGraphemes(_ t: String) -> Int {
            ScalarGrapheme.graphemeOffset(
                text: t, utf16Offset: tapInRun)
        }
        let chars = Array(block.text)
        let spans = Self.mdSrcSpans(block.text)
        func sub(_ a: Int, _ b: Int) -> String {
            guard a >= 0, b <= chars.count, a <= b
            else { return "" }
            return String(chars[a..<b])
        }
        func findText(_ t: String, from: Int)
            -> Int? {
            let tc = Array(t)
            guard !tc.isEmpty,
                  from + tc.count <= chars.count
            else { return nil }
            var i = max(0, from)
            while i + tc.count <= chars.count {
                if Array(chars[i..<(i + tc.count)])
                    == tc { return i }
                i += 1
            }
            return nil
        }
        var cursor = cursorSeed
        for i in 0...target {
            let r = runs[i]
            let t = r["text"] as? String ?? ""
            let isTarget = i == target
            if r["wiki"] as? Bool == true {
                // wiki 保留跳转语义，不入面板账。
                return MdPreviewTapMap()
            }
            var kind: String? = nil
            if r["footRef"] != nil {
                kind = "footnote"
            } else if r["mathTex"] != nil {
                kind = "formula"
            } else {
                kind = InlineTapFaces.markType(of: r)
            }
            guard let kind else {
                // 普通文本 run：字面定位推进；被点
                // 落 at+簇偏移，落标签段内另派生
                // 标签面板身份（落点同值记账）。
                guard let at = findText(t, from: cursor)
                else { return MdPreviewTapMap() }
                if isTarget {
                    let caret = at + tapGraphemes(t)
                    for hr in HashtagScan.ranges(in: t) {
                        if tapInRun >= hr.location,
                           tapInRun < hr.location
                               + hr.length {
                            let pre = (t as NSString)
                                .substring(
                                    to: hr.location)
                            let seg = (t as NSString)
                                .substring(with: hr)
                            let s = at + pre.count
                            return MdPreviewTapMap(
                                caret: caret,
                                face: ("hashtag",
                                    MdSrcSpan(
                                        kind: "hashtag",
                                        fullStart: s,
                                        fullLen: seg.count,
                                        innerStart: s,
                                        innerLen: seg.count,
                                        href: nil,
                                        label: nil),
                                    seg, ""))
                        }
                    }
                    return MdPreviewTapMap(caret: caret)
                }
                cursor = at + t.count
                continue
            }
            if kind == "underline" || kind == "sup"
                || kind == "sub" {
                // HTML 通道形态、mark_grammar 无跨
                // 度：回落进源码（登记）。
                return MdPreviewTapMap()
            }
            let accept: [String] = kind == "bold"
                ? ["bold", "boldItalic"]
                : kind == "italic"
                    ? ["italic", "boldItalic"]
                    : [kind]
            var best: (MdSrcSpan, Int, Int)? = nil
            for sp in spans where accept.contains(sp.kind)
                && sp.fullStart + sp.fullLen > cursor {
                let inner = sub(sp.innerStart,
                                sp.innerStart
                                    + sp.innerLen)
                var matchPos: Int? = nil
                if kind == "footnote" {
                    let defId = r["footDef"]
                        as? String ?? ""
                    if let lb = sp.label,
                       "fn-" + lb == defId
                           || defId.isEmpty {
                        matchPos = sp.innerStart
                    }
                } else if kind == "link",
                          let href = sp.href,
                          let url = r["_link"]
                              as? String,
                          href != url {
                    continue
                } else if cursor >= sp.innerStart,
                          cursor < sp.innerStart
                              + sp.innerLen,
                          sub(cursor,
                              min(chars.count,
                                  cursor + t.count))
                              == t {
                    // 嵌套外层后段（粗体内斜体后
                    // 的粗体尾段）：cursor 已在内
                    // 文中、字面续接。
                    matchPos = cursor
                } else if sp.fullStart >= cursor,
                          inner.hasPrefix(t) {
                    matchPos = sp.innerStart
                }
                guard let mp = matchPos else {
                    continue
                }
                // 最近且最内层优先（嵌套叶面）；
                // 匹配位 mp 随最佳跨度同账（落点
                // 基 = 本 run 文在源码的对应位）。
                let score = (sp.fullStart
                    - cursor) * 100000
                    + sp.innerLen
                if best == nil || score < best!.1 {
                    best = (sp, score, mp) }
            }
            guard let (sp, _, mp) = best else {
                return MdPreviewTapMap()
            }
            if isTarget {
                if kind == "formula" {
                    // 公式走既有区间路：回区间入口
                    // 参数（mathStart 标量口径经折
                    // 算单点、openLen = 内文与全跨
                    // 起点差），落点 = TeX 首字。
                    return MdPreviewTapMap(
                        caret: sp.innerStart,
                        formula: (
                            mathStart: Self
                                .scalarOffset(
                                    text: block.text,
                                    graphemeOffset:
                                        sp.fullStart),
                            openLen: sp.innerStart
                                - sp.fullStart,
                            tex: r["mathTex"]
                                as? String ?? t))
                }
                // 标记落点：匹配位 + 簇偏移，钳
                // 内文界（定界符不落）。
                let caret = min(
                    max(mp + tapGraphemes(t),
                        sp.innerStart),
                    sp.innerStart + sp.innerLen)
                if kind == "footnote" {
                    guard let def = Self.mdFootnoteDef(
                        label: sp.label ?? innerLabel(
                            chars, sp),
                        in: block.text)
                    else { return MdPreviewTapMap() }
                    return MdPreviewTapMap(
                        caret: def.start,
                        face: (kind, MdSrcSpan(
                            kind: kind,
                            fullStart: sp.fullStart,
                            fullLen: sp.fullLen,
                            innerStart: def.start,
                            innerLen: def.len,
                            href: nil,
                            label: sp.label),
                            def.text, ""))
                }
                let inner = sub(sp.innerStart,
                                sp.innerStart
                                    + sp.innerLen)
                return MdPreviewTapMap(
                    caret: caret,
                    face: (kind, sp, inner,
                        sp.href ?? (r["_link"]
                            as? String ?? "")))
            }
            cursor = kind == "footnote"
                ? sp.fullStart + sp.fullLen
                : max(cursor, sp.innerStart)
                    + t.count
            if cursor > sp.innerStart + sp.innerLen {
                cursor = sp.fullStart + sp.fullLen
            }
        }
        return MdPreviewTapMap()
    }
    private func innerLabel(
        _ chars: [Character], _ sp: MdSrcSpan)
        -> String {
        String(chars[sp.innerStart..<min(
            chars.count,
            sp.innerStart + sp.innerLen)])
    }
    /// 源码字面定位（簇坐标）：t 在 chars 中
    /// 自 from 起首现位置；空串/落空回 nil。
    static func mdFindText(
        _ chars: [Character], _ t: String,
        from: Int) -> Int? {
        let tc = Array(t)
        guard !tc.isEmpty,
              from + tc.count <= chars.count
        else { return nil }
        var i = max(0, from)
        while i + tc.count <= chars.count {
            if Array(chars[i..<(i + tc.count)])
                == tc { return i }
            i += 1
        }
        return nil
    }

    /// 解析树段列的渲染纯文（块级映射的定位
    /// 键）：文本/码/删/高亮/上下标直出，样式
    /// 与链接递归子段，公式出 tex，图片/脚注
    /// 引用不出文（定位不认其字面）。
    static func mdSegsPlainText(_ segs: [Any])
        -> String {
        var out = ""
        for s in segs {
            guard let d = s as? [String: Any],
                  let k = d.keys.first, let v = d[k]
            else { continue }
            switch k {
            case "Text", "Code", "Del", "Highlight",
                 "Sup", "Sub":
                out += v as? String ?? ""
            case "Strong", "Em", "Underline":
                out += mdSegsPlainText(
                    v as? [Any] ?? [])
            case "Link":
                out += mdSegsPlainText(
                    (v as? [String: Any])?["children"]
                        as? [Any] ?? [])
            case "Math":
                out += (v as? [String: Any])?["tex"]
                    as? String ?? ""
            case "Wiki":
                out += (v as? [String: Any])?["label"]
                    as? String ?? ""
            case "Break":
                out += "\n"
            default:
                break
            }
        }
        return out
    }

    /// 解析树子块的首段渲染文（子块首定位键，
    /// 递归容器/列表/表格首 cell/脚注首块）。
    static func mdRawFirstText(_ raw: Any) -> String {
        if let d = raw as? [String: Any],
           let k = d.keys.first, let v = d[k] {
            let lv = v as? [String: Any] ?? [:]
            switch k {
            case "Para", "Heading":
                return mdSegsPlainText(
                    lv["segs"] as? [Any] ?? [])
            case "Code":
                return lv["code"] as? String ?? ""
            case "Math":
                return lv["tex"] as? String ?? ""
            case "Quote", "Callout":
                return (lv["blocks"] as? [Any] ?? [])
                    .first.map { mdRawFirstText($0) }
                    ?? ""
            case "List":
                let item = (lv["items"] as? [Any] ?? [])
                    .first as? [String: Any] ?? [:]
                return mdSegsPlainText(
                    item["segs"] as? [Any] ?? [])
            case "Table":
                let cell = (lv["head"] as? [[Any]] ?? [])
                    .first ?? []
                return mdSegsPlainText(cell)
            case "Footnotes":
                let item = (lv["items"] as? [Any] ?? [])
                    .first as? [String: Any] ?? [:]
                return (item["blocks"] as? [Any] ?? [])
                    .first.map { mdRawFirstText($0) }
                    ?? ""
            default:
                return ""
            }
        }
        return ""
    }

    /// 子块首源位（块级点按无精细映射时的回
    /// 落落点）：按子块序顺序对账——前序子块
    /// 以首段文定位推进 cursor，被点子块首段
    /// 文定位即首位；标题认 body_start 真值、
    /// 公式认 TeX 首字、分隔线认行首。定位全
    /// 失回 cursor（不越界、不猜测）。
    func mdSubBlockHead(
        _ block: BlockState, raws: [Any],
        idx: Int) -> Int {
        let chars = Array(block.text)
        var cursor = 0
        for i in 0...idx {
            let raw = raws[i]
            let head: Int
            if let d = raw as? [String: Any],
               let h = d["Heading"]
                   as? [String: Any],
               let bs = h["body_start"] as? Int {
                head = Self.graphemeOffset(
                    text: block.text, scalarOffset: bs)
            } else if let d = raw as? [String: Any],
                      let m = d["Math"]
                          as? [String: Any],
                      let tex = m["tex"] as? String,
                      let span = Self.mathSourceSpan(
                          tex: tex, in: block.text) {
                head = span.start + span.openLen
            } else if raw as? String == "Divider" {
                head = Self.mdDividerLineStart(
                    chars, from: cursor) ?? cursor
            } else {
                let t = Self.mdRawFirstText(raw)
                head = t.isEmpty
                    ? cursor
                    : Self.mdFindText(
                        chars, t, from: cursor)
                        ?? cursor
            }
            if i == idx { return head }
            cursor = head
                + Self.mdRawFirstText(raw).count
        }
        return cursor
    }

    /// 分隔线行首定位：自 from 起首个分隔线行
    /// （≥3 同符独占行，与 skeletonPrefixLen
    /// 同判据）的行首簇位。
    static func mdDividerLineStart(
        _ chars: [Character], from: Int) -> Int? {
        var i = max(0, from)
        while i < chars.count {
            var j = i
            while j < chars.count, chars[j] != "\n" {
                j += 1
            }
            let line = String(chars[i..<j])
                .trimmingCharacters(in: .whitespaces)
            if line.count >= 3, let c0 = line.first,
               c0 == "-" || c0 == "*" || c0 == "_",
               line.allSatisfy({ $0 == c0 }) {
                return i
            }
            i = j + 1
        }
        return nil
    }

    /// 代码块点按落点（行帧 + 等宽列）：行高
    /// 由子块帧高扣内距均分、列宽认等宽字体
    /// 度量（与呈现 f13 同源缩放）；源位 = 代
    /// 码文定位 + 行首偏移 + 列（钳行长）。代
    /// 码文定位失（围栏形态漂移）回子块首。
    /// 横滚偏移未入账（长行横滚后列位按未滚
    /// 位置计，登记）。
    func mdCodeBlockCaret(
        _ block: BlockState, raw: Any,
        point: CGPoint, frame: CGRect) -> Int? {
        guard let d = raw as? [String: Any],
              let lv = d["Code"] as? [String: Any],
              let code = lv["code"] as? String
        else { return nil }
        let chars = Array(block.text)
        let codeStart: Int
        if code.isEmpty {
            // 空围栏：落点 = 围栏行下一行首。
            guard let f = Self.mdFindText(
                chars, "```", from: 0)
            else { return nil }
            var e = f
            while e < chars.count, chars[e] != "\n" {
                e += 1
            }
            codeStart = min(e + 1, chars.count)
        } else if let at = Self.mdFindText(
            chars, code, from: 0) {
            codeStart = at
        } else {
            return nil
        }
        let lines = code.components(
            separatedBy: "\n")
        let wide = Marks.spreadWidth > 0
        let padV: CGFloat = wide ? 10 : 12
        let padH: CGFloat = wide ? 12 : 14
        let contentH = max(frame.height - padV * 2, 1)
        let lineH = contentH
            / CGFloat(max(lines.count, 1))
        let line = min(max(
            Int((point.y - padV) / lineH), 0),
            lines.count - 1)
        // 列宽字体走工厂单点（与代码面 ScaledMetric
        // 同基 13/subheadline；等宽 advance 与字重
        // 档无关）。
        let font = FontFactory.derivedMono(
            pointSize: FontFactory.scaledSize(
                13, style: .subheadline),
            weight: .regular)
        let charW = ("M" as NSString).size(
            withAttributes: [.font: font]).width
        let col = charW > 0
            ? min(max(Int(((point.x - padH)
                / charW).rounded()), 0),
                lines[line].count)
            : 0
        var caret = codeStart + col
        for l in 0..<line {
            caret += lines[l].count + 1
        }
        return min(caret, chars.count)
    }

    /// 表格 cell 源起点（序位顺序对账）：cell
    /// 渲染文自 cursor 起顺序定位（标记 cell
    /// 渲染文即内文、定位落内文首）；空 cell
    /// 认下一竖线后首非空格位；表头→表体过
    /// 渡跳分隔行。全失回 cursor。
    static func mdTableCellSourceStart(
        _ block: BlockState, table: [String: Any],
        ordinal: Int) -> Int {
        let chars = Array(block.text)
        let head = table["head"] as? [[Any]] ?? []
        let rows = table["rows"] as? [[[Any]]] ?? []
        var cells: [String] = head.map {
            mdSegsPlainText($0)
        }
        for r in rows {
            cells += r.map { mdSegsPlainText($0) }
        }
        var cursor = 0
        for (i, plain) in cells.enumerated() {
            if i == head.count, !head.isEmpty {
                // 跳分隔行：cursor 所在行下一行含
                // --- 即整行跳过。
                var e = cursor
                while e < chars.count,
                      chars[e] != "\n" { e += 1 }
                var e2 = e + 1
                while e2 < chars.count,
                      chars[e2] != "\n" { e2 += 1 }
                if e + 1 <= e2,
                   String(chars[(e + 1)..<e2])
                       .contains("---") {
                    cursor = e2 + 1
                }
            }
            let start: Int
            if plain.isEmpty {
                var p = cursor
                while p < chars.count, chars[p] != "|" {
                    p += 1
                }
                var q = min(p + 1, chars.count)
                while q < chars.count, chars[q] == " " {
                    q += 1
                }
                start = q
                cursor = q
            } else if let at = mdFindText(
                chars, plain, from: cursor) {
                start = at
                cursor = at + plain.count
            } else {
                start = cursor
            }
            if i == ordinal { return start }
        }
        return cursor
    }

    /// 块级整盒点按映射（线 X 项5）：先转子块
    /// 文本组同路（活承载命中即委托其字符点
    /// 按处理、含字形守卫与公式路由），未委托
    /// 再按子块帧分型——代码行列、表格 cell
    /// 帧、块公式区间路、余回落子块首。
    func handleMdPreviewBlockTap(
        _ block: BlockState, raws: [Any],
        location: CGPoint, frames: [Int: CGRect],
        windowPoint: CGPoint) {
        if MdTextGroupView.tapCarrier(
            atWindowPoint: windowPoint) {
            return
        }
        let hit = frames.filter {
            $0.value.insetBy(dx: -8, dy: -6)
                .contains(location)
        }.min {
            $0.value.width * $0.value.height
                < $1.value.width * $1.value.height
        }
        guard let hit, raws.indices.contains(hit.key)
        else {
            beginMdEdit(block); return
        }
        let raw = raws[hit.key]
        let frame = hit.value
        let local = CGPoint(
            x: location.x - frame.minX,
            y: location.y - frame.minY)
        if let d = raw as? [String: Any],
           d["Code"] != nil {
            if let caret = mdCodeBlockCaret(
                block, raw: raw, point: local,
                frame: frame) {
                beginMdEdit(block, caretChar: caret,
                            src: "code")
            } else {
                beginMdEdit(
                    block,
                    caretChar: mdSubBlockHead(
                        block, raws: raws,
                        idx: hit.key),
                    src: "head")
            }
            return
        }
        if let d = raw as? [String: Any],
           let table = d["Table"]
               as? [String: Any] {
            let cell = block.mdTableCellFrames
                .filter {
                    $0.value.insetBy(dx: -4, dy: -4)
                        .contains(location)
                }.min {
                    $0.value.width * $0.value.height
                        < $1.value.width
                            * $1.value.height
                }
            if let cell {
                beginMdEdit(
                    block,
                    caretChar: Self
                        .mdTableCellSourceStart(
                            block, table: table,
                            ordinal: cell.key),
                    src: "table")
            } else {
                beginMdEdit(
                    block,
                    caretChar: mdSubBlockHead(
                        block, raws: raws,
                        idx: hit.key),
                    src: "head")
            }
            return
        }
        if let d = raw as? [String: Any],
           let m = d["Math"] as? [String: Any],
           let tex = m["tex"] as? String {
            beginMdEdit(block, mathTex: tex)
            return
        }
        beginMdEdit(
            block,
            caretChar: mdSubBlockHead(
                block, raws: raws, idx: hit.key),
            src: "head")
    }

    /// 脚注定义区间：行首 [^label]: 后定义文
    /// （至行尾，trim 首空格）；无定义回 nil。
    static func mdFootnoteDef(
        label: String, in text: String)
        -> (start: Int, len: Int, text: String)? {
        let chars = Array(text)
        let head = Array("[^" + label + "]:")
        var i = 0
        while i + head.count <= chars.count {
            let lineStart = i == 0
                || chars[i - 1] == "\n"
            if lineStart,
               Array(chars[i..<(i + head.count)])
                   == head {
                var s = i + head.count
                while s < chars.count,
                      chars[s] == " " { s += 1 }
                var e = s
                while e < chars.count,
                      chars[e] != "\n" { e += 1 }
                return (s, e - s,
                        String(chars[s..<e]))
            }
            i += 1
        }
        return nil
    }
    /// 预览标记面板开启（同 atomEdit 会话单
    /// 源）：草稿 = span 内文字面（脚注 = 定义
    /// 文），身份记 full 原字面供提交对账。
    func openMdMarkEdit(
        _ block: BlockState,
        face: (kind: String, span: MdSrcSpan,
               draft: String, url: String)) {
        let chars = Array(block.text)
        let sp = face.span
        let origFull = String(chars[
            sp.fullStart..<min(
                chars.count,
                sp.fullStart + sp.fullLen)])
        capturePanelCaret(blockId: block.id,
                          via: "mdmark-open")
        atomEdit = AtomEditState(
            blockId: block.id, atomId: "",
            type: face.kind, variant: "",
            draft: face.draft,
            origDraft: face.draft,
            markKind: face.kind, url: face.url,
            markStart: sp.innerStart,
            markLen: sp.innerLen,
            srcFullStart: sp.fullStart,
            srcFullLen: sp.fullLen,
            srcOrigFull: origFull,
            srcOrigUrl: face.url)
        DiagLog.shared.log(.info,
            "EDIT md mark edit open \(block.id) "
            + "type=\(face.kind) "
            + "span=\(sp.fullStart)+\(sp.fullLen) "
            + "inner=\(sp.innerStart)+\(sp.innerLen)")
    }
    /// 预览标记提交：full 原字面对账防漂移，
    /// 定界符原样拼回（链接 URL 改动才重构
    /// [文](url)、空 URL 摘链保文、标签去 #
    /// 回纯文本、空草稿整删标记、脚注回写定
    /// 义区间/空草稿删引用芯片）。写回走
    /// removeRunRange+insertRun 纯文本 run，
    /// 源码形态不变、不物化；保持预览态不落
    /// 焦。
    func commitMdMarkEdit(_ st: AtomEditState) {
        var found: BlockState?
        if let b = blocks.first(
            where: { $0.id == st.blockId }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == st.blockId }) {
                    found = it
                    break
                }
            }
        }
        guard let b = found else {
            DiagLog.shared.log(.warn,
                "EDIT md mark edit commit miss "
                + "\(st.blockId) src=editor-hashtag")
            closePanel(restore: .none,
                       via: "mdmark-miss")
            return
        }
        let chars = Array(b.text)
        let fs = st.srcFullStart
        let fe = fs + st.srcFullLen
        guard fs >= 0, fe <= chars.count,
              String(chars[fs..<fe]) == st.srcOrigFull
        else {
            DiagLog.shared.log(.warn,
                "EDIT md mark edit commit drift "
                + "\(b.id) type=\(st.markKind) "
                + "span=\(fs)+\(st.srcFullLen)" + " src=editor-mdpreview")
            closePanel(restore: .none,
                       via: "mdmark-drift")
            return
        }
        let draft = st.draft
            .replacingOccurrences(of: "\r\n",
                                  with: " ")
            .replacingOccurrences(of: "\n",
                                  with: " ")
            .replacingOccurrences(of: "\r",
                                  with: " ")
        pushHistory()
        if st.markKind == "footnote" {
            if draft.isEmpty {
                removeRunRange(b, start: fs,
                               len: st.srcFullLen)
            } else {
                guard st.markStart >= 0,
                      st.markStart + st.markLen
                          <= chars.count,
                      String(chars[st.markStart..<(
                          st.markStart + st.markLen)])
                          == st.origDraft
                else {
                    DiagLog.shared.log(.warn,
                        "EDIT md mark edit commit "
                        + "drift \(b.id) "
                        + "type=footnote def" + " src=editor-mdpreview")
                    closePanel(restore: .none,
                               via: "mdmark-drift")
                    return
                }
                removeRunRange(b, start: st.markStart,
                               len: st.markLen)
                insertRun(b, at: st.markStart,
                          run: ["text": draft])
            }
        } else {
            let innerOff = st.markStart - fs
            let prefix = String(
                Array(st.srcOrigFull)
                    .prefix(max(0, innerOff)))
            let suffix = String(
                Array(st.srcOrigFull).dropFirst(
                    max(0, innerOff + st.markLen)))
            var newFull: String
            if draft.isEmpty {
                newFull = ""
            } else if st.markKind == "hashtag" {
                newFull = draft
            } else if st.markKind == "link" {
                let u = st.url.trimmingCharacters(
                    in: .whitespaces)
                if u.isEmpty {
                    newFull = draft
                } else if u == st.srcOrigUrl {
                    newFull = prefix + draft + suffix
                } else {
                    newFull = "[" + draft + "]("
                        + u + ")"
                }
            } else {
                newFull = prefix + draft + suffix
            }
            removeRunRange(b, start: fs,
                           len: st.srcFullLen)
            if !newFull.isEmpty {
                insertRun(b, at: fs,
                          run: ["text": newFull])
            }
        }
        b.invalidateMdCache()
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT md mark edit commit \(b.id) "
            + "type=\(st.markKind) "
            + "span=\(fs)+\(st.srcFullLen) "
            + "len=\(draft.count) src-preserved" + " src=editor-mdpreview")
        // 预览态不落焦（既有口径）：关闭单点只清会话。
        closePanel(restore: .none, via: "mdmark-save")
        presentRun(anchorId: b.id,
                   reason: "md-mark-edit")
    }
}
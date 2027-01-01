// 光标锚景量测助手（SZ216 体量拆分，
// 2027-01-01：MomentSimCaretAnchor 1017
// 行破 1000 上限，ca-geo 量测/贴行判据/
// 负对照/字号量测/辞焦补刷按功能独立，
// 景步序与断言逐字不变），仅 sim 编入。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    /// ca-geo 段光标几何量测：caret 矩形、所在
    /// 行片段矩形、字形纵区间、存储字号，全实测
    /// 同视图坐标系。行片段/基线口径与产品段帧
    /// 量测同式（片段帧 + typographicBounds +
    /// 容器内距，基线再加 glyphOrigin.y）；字形
    /// 区间认存储字体 ascender/descender。量测
    /// 不可达回 nil，判据显式 FAIL 不估式回落。
    func measureCaretGeo(ok: Bool) -> (
        caret: CGRect, line: CGRect,
        glyphTop: CGFloat, glyphBottom: CGFloat,
        fs: CGFloat)? {
        // 单宿主存储含全篇：量测位认 ca-geo 段内 +8，
        // 不认存储绝对 8（308 storage=913 假 nil）。
        guard ok,
              let tv = ed.tvForBlock("ca-geo"),
              let seg = (tv.delegate as? RunCoordinator)?
                  .runMap.segment(forBlockId: "ca-geo"),
              tv.textStorage.length > seg.range.location + 8,
              let pos = tv.position(
                  from: tv.beginningOfDocument,
                  offset: seg.range.location + 8),
              let font = tv.textStorage.attribute(
                  .font, at: seg.range.location + 8,
                  effectiveRange: nil) as? UIFont,
              let lm = tv.textLayoutManager
        else { return nil }
        let measureOff = seg.range.location + 8
        var found: (line: CGRect, baseline: CGFloat)?
        let docStart = lm.documentRange.location
        lm.enumerateTextLayoutFragments(
            from: docStart, options: [.ensuresLayout]
        ) { frag in
            let fragStart = lm.offset(
                from: docStart,
                to: frag.rangeInElement.location)
            for line in frag.textLineFragments {
                let s = fragStart
                    + line.characterRange.location
                guard s <= measureOff,
                      measureOff < s + line.characterRange.length
                else { continue }
                var r = line.typographicBounds
                r.origin.x += frag.layoutFragmentFrame
                    .origin.x + tv.textContainerInset.left
                r.origin.y += frag.layoutFragmentFrame
                    .origin.y + tv.textContainerInset.top
                let baseline = frag
                    .layoutFragmentFrame.origin.y
                    + tv.textContainerInset.top
                    + line.typographicBounds.origin.y
                    + line.glyphOrigin.y
                found = (r, baseline)
                return false
            }
            return true
        }
        guard let found else { return nil }
        return (tv.caretRect(for: pos), found.line,
                found.baseline - font.ascender,
                found.baseline - font.descender,
                font.pointSize)
    }

    /// 光标贴行谓词（行为判据单点，实测与负对
    /// 照共用）：纵贯字形区间、不溢行片段、窄条
    /// 不盖字、高不逾字号节奏上限。220 收紧行
    /// 容差 fs/4→1pt；227 补高上限入谓词单点：
    /// 行盒 33.4≈2.09fs，底锚 2.2fs 高溢形态
    /// 顶底溢出各约 1pt、恰落行容差内，单靠
    /// 不溢行判据结构性放行（226 头 negctl
    /// tall=1 实测，产品光标 h=26 正常）；高
    /// 上限与 compose 两锁同口径，判别面认
    /// 节奏高行为而非行盒几何。字形覆盖容差
    /// fs/8 不变。
    func caretFitsLine(
        _ g: (caret: CGRect, line: CGRect,
              glyphTop: CGFloat, glyphBottom: CGFloat,
              fs: CGFloat),
        caret c: CGRect) -> Bool {
        let lineTol: CGFloat = 1
        let coverTol = g.fs / 8
        return c.width > 0 && c.width <= g.fs / 4
            && c.height <= g.fs * 1.625 + 1
            && c.minY <= g.glyphTop + coverTol
            && c.maxY >= g.glyphBottom - coverTol
            && c.minY >= g.line.minY - lineTol
            && c.maxY <= g.line.maxY + lineTol
            && c.minX >= g.line.minX - lineTol
            && c.maxX <= g.line.maxX + lineTol
    }

    /// 负对照：同一谓词须接受实测光标、拒绝合
    /// 成三形态——钳短（高取字形高之半居中，空
    /// 段钳制形态）、底探（下移半行高入邻行）、
    /// 盖字宽条（宽取整字号）。任一误判即 FAIL，
    /// 防谓词恒真/恒假假绿。
    func logCaretNegCtl(
        _ m: (caret: CGRect, line: CGRect,
              glyphTop: CGFloat, glyphBottom: CGFloat,
              fs: CGFloat)?) {
        guard let m else {
            log("caret-anchor caret-negctl FAIL "
                + "reason=measure-nil")
            return
        }
        let glyphH = m.glyphBottom - m.glyphTop
        let center = (m.glyphTop + m.glyphBottom) / 2
        let short = CGRect(
            x: m.caret.minX, y: center - glyphH / 4,
            width: m.caret.width, height: glyphH / 2)
        let spill = m.caret.offsetBy(
            dx: 0, dy: m.line.height / 2)
        let wide = CGRect(
            x: m.caret.minX, y: m.caret.minY,
            width: m.fs, height: m.caret.height)
        // 高溢形态（220 负对照）：底锚高 2.2×fs
        // = 219 原生高形态，旧 fs/4 容差放行、
        // 收紧后须拒。
        let tall = CGRect(
            x: m.caret.minX,
            y: m.caret.maxY - m.fs * 2.2,
            width: m.caret.width,
            height: m.fs * 2.2)
        let ok = caretFitsLine(m, caret: m.caret)
            && !caretFitsLine(m, caret: short)
            && !caretFitsLine(m, caret: spill)
            && !caretFitsLine(m, caret: wide)
            && !caretFitsLine(m, caret: tall)
        log("caret-anchor caret-negctl "
            + "\(ok ? "PASS" : "FAIL") "
            + "short=\(caretFitsLine(m, caret: short) ? 1 : 0) "
            + "spill=\(caretFitsLine(m, caret: spill) ? 1 : 0) "
            + "wide=\(caretFitsLine(m, caret: wide) ? 1 : 0) "
            + "tall=\(caretFitsLine(m, caret: tall) ? 1 : 0)")
    }

    /// ca-geo 段存储字号（字体档切换落定判据）。
    func measureCaretFs() -> CGFloat {
        guard let tv = ed.tvForBlock("ca-geo"),
              let seg = (tv.delegate as? RunCoordinator)?
                  .runMap.segment(forBlockId: "ca-geo"),
              tv.textStorage.length > seg.range.location + 8
        else { return -1 }
        return (tv.textStorage.attribute(
            .font, at: seg.range.location + 8,
            effectiveRange: nil) as? UIFont)?
            .pointSize ?? -1
    }
    /// 字号升档后辞焦触发字体补刷：持焦面
    /// epoch 重建走失焦补刷（RunView 门：持焦
    /// 仅记 pendingFontRefresh），辞焦触发整串
    /// 重建后量测新档。
    func resignCaretGeoForFontRefresh() {
        ed.tvForBlock("ca-geo")?
            .resignFirstResponder()
    }
}

#endif

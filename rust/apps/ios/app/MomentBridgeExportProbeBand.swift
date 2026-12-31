// Bridge 测试面隔离（波次 2）：仅 MOMENT_BRIDGE_TESTS 编译旗开启时编入；生产包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥导出探针·内容列标记带扫描与待办行分组量测（SZ216 拆分，线 CS-①b 合并对账）：
// bandScan/bandRegion 带区选段与 todoRowGroups 分组纯函数自 ProbeBg/ProbePixel 迁出
// （两文件破 1000 行体量锁）；量测单点与自检随迁，行为逐值不变。
import Foundation
import PDFKit
import UIKit
import WebKit

extension BridgeExportProbe {
    /// 内容列标记带扫描（fix_pdf_content_inset 立、
    /// fix_export_todo_inset 抽共用）：首页渲染逐行扫
    /// 代码底色带（pre 满列宽绘画带、底色 = --code-bg
    /// 落值；判带 = 与代码色逐通道差 ≤0.05 且与页底
    /// 色最大通道差 >0.03），每行取最长连续带段、段
    /// 长 ≥ 页宽 minRunFrac 的行入框，回像素面与带
    /// 框（左/右/底行）。聚合认已绘连续段选段
    /// （bandRegion，线 CS-①b：同色卡面同为带行，
    /// 带底不取全页最大值）。无合格行回 nil。
    static func bandScan(
        doc: PDFDocument,
        code: (CGFloat, CGFloat, CGFloat),
        bg: (CGFloat, CGFloat, CGFloat),
        minRunFrac: Double)
        -> (w: Int, h: Int, px: [UInt8],
            leftPx: Int, rightPx: Int,
            bottomPx: Int)? {
        guard let page = doc.page(at: 0) else {
            return nil
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size,
            for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img)
        else { return nil }
        func isBand(_ x: Int, _ y: Int) -> Bool {
            let off = (y * w + x) * 4
            let r = CGFloat(px[off]) / 255
            let g = CGFloat(px[off + 1]) / 255
            let b = CGFloat(px[off + 2]) / 255
            let dCode = max(abs(r - code.0),
                            abs(g - code.1),
                            abs(b - code.2))
            let dBg = max(abs(r - bg.0),
                          abs(g - bg.1),
                          abs(b - bg.2))
            return dCode <= 0.05 && dBg > 0.03
        }
        let minRun = Int(minRunFrac * Double(w))
        // 逐行收集 (最长段长, 段左, 段右, 带色像素
        // 数)，聚合改选段（线 CS-①b）：旧式 bottom
        // 取全页带行最大值，默认带色面唯一；图文卡
        // 白面与代码带色差 0.035 落入带容差，itc 行
        // 同为带行把带底拉至 itc 底、待办行被排除
        // 在扫描区外（50822253883 诊断实证）。改认
        // 已绘连续段：绘制矩形行带色像素过半，取含
        // 合格段的最宽段、同宽取最上，带框认段本体。
        var rows: [(run: Int, left: Int,
                    right: Int, count: Int)] = []
        for y in 0..<h {
            var runStart: Int? = nil
            var best: (Int, Int)? = nil
            var count = 0
            for x in 0..<w {
                if isBand(x, y) {
                    count += 1
                    if runStart == nil {
                        runStart = x
                    }
                    if x == w - 1, let s = runStart,
                       best == nil
                        || (best != nil
                            && x - s
                                > best!.1 - best!.0) {
                        best = (s, x)
                    }
                } else if let s = runStart {
                    if best == nil
                        || x - 1 - s
                            > best!.1 - best!.0 {
                        best = (s, x - 1)
                    }
                    runStart = nil
                }
            }
            if let b = best {
                rows.append((b.1 - b.0 + 1,
                             b.0, b.1, count))
            } else {
                rows.append((0, 0, -1, 0))
            }
        }
        guard let region = bandRegion(
            rows: rows, minRun: minRun)
        else {
            DiagLog.shared.log(.error,
                "EXPORT pdf bandscan nil page=\(w)x\(h)"
                + " minRun=\(minRun) maxRun="
                + "\(rows.map(\.run).max() ?? -1)"
                + " maxCount="
                + "\(rows.map(\.count).max() ?? -1) src=export-probe")
            return nil
        }
        return (w, h, px, region.left,
                region.right, region.bottom)
    }


    /// 带区选段纯函数（线 CS-①b）：合格行 =
    /// run ≥ minRun；已绘行 = 带色像素数 ≥ 最宽
    /// 合格 run 之半（绘制矩形行多半带色、字形行
    /// 亦然，待办白勾远不及半）；已绘连续段中含
    /// 合格行者为候选，取最宽段（段内最大 run），
    /// 同宽取最上；左/右认段内合格行极值，底认
    /// 段底行。无合格行回 nil。
    static func bandRegion(
        rows: [(run: Int, left: Int,
                right: Int, count: Int)],
        minRun: Int)
        -> (left: Int, right: Int,
            bottom: Int)? {
        let qual = rows.indices.filter {
            rows[$0].run >= minRun
        }
        guard let widest = qual.map({
            rows[$0].run
        }).max() else { return nil }
        func drawn(_ y: Int) -> Bool {
            rows[y].count * 2 >= widest
        }
        var bestSeg: (top: Int, bottom: Int,
                      width: Int)? = nil
        var y = 0
        while y < rows.count {
            guard drawn(y) else {
                y += 1
                continue
            }
            var end = y
            while end + 1 < rows.count
                && drawn(end + 1) {
                end += 1
            }
            let segQual = qual.filter {
                $0 >= y && $0 <= end
            }
            if let segWidest = segQual.map({
                rows[$0].run
            }).max() {
                if bestSeg == nil
                    || segWidest > bestSeg!.width {
                    bestSeg = (y, end, segWidest)
                }
            }
            y = end + 1
        }
        guard let seg = bestSeg else {
            return nil
        }
        let segQual = qual.filter {
            $0 >= seg.top && $0 <= seg.bottom
        }
        return (segQual.map { rows[$0].left }.min()!,
                segQual.map { rows[$0].right }.max()!,
                seg.bottom)
    }

    /// bandRegion 自检（线 CS-①b）：三例锁行为。
    /// 例一 pre 段+待办间隙+itc 同宽段在下：底认
    /// pre 段底（旧全局最大值式必认 itc 底，负
    /// 对照）；例二双栏窄带 259 胜上方 pill 200
    /// 段；例三无合格行回 nil。
    static func bandRegionSelfCheck() -> Bool {
        func row(_ run: Int, _ count: Int)
            -> (run: Int, left: Int,
                right: Int, count: Int) {
            (run, 25, 25 + run - 1, count)
        }
        // 例一：pre 段 10 行（run 500 全带色）+
        // 间隙 3 行（白勾少量像素）+ itc 段 8 行
        var rows1: [(run: Int, left: Int,
                     right: Int, count: Int)] = []
        for _ in 0..<10 { rows1.append(row(500, 500)) }
        for _ in 0..<3 { rows1.append(row(10, 10)) }
        for _ in 0..<8 { rows1.append(row(500, 500)) }
        guard let r1 = bandRegion(rows: rows1,
                                  minRun: 150),
              r1.bottom == 9, r1.left == 25,
              r1.right == 524
        else { return false }
        // 例二：pill 段 run 200 在上、窄带 259 在下
        var rows2: [(run: Int, left: Int,
                     right: Int, count: Int)] = []
        for _ in 0..<4 { rows2.append(row(200, 200)) }
        for _ in 0..<2 { rows2.append(row(0, 0)) }
        for _ in 0..<6 { rows2.append(row(259, 259)) }
        guard let r2 = bandRegion(rows: rows2,
                                  minRun: 150),
              r2.bottom == 11, r2.right == 283
        else { return false }
        // 例三：无合格行
        let rows3 = [row(100, 100), row(120, 120)]
        return bandRegion(rows: rows3,
                          minRun: 150) == nil
    }


    /// 待办行分组（线 CS-① 根治）：旧式固定
    /// 3px 空行拆组与行几何无关——行内文
    /// 行间隙 >3px 即误拆一行、相邻行距
    /// ≤3px 即误并两行，打印栅格尺度漂移
    /// 即假红（pdf_todo_* 登记项）。新式按
    /// 期望行高 H（圆径像素 = todoDiam-
    /// Expect×页宽，与几何期望同源）派生：
    /// 空行 ≤0.12H 桥接合并（行内圆弧墨
    /// 行本连续，桥接只补抗锯齿断行；首
    /// 版 0.35H 桥接把段落行并入待办组、
    /// 签名面 c0 被邻行墨污染致 no-rows，
    /// 50802791202 实证收紧）、组高
    /// >1.15H 时在组内最长空行段递归拆
    /// 分（待办行墨高 ≈H，组纯度认签名
    /// 面）、组高 <0.5H 弃（噪点行）。纯
    /// 函数供 todoRowBoxes 与 todoRow-
    /// Frame 共用单点，合成自检 todo-
    /// GroupingSelfCheck 锁行为带负对照
    /// （旧 3px 式在自检两例上必错）。
    static func todoRowGroups(
        inkRows: [Bool], expectH: Int)
        -> [(Int, Int)] {
        let h = max(expectH, 4)
        let bridge = max(2, Int(0.12 * Double(h)))
        var groups: [(Int, Int)] = []
        var cur: (Int, Int)? = nil
        var gap = 0
        for (y, has) in inkRows.enumerated() {
            if has {
                cur = cur.map { ($0.0, y) }
                    ?? (y, y)
                gap = 0
            } else if cur != nil {
                gap += 1
                if gap > bridge {
                    groups.append(cur!)
                    cur = nil
                    gap = 0
                }
            }
        }
        if let cur { groups.append(cur) }
        // 谷底拆分：组高超 1.15H 认多行误
        // 并，在组内找最长空行段中点拆开
        // （空行段即行间隙本体；无空行段时
        // 认单行高内容不拆，签名面后续判读）。
        func split(_ g: (Int, Int))
            -> [(Int, Int)] {
            guard g.1 - g.0 + 1
                    > Int(1.15 * Double(h))
            else { return [g] }
            var best: (Int, Int)? = nil
            var run: (Int, Int)? = nil
            for y in g.0...g.1 {
                if !inkRows[y] {
                    run = run.map { ($0.0, y) }
                        ?? (y, y)
                } else {
                    if let r = run,
                       best == nil
                        || r.1 - r.0
                            > best!.1 - best!.0 {
                        best = r
                    }
                    run = nil
                }
            }
            guard let b = best else { return [g] }
            let mid = (b.0 + b.1) / 2
            guard mid > g.0, mid < g.1
            else { return [g] }
            return split((g.0, mid - 1))
                + split((mid + 1, g.1))
        }
        return groups.flatMap(split).filter {
            $0.1 - $0.0 + 1
                >= Int(0.5 * Double(h))
        }
    }

    /// 行分组合成自检（线 CS-①）：三例锁
    /// 行为——行内 4px 空行须并为一组
    /// （旧 3px 式误拆，负对照）、相邻行
    /// 2px 间隙须拆为两组（旧式误并，负
    /// 对照）、0.8H 行距须两组（正对照）。
    /// 纯函数自检不依赖产物数据，任一例
    /// 不符即分组机制回归。
    static func todoGroupingSelfCheck() -> Bool {
        let h = 34
        func rows(_ spans: [(Int, Int)],
                  _ n: Int) -> [Bool] {
            var r = [Bool](repeating: false,
                           count: n)
            for s in spans {
                for y in s.0...s.1 { r[y] = true }
            }
            return r
        }
        // 行内空行 4px：一行两文行（组高
        // 30 ≤1.15H 不拆）
        let merged = todoRowGroups(
            inkRows: rows([(0, 12), (17, 29)], 36),
            expectH: h)
        // 相邻行间隙 2px：两行误并面
        let split2 = todoRowGroups(
            inkRows: rows([(0, 33), (36, 69)], 76),
            expectH: h)
        // 行距 27px（≈0.8H）：常规两行
        let apart = todoRowGroups(
            inkRows: rows([(0, 33), (61, 94)], 100),
            expectH: h)
        return merged.count == 1
            && split2.count == 2
            && apart.count == 2
    }

    /// 文本锚待办行（308 存量红根治）：像素行
    /// 分组在打印面把两待办行与邻卡边框并为
    /// 一组、首墨贴带左致签名拒行。行定位整
    /// 替认 PDF 文本层锚（已办/未办字面），圆
    /// 几何仍逐像素量、签名守卫（偏移/簇宽/
    /// 空缺）逐值不变；无待办文本的负对照恒
    /// 无行。锚缺失/签名不合记决策行定责。
    static func todoRowsByTextAnchor(
        doc: PDFDocument, w: Int, h: Int,
        px: [UInt8], leftPx: Int,
        bg: (CGFloat, CGFloat, CGFloat))
        -> [(circle: Double, diam: Double,
             text: Double, cx: Double,
             cy: Double, r: Double)] {
        guard let page = doc.page(at: 0)
        else { return [] }
        let bounds = page.bounds(for: .mediaBox)
        let scale = Double(w) / Double(bounds.width)
        func ink(_ x: Int, _ y: Int) -> Bool {
            let o = (y * w + x) * 4
            return max(
                abs(CGFloat(px[o]) / 255 - bg.0),
                abs(CGFloat(px[o + 1]) / 255 - bg.1),
                abs(CGFloat(px[o + 2]) / 255 - bg.2))
                > 0.08
        }
        var rows: [(circle: Double, diam: Double,
                    text: Double, cx: Double,
                    cy: Double, r: Double)] = []
        for anchor in ["几何已办", "几何未办",
                       "自绘已办", "自绘未办"] {
            let sel = doc.findString(
                    anchor, withOptions: []).first
                ?? page.string.flatMap { str -> PDFSelection? in
                    let r = (str as NSString).range(of: anchor)
                    return r.location == NSNotFound
                        ? nil : page.selection(for: r)
                }
            guard let sel else {
                DiagLog.shared.log(.error,
                    "EXPORT pdf todogeo anchor="
                    + anchor + " text-missing src=export-probe")
                continue
            }
            let b = sel.bounds(for: page)
            let textX = Int(b.minX * scale)
            let cyPx = (Double(bounds.height)
                - Double(b.midY)) * scale
            let half = max(6, Int(
                todoDiamExpect() * Double(w) / 2))
            let y0 = max(0, Int(cyPx) - half)
            let y1 = min(h - 1, Int(cyPx) + half)
            var proj = [Bool](repeating: false,
                              count: w)
            for y in y0...y1 {
                for x in leftPx..<max(leftPx, textX)
                where ink(x, y) { proj[x] = true }
            }
            guard let c0 = (leftPx..<max(leftPx, textX))
                    .first(where: { proj[$0] })
            else {
                DiagLog.shared.log(.error,
                    "EXPORT pdf todogeo anchor="
                    + anchor + " noink textX=\(textX) src=export-probe")
                continue
            }
            var empty = 0, gapStart = 0
            var t0: Int? = nil
            for x in c0..<textX {
                if proj[x] {
                    if empty >= Int(0.010 * Double(w)) {
                        t0 = x; gapStart = x - empty
                        break
                    }
                    empty = 0
                } else { empty += 1 }
            }
            if t0 == nil {
                gapStart = textX - empty
                t0 = textX
            }
            let off = c0 - leftPx
            let cw = gapStart - c0
            DiagLog.shared.log(.info,
                "EXPORT pdf todogeo anchor=" + anchor
                + " off=\(off) cw=\(cw)"
                + " textX=\(textX) cy=\(Int(cyPx)) src=export-probe")
            guard off >= Int(0.010 * Double(w)),
                  off <= Int(0.065 * Double(w)),
                  cw > 0,
                  cw <= Int(0.075 * Double(w))
            else { continue }
            rows.append((
                circle: Double(c0) / Double(w),
                diam: Double(cw) / Double(w),
                text: Double(t0!) / Double(w),
                cx: Double(c0) + Double(cw) / 2,
                cy: cyPx, r: Double(cw) / 2))
        }
        return rows
    }

}
#endif

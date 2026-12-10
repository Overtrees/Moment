// ── 游程段面饰（文本层原生化重构 S2）──
// 逐块行盒的面饰（引用/提示底 + 描边、引用引
// 号标、列表标记）在游程内由布局片
// 段按段绘制：RunDecorFragment（系统布局片
// 段子类——段面饰先行、字形随后）按 RunDecor-
// Context（RunMap 段表 + 列
// 表标记账）在每片段内对相交段绘其面饰部分。
// 几何逐值对表现行行盒：底面圆角统一
// T.mdFaceRadius，纵向覆蓋 = 段文本上
// 下各型别 padding（callout 含标题带）；横向收
// 至段文本最大右缘 + 右内距（用户 2026-12-09
// 编辑框 fit-content、待办整宽不在本面）；多片
// 段段（块内软换行）仅首/末片段圆外角、中间片
// 段方接（描边同理只绘左右边 + 首尾横边）。

import Foundation
import UIKit

/// 装饰上下文（reloadRun 整表刷新）：段表 +
/// 列表标记账（序号起点/是否有序）。
final class RunDecorContext {
    var segments: [(block: BlockState,
                    range: NSRange)] = []
    var isList = false
    var numbered = false
    var listStart = 1
    /// 切片首项在宿主全项序中的下标（标记序号
    /// = listStart + indexOffset + 片内序）。
    var indexOffset = 0
}

/// 游程布局委托（片段工厂）：全部元素回装饰片
/// 段（无面饰段时与胶囊片段等价）。
final class RunLayoutDelegate: NSObject,
    NSTextLayoutManagerDelegate {

    var context: RunDecorContext?
    /// 工厂达记行闩（实例级一次性，fix_run_
    /// decor_todo_hashtag）。
    private var factoryLogged = false

    /// 片段工厂（契约确切形，fix_run_decor_
    /// carrier_20261205 F-1 定案）：协议选择子
    /// 为 textLayoutManager:textLayoutFragment-
    /// ForLocation:inTextElement:（SDK 头
    /// NSTextLayoutManager.h:346）——旧两参形
    /// 是另一个选择子、可选协议方法不报编译
    /// 错、布局管理器永不派发，真机三记行全
    /// 零即此。改判：三参契约形、element 由协
    /// 议直喂（旧 enumerate 自取 element 的绕
    /// 行整段删净）。
    func textLayoutManager(
        _ textLayoutManager: NSTextLayoutManager,
        textLayoutFragmentFor location: NSTextLocation,
        in textElement: NSTextElement
    ) -> NSTextLayoutFragment {
        // 工厂达记行（红线 9 决策覆盖）：委托赋
        // 值（EDIT hashtag layout delegate=1）只
        // 证安装动作、非证工厂被调用；首达记行
        // 后，装机 Diag 无此行 = 片段面（胶囊/
        // 面饰/标记）整体未达的代码外断点。
        if !factoryLogged {
            factoryLogged = true
            DiagLog.shared.log(.info,
                "EDIT run frag factory=run")
        }
        return RunDecorFragment(
            textElement: textElement, range: nil)
    }
}

/// 装饰片段：draw 先绘段面饰、再 super（字
/// 形）——层序 = 底面 < 字形（与行盒 .back-
/// ground < 内容的 SwiftUI 层序同构）。标签蓝
/// 字为纯属性涂装、不经本片段（胶囊片段基类
/// 随 HT236 改判退役、本类直继系统片段类）。
final class RunDecorFragment:
    NSTextLayoutFragment {

    override func draw(at point: CGPoint,
                       in context: CGContext) {
        drawDecor(at: point, in: context)
        super.draw(at: point, in: context)
    }

    private func drawDecor(at point: CGPoint,
                           in ctx: CGContext) {
        guard let lm = textLayoutManager,
              let delegate = lm.delegate
                  as? RunLayoutDelegate,
              let decor = delegate.context,
              !decor.segments.isEmpty
        else { return }
        // 面饰绘制达记行（fix_run_decor_todo_
        // hashtag）：drawDecor 首达记一行（段数
        // = 上下文段表），与 frag factory 行成对
        // 判读片段绘制链（工厂达 → 片段建 →
        // draw 达）的断点落位。
        DiagLog.shared.logOnce(
            "edit-run-decor-draw", .info,
            "EDIT run decor draw segs="
            + "\(decor.segments.count)")
        let docStart = lm.documentRange.location
        let fragStart = lm.offset(
            from: docStart, to: rangeInElement.location)
        let fragEnd = lm.offset(
            from: docStart, to: rangeInElement.endLocation)
        guard fragEnd > fragStart else { return }
        let traits = UITraitCollection.current
        let containerW = lm.textContainer?.size.width
            ?? layoutFragmentFrame.width
        // 容器坐标 → 绘制坐标的平移（胶囊绘制同
        // 式：point 为片段原点的绘制系位置）。
        let dx = point.x - layoutFragmentFrame.origin.x
        let dy = point.y - layoutFragmentFrame.origin.y
        // 本片段的行矩形（容器坐标）。
        var lines: [(range: NSRange, rect: CGRect)] = []
        for line in textLineFragments {
            var r = line.typographicBounds
            r.origin.x += layoutFragmentFrame.origin.x
            r.origin.y += layoutFragmentFrame.origin.y
            lines.append((
                NSRange(location: fragStart
                    + line.characterRange.location,
                        length: line
                            .characterRange.length),
                r))
        }
        guard !lines.isEmpty else { return }
        for (idx, seg) in decor.segments.enumerated() {
            let segRange = seg.range
            let hit = lines.filter {
                NSIntersectionRange($0.range, segRange)
                    .length > 0
                    || (segRange.length == 0
                        && $0.range.location
                            == segRange.location)
            }
            guard !hit.isEmpty else { continue }
            var union = hit[0].rect
            for l in hit.dropFirst() {
                union = union.union(l.rect)
            }
            let isFirst = fragStart <= segRange.location
            let isLast = fragEnd
                >= segRange.location + segRange.length
            let block = seg.block
            if decor.isList {
                if isFirst {
                    drawMarker(
                        decor: decor, idx: idx,
                        firstLine: hit[0].rect, dx: dx,
                        dy: dy, traits: traits, in: ctx)
                }
                continue
            }
            // 块公式编辑面（裁定落地 2026-12-09）：
            // 整段 $$ 源码段绘 MdFace 极淡面（与
            // 预览 MdMathView 同令牌：mathBg .45+
            // 0.5 边+圆角 18+内距 12/14），面收宽
            // 左锚（游程文本左排、预览居中，面宽
            // 随源码/公式各自收宽）。
            if RunStyle.isMathBlockSource(block) {
                drawFace(
                    rect: faceRect(
                        union: union,
                        textMaxX: segTextMaxX(
                            lm, segRange: segRange,
                            fallback: union.maxX),
                        isFirst: isFirst,
                        isLast: isLast,
                        topPad: RunStyle.topPad(block),
                        bottomPad: RunStyle
                            .bottomPad(block),
                        rightPad: T.mdFacePadH,
                        containerW: containerW),
                    radius: T.mdFaceRadius,
                    isFirst: isFirst, isLast: isLast,
                    fill: T.mdFaceMathBgUI
                        .resolvedColor(with: traits),
                    dx: dx, dy: dy, traits: traits,
                    in: ctx)
                continue
            }
            switch block.type {
            case "quote":
                drawFace(
                    rect: faceRect(
                        union: union,
                        textMaxX: segTextMaxX(
                            lm, segRange: segRange,
                            fallback: union.maxX),
                        isFirst: isFirst,
                        isLast: isLast,
                        topPad: RunStyle.topPad(block),
                        bottomPad: RunStyle
                            .bottomPad(block),
                        rightPad: 14,
                        containerW: containerW),
                    radius: T.mdFaceRadius,
                    isFirst: isFirst, isLast: isLast,
                    fill: T.mdFaceBgUI.resolvedColor(
                        with: traits),
                    dx: dx, dy: dy, traits: traits,
                    in: ctx)
                // 引用引号标（任务39 去左条）：面
                // 左上内距带绘 “ 字形，与预览/
                // 行面 MdQuoteMark 同位同色。
                if isFirst, let face = lastFaceRect {
                    let mark = NSAttributedString(
                        string: "\u{201C}",
                        attributes: [
                            .font: FontFactory.uiFont(
                                size: T.mdFaceQuoteMarkSize,
                                weight: .bold,
                                style: .body),
                            .foregroundColor: T
                                .mdFaceQuoteMarkUI
                                .resolvedColor(
                                    with: traits),
                        ])
                    mark.draw(at: CGPoint(
                        x: face.minX
                            + T.mdFaceQuoteMarkX,
                        y: face.minY
                            + T.mdFaceQuoteMarkY))
                }
            case "callout":
                drawFace(
                    rect: faceRect(
                        union: union,
                        textMaxX: segTextMaxX(
                            lm, segRange: segRange,
                            fallback: union.maxX),
                        isFirst: isFirst,
                        isLast: isLast,
                        topPad: RunStyle.topPad(block)
                            + RunStyle
                                .calloutTitleHeight(),
                        bottomPad: RunStyle
                            .bottomPad(block),
                        rightPad: 14,
                        containerW: containerW),
                    radius: T.mdFaceRadius,
                    isFirst: isFirst, isLast: isLast,
                    fill: T.mdFaceCalloutBgUI(
                        block.calloutVariant)
                        .resolvedColor(with: traits),
                    stroke: false,
                    dx: dx, dy: dy, traits: traits,
                    in: ctx)
            // H1 下划线退役（任务39 融合）。
            default:
                break
            }
        }
    }

    /// 最近一次 drawFace 的绘制系矩形（左条定位
    /// 消费；drawDecor 内同段顺序调用）。
    private var lastFaceRect: CGRect?

    /// 段面矩形（容器坐标系）：横向 = 段文本最大
    /// 右缘 + 右内距（fit-content，封顶容器宽；左
    /// 内距已含在段缩进里、面左缘恒 0）、纵向 =
    /// 段行并集 ± 型别 padding（首/末片段才外
    /// 扩，中间片段贴片段帧边无缝拼接）。
    private func faceRect(
        union: CGRect, textMaxX: CGFloat,
        isFirst: Bool, isLast: Bool,
        topPad: CGFloat, bottomPad: CGFloat,
        rightPad: CGFloat,
        containerW: CGFloat
    ) -> CGRect {
        let top = isFirst
            ? union.minY - topPad
            : layoutFragmentFrame.minY
        let bottom = isLast
            ? union.maxY + bottomPad
            : layoutFragmentFrame.maxY
        return CGRect(
            x: 0, y: top,
            width: min(containerW,
                       textMaxX + rightPad),
            height: bottom - top)
    }

    /// 段文本最大右缘（容器坐标）：跨片段枚举段
    /// 内全部行取 typographicBounds 右缘最大值，
    /// 使多片段段面宽恒定不阶梯；枚举无果回落本
    /// 片段并集右缘。
    private func segTextMaxX(
        _ lm: NSTextLayoutManager,
        segRange: NSRange, fallback: CGFloat
    ) -> CGFloat {
        let docStart = lm.documentRange.location
        // 初值不得取 fallback（行并集右缘=容器满宽，
        // 取之面宽恒满宽收不窄，模拟器判读实证）；
        // 枚举无果才回落。
        var maxX: CGFloat = 0
        lm.enumerateTextLayoutFragments(
            from: docStart, options: []
        ) { frag in
            let fs = lm.offset(
                from: docStart,
                to: frag.rangeInElement.location)
            if fs >= segRange.location
                + segRange.length {
                return false
            }
            for line in frag.textLineFragments {
                let r = NSRange(
                    location: fs
                        + line.characterRange.location,
                    length: line.characterRange.length)
                if NSIntersectionRange(r, segRange)
                    .length > 0 {
                    maxX = max(
                        maxX,
                        frag.layoutFragmentFrame.minX
                            + line.typographicBounds.maxX)
                }
            }
            return true
        }
        return maxX > 0 ? maxX : fallback
    }

    /// 面绘制：填充（外角圆、内接方）+ 描边（左
    /// 右边恒绘、横边仅首/末片段——多片段段不在
    /// 接缝处留横线）。
    private func drawFace(
        rect: CGRect,
        radius: CGFloat, isFirst: Bool,
        isLast: Bool, fill: UIColor,
        stroke: Bool = true,
        dx: CGFloat, dy: CGFloat,
        traits: UITraitCollection, in ctx: CGContext
    ) {
        let r = rect.offsetBy(dx: dx, dy: dy)
        lastFaceRect = r
        let path = Self.facePath(
            rect: r, radius: radius,
            roundTop: isFirst, roundBottom: isLast)
        fill.setFill()
        path.fill()
        // 描边（0.5 mdFaceBorder，任务39；callout
        // 淡色面 stroke=false 去描边）：整路描会
        // 给中间片段添横边——边段拼装。
        guard stroke else { return }
        if isFirst && isLast {
            T.mdFaceBorderUI.resolvedColor(with: traits)
                .setStroke()
            path.lineWidth = 0.5
            path.stroke()
        } else {
            T.mdFaceBorderUI.resolvedColor(
                with: traits).setStroke()
            let edges = UIBezierPath()
            edges.move(to: CGPoint(x: r.minX + 0.5,
                                   y: r.minY))
            edges.addLine(to: CGPoint(x: r.minX + 0.5,
                                      y: r.maxY))
            edges.move(to: CGPoint(x: r.maxX - 0.5,
                                   y: r.minY))
            edges.addLine(to: CGPoint(x: r.maxX - 0.5,
                                      y: r.maxY))
            if isFirst {
                edges.move(to: CGPoint(
                    x: r.minX + radius, y: r.minY + 0.5))
                edges.addLine(to: CGPoint(
                    x: r.maxX - radius,
                    y: r.minY + 0.5))
            }
            if isLast {
                edges.move(to: CGPoint(
                    x: r.minX + radius,
                    y: r.maxY - 0.5))
                edges.addLine(to: CGPoint(
                    x: r.maxX - radius,
                    y: r.maxY - 0.5))
            }
            edges.lineWidth = 0.5
            edges.stroke()
        }
    }

    /// 外角圆/内接方的圆角矩形路径（逐角半径）。
    private static func facePath(
        rect: CGRect, radius: CGFloat,
        roundTop: Bool, roundBottom: Bool
    ) -> UIBezierPath {
        let p = UIBezierPath()
        let tl = roundTop ? radius : 0
        let tr = roundTop ? radius : 0
        let bl = roundBottom ? radius : 0
        let br = roundBottom ? radius : 0
        p.move(to: CGPoint(x: rect.minX + tl,
                           y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - tr,
                              y: rect.minY))
        if tr > 0 {
            p.addArc(withCenter: CGPoint(
                x: rect.maxX - tr, y: rect.minY + tr),
                radius: tr, startAngle: -.pi / 2,
                endAngle: 0, clockwise: true)
        }
        p.addLine(to: CGPoint(x: rect.maxX,
                              y: rect.maxY - br))
        if br > 0 {
            p.addArc(withCenter: CGPoint(
                x: rect.maxX - br, y: rect.maxY - br),
                radius: br, startAngle: 0,
                endAngle: .pi / 2, clockwise: true)
        }
        p.addLine(to: CGPoint(x: rect.minX + bl,
                              y: rect.maxY))
        if bl > 0 {
            p.addArc(withCenter: CGPoint(
                x: rect.minX + bl, y: rect.maxY - bl),
                radius: bl, startAngle: .pi / 2,
                endAngle: .pi, clockwise: true)
        }
        p.addLine(to: CGPoint(x: rect.minX,
                              y: rect.minY + tl))
        if tl > 0 {
            p.addArc(withCenter: CGPoint(
                x: rect.minX + tl, y: rect.minY + tl),
                radius: tl, startAngle: .pi,
                endAngle: .pi * 1.5, clockwise: true)
        }
        p.close()
        return p
    }

    /// 列表标记绘制（段面饰）：标记文右对齐于
    /// 标记带（宽 20、.callout 缩放，与 List-
    /// BlockView 的 markerW 同源）、纵向 = 首行
    /// 顶 + 基线偏移（Marks.listMarkerTopOffset
    /// 单点、与预览/单块列表同式：行高倍数放
    /// 大使正文基线下移、标记随之；字号 16 常
    /// 规 .callout 缩放、textMain）。只由段首
    /// 所在片段调用（drawDecor 的 isFirst 守卫）。
    private func drawMarker(
        decor: RunDecorContext, idx: Int,
        firstLine: CGRect, dx: CGFloat, dy: CGFloat,
        traits: UITraitCollection, in ctx: CGContext
    ) {
        let text = decor.numbered
            ? "\(decor.listStart + decor.indexOffset + idx)."
            : "•"
        let font = FontFactory.uiFont(
            size: 16, weight: .regular, style: .callout)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: T.textMainUI
                .resolvedColor(with: traits),
        ]
        let s = NSAttributedString(
            string: text, attributes: attrs)
        let w = s.size().width
        let band = FontFactory.scaledSize(
            20, style: .callout)
        let rect = CGRect(
            x: band - w + dx,
            y: firstLine.minY + dy + Marks
                .listMarkerTopOffset(
                    font: font,
                    block: decor.segments[idx].block),
            width: w, height: font.lineHeight)
        s.draw(in: rect)
    }
}

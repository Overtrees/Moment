// ── 游程段面饰（文本层原生化重构 S2）──
// 本片段只绘列表标记；编辑面（公式/代码/引
// 用/callout 底面+描边+引号标）整段一层由
// 布局面绘制（RunLayout.faceLayers，面规格
// RunStyle.editFace 单源）——逐片段绘面被片
// 段帧裁切（fix_ios_formula_edit_box 实证：
// 顶角方、闭合行落在面外、面高随光标行变）。

import Foundation
import SwiftUI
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
    var drawLogged = false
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
        // 231：非列表段本片段零绘制（面层归布
        // 局面），逐片段逐绘制扫段表+行数组分
        // 配是组字逐键重绘的自有 O(片段×段)
        // 工作——非列表恒早退，记行闩认上下文
        // 布尔不走 logOnce 逐绘制分配。
        if !decor.drawLogged {
            decor.drawLogged = true
            DiagLog.shared.log(.info,
                "EDIT run decor draw segs="
                + "\(decor.segments.count)")
        }
        guard decor.isList else { return }
        let docStart = lm.documentRange.location
        let fragStart = lm.offset(
            from: docStart, to: rangeInElement.location)
        let fragEnd = lm.offset(
            from: docStart, to: rangeInElement.endLocation)
        guard fragEnd > fragStart else { return }
        let traits = UITraitCollection.current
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
            let isFirst = fragStart <= segRange.location
            if decor.isList {
                if isFirst {
                    drawMarker(
                        decor: decor, idx: idx,
                        firstLine: hit[0].rect, dx: dx,
                        dy: dy, traits: traits, in: ctx)
                }
                continue
            }
            // 编辑面（公式/代码/引用/callout）
            // 整段一层由布局面绘制（RunLayout
            // faceLayers）：逐片段绘面被片段帧裁
            // 切（顶角方、闭合行落在面外，模拟器
            // 实证），本片段只绘列表标记。
        }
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

extension RunCoordinator {
    /// 编辑面层定位（布局面，fix_ios_formula_
    /// edit_box）：有面段整段一层（tv.layer 最
    /// 底层、字形之下），几何自段帧 + 面规格
    /// 单源派生——面左缘 0、宽随文本最大右缘
    /// + 右内距封顶容器（fit-content 动态包
    /// 裹）、纵向段帧 ± padV（真型 callout 含
    /// 标题带）、圆角 mdFaceRadius 恒四角。
    /// 旧逐片段绘面被片段帧裁切（顶角方、闭
    /// 合行落在面外、面高随光标行变，模拟器
    /// 实证）整替。引用引号标为面层子层同位
    /// （预览 MdQuoteMark 左 6 上 7）。
    func layoutFaceLayers(
        _ tv: EditorTextView) {
        var wanted: Set<String> = []
        let traits = tv.traitCollection
        for seg in runMap.segments {
            let b = seg.block
            guard let face = RunStyle.editFace(b),
                  let frame = segmentFrames[b.id]
            else { continue }
            wanted.insert(b.id)
            let layer = faceLayers[b.id] ?? {
                let l = CALayer()
                tv.layer.insertSublayer(l, at: 0)
                faceLayers[b.id] = l
                return l
            }()
            let titleH = b.type == "callout"
                ? RunStyle.calloutTitleHeight() : 0
            var width = frame.maxX + face.rightPad
            if b.type == "callout" {
                // 标题行保宽：正文短于标题时面须
                // 包住 chip+间距+标题文（旧面宽只
                // 随正文、标题溢出面外）。
                let chip = FontFactory.scaledSize(
                    T.mdFaceCalloutChip, style: .body)
                let titleW = (b.calloutTitle as NSString)
                    .size(withAttributes: [
                        .font: FontFactory.uiFont(
                            size: 15, weight: .bold,
                            style: .subheadline),
                    ]).width
                width = max(width, face.textX + chip
                    + 8 + titleW + face.rightPad)
            }
            // 只双栏填栏：引用/提示双栏面宽恒
            // 满栏（右缘与正文对齐、与预览同
            // 口径），单列收宽保留；代码/公式
            // 两态恒收宽左锚不变。
            let fillColumn = (face.kind == .quote
                || face.kind == .callout)
                && Marks.spreadWidth > 0
            let rect = CGRect(
                x: 0,
                y: frame.minY - face.padV - titleH,
                width: fillColumn
                    ? tv.bounds.width
                    : min(tv.bounds.width, width),
                height: frame.height
                    + face.padV * 2 + titleH)
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            layer.frame = rect
            layer.cornerRadius = T.mdFaceRadius
            layer.backgroundColor = face.fill(traits)
                .cgColor
            layer.borderWidth = face.stroke ? 0.5 : 0
            layer.borderColor = T.mdFaceBorderUI
                .resolvedColor(with: traits).cgColor
            // 引用边饰子层（仅引用面，差分增删；
            // blockLayout quoteEdge：mark 引号标
            // / bar 左边线 / none 无边饰）。
            let mark = layer.sublayers?.first
            let edge = face.kind == .quote
                ? BlockStyleStore.shared.tokens
                    .quote.quoteEdge : "none"
            if edge == "mark" {
                if !(mark is CATextLayer) {
                    mark?.removeFromSuperlayer()
                }
                let m = (layer.sublayers?.first
                    as? CATextLayer) ?? {
                    let t = CATextLayer()
                    t.string = "\u{201C}"
                    t.contentsScale = tv.window?
                        .screen.scale
                        ?? UIScreen.main.scale
                    layer.addSublayer(t)
                    return t
                }()
                let font = FontFactory.uiFont(
                    size: 18, weight: .bold,
                    style: .body)
                m.font = font
                m.fontSize = font.pointSize
                m.foregroundColor = T
                    .mdFaceQuoteMarkUI
                    .resolvedColor(with: traits)
                    .cgColor
                m.backgroundColor = nil
                m.cornerRadius = 0
                m.frame = CGRect(x: 6, y: 7,
                                 width: 12, height: 22)
            } else if edge == "bar" {
                let m = mark ?? {
                    let t = CALayer()
                    layer.addSublayer(t)
                    return t
                }()
                if let t = m as? CATextLayer {
                    t.string = nil
                }
                m.backgroundColor = T
                    .mdFaceQuoteMarkUI
                    .resolvedColor(with: traits)
                    .cgColor
                m.cornerRadius = 2
                m.frame = CGRect(
                    x: 8, y: 10, width: 3,
                    height: max(0, rect.height - 20))
            } else {
                mark?.removeFromSuperlayer()
            }
            CATransaction.commit()
            // 面底越界量入决策行（R53 写者点）：
            // overflow = 面底 − tv 界高，正常恒
            // ≈ −inset.bottom；>0 即面底被行裁切
            // （294 callout 平角），一行分责量高
            // 账 vs 面层几何。L2 呈现面留痕。
            let overflow = rect.maxY
                - tv.bounds.height
            let logSig = "\(b.id)|\(face.kind)|"
                + "\(Int(rect.width))x"
                + "\(Int(rect.height))|"
                + "\(Int(overflow.rounded()))"
            if faceLogSig != logSig {
                faceLogSig = logSig
                DiagLog.shared.log(.info,
                    "EDIT run face kind=\(face.kind) "
                    + "w=\(Int(rect.width)) "
                    + "h=\(Int(rect.height)) "
                    + "segH=\(Int(frame.height)) "
                    + "overflow="
                    + "\(Int(overflow.rounded())) "
                    + "src=editor-run")
            }
        }
        for (id, layer) in faceLayers
        where !wanted.contains(id) {
            layer.removeFromSuperlayer()
            faceLayers[id] = nil
        }
    }

}

extension RunCoordinator {
    /// 游程层树普查行（滚动结构线判别，L1 编辑
    /// 面滚动帧构成决策）：首布局一拍递归数层
    /// 与 contents 位图形态——tile 化（多小图）
    /// 与全高单图（maxContentsH≈内容高×倍率）
    /// 代码层不可见，255 真机日志据此定结构层
    /// 与状态栏 bitmapCrossing 源图两未知。只
    /// 在首布局调用一次，滚动期零成本。
    func layerCensusLine(_ tv: UITextView) -> String {
        var layers = 0
        var contentsLayers = 0
        var maxW = 0
        var maxH = 0
        var stack: [CALayer] = [tv.layer]
        while let layer = stack.popLast() {
            layers += 1
            if let img = layer.contents,
               CFGetTypeID(img as CFTypeRef)
                == CGImage.typeID {
                let cg = img as! CGImage
                contentsLayers += 1
                maxW = max(maxW, cg.width)
                maxH = max(maxH, cg.height)
            }
            stack.append(
                contentsOf: layer.sublayers ?? [])
        }
        return "EDIT run layout first frames="
            + "\(segmentFrames.count) todos="
            + "\(edgeButtons.count) layers=\(layers) "
            + "contents=\(contentsLayers) "
            + "maxContents=\(maxW)x\(maxH) "
            + "tvH=\(Int(tv.bounds.height)) "
            + "storage=\(tv.textStorage.length) "
            + "src=editor-run"
    }
}

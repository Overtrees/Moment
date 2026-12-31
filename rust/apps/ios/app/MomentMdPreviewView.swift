// MomentMdPreviewView.swift：MD 源段落预览
// 盒（308 B 件整替：单宿主为唯一 MD 预览
// 承载，旧逐子块子树与开关全删）。整块一
// 个 MdTextGroupView，编译认
// MdSingleHost.compile 全型账；点按分工
// 认墨迹帧判据，字符/面内点按认 TapSeg/
// FaceInfo 路由。量帧判别臂（ScrollArm）
// 保留：臂2 C1-lite 判别面优先，默认臂
// 恒单宿主。
import Combine
import Foundation
import SwiftUI
import UIKit

/// MD 源段落的预览面：整块点按回源码编辑。
struct MdPreviewView: View {
    var editor: EditorModel
    var block: BlockState
    @EnvironmentObject private var langStore: LangStore
    // 三臂判别原型开关（MomentScrollArm）：
    // 默认 0 现行（单宿主），臂1 活层栅格/
    // 臂2 C1-lite 文本型单承载；量帧触发在
    // onAppear。
    @AppStorage(ScrollArmGate.key)
    private var armRaw = 0
    @Environment(\.colorScheme) private var colorScheme
    // 字体代次观察（fix_dynamic_type_follow）：
    // 类别变更重演算，编译签名认类别重编。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .callout)
    private var f16: CGFloat = 16
    @Environment(\.wikiTap) private var wikiTap
    @Environment(\.openURL) private var openURL
    // 图仓版本观察：Image 段占位→真面重编。
    @ObservedObject private var imageStore =
        MdImageStore.shared
    // folding 开合 tick + 面点按去重账
    // （@State 禁区：ObservableObject 承载，
    // toggle 后 body 重演重编，编译签名认
    // foldVersion；overlay 转发与承载识别
    // 器同拍双达只路由一次）。
    @StateObject private var tapState = TapState()
    private final class TapState: ObservableObject {
        @Published var foldTick = 0
        var lastFaceTap:
            (idx: Int, x: Int, y: Int, at: Date)?
    }

    /// 整盒帧账（预览坐标系）：点按分工认
    /// 墨迹帧（编译 inkWidth × 整盒高）——
    /// 落点在墨迹帧外扩内回编辑、内容底缘
    /// 下尾带走 below、余空白 miss 不劫持
    /// 他段会话（线G 判据单点
    /// mdPreviewTapVerdict）。
    @StateObject private var frameStore =
        FrameStore()

    private final class FrameStore:
        ObservableObject {
        // 只在点按手势时读、body 不读，恒非
        // 发布（量测通道不发布，滚动不逐帧
        // 写模型）。
        var boxH: CGFloat = 0
        weak var hostView: UIView?
    }

    var body: some View {
        let matStamp = ScrollPerfBuckets.stamp()
        defer {
            ScrollPerfBuckets.addStamp(
                "mdPreviewMat", since: matStamp)
        }
        let _ = tapState.foldTick
        let _ = imageStore.version
        let raws = editor.mdBlocks(for: block)
        let arm = ScrollArm(rawValue: armRaw)
            ?? .current
        let single = singleCompiled(raws: raws)
        return Group {
            if arm == .c1lite,
               MdC1Lite.eligible(raws: raws) {
                c1View(raws: raws)
            } else {
                singleHostView(single, raws: raws)
            }
        }
        // 空骨架预览（空标题/待办/列表）最小
        // 命中高 44，非空预览几何不变。
        .frame(maxWidth: .infinity,
               minHeight: EditorModel
                   .mdSkeletonEmpty(block.text)
                   ? 44 : nil,
               alignment: .topLeading)
        .onGeometryChange(for: CGFloat.self) { proxy in
            ScrollPerfBuckets.geoTransform(
                "geoTransform-mdBox") {
                proxy.size.height
            }
        } action: { h in
            ScrollPerfBuckets.countAlways("geoCbMdBox")
            if frameStore.boxH != h {
                frameStore.boxH = h
            }
            noteInk(inkWidth: single.inkWidth,
                    boxH: h)
        }
        .coordinateSpace(name: "mdPreview")
        .background {
            WindowFrameProbe { v in
                frameStore.hostView = v
                block.mdPreviewHostView = v
            }
            // 臂1 活层栅格（判别原型，默认关）。
            if arm == .snapshot {
                MdRasterizeProbe()
            }
        }
        .onAppear {
            ScrollPerfBuckets.countAlways(
                "mdPreviewAppear")
            if let host = frameStore.hostView {
                ScrollArmMeasure.shared.maybeStart(
                    host: host,
                    seedKind: Library.seedKind(
                        for: editor.item.id),
                    matRows: { [weak editor] in
                        editor?.blocks.filter(
                            \.rowMeasured).count ?? 0
                    },
                    blocks: editor.blocks.count)
            }
        }
        // P-06：预览内容保留子元素朗读、补
        // 「编辑」自定义动作。
        .accessibilityElement(children: .contain)
        .accessibilityAction(
            named: Text(Lang.t("cardmenu.edit"))) {
            editor.beginMdEdit(block)
        }
        .accessibilityAction(
            named: Text(Lang.t("a11y.footnote_back"))) {
            for tap in single.taps {
                if case .footBack(let rid)
                    = tap.kind {
                    MdAnchorRegistry.shared
                        .scrollToRef(refId: rid)
                    break
                }
            }
        }
        .contentShape(Rectangle())
        // 点按分工：墨迹帧判据（见 frameStore
        // 注）；承载字符/面点按自行消费，整
        // 盒手势承接尾带 below 与承载未命中
        // 的编辑回落（转承载同路判读）。
        .gesture(SpatialTapGesture().onEnded {
            value in
            let inkFrame = CGRect(
                x: 0, y: 0,
                width: single.inkWidth,
                height: frameStore.boxH)
            let verdict = EditorModel
                .mdPreviewTapVerdict(
                    location: value.location,
                    frames: single.inkWidth > 0
                        && frameStore.boxH > 0
                        ? [inkFrame] : [],
                    boxH: frameStore.boxH)
            DiagLog.shared.log(.info,
                "EDIT md tap \(block.id)"
                + " x=\(Int(value.location.x))"
                + " y=\(Int(value.location.y))"
                + " bottom=\(Int(frameStore.boxH))"
                + " edit=\(editor.editingBlockId ?? "nil")"
                + " -> \(verdict.rawValue)")
            switch verdict {
            case .below: editor.focusBelowMd(block)
            case .miss: break
            case .edit:
                let windowPoint = frameStore.hostView?
                    .convert(value.location, to: nil)
                    ?? value.location
                if !MdTextGroupView.tapCarrier(
                    atWindowPoint: windowPoint) {
                    editor.beginMdEdit(block)
                }
            }
        })
    }

    /// 墨迹账入账（拾起框留白归一认墨迹界
    /// 不认整盒宽）：编译 inkWidth × 整盒高
    /// 单帧，账变记决策行。
    private func noteInk(inkWidth: CGFloat,
                         boxH: CGFloat) {
        guard inkWidth > 0, boxH > 0 else { return }
        let changed =
            abs(inkWidth - block.mdContentW) > 0.5
            || abs(boxH - block.mdContentH) > 0.5
            || block.mdContentMinX != 0
            || block.mdContentMinY != 0
        guard changed else { return }
        block.mdContentMinX = 0
        block.mdContentMinY = 0
        block.mdContentW = inkWidth
        block.mdContentH = boxH
        DiagLog.shared.log(.trace,
            "EDIT md ink \(block.id)"
            + " kind=\(editor.mdKind(for: block))"
            + " x=0 y=0"
            + " w=\(Int(inkWidth))"
            + " h=\(Int(boxH))"
            + " rowW=\(Int(block.rowW))")
    }
}

extension MdPreviewView {
    /// 单宿主编译入口：文宽认行量测 rowW，
    /// 未量测认屏宽估（承载提案宽到达后经
    /// mathRebuild 同路重编校正）；双栏认
    /// spreadWidth（旧 wideTop 同源）。
    func singleCompiled(raws: [Any])
        -> MdSingleHost.Result {
        let w = block.rowW > 0 ? block.rowW
            : UIScreen.main.bounds.width - 32
        return MdSingleHost.compile(
            raws: raws, block: block, baseSize: f16,
            dark: colorScheme == .dark,
            textWidth: w,
            wide: Marks.spreadWidth > 0,
            library: editor.library)
    }

    /// 单宿主承载：整块一个只读 UITextView
    /// （MdTextGroupView），字符点按认
    /// TapSeg 路由、面点按认 FaceInfo 路
    /// 由、overlay 认超宽横滚/动图、脚注
    /// 定义锚随承载绑定。
    @ViewBuilder
    func singleHostView(
        _ single: MdSingleHost.Result,
        raws: [Any]) -> some View {
        MdTextGroupView(
            attr: single.attr,
            interactive: single.interactive,
            displayBlockId: block.id,
            mathRebuild: { w in
                MdSingleHost.compile(
                    raws: raws, block: block,
                    baseSize: f16,
                    dark: colorScheme == .dark,
                    textWidth: w,
                    wide: Marks.spreadWidth > 0,
                    library: editor.library).attr
            }, onOpenURL: { url in
                if url.scheme == "wiki" {
                    let t = String(
                        url.absoluteString.dropFirst(5))
                        .removingPercentEncoding ?? ""
                    wikiTap?(t)
                } else if url.scheme == "mnfn" {
                    let rid = String(
                        url.absoluteString.dropFirst(5))
                        .removingPercentEncoding ?? ""
                    MdAnchorRegistry.shared
                        .scrollToDef(refId: rid)
                }
                // 外链认字符点按面板（统一面板
                // 裁定），不在此打开防双路。
                return .handled
            }, onMathTap: !single.mathTaps.isEmpty
                ? { n in
                    guard n < single.mathTaps.count
                    else { return }
                    let t = single.mathTaps[n]
                    editor.beginMdEdit(
                        block, mathStart: t.start,
                        openLen: t.openLen, tex: t.tex)
                }
                : nil, onCharTap: { idx in
                routeTapSegs(
                    single.taps, idx: idx,
                    attr: single.attr)
            }, selectionEditor: editor,
            faceOverlays: single.overlays,
            onFaceTap: { faceIdx, point in
                routeFaceTap(
                    single, faceIdx: faceIdx,
                    point: point)
            }, footnoteDefs: single.defs)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
    }

    /// 点按段路由单点（顶层串与面内串同
    /// 认）：wiki 链保跳转；TapSeg 分流待
    /// 办勾选/公式区间/segs 同路映射/开合/
    /// 回链/脚注体链接打开；无段认整块进
    /// 编辑。
    func routeTapSegs(
        _ taps: [MdSingleHost.TapSeg], idx: Int,
        attr: NSAttributedString) {
        if idx < attr.length,
           let link = attr.attribute(
               .link, at: idx, effectiveRange: nil) {
            let s = (link as? URL)?.absoluteString
                ?? (link as? String) ?? ""
            if s.hasPrefix("wiki:") {
                let t = String(s.dropFirst(5))
                    .removingPercentEncoding ?? ""
                wikiTap?(t)
                return
            }
        }
        guard let tap = taps.first(where: {
            idx >= $0.range.location
                && idx < $0.range.location
                    + $0.range.length
        }) else {
            editor.beginMdEdit(block)
            return
        }
        switch tap.kind {
        case .task(let ordinal):
            editor.toggleMdTaskItem(
                block, ordinal: ordinal)
        case .math(let start, let openLen,
                   let tex):
            editor.beginMdEdit(
                block, mathStart: start,
                openLen: openLen, tex: tex)
        case .segs(let segs):
            editor.handleMdPreviewCharTap(
                block, segs: segs,
                charIdx: idx - tap.range.location,
                attr: attr.attributedSubstring(
                    from: tap.range))
        case .openSegs:
            routeOpenLink(attr: attr, idx: idx)
        case .fold(let ordinal, let folding):
            MdSingleHost.toggleFold(
                blockId: block.id, ordinal: ordinal,
                folding: folding)
            tapState.foldTick += 1
        case .footBack(let rid):
            MdAnchorRegistry.shared
                .scrollToRef(refId: rid)
        }
    }

    /// 脚注体链接打开（旧脚注体无编辑宿主
    /// 口径）：wiki 跳转、mnfn 滚定义、外
    /// 链经白名单打开；非链接整块进编辑。
    func routeOpenLink(
        attr: NSAttributedString, idx: Int) {
        guard idx < attr.length,
              let link = attr.attribute(
                  .link, at: idx, effectiveRange: nil)
        else {
            editor.beginMdEdit(block)
            return
        }
        let s = (link as? URL)?.absoluteString
            ?? (link as? String) ?? ""
        if s.hasPrefix("wiki:") {
            let t = String(s.dropFirst(5))
                .removingPercentEncoding ?? ""
            wikiTap?(t)
        } else if s.hasPrefix("mnfn:") {
            let rid = String(s.dropFirst(5))
                .removingPercentEncoding ?? ""
            MdAnchorRegistry.shared
                .scrollToDef(refId: rid)
        } else if let url = URL(string: s) {
            MdRender.openLink(url, via: openURL)
        } else {
            editor.beginMdEdit(block)
        }
    }

    /// 面点按路由：去重后按面型分流（内文
    /// 字符映射/callout 开合/表格 cell/代
    /// 码行列/公式区间/余整块进编辑）。
    func routeFaceTap(
        _ single: MdSingleHost.Result,
        faceIdx: Int, point: CGPoint) {
        let now = Date()
        if let last = tapState.lastFaceTap,
           last.idx == faceIdx,
           last.x == Int(point.x),
           last.y == Int(point.y),
           now.timeIntervalSince(last.at) < 0.35 {
            return
        }
        tapState.lastFaceTap = (faceIdx, Int(point.x),
                       Int(point.y), now)
        guard single.faces.indices.contains(faceIdx)
        else {
            editor.beginMdEdit(block)
            return
        }
        routeFaceKind(
            single.faces[faceIdx].kind, point: point)
    }

    func routeFaceKind(
        _ kind: MdSingleHost.FaceKind,
        point: CGPoint) {
        switch kind {
        case .plain:
            editor.beginMdEdit(block)
        case .inner(let inner):
            routeInnerTap(inner, point: point)
        case .callout(let ordinal, let folding,
                      let titleRect, let inner):
            if let folding,
               titleRect.contains(point) {
                MdSingleHost.toggleFold(
                    blockId: block.id,
                    ordinal: ordinal,
                    folding: folding)
                tapState.foldTick += 1
            } else if let inner {
                routeInnerTap(inner, point: point)
            } else {
                editor.beginMdEdit(block)
            }
        case .table(let cells, let raw):
            routeTableTap(
                cells: cells, raw: raw, point: point)
        case .code(let code, let padV, let padH,
                   let natural):
            if let caret = editor.mdCodeFaceCaret(
                block, code: code, point: point,
                frame: CGRect(origin: .zero,
                              size: natural),
                padV: padV, padH: padH) {
                editor.beginMdEdit(
                    block, caretChar: caret,
                    src: "code")
            } else {
                editor.beginMdEdit(block)
            }
        case .math(let tex):
            editor.beginMdEdit(block, mathTex: tex)
        }
    }

    /// 面内文点按：内串布局折算字符位，嵌
    /// 套面递归、行内公式认区间、余认内点
    /// 按段同路路由。
    func routeInnerTap(
        _ inner: MdSingleHost.InnerFace,
        point: CGPoint) {
        let p = CGPoint(
            x: point.x - inner.origin.x,
            y: point.y - inner.origin.y)
        let idx = Self.charIndex(
            inner.attr, width: inner.width, point: p)
        guard idx < inner.attr.length else {
            editor.beginMdEdit(block)
            return
        }
        if let face = inner.faces.first(where: {
            idx >= $0.range.location
                && idx < $0.range.location
                    + $0.range.length
        }) {
            let fr = Self.glyphRect(
                inner.attr, width: inner.width,
                range: face.range)
            routeFaceKind(
                face.kind,
                point: CGPoint(x: p.x - fr.minX,
                               y: p.y - fr.minY))
            return
        }
        if let n = inner.attr.attribute(
            Marks.mathTapIndexKey, at: idx,
            effectiveRange: nil) as? Int,
           inner.mathTaps.indices.contains(n) {
            let t = inner.mathTaps[n]
            editor.beginMdEdit(
                block, mathStart: t.start,
                openLen: t.openLen, tex: t.tex)
            return
        }
        routeTapSegs(inner.taps, idx: idx,
                     attr: inner.attr)
    }

    /// 表格面点按：cell 矩形定 cell（界外
    /// 钳最近行列），cell 内字符位认 cell
    /// 串布局折算，公式认区间、余认 cell
    /// 字符映射同路。
    func routeTableTap(
        cells: [MdSingleHost.CellFace],
        raw: [String: Any], point: CGPoint) {
        guard !cells.isEmpty else {
            editor.beginMdEdit(block)
            return
        }
        let cell = cells.first {
            $0.rect.contains(point)
        } ?? cells.min {
            Self.rectDistance($0.rect, point)
                < Self.rectDistance($1.rect, point)
        }!
        let padH = T.mdTableCellPadH(
            density: BlockStyleStore.shared
                .tokens.table.tableDensity)
        let padV = T.mdTableCellPadV(
            density: BlockStyleStore.shared
                .tokens.table.tableDensity)
        let local = CGPoint(
            x: point.x - cell.rect.minX - padH,
            y: point.y - cell.rect.minY - padV)
        let idx = Self.charIndex(
            cell.attr,
            width: max(10, cell.rect.width - padH * 2),
            point: local)
        if idx < cell.attr.length,
           let n = cell.attr.attribute(
               Marks.mathTapIndexKey, at: idx,
               effectiveRange: nil) as? Int,
           cell.mathTaps.indices.contains(n) {
            let t = cell.mathTaps[n]
            editor.beginMdEdit(
                block, mathStart: t.start,
                openLen: t.openLen, tex: t.tex)
            return
        }
        editor.handleMdTableCellTap(
            block, table: raw,
            ordinal: cell.ordinal, segs: cell.segs,
            charIdx: min(idx, cell.attr.length),
            attr: cell.attr)
    }
    private static func rectDistance(
        _ r: CGRect, _ p: CGPoint) -> CGFloat {
        let dx = max(r.minX - p.x, 0, p.x - r.maxX)
        let dy = max(r.minY - p.y, 0, p.y - r.maxY)
        return dx * dx + dy * dy
    }

    /// 串布局字符位折算（面内/cell 点按单
    /// 点）：认给定文宽的 TextKit 布局。
    static func charIndex(
        _ attr: NSAttributedString,
        width: CGFloat, point: CGPoint) -> Int {
        let (layout, container) = layout(
            attr, width: width)
        return layout.characterIndex(
            for: point, in: container,
            fractionOfDistanceBetweenInsertionPoints:
                nil)
    }
    static func glyphRect(
        _ attr: NSAttributedString,
        width: CGFloat, range: NSRange) -> CGRect {
        let (layout, container) = layout(
            attr, width: width)
        let glyphs = layout.glyphRange(
            forCharacterRange: range,
            actualCharacterRange: nil)
        return layout.boundingRect(
            forGlyphRange: glyphs, in: container)
    }
    private static func layout(
        _ attr: NSAttributedString, width: CGFloat)
        -> (NSLayoutManager, NSTextContainer) {
        let storage = NSTextStorage(
            attributedString: attr)
        let layout = NSLayoutManager()
        let container = NSTextContainer(
            size: CGSize(
                width: max(width, 10),
                height: .greatestFiniteMagnitude))
        container.lineFragmentPadding = 0
        storage.addLayoutManager(layout)
        layout.addTextContainer(container)
        layout.ensureLayout(for: container)
        return (layout, container)
    }

    /// 臂2 C1-lite 单承载（量帧判别面，保
    /// 留）：文本型子块编译单串入一个只读
    /// UITextView；默认臂恒单宿主全型。
    @ViewBuilder
    func c1View(raws: [Any]) -> some View {
        let segs = MdC1Lite.allSegs(raws: raws)
        let taps = MdSegsMath.inlineMathRanges(segs)
        MdTextGroupView(
            attr: MdC1Lite.attr(
                raws: raws, block: block,
                dark: colorScheme == .dark),
            interactive: MdRender.hasInteractive(segs),
            displayBlockId: block.id,
            mathRebuild: MdRender.hasInlineMath(segs)
                ? { w in
                    MdC1Lite.attr(
                        raws: raws, block: block,
                        dark: colorScheme == .dark,
                        textWidth: w)
                }
                : nil, onOpenURL: { url in
                if url.scheme == "wiki" {
                    let t = String(
                        url.absoluteString.dropFirst(5))
                        .removingPercentEncoding ?? ""
                    wikiTap?(t)
                }
                return .handled
            }, onMathTap: !taps.isEmpty
                ? { n in
                    guard n < taps.count else { return }
                    let t = taps[n]
                    editor.beginMdEdit(
                        block, mathStart: t.start,
                        openLen: t.openLen, tex: t.tex)
                }
                : nil, selectionEditor: editor)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
    }
}

/// 窗坐标宿主探针：只登记宿主 UIView 弱
/// 引用，窗坐标在点按/景读时现 convert；
/// 无逐帧回调、无模型写。
struct WindowFrameProbe: UIViewRepresentable {
    var onRegister: (UIView) -> Void
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.isUserInteractionEnabled = false
        v.backgroundColor = .clear
        DispatchQueue.main.async { onRegister(v) }
        return v
    }
    func updateUIView(_ uiView: UIView,
                      context: Context) {
        DispatchQueue.main.async {
            onRegister(uiView)
        }
    }
}

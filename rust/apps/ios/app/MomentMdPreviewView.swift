// MomentMdPreviewView.swift：MD 源段落预览盒（自 MomentMdBlockViews.swift 按作用拆出，线 X 体量锁；整盒点按分工与块级映射分发）。
import Combine
import Foundation
import SwiftUI
import UIKit
/// MD 源段落的预览面：整块点按回源码编辑。
struct MdPreviewView: View {
    // 287 W13：editor 不再观察，预览行失效经
    // RowSnap（text 哈希/editing/focus）差分；
    // 公式就绪由承载 Coordinator 直订 store 承接。
    var editor: EditorModel
    var block: BlockState
    // P-06 伴生（IL197 规矩）：本批 body 内新增
    // Lang.t 消费（无障碍自定义动作名），必持
    // LangStore 观察防语言切换冻结。
    @EnvironmentObject private var langStore: LangStore
    // 三臂判别原型开关（MomentScrollArm）：
    // 默认 0 现行，臂1 活层栅格/臂2 C1-lite
    // 文本型单承载；量帧触发在 onAppear。
    @AppStorage(ScrollArmGate.key)
    private var armRaw = 0
    // B 线 MD 预览单宿主开关（默认关隔离，
    // MdSingleHostGate 单源；量帧臂优先）。
    @AppStorage(MdSingleHostGate.key)
    private var mdSingleOn = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.wikiTap) private var wikiTap
    @Environment(\.openURL) private var openURL
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .callout)
    private var f16: CGFloat = 16

    /// 顶层子块帧账（预览坐标系）：点按分工的
    /// 几何单点——整盒高 boxH 与各子帧 maxY
    /// （内容底缘）。判据（任务28 改判，用户真机
    /// 「标题预览态很难点进编辑」）：落点在内容
    /// 底缘内（含字形下半）→ 回编辑态；超过内
    /// 容底缘的尾部空白带 → below 路。旧「过半
    /// 即下」口径（2026-12-07 双端统一）下单行
    /// 标题盒高约 42pt、半界 21pt 落在字形中
    /// 部，自然点按恒过半跳下方行首，进编辑只
    /// 剩上半窄带。下方落点仍由尾部空白带与行
    /// 间 gap 热区承接，不丢 below 路。
    @StateObject private var frameStore =
        FrameStore()

    private final class FrameStore:
        ObservableObject {
        // 三量只在点按手势时读、body 不读，恒非
        // 发布（fix_statusbar_band_prune 同批全
        // 面排查）：globalOrigin 随滚动逐帧变，
        // @Published 写使每 MD 预览行 body 逐帧
        // 重演算（mdBlocks 比较+子块 ForEach），
        // 与行几何消费门同族——量测通道不发布。
        var frames: [Int: CGRect] = [:]
        /// 整盒高（含内边距），点按过半判据的分母。
        var boxH: CGFloat = 0
        /// 预览盒宿主视图（弱引用）：窗原点
        /// 点按时现 convert（A 案删逐帧几何
        /// 回调，滚动不再逐帧写模型）。
        weak var hostView: UIView?
    }

    var body: some View {
        // MD 预览行物化判别桶（289 续）：body
        // 求值全程（mdBlocks 解析+子块视图构
        // 造）入桶，种子单行 md 块主形态与正
        // 常长文分桶判读（会话行 seed 字段认
        // 篇）；未起臂 stamp 为 nil 零税。
        let matStamp = ScrollPerfBuckets.stamp()
        defer {
            ScrollPerfBuckets.addStamp(
                "mdPreviewMat", since: matStamp)
        }
        let raws = editor.mdBlocks(for: block)
        let arm = ScrollArm(rawValue: armRaw)
            ?? .current
        return Group {
          if arm == .c1lite,
             MdC1Lite.eligible(raws: raws) {
            c1View(raws: raws)
          } else if mdSingleOn, arm == .current,
                    let single = singleCompiled(
                        raws: raws),
                    single.fallback == nil {
            singleHostView(single, raws: raws)
          } else {
        VStack(alignment: .leading, spacing: 6) {
            if raws.isEmpty {
                // 解析为空（如全文是未被引用的定义行）：
                // 原文兜底呈现，避免空白块被误认内容
                // 丢失（审计 D-R1；Web 有原文兜底）。
                Text(block.text)
                    .font(FontFactory.font(size: f16, weight: .regular))
                    .foregroundStyle(T.textMain)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
            }
            ForEach(Array(raws.enumerated()),
                    id: \.offset) { idx, raw in
                MdBlockView(raw: raw, block: block,
                            library: editor.library,
                            topLevel: true,
                            editor: editor,
                            fitWidth: MdInk
                                .topFitWidth(raw),
                            taskBase: raws.prefix(idx)
                                .reduce(0) {
                                    $0 + MdBlockView
                                        .taskCount(in: $1)
                                })
                    .padding(.top,
                             headingExtraTop(raw, idx))
                    .onGeometryChange(
                        for: CGRect.self
                    ) { proxy in
                        ScrollPerfBuckets.geoTransform(
                            "geoTransform-mdSub") {
                            proxy.frame(in: .named(
                                "mdPreview"))
                        }
                    } action: { frame in
                        ScrollPerfBuckets
                            .countAlways("geoCbMdSub")
                        if frameStore.frames[idx]
                            != frame {
                            frameStore.frames[idx] =
                                frame
                            block.mdPreviewSubFrames[idx]
                                = frame
                            // 墨迹界喂拾起留白归一
                            // （MdInk 单点入账）。
                            MdInk.noteInk(
                                block: block,
                                raws: raws,
                                frames: frameStore
                                    .frames,
                                kind: editor.mdKind(
                                    for: block))
                        }
                    }
            }
        }
          }
        }
        // 空骨架预览（空标题/待办/列表）最小命中
        // 高 44，非空预览几何不变。
        .frame(maxWidth: .infinity,
               minHeight: EditorModel
                   .mdSkeletonEmpty(block.text)
                   ? 44 : nil,
               alignment: .topLeading)
        // 整盒高（含内边距）：过半判据的分母，与下方
        // gesture 同一坐标系（.local 于本 contentShape）。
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
        }
        .coordinateSpace(name: "mdPreview")
        // 宿主视图登记（A 案）：窗原点认点按
        // 时 convert，不挂逐帧几何回调。
        .background {
            WindowFrameProbe { v in
                frameStore.hostView = v
                block.mdPreviewHostView = v
            }
            // 臂1 B3 活层栅格（判别原型，
            // 默认关）：压平宿主层合成量上界。
            if arm == .snapshot {
                MdRasterizeProbe()
            }
        }
        // 物化点入桶（290 种子判别补件）：
        // 289 真机 seed=1 会话 mdPreviewMat
        // =0/N=0——body 求值桶在会话起臂后
        // 已物化行滚动不重演、恒不触发，判
        // 别面与顿挫面错位。行入窗 onAppear
        // 是物化点，计数入同桶（耗时仍认
        // body 段，N 认入窗行数）。
        .onAppear {
            ScrollPerfBuckets.countAlways(
                "mdPreviewAppear")
            // 三臂量帧触发（默认关）：宿主
            // 在位才起驱动，单实例守卫防重入。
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
        // 公式面帧到达重入墨迹账（面帧与子块帧
        // 到达序不定，noteInk 缺席暂缓）。
        .onChange(of: block.mdMathFaceFrames) {
            _ in
            MdInk.noteInk(
                block: block, raws: raws,
                frames: frameStore.frames,
                kind: editor.mdKind(for: block))
        }
        // P-06：预览内容保留子元素朗读、补「编辑」
        // 自定义动作（点按进编辑的无障碍等价路）。
        .accessibilityElement(children: .contain)
        .accessibilityAction(
            named: Text(Lang.t("cardmenu.edit"))) {
            editor.beginMdEdit(block)
        }
        .contentShape(Rectangle())
        // 点按分工（设计 §5.6，任务28 改判内容底
        // 缘判据，见 frameStore 注）：落点在内容
        // 底缘内 → 回编辑态；尾部空白带 →
        // focusBelowMd 下方行首落点、MD 块保持
        // 渲染态。勾选钮等子级 Button 自行消费、
        // 不达本手势。决策记行（y/底缘/去向），
        // 点按分工异常可读断点。
        .gesture(SpatialTapGesture().onEnded {
            value in
            let contentBottom = frameStore.frames
                .values.map(\.maxY).max()
                ?? frameStore.boxH
            // 墨迹命中判据单点（线G）：空白带点按不劫持他段会话。
            let verdict = EditorModel.mdPreviewTapVerdict(location: value.location, frames: Array(frameStore.frames.values), boxH: frameStore.boxH)
            DiagLog.shared.log(.info, "EDIT md tap \(block.id) x=\(Int(value.location.x)) y=\(Int(value.location.y)) bottom=\(Int(contentBottom)) edit=\(editor.editingBlockId ?? "nil") -> \(verdict.rawValue)")
            switch verdict {
            case .below: editor.focusBelowMd(block)
            case .miss: break
            case .edit:
                // 块级映射（线 X 项5）：子块帧命中
                // 转文本组同路/代码行列/表格 cell/
                // 子块首，恒段尾只留对账失败回落
                // （旧 x<48 落 0 的坐标误用退役）。
                editor.handleMdPreviewBlockTap( block, raws: raws,
                    location: value.location, frames: frameStore.frames,
                    windowPoint: frameStore.hostView?
                        .convert(value.location, to: nil)
                        ?? value.location)
            }
        })
    }
}


extension MdPreviewView {
    /// B 线单宿主编译入口：文宽认行量测
    /// rowW，未量测认屏宽估（承载提案宽
    /// 到达后经 mathRebuild 同路重编校正，
    /// TapSeg 区间不随文宽变）。
    func singleCompiled(raws: [Any])
        -> MdSingleHost.Result? {
        let w = block.rowW > 0 ? block.rowW
            : UIScreen.main.bounds.width - 32
        return MdSingleHost.compile( raws: raws, block: block,
            dark: colorScheme == .dark, textWidth: w)
    }

    /// B 线单宿主承载：整块一个只读
    /// UITextView（MdTextGroupView 同承
    /// 载），字符点按认 TapSeg 路由、行
    /// 内公式认重编序号、链接同 c1 路。
    @ViewBuilder
    func singleHostView( _ single: MdSingleHost.Result,
        raws: [Any]) -> some View {
        MdTextGroupView( attr: single.attr,
            interactive: single.interactive, displayBlockId: block.id,
            mathRebuild: { w in
                // 提案宽下转回退（超宽面）不
                // 换空串，保现串待下拍 body
                // 分型回退整块子树。
                let r = MdSingleHost.compile( raws: raws, block: block,
                    dark: colorScheme == .dark, textWidth: w)
                return r.fallback == nil
                    ? r.attr : single.attr
            }, onOpenURL: { url in
                if url.scheme == "wiki" {
                    let t = String( url.absoluteString.dropFirst(5))
                        .removingPercentEncoding ?? ""
                    wikiTap?(t)
                }
                return .handled
            }, onMathTap: !single.mathTaps.isEmpty
                ? { n in
                    guard n < single.mathTaps.count
                    else { return }
                    let t = single.mathTaps[n]
                    editor.beginMdEdit( block, mathStart: t.start,
                        openLen: t.openLen, tex: t.tex)
                }
                : nil, onCharTap: { idx in
                routeSingleTap(single, idx: idx)
            }, selectionEditor: editor) .frame(maxWidth: .infinity,
                   alignment: .leading)
    }

    /// 单宿主字符点按路由：wiki 链保跳转；
    /// TapSeg 分流待办勾选/公式区间/segs
    /// 同路映射；面附件与段间空白无段认
    /// 整块进编辑（不恒段尾之外的回落）。
    func routeSingleTap( _ single: MdSingleHost.Result, idx: Int) {
        if idx < single.attr.length, let link = single.attr.attribute(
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
        guard let tap = single.taps.first(where: {
            idx >= $0.range.location
                && idx < $0.range.location
                    + $0.range.length
        }) else {
            editor.beginMdEdit(block)
            return
        }
        switch tap.kind {
        case .task(let ordinal): editor.toggleMdTaskItem(
                block, ordinal: ordinal)
        case .math(let start, let openLen, let tex): editor.beginMdEdit(
                block, mathStart: start, openLen: openLen, tex: tex)
        case .segs(let segs): editor.handleMdPreviewCharTap(
                block, segs: segs, charIdx: idx - tap.range.location,
                attr: single.attr .attributedSubstring(
                        from: tap.range))
        }
    }

    /// 臂2 C1-lite 单承载：文本型子块编译
    /// 单串入一个只读 UITextView（行模型/
    /// 双栏不动）。链接/行内公式点按与
    /// MdSegsView 同路；字符点按映射暂缺
    /// （合并串偏移不对齐分组 segs，整盒
    /// 点按回编辑仍由预览手势承接）。
    @ViewBuilder
    func c1View(raws: [Any]) -> some View {
        let segs = MdC1Lite.allSegs(raws: raws)
        let taps = MdSegsView.inlineMathRanges(segs)
        MdTextGroupView( attr: MdC1Lite.attr( raws: raws, block: block,
                dark: colorScheme == .dark),
            interactive: MdRender.hasInteractive(segs),
            displayBlockId: block.id,
            mathRebuild: MdRender.hasInlineMath(segs)
                ? { w in
                    MdC1Lite.attr( raws: raws, block: block,
                        dark: colorScheme == .dark, textWidth: w)
                }
                : nil, onOpenURL: { url in
                if url.scheme == "wiki" {
                    let t = String( url.absoluteString.dropFirst(5))
                        .removingPercentEncoding ?? ""
                    wikiTap?(t)
                    return .handled
                }
                return .handled
            }, onMathTap: !taps.isEmpty
                ? { n in
                    guard n < taps.count else { return }
                    let t = taps[n]
                    editor.beginMdEdit( block, mathStart: t.start,
                        openLen: t.openLen, tex: t.tex)
                }
                : nil, selectionEditor: editor)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// 窗坐标宿主探针（A 案删几何回调群）：
/// 只登记宿主 UIView 弱引用，窗坐标在点按/
/// 景读时现 convert；无逐帧回调、无模型写。
struct WindowFrameProbe: UIViewRepresentable {
    var onRegister: (UIView) -> Void
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.isUserInteractionEnabled = false
        v.backgroundColor = .clear
        DispatchQueue.main.async { onRegister(v) }
        return v
    }
    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            onRegister(uiView)
        }
    }
}
// ── B 线 MD 预览单宿主（方案 §10/波 2，
// 2026-12-30 并行裁定）：逐块 SwiftUI 子树
// 整替为块内单串单承载——Heading/Para/
// List 原生串（MdRender.attributed 同串）、
// Quote/Callout/Code/Table/Math/Divider
// 栅格附件面（SingleHostFace 同面语言），
// 整块只剩一个 MdTextGroupView。分型回退
// 保留：Image 段/Footnotes/folding
// callout/超宽代码·表格·公式/未知型任一
// 命中，本块整块回退现行逐块子树（同篇
// 其他 MD 块不受牵连），回退记 Diag
// SINGLEHOST md-preview fallback 一行
// 分责。开关 moment.mdSingleHost 默认关
// 隔离：关态现行逐字不变（锁 [431] 负对
// 照），开态才入单宿主；量帧臂 arm2
// C1-lite 判别面优先于本开关，量测会话
// 不受污染。数据零迁移：只换预览承载，
// 块模型/源文本/锚格式全不动。点按映射：
// 原生段字符位经 TapSeg 回 segs 同路
// handleMdPreviewCharTap（标记面板/公式
// 区间/普通落簇位与逐块面同判），待办
// 标记附件位认 toggleMdTaskItem 先序序
// 号，面附件内点按回整块进编辑（面内横
// 滚/勾选/字符映射为后续波次，未验项
// 登记不冒充）。行内公式 tap 序号在合并
// 串上全局重编（Marks 逐段从 0 起，合并
// 后必重编否则序号串段）。
enum MdSingleHostGate {
    static let key = "moment.mdSingleHost"
    static var on: Bool {
        UserDefaults.standard.bool(forKey: key)
    }
    static func set(_ v: Bool) {
        UserDefaults.standard.set(v, forKey: key)
    }
}
enum MdSingleHost {
    enum TapKind {
        case segs([Any])
        case task(Int)
        case math(Int, Int, String)
    }
    struct TapSeg {
        var range: NSRange
        var kind: TapKind
    }
    struct Result {
        var attr: NSAttributedString = NSAttributedString()
        var taps: [TapSeg] = []
        var mathTaps: [(start: Int, openLen: Int, tex: String)] = []
        var faceN = 0
        var needsMath = false
        var interactive = false
        /// 非 nil = 本块分型回退原因。
        var fallback: String? }
    private struct Piece {
        var attr: NSMutableAttributedString
        var taps: [TapSeg] = []
    }
    private struct Fallback: Error {
        var reason: String
    }
    private final class Ctx {
        let block: BlockState
        let dark: Bool
        let textWidth: CGFloat
        var faceN = 0
        var needsMath = false
        /// 待办先序序号（面内任务亦推进，
        /// 与 MdBlockView taskBase 同序）。
        var taskNext = 0
        var mathTaps: [(start: Int, openLen: Int, tex: String)] = []
        init(block: BlockState, dark: Bool, textWidth: CGFloat) {
            self.block = block
            self.dark = dark
            self.textWidth = textWidth
        }
    }
    // 签名缓存：块 id/文哈希/文宽/明暗/去
    // 玻璃态，公式面另认 store 版本（pending
    // 换真面）；上限整清防无界（预览块数
    // 量级内命中为主）。
    private static var cache: [String: Result] = [:]
    private static var cacheMathVersion = -1
    static func compile(raws: [Any], block: BlockState, dark: Bool,
                        textWidth: CGFloat)
        -> Result {
        guard !raws.isEmpty else {
            return Result(fallback: "empty")
        }
        guard textWidth > 40 else {
            return Result(fallback: "width")
        }
        let mv = MathImageStore.shared.version
        if mv != cacheMathVersion {
            cache.removeAll()
            cacheMathVersion = mv
        }
        let sig = "\(block.id)|\(block.text.hashValue)"
            + "|\(Int(textWidth.rounded()))"
            + "|\(dark ? 1 : 0)"
            + "|" + UIApplication.shared
                .preferredContentSizeCategory.rawValue
            + "|" + LangStore.shared.code
        if let hit = cache[sig] { return hit }
        let ctx = Ctx(block: block, dark: dark, textWidth: textWidth)
        var result: Result
        do {
            let piece = try compileRaws(
                raws, baseSize: 16, quoteDepth: 0,
                indent: 0, spacing: 6, routable: true, ctx: ctx)
            result = Result(attr: piece.attr, taps: piece.taps,
                            mathTaps: ctx.mathTaps, faceN: ctx.faceN,
                            needsMath: ctx.needsMath)
            renumberMath(&result)
            result.interactive = hasLink(result.attr)
                || !result.mathTaps.isEmpty
        } catch let f as Fallback {
            result = Result(faceN: ctx.faceN, needsMath: ctx.needsMath,
                            fallback: f.reason)
            DiagLog.shared.logOnce( "md-single-host-fallback-" + sig,
                .info, "SINGLEHOST md-preview fallback"
                + " reason=\(f.reason)"
                + " block=\(block.id)"
                + " src=md-single-host")
        } catch {
            result = Result(fallback: "unknown")
        }
        if cache.count > 96 { cache.removeAll() }
        cache[sig] = result
        return result
    }
    /// 行内公式序号全局重编：合并串内
    /// mathTapIndexKey 逐处按出现序改
    /// 0..n，与 mathTaps 同序；计数对不
    /// 上（构造漂移）剥序号、字符点按仍
    /// 经 segs 映射走公式区间，不串段。
    private static func renumberMath( _ result: inout Result) {
        let m = NSMutableAttributedString(
            attributedString: result.attr)
        var ranges: [NSRange] = []
        m.enumerateAttribute( Marks.mathTapIndexKey,
            in: NSRange(location: 0, length: m.length),
            options: []) { v, r, _ in
            if v != nil { ranges.append(r) }
        }
        guard ranges.count == result.mathTaps.count
        else {
            for r in ranges {
                m.removeAttribute( Marks.mathTapIndexKey, range: r)
            }
            result.mathTaps = []
            result.attr = m
            DiagLog.shared.log(.warn, "SINGLEHOST md-preview math-index"
                + " mismatch ranges=\(ranges.count)"
                + " src=md-single-host")
            return
        }
        for (i, r) in ranges.enumerated() {
            m.addAttribute(Marks.mathTapIndexKey, value: i, range: r)
        }
        result.attr = m
    }
    private static func hasLink( _ attr: NSAttributedString) -> Bool {
        var found = false
        attr.enumerateAttribute( .link, in: NSRange(location: 0,
                        length: attr.length),
            options: []) { v, _, stop in
            if v != nil {
                found = true
                stop.pointee = true
            }
        }
        return found
    }
    // ── 子块编译 ────────────────────────
    private static func compileRaws( _ raws: [Any], baseSize: CGFloat,
        quoteDepth: Int, indent: CGFloat,
        spacing: CGFloat, routable: Bool, ctx: Ctx) throws -> Piece {
        var out = Piece( attr: NSMutableAttributedString())
        for (idx, raw) in raws.enumerated() {
            let piece = try compileRaw( raw, baseSize: baseSize,
                quoteDepth: quoteDepth, indent: indent,
                routable: routable, ctx: ctx)
            var before: CGFloat = idx == 0
                ? 0 : spacing
            if idx > 0, let d = raw as? [String: Any],
               let hv = d["Heading"]
                   as? [String: Any] {
                let level = hv["level"] as? Int ?? 2
                before += level <= 1 ? 11
                    : level == 2 ? 8
                    : level == 3 ? 6
                    : level == 4 ? 5 : 3
            }
            append(&out, piece, spacingBefore: before)
        }
        if out.attr.length == 0 {
            out.attr.append(blankSegment())
        }
        return out
    }
    private static func compileRaw( _ raw: Any, baseSize: CGFloat,
        quoteDepth: Int, indent: CGFloat,
        routable: Bool, ctx: Ctx) throws -> Piece {
        if let name = raw as? String {
            guard name == "Divider" else {
                throw Fallback( reason: "unknown:\(name)")
            }
            ctx.faceN += 1
            return facePiece( SingleHostFace.divider(
                    textWidth: ctx.textWidth, dark: ctx.dark),
                alignment: .left)
        }
        guard let d = raw as? [String: Any], let k = d.keys.first,
              let lv = d[k] as? [String: Any]
        else {
            throw Fallback(reason: "unknown:raw")
        }
        switch k {
        case "Heading": let level = lv["level"] as? Int ?? 2
            let style: UIFont.TextStyle = level <= 1 ? .title1
                : level == 2 ? .title2
                : level == 3 ? .title3
                : level == 4 ? .headline
                : level == 5 ? .subheadline
                : .footnote
            let base = Marks.dynFont( size: T.mdFaceHeadingSize(
                    level: level) * baseSize / 16,
                weight: .bold, style: style)
            return try nativeSegs( lv["segs"] as? [Any] ?? [],
                base: base, routable: routable, ctx: ctx)
        case "Para": return try nativeSegs( lv["segs"] as? [Any] ?? [],
                base: Marks.dynFont(size: baseSize),
                routable: routable, ctx: ctx)
        case "List": return try compileList( lv, baseSize: baseSize,
                indent: indent, routable: routable, ctx: ctx)
        case "Quote": let inner = try compileRaws(
                lv["blocks"] as? [Any] ?? [],
                baseSize: T.mdFaceQuoteSize, quoteDepth: quoteDepth + 1,
                indent: 0, spacing: 3, routable: false, ctx: ctx)
            ctx.faceN += 1
            return facePiece( SingleHostFace.quote( inner: inner.attr,
                    depth: quoteDepth, textWidth: ctx.textWidth,
                    dark: ctx.dark), alignment: .left)
        case "Callout": guard lv["folding"] == nil else {
                throw Fallback( reason: "callout-folding")
            }
            let rawTitle = lv["title"] as? String
                ?? ""
            let title = rawTitle.hasPrefix( "md.callout.")
                ? Lang.t(rawTitle) : rawTitle
            let inner = try compileRaws( lv["blocks"] as? [Any] ?? [],
                baseSize: 14, quoteDepth: quoteDepth,
                indent: 0, spacing: 5, routable: false, ctx: ctx)
            ctx.faceN += 1
            return facePiece( SingleHostFace.callout(
                    style: lv["style"] as? String
                        ?? "note", title: title, inner: inner.attr,
                    textWidth: ctx.textWidth, dark: ctx.dark),
                alignment: .left)
        case "Code": let code = lv["code"] as? String ?? ""
            let lang = lv["lang"] as? String
            guard SingleHostFace.codeNaturalWidth(
                code: code, lang: lang)
                <= ctx.textWidth else {
                throw Fallback(reason: "code-wide")
            }
            ctx.faceN += 1
            return facePiece( SingleHostFace.code(
                    code: code, lang: lang, textWidth: ctx.textWidth,
                    dark: ctx.dark), alignment: .left)
        case "Math": return try mathPiece(
                tex: lv["tex"] as? String ?? "",
                start: lv["start"] as? Int,
                routable: routable, ctx: ctx)
        case "Table": return try tablePiece(lv, ctx: ctx)
        case "Footnotes": throw Fallback(reason: "footnotes")
        default: throw Fallback(reason: "unknown:\(k)")
        }
    }
    /// 原生段串：MdRender.attributed 同串；
    /// Image 段整块回退；display 公式段拆
    /// 公式面（MdSegsView 分段同口径）；
    /// routable 段登记 TapSeg 与行内公式
    /// 区间（出现序 = 合并串重编序）。
    private static func nativeSegs( _ segs: [Any], base: UIFont,
        routable: Bool, ctx: Ctx) throws -> Piece {
        var groups: [[Any]] = [[]]
        var maths: [(tex: String, start: Int)] = []
        for s in segs {
            let d = s as? [String: Any]
            let k = d?.keys.first
            if k == "Image" {
                throw Fallback(reason: "image")
            }
            if k == "Math", let mv = d?["Math"]
                   as? [String: Any] {
                let tex = mv["tex"] as? String ?? ""
                if (mv["display"] as? Bool) == true {
                    maths.append(( tex, mv["start"] as? Int ?? 0))
                    groups.append([])
                    continue
                }
                ctx.needsMath = true
            }
            groups[groups.count - 1].append(s)
        }
        var out = Piece( attr: NSMutableAttributedString())
        for (i, group) in groups.enumerated() {
            if i > 0 {
                let m = maths[i - 1]
                let piece = try mathPiece( tex: m.tex, start: m.start,
                    routable: routable, ctx: ctx)
                append(&out, piece, spacingBefore: 6)
            }
            if !group.isEmpty {
                if routable {
                    // 嵌套行内公式同递归序收集
                    // （inlineMathRanges 单源，
                    // display 面 openLen=2 另账）。
                    ctx.mathTaps += MdSegsView .inlineMathRanges(group)
                        .filter { $0.openLen == 1 }
                }
                let attr = MdRender.attributed( group, base: base,
                    block: ctx.block, dark: ctx.dark,
                    textWidth: ctx.textWidth)
                var piece = Piece(attr: NSMutableAttributedString(
                        attributedString: attr.length > 0
                            ? attr
                            : blankSegment(base: base)))
                if routable {
                    piece.taps.append(TapSeg( range: NSRange(
                            location: 0, length: piece.attr.length),
                        kind: .segs(group)))
                }
                append(&out, piece, spacingBefore: i == 0 ? 0 : 6)
            }
        }
        if out.attr.length == 0 {
            out.attr.append(blankSegment(base: base))
        }
        return out
    }
    /// 块公式面：ready 图/failed 红码/
    /// pending 占位（store 版本推进重编
    /// 换真面）；超宽整块回退（面内横滚
    /// 后续波次）。routable 且源起点在位
    /// 登记公式点按段。
    private static func mathPiece( tex: String, start: Int?,
        routable: Bool, ctx: Ctx) throws -> Piece {
        ctx.needsMath = true
        ctx.faceN += 1
        var piece: Piece
        switch MathImageStore.shared.entry(
            tex: tex, fontSize: 16, display: true, dark: ctx.dark) {
        case .ready(let img, _): guard img.size.width + T.mdFacePadH * 2
                <= ctx.textWidth else {
                throw Fallback(reason: "math-wide")
            }
            piece = facePiece( SingleHostFace.math(
                    image: img, dark: ctx.dark), alignment: .center)
        case .failed: piece = facePiece( SingleHostFace.mathFailed(
                    tex: tex, textWidth: ctx.textWidth, dark: ctx.dark),
                alignment: .center)
        case .pending: piece = facePiece( SingleHostFace.math(
                    image: nil, dark: ctx.dark), alignment: .center)
        }
        if routable, let start {
            piece.taps.append(TapSeg( range: NSRange( location: 0,
                    length: piece.attr.length),
                kind: .math(start, 2, tex)))
        }
        return piece
    }
    /// 表格面：cell 串认 MdTableCellView
    /// 同构成，自然宽超文宽整块回退；
    /// cell 内 Image/display 公式回退。
    private static func tablePiece( _ lv: [String: Any], ctx: Ctx)
        throws -> Piece {
        let head = lv["head"] as? [[Any]] ?? []
        let rows = lv["rows"] as? [[[Any]]] ?? []
        let aligns = lv["align"] as? [Int] ?? []
        var cells: [[NSAttributedString]] = []
        for (ri, row) in ([head] + rows) .enumerated() {
            var outRow: [NSAttributedString] = []
            for (ci, cell) in row.enumerated() {
                for s in cell {
                    let d = s as? [String: Any]
                    if d?.keys.first == "Image" {
                        throw Fallback(reason: "image")
                    }
                    if let mv = d?["Math"]
                        as? [String: Any] {
                        if (mv["display"] as? Bool)
                            == true {
                            throw Fallback( reason: "table-math")
                        }
                        ctx.needsMath = true
                    }
                }
                let isHead = ri == 0
                let font = Marks.dynFont( size: isHead
                        ? T.mdTableHeadSize
                        : T.mdTableFontSize,
                    weight: isHead ? .bold : .regular,
                    style: .subheadline)
                let align: NSTextAlignment = aligns.indices.contains(ci)
                    ? (aligns[ci] == 1 ? .center
                       : aligns[ci] == 2
                           ? .right : .left)
                    : .left
                outRow.append(MdRender.attributed( cell, base: font,
                    block: ctx.block, dark: ctx.dark,
                    baseColor: T.textMainUI, lineHeightFactor:
                        T.mdTableLineHeight, textAlignment: align,
                    textWidth: T.mdTableCellMaxWidth
                        - T.mdTableCellPadH(
                            density: BlockStyleStore
                                .shared.tokens.table
                                .tableDensity) * 2))
            }
            cells.append(outRow)
        }
        let widths = SingleHostFace .tableColumnWidths(cells: cells)
        guard widths.reduce(0, +) <= ctx.textWidth
        else {
            throw Fallback(reason: "table-wide")
        }
        ctx.faceN += 1
        return facePiece( SingleHostFace.table(
                cells: cells, aligns: aligns, dark: ctx.dark),
            alignment: .left)
    }
    /// 列表原生串：标记（•/N. 文本或待办
    /// 勾选附件）+ tab + 正文悬挂缩进，
    /// 文起点同 MdBlockView List 支；待办
    /// 标记位登记勾选点按段（先序序号），
    /// 完成态认 applyDoneStyle。
    private static func compileList(
        _ lv: [String: Any], baseSize: CGFloat,
        indent: CGFloat, routable: Bool, ctx: Ctx) throws -> Piece {
        let ordered = lv["ordered"] as? Bool
            ?? false
        let start = lv["start"] as? Int ?? 1
        let items = (lv["items"] as? [Any] ?? [])
            .map { $0 as? [String: Any] ?? [:] }
        let scaledBase = FontFactory.scaledSize( baseSize, style: .body)
        let base = Marks.dynFont(size: baseSize)
        var out = Piece( attr: NSMutableAttributedString())
        for (idx, item) in items.enumerated() {
            let checked = item["checked"] as? Bool
            let ordinal = checked != nil
                ? ctx.taskNext : -1
            if checked != nil { ctx.taskNext += 1 }
            let textStart: CGFloat = checked != nil
                ? TodoGeom.textStart
                : (ordered ? 1.4 : 1.2) * scaledBase
            var seg = Piece(attr: NSMutableAttributedString())
            if let checked {
                let marker = SingleHostFace
                    .todoMarker(checked: checked, dark: ctx.dark)
                let att = NSTextAttachment()
                att.image = marker.image
                // 圆心锚首行字形中心认
                // TodoGeom 单源（旧
                // y=−descender 圆心高约
                // 9pt、文本下沉，301 真机）。
                att.bounds = CGRect( x: 0,
                    y: TodoGeom.markerAttachmentY(
                        font: base),
                    width: marker.size.width,
                    height: marker.size.height)
                seg.attr.append(NSAttributedString( attachment: att))
                if routable {
                    seg.taps.append(TapSeg( range: NSRange(location: 0,
                                       length: 1),
                        kind: .task(ordinal)))
                }
            } else {
                seg.attr.append(NSAttributedString( string: ordered
                        ? "\(start + idx)." : "•", attributes: [
                        .font: base, .foregroundColor: T.textMainUI, ]))
            }
            // 待办标记附件宽恒 = textStart，
            // 后随 tab 跳过文起点把正文挤到
            // 下行/吞没（300 真机深浅两图；
            // 2cc 同修另两面漏本面），只非任
            // 务加 tab。
            if checked == nil {
                seg.attr.append(NSAttributedString(
                    string: "\t",
                    attributes: [.font: base]))
            }
            let body = try nativeSegs( item["segs"] as? [Any] ?? [],
                base: base, routable: routable, ctx: ctx)
            let bodyStart = seg.attr.length
            appendRaw(&seg, body)
            if checked == true {
                InlineDerive.applyDoneStyle( seg.attr, done: true,
                    range: NSRange( location: bodyStart,
                        length: seg.attr.length
                            - bodyStart))
            }
            applyHanging(seg.attr, indent: indent, textStart: textStart)
            append(&out, seg, spacingBefore: idx == 0 ? 0 : 2)
            for sub in item["sub"] as? [Any] ?? [] {
                let subPiece = try compileRaw( sub, baseSize: baseSize,
                    quoteDepth: 0, indent: indent + textStart,
                    routable: routable, ctx: ctx)
                append(&out, subPiece, spacingBefore: 4)
            }
        }
        if out.attr.length == 0 {
            out.attr.append(blankSegment())
        }
        return out
    }
    private static func applyHanging( _ seg: NSMutableAttributedString,
        indent: CGFloat, textStart: CGFloat) {
        guard seg.length > 0 else { return }
        let firstEnd = (seg.string as NSString)
            .range(of: "\n").location
        let range = NSRange( location: 0, length: firstEnd == NSNotFound
                ? seg.length : firstEnd)
        let old = seg.attribute( .paragraphStyle, at: 0,
            effectiveRange: nil)
            as? NSParagraphStyle
        let ps = (old?.mutableCopy()
            as? NSMutableParagraphStyle)
            ?? NSMutableParagraphStyle()
        ps.firstLineHeadIndent = indent
        ps.headIndent = indent + textStart
        ps.tabStops = [NSTextTab( textAlignment: .left,
            location: indent + textStart)]
        seg.addAttribute(.paragraphStyle, value: ps, range: range)
    }
    // ── 段装配 ──────────────────────────
    private static func facePiece( _ render: SingleHostFace.Render,
        alignment: NSTextAlignment) -> Piece {
        let att = NSTextAttachment()
        att.image = render.image
        att.bounds = CGRect( x: 0, y: 0, width: render.size.width,
            height: render.size.height)
        let ps = NSMutableParagraphStyle()
        ps.alignment = alignment
        ps.minimumLineHeight = render.size.height
        ps.maximumLineHeight = render.size.height
        let seg = NSMutableAttributedString( attachment: att)
        seg.addAttributes( [.paragraphStyle: ps,
             .font: Marks.dynFont(size: 16)],
            range: NSRange(location: 0, length: seg.length))
        return Piece(attr: seg)
    }
    /// 段拼接：段间单换行，段前距写本段
    /// 首段样式（末段段后距不入高同教
    /// 训）；TapSeg 随拼接偏移移位。
    private static func append( _ out: inout Piece, _ piece: Piece,
        spacingBefore: CGFloat) {
        let piece = piece
        if piece.attr.length == 0 {
            piece.attr.append(blankSegment())
        }
        if spacingBefore > 0 {
            let firstEnd = (piece.attr.string
                as NSString) .range(of: "\n").location
            let range = NSRange( location: 0,
                length: firstEnd == NSNotFound
                    ? piece.attr.length : firstEnd)
            let old = piece.attr.attribute( .paragraphStyle, at: 0,
                effectiveRange: nil)
                as? NSParagraphStyle
            let ps = (old?.mutableCopy()
                as? NSMutableParagraphStyle)
                ?? NSMutableParagraphStyle()
            ps.paragraphSpacingBefore = spacingBefore
            piece.attr.addAttribute( .paragraphStyle, value: ps,
                range: range)
        }
        if out.attr.length > 0 {
            out.attr.append(NSAttributedString( string: "\n",
                attributes: [ .font: Marks.dynFont(size: 16), ]))
        }
        appendRaw(&out, piece)
    }
    private static func appendRaw( _ out: inout Piece, _ piece: Piece) {
        let offset = out.attr.length
        out.attr.append(piece.attr)
        for tap in piece.taps {
            out.taps.append(TapSeg( range: NSRange(
                    location: tap.range.location
                        + offset, length: tap.range.length),
                kind: tap.kind))
        }
    }
    private static func blankSegment(
        base: UIFont = Marks.dynFont(size: 16))
        -> NSAttributedString {
        NSAttributedString( string: " ", attributes: [ .font: base,
                .foregroundColor: T.textMainUI, ])
    }
}

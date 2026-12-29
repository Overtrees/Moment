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
                editor.handleMdPreviewBlockTap(
                    block, raws: raws,
                    location: value.location,
                    frames: frameStore.frames,
                    windowPoint: frameStore.hostView?
                        .convert(value.location,
                                 to: nil)
                        ?? value.location)
            }
        })
    }
}


extension MdPreviewView {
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
                : nil,
            onOpenURL: { url in
                if url.scheme == "wiki" {
                    let t = String(
                        url.absoluteString.dropFirst(5))
                        .removingPercentEncoding ?? ""
                    wikiTap?(t)
                    return .handled
                }
                return .handled
            },
            onMathTap: !taps.isEmpty
                ? { n in
                    guard n < taps.count else { return }
                    let t = taps[n]
                    editor.beginMdEdit(
                        block, mathStart: t.start,
                        openLen: t.openLen, tex: t.tex)
                }
                : nil,
            selectionEditor: editor)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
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
    func updateUIView(_ uiView: UIView,
                      context: Context) {
        DispatchQueue.main.async {
            onRegister(uiView)
        }
    }
}

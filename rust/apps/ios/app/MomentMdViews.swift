// MD 渲染族（上帝文件拆分 B8 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。MdRender（core 解析树
// → 行内 runs/分段）+ MdImageView + MdTextGroupView
// + MdSegsView + MdBlockView + MdCalloutView +
// MdPreviewView 整段迁出。公式成像族已再拆出
// （refactor_math_jsc_svg §3.3）：store 在
// MomentMathStore.swift、块级呈现在
// MomentMathViews.swift、引擎/栅格在
// MomentMathEngine/MomentMathSvgRaster.swift。
import Combine
import Foundation
import SwiftUI
import UIKit

/// MD 预览渲染（E16）：core 解析树（serde 外部标签
/// JSON）→ SwiftUI。行内段先转 runs 字典走 Marks 既有
/// 标记管线（粗/斜/下划线/删除/行内码/链接）；高亮
/// ==…== 只渲正文 + highlight run（Web .moment-
/// highlight，二轮 E7）；行内公式走 JSC 栅格附件
/// （MathImageStore，J1/E5），块级公式由 MdSegsView
/// 分段走 MdMathView（MomentMathViews）。
enum MdRender {
    static func runs(_ segs: [Any]) -> [[String: Any]] {
        var out: [[String: Any]] = []
        func push(_ text: String,
                  _ extra: [String: Any] = [:]) {
            guard !text.isEmpty else { return }
            var r: [String: Any] = ["text": text]
            for (k, v) in extra { r[k] = v }
            out.append(r)
        }
        func styled(_ v: Any, key: String) {
            for r in runs(v as? [Any] ?? []) {
                var r = r
                r[key] = true
                out.append(r)
            }
        }
        for s in segs {
            guard let d = s as? [String: Any],
                  let k = d.keys.first, let v = d[k]
            else { continue }
            switch k {
            case "Text": push(v as? String ?? "")
            case "Code": push(v as? String ?? "",
                              ["code": true])
            case "Strong": styled(v, key: "bold")
            case "Em": styled(v, key: "italic")
            case "Underline": styled(v, key: "underline")
            case "Del": push(v as? String ?? "",
                             ["strikethrough": true])
            case "Highlight":
                // 只渲正文（Web .moment-highlight）：
                // == 定界符不进呈现，底色/字重由
                // Marks 的 highlight run 兑现。
                push(v as? String ?? "",
                     ["highlight": true])
            case "Sup": push(v as? String ?? "",
                             ["sup": true])
            case "Sub": push(v as? String ?? "",
                             ["sub": true])
            case "Link":
                let lv = v as? [String: Any] ?? [:]
                let href = lv["href"] as? String ?? ""
                for r in runs(lv["children"] as? [Any]
                                ?? []) {
                    var r = r
                    r["_link"] = href
                    r["underline"] = true
                    out.append(r)
                }
            case "Wiki":
                let lv = v as? [String: Any] ?? [:]
                // target 经百分号编码才成合法 URL（中文
                // 标题裸拼会让 URL(string:) 失败、链接
                // 属性挂不上）。wiki 标记供 Marks 区分
                // 虚线下划线（J2-M01）。
                let enc = (lv["target"] as? String ?? "")
                    .addingPercentEncoding(
                        withAllowedCharacters:
                            .urlPathAllowed) ?? ""
                push(lv["label"] as? String ?? "",
                     ["_link": "wiki:" + enc, "wiki": true])
            case "FootRef":
                let lv = v as? [String: Any] ?? [:]
                push("\(lv["number"] as? Int ?? 0)",
                     ["sup": true])
            case "Math":
                // 行内公式（display 段由 MdSegsView 分
                // 段走块级）：tex 入 mathTex run，呈现
                // 由 Marks 的快照附件/失败红码兑现。
                let lv = v as? [String: Any] ?? [:]
                push(lv["tex"] as? String ?? "",
                     ["mathTex": lv["tex"] as? String ?? ""])
            case "Break": push("\n")
            default: break  // Image 由 MdSegsView 分段处理
            }
        }
        return out
    }

    static func attributed(_ segs: [Any], base: UIFont,
                           block: BlockState,
                           baseColor: UIColor = T.textMainUI)
        -> NSAttributedString {
        // 基准色随串构建（fix_dark_mode_full）：与
        // 承载 MdTextGroupView 的 textColor 同值同
        // 喂——textColor 通道不达 attributedText
        // 渲染（见 Marks.attributed 头注），串内显
        // 式前景才是真源。表格头调用点传
        // quoteTextUI 与其视图面同账。
        Marks.withRhythm(
            Marks.attributed(runs: runs(segs), base: base,
                             baseColor: baseColor),
            block: block)
    }

    /// 组是否需要交互：含链接（点按）或行内公式
    /// （附件）的组才开交互；无链无公式的组由承
    /// 载关交互，避免 UITextView 吞编辑块的长按
    /// 拾起/落焦手势（deepdive_inline_math 风险 1
    /// 缓解）。
    static func hasInteractive(_ segs: [Any]) -> Bool {
        runs(segs).contains {
            $0["_link"] != nil || $0["mathTex"] != nil
        }
    }

    /// 段序列是否含行内公式段（承载 store 订阅
    /// 开关单源：MdSegsView 组与表格单元格共用，
    /// fix_math_display_link）。
    static func hasInlineMath(_ segs: [Any]) -> Bool {
        segs.contains { s in
            (s as? [String: Any])?["Math"] != nil
        }
    }
}

/// MD 预览内 wiki 点按通道（EditorView 注入、MdSegsView
/// 消费；环境值穿透 MdBlockView 递归层）。
private struct WikiTapKey: EnvironmentKey {
    static let defaultValue: ((String) -> Void)? = nil
}

extension EnvironmentValues {
    var wikiTap: ((String) -> Void)? {
        get { self[WikiTapKey.self] }
        set { self[WikiTapKey.self] = newValue }
    }
}

/// MD 预览专用图（Web .markdown-render img 口径）：
/// max-width 100%、height auto（自然比例、不放
/// 大）、radius 10、margin 由组间 spacing 兑现。与
/// 编辑块 ItemImageView 分开——后者是填充裁切口
/// 径（封面共用），预览借用会裁切变形（二轮 E8）。
struct MdImageView: View {
    var urlString: String
    var library: Library
    @StateObject private var loader = ImageLoader()

    var body: some View {
        Group {
            if let img = loader.image {
                // 动图承载（AUD-D-01）：fit + 自然
                // 宽上限由 AnimImageView 复刻，GIF
                // 逐帧由 UIImageView 驱动。
                AnimImageView(image: img,
                              mode: .scaleAspectFit)
                    .clipShape(RoundedRectangle(
                        cornerRadius: Radius.mdImage))
            } else {
                RoundedRectangle(cornerRadius: Radius.mdImage)
                    .fill(T.fillSubtle)
                    .frame(height: 120)
                    .overlay {
                        Image(systemName: loader.failed
                            ? Icons.photoBadgeExclamationmark
                            : Icons.photo)
                            .foregroundStyle(T.textSecondary)
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            loader.load(fileId: nil, urlString: urlString,
                        library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
    }
}

/// 呈现判读面注册表（fix_math_display_link）：
/// 块 id → 各活承载的附件数。只由承载从其活
/// UITextView 的当前 attributedText 同步——
/// 「图已入串上屏」的唯一实态源（store 态只
/// 证图已生成、不证行已呈现）。承载拆除时注
/// 销；行面 display 键与场景据此判读。
final class MdDisplayRegistry {
    static let shared = MdDisplayRegistry()
    private var byBlock: [String: [ObjectIdentifier: Int]] = [:]

    func sync(blockId: String?,
              token: ObjectIdentifier, attach: Int) {
        guard let blockId else { return }
        byBlock[blockId, default: [:]][token] = attach
    }

    func remove(token: ObjectIdentifier) {
        for k in Array(byBlock.keys) {
            byBlock[k]?.removeValue(forKey: token)
        }
    }

    /// 块的活承载附件合计；无活承载回 nil。
    func attachTotal(blockId: String) -> Int? {
        guard let m = byBlock[blockId], !m.isEmpty
        else { return nil }
        return m.values.reduce(0, +)
    }
}

/// MD 文本组承载（deepdive_inline_math 定性）：
/// SwiftUI Text 无 NSTextAttachment 渲染路径，
/// 行内公式附件穿 Text 必空白——只换承载不动
/// 上游，NSAttributedString（附件/段落节奏/链
/// 接全在内）喂只读 UITextView，TextKit 原生
/// 排附件。inset/padding 清零是与 SwiftUI Text
/// 布局盒对齐的关键（默认上下 8 + 行片段 5 不
/// 清会系统性多出偏移）。无链无公式的组关交互
/// （interactive=false），免吞编辑块长按拾起/
/// 落焦手势。呈现失效模型（fix_math_display_
/// link 替换）：旧形态靠 MdSegsView 单点观察
/// store → SwiftUI 树重演 → updateUIView 换
/// 串，传播四层任一层不重演即静默失效、且只
/// 覆盖 MdSegsView 之下的组（表格单元格无观察
/// 者恒无路）；新形态承载自持失效——含公式组
/// 的 Coordinator 直订 store 终态、经 math-
/// Rebuild 重建、由单点 swap 换入，全部消费
/// 面（段落/引用/列表/表格）同得，MdSegsView
/// 的 @ObservedObject 已退役删除。
struct MdTextGroupView: UIViewRepresentable {
    var attr: NSAttributedString
    var interactive: Bool
    var textColor: UIColor = T.textMainUI
    /// 呈现判读面归属块（行面 display 键的数据
    /// 源）；nil = 不入册（无块归属的组）。
    var displayBlockId: String? = nil
    /// store 终态直达重建闭包（以当前输入重跑
    /// 归因构建）；仅含公式的组传入，非 nil 即
    /// 订阅 store——Coordinator 据此换串。
    var mathRebuild: (() -> NSAttributedString)? = nil
    // 声明序与全部调用点同形（onOpenURL 末位）：
    // 本线三调用点（段落组/表头/表体）皆以
    // displayBlockId/mathRebuild 在前、onOpenURL
    // 收尾传入——0.9.90 组版 tree 全量类型检首跑
    // 抓出声明序不一致（本线本地仅 parse 级自检
    // 未及），声明移位收口、行为等价。
    var onOpenURL: (URL) -> OpenURLAction.Result
    /// 行内公式点按回调（公式源区间线
    /// 2026-12-05）：参数 = 被点公式在本组内
    /// 的序号（Marks.mathTapIndexKey 的值，
    /// 与组公式区间表同序）；nil = 本组不挂
    /// 公式点按面。声明置于 onOpenURL 之后，
    /// 既有调用点（表头/表体不传此参）零影响。
    var onMathTap: ((Int) -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        // 字体类别自适应（fix_dynamic_type_follow）：
        // 纯字体面随类别自动缩放；attributed 串内的
        // 快照字体由 MdBlockView 的 hub 观察重建新串
        // 后经 updateUIView 换入。
        tv.adjustsFontForContentSizeCategory = true
        tv.isEditable = false
        tv.isScrollEnabled = false
        tv.backgroundColor = nil
        tv.textContainerInset = .zero
        tv.textContainer.lineFragmentPadding = 0
        tv.dataDetectorTypes = []
        tv.delegate = context.coordinator
        tv.textColor = textColor
        tv.isSelectable = interactive
        tv.isUserInteractionEnabled = interactive
        tv.attributedText = attr
        context.coordinator.attach(to: tv, parent: self)
        MdDisplayRegistry.shared.sync(
            blockId: displayBlockId,
            token: ObjectIdentifier(tv),
            attach: Self.attachmentCount(attr))
        DiagLog.shared.logOnce(
            "md-textgroup-carrier", .info,
            "MD textgroup carrier uitextview")
        return tv
    }

    func updateUIView(_ tv: UITextView,
                      context: Context) {
        context.coordinator.parent = self
        context.coordinator.syncMathTap(tv)
        tv.textColor = textColor
        tv.isSelectable = interactive
        tv.isUserInteractionEnabled = interactive
        Self.swap(tv, to: attr, via: "ui")
        MdDisplayRegistry.shared.sync(
            blockId: displayBlockId,
            token: ObjectIdentifier(tv),
            attach: Self.attachmentCount(
                tv.attributedText))
    }

    static func dismantleUIView(_ tv: UITextView,
                                coordinator: Coordinator) {
        coordinator.detach()
        MdDisplayRegistry.shared.remove(
            token: ObjectIdentifier(tv))
    }

    /// 换串单点（fix_math_display_link）：SwiftUI
    /// 更新路（via=ui）与 store 直达路（via=
    /// store）共用——不等才换、附件数变化记行
    /// （公式快照就绪后占位串 → 附件串的换入在
    /// 此兑现，本行在 = 渲染图真达文本视图，与
    /// store 的 ready 行成对判读）、普通文本组
    /// 恒 0→0 不入账。
    @discardableResult
    static func swap(_ tv: UITextView,
                     to attr: NSAttributedString,
                     via: String) -> Bool {
        guard tv.attributedText != attr else {
            return false
        }
        let oldN = attachmentCount(tv.attributedText)
        let newN = attachmentCount(attr)
        if oldN != newN {
            DiagLog.shared.log(.info,
                "MD textgroup attach "
                + "\(oldN)->\(newN) via=\(via)")
        }
        tv.attributedText = attr
        return true
    }

    static func attachmentCount(
        _ s: NSAttributedString) -> Int {
        var n = 0
        s.enumerateAttribute(
            .attachment,
            in: NSRange(location: 0, length: s.length),
            options: []) { v, _, _ in
            if v != nil { n += 1 }
        }
        return n
    }

    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView: UITextView,
                      context: Context) -> CGSize? {
        let w = proposal.width ?? .infinity
        let fit = uiView.sizeThatFits(
            CGSize(width: w, height: .infinity))
        return CGSize(width: w.isFinite ? w : fit.width,
                      height: fit.height)
    }

    final class Coordinator: NSObject,
        UITextViewDelegate {
        var parent: MdTextGroupView
        /// store 终态直达订阅（fix_math_display_
        /// link）：含公式组在 makeUIView 时建立、
        /// dismantle 时取消——ready/failed 发布即
        /// 经单点 swap 换串 + 同步判读面 + 失效
        /// 布局，不依赖 SwiftUI 观察链重演。
        private var storeSink: AnyCancellable?
        private weak var textView: UITextView?

        init(parent: MdTextGroupView) {
            self.parent = parent
        }

        /// 公式点按识别器（公式源区间线）：与
        /// onMathTap 的有无同步——在位且未挂则
        /// 挂、撤位则摘。cancelsTouchesInView
        /// = false 与链接点按/选区共存，命中与
        /// 否在 handleMathTap 内按字符属性判。
        private var mathTapRecognizer:
            UITapGestureRecognizer?

        func syncMathTap(_ tv: UITextView) {
            if parent.onMathTap != nil {
                guard mathTapRecognizer == nil
                else { return }
                let g = UITapGestureRecognizer(
                    target: self,
                    action: #selector(handleMathTap(_:)))
                g.cancelsTouchesInView = false
                tv.addGestureRecognizer(g)
                mathTapRecognizer = g
            } else if let g = mathTapRecognizer {
                tv.removeGestureRecognizer(g)
                mathTapRecognizer = nil
            }
        }

        /// 点按落点：字符下标 → mathTapIndex
        /// 序号 → 回调。带 .link 的字符不走公
        /// 式面（链接是显式作者动作目标、优先
        /// 于公式回编辑）；序号缺失（非公式字
        /// 符）静默不动作。
        @objc func handleMathTap(
            _ g: UITapGestureRecognizer) {
            guard let tv = textView,
                  let onMathTap = parent.onMathTap
            else { return }
            var p = g.location(in: tv)
            p.x -= tv.textContainerInset.left
                - tv.textContainer.lineFragmentPadding
            p.y -= tv.textContainerInset.top
            let idx = tv.layoutManager.characterIndex(
                for: p, in: tv.textContainer,
                fractionOfDistanceBetweenInsertionPoints: nil)
            guard let s = tv.attributedText else { return }
            guard idx < s.length else { return }
            if s.attribute(.link, at: idx,
                           effectiveRange: nil) != nil {
                return
            }
            if let n = s.attribute(
                Marks.mathTapIndexKey, at: idx,
                effectiveRange: nil) as? Int {
                onMathTap(n)
            }
        }

        func attach(to tv: UITextView,
                    parent: MdTextGroupView) {
            self.parent = parent
            textView = tv
            syncMathTap(tv)
            guard parent.mathRebuild != nil else { return }
            storeSink = MathImageStore.shared.$version
                .dropFirst()
                .sink { [weak self] _ in
                    guard let self,
                          let tv = self.textView,
                          let rebuild =
                            self.parent.mathRebuild
                    else { return }
                    if MdTextGroupView.swap(
                        tv, to: rebuild(), via: "store") {
                        MdDisplayRegistry.shared.sync(
                            blockId: self.parent
                                .displayBlockId,
                            token: ObjectIdentifier(tv),
                            attach: MdTextGroupView
                                .attachmentCount(
                                    tv.attributedText))
                        tv.invalidateIntrinsicContentSize()
                    }
                }
        }

        func detach() {
            storeSink?.cancel()
            storeSink = nil
            if let tv = textView,
               let g = mathTapRecognizer {
                tv.removeGestureRecognizer(g)
            }
            mathTapRecognizer = nil
            textView = nil
        }

        // 链接点按全由 onOpenURL 闭包接管（wiki
        // 拦截语义在闭包内逐字保留），恒 false
        // 不让 UITextView 自行打开。
        func textView(_ textView: UITextView,
                      shouldInteractWith URL: URL,
                      in characterRange: NSRange,
                      interaction: UITextItemInteraction)
            -> Bool {
            let r = parent.onOpenURL(URL)
            DiagLog.shared.log(
                .info,
                "MD link tap \(URL.absoluteString) -> \(r)")
            return false
        }
    }
}

/// 行内段序列：文本段聚成组，Image 段独立成图、
/// display 公式独立成块（纵排）。
struct MdSegsView: View {
    var segs: [Any]
    var base: UIFont
    var block: BlockState
    var library: Library
    /// 公式点按宿主（公式源区间线 2026-12-05）：
    /// 非 nil 时 display 组与行内公式按解析树
    /// 源区间挂点按面（点之落 TeX 区间进编辑
    /// 态）；nil = 纯呈现（脚注体等无交互面）。
    var editor: EditorModel? = nil
    @Environment(\.wikiTap) private var wikiTap
    @Environment(\.openURL) private var openURL
    // 行内公式就绪交付已下沉承载（Coordinator
    // 直订 store，fix_math_display_link）——本
    // 视图不再观察 store，旧 @ObservedObject
    // 观察链退役删除。

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(groups.enumerated()),
                    id: \.offset) { _, g in
                if let src = g.image {
                    MdImageView(urlString: src,
                                library: library)
                } else if let tex = g.math {
                    MdMathView(tex: tex,
                               editor: editor,
                               block: block,
                               srcStart: g.mathStart,
                               srcOpenLen: 2)
                } else {
                    // 承载换只读 UITextView（附件穿
                    // SwiftUI Text 必空白，见
                    // MdTextGroupView 头注）；链接点
                    // 按闭包逐字承接原 OpenURLAction
                    // 语义：wiki 拦截 → wikiTap、余
                    // 由环境 openURL 执行系统打开
                    // （原 .systemAction 等价）。
                    let builtAttr = buildGroupAttr(g.segs)
                    let taps = Self.inlineMathRanges(g.segs)
                    MdTextGroupView(
                        attr: builtAttr,
                        interactive: MdRender.hasInteractive(
                            g.segs),
                        displayBlockId: block.id,
                        mathRebuild: MdRender.hasInlineMath(
                            g.segs)
                            ? { MdRender.attributed(
                                g.segs, base: base,
                                block: block) }
                            : nil,
                        onOpenURL: { url in
                            if url.scheme == "wiki" {
                                let t = String(
                                    url.absoluteString
                                        .dropFirst(5))
                                    .removingPercentEncoding
                                    ?? ""
                                wikiTap?(t)
                                return .handled
                            }
                            openURL(url)
                            return .handled
                        },
                        onMathTap: editor != nil
                            && !taps.isEmpty
                            ? { n in
                                guard n < taps.count,
                                      let editor
                                else { return }
                                let t = taps[n]
                                editor.beginMdEdit(
                                    block,
                                    mathStart: t.start,
                                    openLen: t.openLen,
                                    tex: t.tex)
                            }
                            : nil)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                }
            }
        }
    }

    private struct Group {
        var segs: [Any] = []
        var image: String?
        var math: String?
        /// display 组的源区间起点（解析树 Math
        /// 段 start，公式源区间线）；呈现组恒有
        /// 值、文本/图组不用。
        var mathStart: Int = 0
    }

    /// 组内行内公式区间表（公式源区间线）：与
    /// MdRender.runs 同序递归（Strong/Em/
    /// Underline 样式递归、Link 子段），收集
    /// Math 段 (start, openLen, tex)——序号与
    /// Marks.attributed 给 mathTex run 打的序
    /// 号（mathTapIndexKey）同序同值，点按回
    /// 查落点。空 tex 段与 runs 的 push 空守
    /// 卫同口径跳过（序号不漂移）。
    static func inlineMathRanges(
        _ segs: [Any])
        -> [(start: Int, openLen: Int, tex: String)] {
        var out: [(start: Int, openLen: Int,
                   tex: String)] = []
        for s in segs {
            guard let d = s as? [String: Any],
                  let k = d.keys.first, let v = d[k]
            else { continue }
            switch k {
            case "Math":
                let lv = v as? [String: Any] ?? [:]
                let tex = lv["tex"] as? String ?? ""
                guard !tex.isEmpty else { continue }
                out.append((
                    start: lv["start"] as? Int ?? 0,
                    openLen: (lv["display"] as? Bool
                        ?? false) ? 2 : 1,
                    tex: tex))
            case "Strong", "Em", "Underline":
                out += inlineMathRanges(
                    v as? [Any] ?? [])
            case "Link":
                let lv = v as? [String: Any] ?? [:]
                out += inlineMathRanges(
                    lv["children"] as? [Any] ?? [])
            default:
                break
            }
        }
        return out
    }

    /// 组串构建单点：构建后即记呈现构建行（见
    /// logBuildIfMath），body 与承载重建闭包同
    /// 经 MdRender.attributed、口径一致。
    private func buildGroupAttr(_ segs: [Any])
        -> NSAttributedString {
        let attr = MdRender.attributed(
            segs, base: base, block: block)
        logBuildIfMath(segs, attr: attr)
        return attr
    }

    /// 呈现构建记行（fix_math_display_link 永
    /// 久留痕）：含公式组每次构建记块 id、各
    /// Math 段 store 态（构建后 peek）、附件是
    /// 否入串与首附件 bounds——与 MATH inline
    /// ready 行（图已生成）、MD textgroup
    /// attach 行（图已换入）三点成链：ready 有
    /// 而 build attach=0 = 构建时未就绪（看后
    /// 续 attach 行）；ready 有、build attach
    /// 已入串仍不可见 = 图内容问题（查 ready
    /// 行 ink）。同签名（块+段态+附件数）只记
    /// 一次，防滚动重演刷爆日志环。
    private func logBuildIfMath(_ segs: [Any],
                                attr: NSAttributedString) {
        let texs: [String] = segs.compactMap { s in
            ((s as? [String: Any])?["Math"]
                as? [String: Any])?["tex"] as? String
        }
        guard !texs.isEmpty else { return }
        let states = texs.map { tex -> String in
            let st: String
            switch MathImageStore.shared.peek(
                tex: tex, fontSize: base.pointSize) {
            case .ready: st = "ready"
            case .failed: st = "failed"
            case .pending: st = "pending"
            case nil: st = "unrequested"
            }
            return "\(tex)=\(st)"
        }
        let n = MdTextGroupView.attachmentCount(attr)
        var bounds = "-"
        attr.enumerateAttribute(
            .attachment,
            in: NSRange(location: 0, length: attr.length),
            options: []) { v, _, stop in
            if let a = v as? NSTextAttachment {
                bounds = "\(Int(a.bounds.width))x"
                    + "\(Int(a.bounds.height))"
                stop.pointee = true
            }
        }
        DiagLog.shared.logOnce(
            "mdbuild-\(block.id)-"
                + "\(states.joined(separator: ","))-a\(n)",
            .info,
            "MD build \(block.id) math=["
                + "\(states.joined(separator: ","))] "
                + "attach=\(n) bounds=\(bounds)")
    }

    private var groups: [Group] {
        var out: [Group] = []
        var cur = Group()
        for s in segs {
            if let d = s as? [String: Any],
               let src = (d["Image"] as? [String: Any])?["src"]
                   as? String {
                if !cur.segs.isEmpty {
                    out.append(cur)
                    cur = Group()
                }
                out.append(Group(image: src))
            } else if let d = s as? [String: Any],
                      let mv = d["Math"] as? [String: Any],
                      mv["display"] as? Bool == true {
                // 段中 $$…$$（Web MathSpan display 分
                // 支）：独立成块居中呈现，与块级公式
                // 同路 MdMathView。
                if !cur.segs.isEmpty {
                    out.append(cur)
                    cur = Group()
                }
                out.append(Group(
                    math: mv["tex"] as? String ?? "",
                    mathStart: mv["start"] as? Int ?? 0))
            } else {
                cur.segs.append(s)
            }
        }
        if !cur.segs.isEmpty { out.append(cur) }
        return out
    }
}


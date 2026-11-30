// MD 渲染族（上帝文件拆分 B8 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。MdRender（core 解析树
// → 行内 runs/分段）+ MdImageView + MdTextGroupView
// + MdSegsView + MdBlockView + MdCalloutView +
// MathImageStore/MathHeightBox + MdMathView +
// MdPreviewView 整段迁出。
import Combine
import Foundation
import SwiftUI
import UIKit
import WebKit

/// MD 预览渲染（E16）：core 解析树（serde 外部标签
/// JSON）→ SwiftUI。行内段先转 runs 字典走 Marks 既有
/// 标记管线（粗/斜/下划线/删除/行内码/链接）；高亮
/// ==…== 只渲正文 + highlight run（Web .moment-
/// highlight，二轮 E7）；行内公式走 MathML 快照附件
/// （MathImageStore，J1/E5），块级公式由 MdSegsView
/// 分段走 MdMathView。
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

        func attach(to tv: UITextView,
                    parent: MdTextGroupView) {
            self.parent = parent
            textView = tv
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
                    MdMathView(tex: tex)
                } else {
                    // 承载换只读 UITextView（附件穿
                    // SwiftUI Text 必空白，见
                    // MdTextGroupView 头注）；链接点
                    // 按闭包逐字承接原 OpenURLAction
                    // 语义：wiki 拦截 → wikiTap、余
                    // 由环境 openURL 执行系统打开
                    // （原 .systemAction 等价）。
                    let builtAttr = buildGroupAttr(g.segs)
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
                        })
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
                    math: mv["tex"] as? String ?? ""))
            } else {
                cur.segs.append(s)
            }
        }
        if !cur.segs.isEmpty { out.append(cur) }
        return out
    }
}

/// 解析树单块渲染（递归：Quote/Callout/List 子块）。
struct MdBlockView: View {
    var raw: Any
    var block: BlockState
    var library: Library
    /// 容器字号（线 1 #49/#51/#54）：引用/Callout 子
    /// 块 14、脚注子块 13，顶层 16；Para 与标题梯按
    /// 此缩放。
    var baseSize: CGFloat = 16
    /// 是否为预览顶层块（MdPreviewView 直子）：Web
    /// 宽屏段的 pre/引用/表格规则只命中顶层（选择
    /// 器 .md-preview.block > * 与 .editor-body >
    /// *），递归子块不带此标记。
    var topLevel = false
    /// 宽屏顶层判据：宽屏信号与 EditorView.syncWide
    /// 同源（Marks.spreadWidth）。
    private var wideTop: Bool {
        topLevel && Marks.spreadWidth > 0
    }
    // 字体代次观察（fix_dynamic_type_follow）：类
    // 别变更时本视图重演算，body 内的 dynFont 以
    // 新档重算、base 变化驱动 MdSegsView 重建
    // attributed 串（MdTextGroupView 随之换串）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let name = raw as? String {
            // 单元变体（serde 外部标签为纯字符串）。
            if name == "Divider" {
                // 渐变线（同编辑块 #55；上下距在预览
                // spacing 之外以 padding 近似）。
                LinearGradient(
                    colors: [.clear, T.borderSoft, .clear],
                    startPoint: .leading, endPoint: .trailing)
                    .frame(height: 1)
                    .padding(.vertical, 6)
            }
        } else if let d = raw as? [String: Any],
                  let k = d.keys.first, let v = d[k] {
            content(kind: k, v: v)
        }
    }

    @ViewBuilder
    private func content(kind k: String, v: Any)
        -> some View {
        let lv = v as? [String: Any] ?? [:]
        switch k {
        case "Heading":
            let level = lv["level"] as? Int ?? 2
            // 字号梯（tokens --md-heading-h1..h4 +
            // h5/h6 按审计口径 13/11），容器内按比例
            // 缩放；字重原 .heavy 近似 750（#47），
            // 2026-11-29 两档改判归系统粗体。
            let size: CGFloat = (level <= 1 ? 28
                : level == 2 ? 23
                : level == 3 ? 20
                : level == 4 ? 17
                : level == 5 ? 13 : 11) * baseSize / 16
            let style: UIFont.TextStyle = level <= 1 ? .title1
                : level == 2 ? .title2
                : level == 3 ? .title3
                : level == 4 ? .headline
                : level == 5 ? .subheadline : .footnote
            VStack(alignment: .leading, spacing: 0) {
                MdSegsView(
                    segs: lv["segs"] as? [Any] ?? [],
                    base: Marks.dynFont(
                        size: size, weight: .bold,
                        style: style),
                    block: block, library: library)
                if level <= 1 && baseSize == 16 {
                    // H1 下边线（#47，同编辑标题口径）。
                    Rectangle()
                        .fill(T.borderSoft)
                        .frame(height: 1)
                        .padding(.top, 7)
                }
            }
        case "Para":
            MdSegsView(segs: lv["segs"] as? [Any] ?? [],
                       base: Marks.dynFont(size: baseSize),
                       block: block, library: library)
        case "Code":
            Text(lv["code"] as? String ?? "")
                .font(.system(size: f13, design: .monospaced))
                .lineSpacing(7.8)
                .foregroundStyle(T.textMain)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .padding(.vertical, wideTop ? 10 : 12)
                .padding(.horizontal, wideTop ? 12 : 14)
                .background(T.codeBg,
                            in: RoundedRectangle(
                                cornerRadius: Radius.block))
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.block)
                        .strokeBorder(T.borderSoft,
                                      lineWidth: 1)
                }
        case "Math":
            MdMathView(tex: lv["tex"] as? String ?? "")
        case "Quote":
            // Web blockquote 口径（#49/#50）：子块字
            // 号 14、文距盒左缘 3+14=17、左 3px 条贴
            // 盒边、三边 1px 描边、padding 上下 10。
            // 宽屏顶层（审计 L-8，Web 宽屏段 block-
            // quote padding 9/12）：纵 9、左 = 条 3
            // + 12 = 15、右 12。
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(
                    (lv["blocks"] as? [Any] ?? [])
                        .enumerated()), id: \.offset) {
                    _, sub in
                    MdBlockView(raw: sub, block: block,
                                library: library,
                                baseSize: 14)
                }
            }
            .padding(.vertical, wideTop ? 9 : 10)
            .padding(.leading, wideTop ? 15 : 17)
            .padding(.trailing, wideTop ? 12 : 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(T.quoteBg,
                        in: RoundedRectangle(
                            cornerRadius: Radius.quote))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.quote)
                    .strokeBorder(T.borderSoft, lineWidth: 1)
            }
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(T.quoteBar)
                    .frame(width: 3)
            }
        case "Callout":
            MdCalloutView(
                style: lv["style"] as? String ?? "note",
                title: lv["title"] as? String ?? "",
                folding: lv["folding"] as? String,
                blocks: lv["blocks"] as? [Any] ?? [],
                block: block, library: library)
        case "List":
            let ordered = lv["ordered"] as? Bool ?? false
            let start = lv["start"] as? Int ?? 1
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(
                    (lv["items"] as? [Any] ?? [])
                        .enumerated()), id: \.offset) {
                    idx, itemAny in
                    let item = itemAny as? [String: Any]
                        ?? [:]
                    // 文起点（J2-M09）：非任务支 HStack
                    // 间距 = Web padding-left（ul 1.2em /
                    // ol 1.4em，按容器字号缩放）− 标记框
                    // markerW，基字 16 时为 1.2/4.4；任务
                    // 勾选支维持 8 不动。小字号容器下钳 0。
                    // 标记框（impl_dt_layout_resilience）：
                    // markerW = 1.125em（基字 16 时 = 旧
                    // 定值 18、逐值不变）——旧定宽 18 在
                    // 字号放大时两位数标记溢出框外，现框
                    // 宽随 baseSize 同源缩放、文起点 em
                    // 账恒成立。
                    let isTask = item["checked"] != nil
                    // em 账基字与同行正文同档（fix_
                    // dynamic_type_follow）：正文经
                    // dynFont 按类别缩放，此前标记字/
                    // markerW/文起点用未缩放 baseSize、
                    // 类别变更后与正文脱档；现以工厂缩
                    // 放基字立账（默认档 = baseSize、
                    // 逐值不变，em 账恒成立）。
                    let scaledBase = FontFactory.scaledSize(
                        baseSize, style: .body)
                    let markerW = scaledBase * 1.125
                    HStack(alignment: .top,
                           spacing: isTask ? 8
                               : max(0, (ordered ? 1.4 : 1.2)
                                     * scaledBase - markerW)) {
                        if let checked = item["checked"]
                            as? Bool {
                            Image(systemName: checked
                                ? Icons.checkmarkSquareFill
                                : Icons.square)
                                .font(FontFactory.font(size: f15, weight: .regular))
                                // 未选标记与编辑面同走
                                // checkBorder 单源（Web
                                // MD 与编辑面同一 checkbox
                                // 令牌；此前误用 text-
                                // Secondary——浅值近似不可
                                // 见、深值分叉，fix_dark_
                                // mode_full 归令）。
                                .foregroundStyle(checked
                                    ? T.checkChecked
                                    : T.checkBorder)
                        } else {
                            Text(ordered
                                 ? "\(start + idx)."
                                 : "•")
                                .font(FontFactory.font(size: scaledBase, weight: .regular))
                                .foregroundStyle(T.textMain)
                                .frame(width: markerW,
                                       alignment: .trailing)
                        }
                        VStack(alignment: .leading,
                               spacing: 4) {
                            MdSegsView(
                                segs: item["segs"] as? [Any]
                                    ?? [],
                                base: Marks.dynFont(
                                    size: baseSize),
                                block: block,
                                library: library)
                            ForEach(Array(
                                (item["sub"] as? [Any] ?? [])
                                    .enumerated()),
                                    id: \.offset) { _, sub in
                                MdBlockView(
                                    raw: sub, block: block,
                                    library: library,
                                    baseSize: baseSize)
                            }
                        }
                    }
                }
            }
        case "Table":
            let head = lv["head"] as? [[Any]] ?? []
            let rows = lv["rows"] as? [[[Any]]] ?? []
            let aligns = lv["align"] as? [Int] ?? []
            // Web table 口径（editor.css:2-16，J2-M04）：
            // 横滚、宽 max-content（min 160）、--card-bg
            // 底、1px --border-color 边、radius 12；th
            // 12/600 --md-text-muted、cell 横 pad 12、
            // 纵 9、td max-width 18rem=288、列对齐按
            // align、行间分隔。字号更正（规格 §三.4 裁
            // 定并入本项）：table 字号 14、td 无独立覆
            // 盖继承 14——原生旧值 16 系 audit2 #53 误
            // 读，本项一并改 14。宽屏顶层（审计 L-8，
            // Web 宽屏段）：th/td min-width 5rem=80、
            // cell pad 改纵 7 横 9。
            ScrollView(.horizontal, showsIndicators: false) {
                Grid(alignment: .leading,
                     horizontalSpacing: 0,
                     verticalSpacing: 0) {
                    GridRow {
                        ForEach(Array(head.enumerated()),
                                id: \.offset) { ci, cell in
                            MdTextGroupView(
                                attr: MdRender.attributed(
                                    cell,
                                    base: Marks.dynFont(
                                        size: 12,
                                        weight: .bold),
                                    block: block,
                                    baseColor: T.quoteTextUI),
                                interactive:
                                    MdRender.hasInteractive(cell),
                                textColor: T.quoteTextUI,
                                displayBlockId: block.id,
                                mathRebuild: MdRender
                                    .hasInlineMath(cell)
                                    ? { MdRender.attributed(
                                        cell,
                                        base: Marks.dynFont(
                                            size: 12,
                                            weight: .bold),
                                        block: block,
                                        baseColor: T.quoteTextUI) }
                                    : nil,
                                onOpenURL: { url in
                                    openURL(url)
                                    return .handled
                                })
                                .frame(minWidth: wideTop
                                           ? 80 : nil,
                                       maxWidth: 288,
                                       alignment: tableAlign(
                                           aligns, ci))
                                .padding(.horizontal,
                                         wideTop ? 9 : 12)
                                .padding(.vertical,
                                         wideTop ? 7 : 9)
                        }
                    }
                    Divider().gridCellColumns(
                        max(1, head.count))
                    ForEach(Array(rows.enumerated()),
                            id: \.offset) { ri, row in
                        GridRow {
                            ForEach(Array(row.enumerated()),
                                    id: \.offset) { ci, cell in
                                MdTextGroupView(
                                    attr: MdRender.attributed(
                                        cell,
                                        base: Marks.dynFont(
                                            size: 14),
                                        block: block),
                                    interactive:
                                        MdRender.hasInteractive(
                                            cell),
                                    displayBlockId: block.id,
                                    mathRebuild: MdRender
                                        .hasInlineMath(cell)
                                        ? { MdRender.attributed(
                                            cell,
                                            base: Marks.dynFont(
                                                size: 14),
                                            block: block) }
                                        : nil,
                                    onOpenURL: { url in
                                        openURL(url)
                                        return .handled
                                    })
                                    .frame(minWidth: wideTop
                                               ? 80 : nil,
                                           maxWidth: 288,
                                           alignment:
                                               tableAlign(
                                                   aligns, ci))
                                    .padding(.horizontal,
                                             wideTop ? 9 : 12)
                                    .padding(.vertical,
                                             wideTop ? 7 : 9)
                            }
                        }
                        if ri < rows.count - 1 {
                            Divider()
                                .gridCellColumns(
                                    max(1, head.count))
                        }
                    }
                }
                .frame(minWidth: 160, alignment: .leading)
                .background(T.cardBg,
                            in: RoundedRectangle(
                                cornerRadius: Radius.block))
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.block)
                        .strokeBorder(T.borderSoft,
                                      lineWidth: 1)
                }
                .clipShape(RoundedRectangle(
                    cornerRadius: Radius.block))
            }
        case "Footnotes":
            // Web 口径（#54）：字 13、--text-secondary、
            // 上边 1px 线、项距 0.2em。
            VStack(alignment: .leading, spacing: 10) {
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(height: 1)
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(Array(
                        (lv["items"] as? [Any] ?? [])
                            .enumerated()), id: \.offset) {
                        idx, itemAny in
                        let item = itemAny as? [String: Any]
                            ?? [:]
                        HStack(alignment: .top, spacing: 6) {
                            // 标签按序号呈现（内部 id 不
                            // 出画，与正文 FootRef 的
                            // number 同源）。
                            Text("\(idx + 1).")
                                .font(FontFactory.font(size: f13, weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                            VStack(alignment: .leading,
                                   spacing: 4) {
                                ForEach(Array(
                                    (item["blocks"] as? [Any]
                                        ?? []).enumerated()),
                                        id: \.offset) {
                                    _, sub in
                                    MdBlockView(
                                        raw: sub, block: block,
                                        library: library,
                                        baseSize: 13)
                                }
                                // 回链（Web .footnote-
                                // backlinks 口径，J2-M02）：
                                // 按 core 的 ref_ids 逐个
                                // 出 ↩，32×32 命中盒、link
                                // 色、行 gap 4、左距 0.35em
                                // （13 号字 ≈ 4.6）。点击跳
                                // 转为动作子项存疑（预览整
                                // 块点按回源码、无锚点滚动
                                // 面），此处只落视觉形态。
                                let refIds = item["ref_ids"]
                                    as? [String] ?? []
                                if !refIds.isEmpty {
                                    HStack(spacing: 4) {
                                        ForEach(Array(
                                            refIds.enumerated()),
                                                id: \.offset) {
                                            _, _ in
                                            Text("↩")
                                                .font(FontFactory.font(size: f13, weight: .regular))
                                                .foregroundStyle(
                                                    T.linkBlue)
                                                .frame(width: 32,
                                                       height: 32)
                                        }
                                    }
                                    .padding(.leading, 4.6)
                                }
                            }
                        }
                    }
                }
            }
        default:
            EmptyView()
        }
    }

    private func tableAlign(_ aligns: [Int], _ ci: Int)
        -> Alignment {
        switch aligns.indices.contains(ci) ? aligns[ci] : 0 {
        case 1: return .center
        case 2: return .trailing
        default: return .leading
        }
    }
}

/// MD Callout（折叠兑现）：folding 为 "-"/"+" 时标题
/// 行可开合（"-" 默认收起、"+" 默认展开），无折叠符
/// 恒展开；开合只动呈现、正文点按仍由预览层回源码。
struct MdCalloutView: View {
    var style: String
    var title: String
    var folding: String?
    var blocks: [Any]
    var block: BlockState
    var library: Library
    @StateObject private var state = CalloutState()
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f18: CGFloat = 18
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15

    private final class CalloutState: ObservableObject {
        @Published var open: Bool?
    }

    private var isOpen: Bool {
        state.open ?? (folding != "-")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Button {
                if folding != nil {
                    // M28：箭头旋转 0.16s（Web summary
                    // ::after transition 口径）。
                    withAnimation(.easeInOut(duration: 0.16)) {
                        state.open = !isOpen
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(FontFactory.font(size: f18,
                                      weight: .bold))
                        .foregroundStyle(
                            T.calloutAccent(style))
                    Text(title)
                        .font(FontFactory.font(size: f15, weight: .bold))
                        .foregroundStyle(T.textMain)
                    if folding != nil {
                        Spacer()
                        Image(systemName: Icons.chevronDown)
                            .font(FontFactory.font(size: f11, weight: .bold))
                            .foregroundStyle(
                                T.calloutAccent(style))
                            .rotationEffect(.degrees(
                                isOpen ? 180 : 0))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(folding == nil)
            if isOpen {
                ForEach(Array(blocks.enumerated()),
                        id: \.offset) { _, sub in
                    MdBlockView(raw: sub, block: block,
                                library: library,
                                baseSize: 14)
                }
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(T.calloutBg(style),
                    in: RoundedRectangle(
                        cornerRadius: Radius.block))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.block)
                .strokeBorder(T.borderSoft, lineWidth: 1)
        }
    }

    private var icon: String {
        switch style {
        case "tip": return Icons.lightbulbFill
        case "warning": return Icons.exclamationmarkTriangleFill
        case "important": return Icons.exclamationmarkCircleFill
        case "caution": return Icons.exclamationmarkOctagonFill
        default: return Icons.infoCircleFill
        }
    }
}

/// 行内公式快照库（J1/E5，Web .math-inline 的原生
/// 等价）：core MathML（FFI renderMathml display=
/// false）经隐藏 WKWebView 排版后快照成图；JS 量
/// 测宽/高/基线——strut 法（零尺寸 inline-block 以
/// baseline 对齐、其顶边与 math 顶边的差即基线位
/// 置，下沉量 = 高 − 基线）；按 (字号×2, 明暗,
/// tex) 缓存、串行单 webview 逐个处理。就绪/失败
/// 经 @Published version 发布，承载 Coordinator
/// 直订交付（见 MdTextGroupView 头注）。收口为
/// 验证式（fix_math_display_link）：快照须过墨
/// 迹验证（ink>0）才入 ready——旧形态 didFinish
/// 即快照、ready 不验内容，离屏未绘制的空白捕
/// 获与真图同路 certify、整行恒空白且重进不恢
/// 复（0.9.88 真机定罪）；空白在作业内重拍（绘
/// 制等待递增、至多 3 次），终败 reason=blank
/// 落红色原码——ready ⟹ 有墨，构造保证。
/// 捕获层二修（fix_math_capture_device）：
/// 0.9.90 真机三跑同指纹——诚实层活（空白检
/// 出/重试/终败带 reason），但新承载（窗底层
/// alpha 0）下 fresh 捕获零 ready、快照恒无
/// 墨。整机制再修三件：① 承载改挂根视图图层
/// 树底层 + alpha 恒 1（与可见内容同一合成
/// 树、被应用内容整幅覆住；两旧形态不在可见
/// 合成树内、WebKit 不产绘制帧为 inferred 主
/// 因，探针三格真机分判）；② 单次尝试内捕获
/// 面级联（快照原矩形 → 快照整幅裁切 →
/// drawHierarchy），每面过双口径墨门（绘制
/// 口径 + 原始字节直读口径，分歧记
/// inkdiverge 行——计数器假阴性与图空白从此
/// 分形）；③ 承载事实/脱树补挂记行 + 专设探
/// 针 MathCaptureProbe（场景 math_capture_
/// probe 驱动，三承载 × 三面逐格账面）。
/// 失败 = FFI 空串或量测/快照失败 → 调用方回
/// 退红色原码（.math-source）。
/// 判读面（fix_math_render_chain）：请求/就绪/
/// 失败逐键记行（MATH inline queued/ready/
/// failed reason=*），在飞作业带 6s 看门狗
/// （timeout 记行 + 强制失败收口，防回调丢失
/// 的静默停滞）；peek 为无副作用读态面，供
/// 行面/场景判读「未请求/在飞/终态」。
/// S13 附着点：公式预热 guard 步名 OpsStep
/// .mathPreheat 已登记——现无预热调用（entry 懒
/// 加载、webview 首用才建）；将来新增预热必须先
/// 查 OpsDirectives.cached().isDisabled(该步名)。
final class MathImageStore: NSObject, ObservableObject,
    WKNavigationDelegate {
    static let shared = MathImageStore()

    enum Entry {
        case ready(UIImage, descent: CGFloat)
        case failed
        case pending
    }

    @Published private(set) var version = 0
    private var entries: [String: Entry] = [:]
    private var queue: [(key: String, tex: String,
                         size: CGFloat, dark: Bool)] = []
    private var busy = false
    private var webView: WKWebView?
    private var currentKey: String?
    private var currentTex: String?
    /// 在飞作业看门狗（fix_math_render_chain）：
    /// 导航回调/量测/快照任一环丢失回调时旧形
    /// 态 busy 永置、队列永堵、公式恒占位且无
    /// 任何记行（静默停滞）。看门狗到点强制收
    /// 口为失败终态 + 记行，停滞从不可见变可
    /// 判读；成功路在 finishCurrent 内取消，行
    /// 为逐值不变。
    private var jobWatchdog: DispatchWorkItem?

    /// 缓存键单源（entry/peek 共用）：(字号×2,
    /// 明暗, tex)。
    static func cacheKey(tex: String,
                         fontSize: CGFloat,
                         dark: Bool) -> String {
        "\(Int(fontSize * 2))|\(dark ? 1 : 0)|\(tex)"
    }

    func entry(tex: String, fontSize: CGFloat) -> Entry {
        let dark = UITraitCollection.current
            .userInterfaceStyle == .dark
        let key = Self.cacheKey(tex: tex,
                                fontSize: fontSize,
                                dark: dark)
        if let e = entries[key] { return e }
        if currentKey != key
            && !queue.contains(where: { $0.key == key }) {
            queue.append((key: key, tex: tex,
                          size: fontSize, dark: dark))
            // 请求记行（fix_math_render_chain）：
            // 每键每进程恰一行（入队分支唯一），
            // 与 ready/failed 行成链判读。
            DiagLog.shared.log(.info,
                "MATH inline queued '\(tex)'")
            pump()
        }
        return .pending
    }

    /// 无副作用判读（fix_math_render_chain）：
    /// 只读缓存/在飞态，绝不入队——行面 math
    /// 状态与场景据此读态而不改态（读态若触
    /// 发请求会掩盖「预览从未请求」这一断点
    /// 形态）。未请求过回 nil。
    func peek(tex: String, fontSize: CGFloat)
        -> Entry? {
        let dark = UITraitCollection.current
            .userInterfaceStyle == .dark
        let key = Self.cacheKey(tex: tex,
                                fontSize: fontSize,
                                dark: dark)
        if let e = entries[key] { return e }
        if currentKey == key
            || queue.contains(where: { $0.key == key }) {
            return .pending
        }
        return nil
    }

    private func pump() {
        guard !busy, !queue.isEmpty else { return }
        let job = queue.removeFirst()
        let ml = renderMathml(tex: job.tex, display: false)
        guard !ml.isEmpty else {
            entries[job.key] = .failed
            DiagLog.shared.log(.warn,
                "MATH inline failed '\(job.tex)' "
                + "reason=ffi")
            version += 1
            pump()
            return
        }
        busy = true
        currentKey = job.key
        currentTex = job.tex
        let wv = ensureWebView()
        ensureHosted()
        logHostFactsOnce()
        wv.overrideUserInterfaceStyle = job.dark
            ? .dark : .light
        wv.loadHTMLString(Self.html(ml, size: job.size),
                          baseURL: nil)
        // 看门狗：6s 未收口 = 某环回调丢失，强
        // 制失败收口（见 jobWatchdog 头注）。
        let wd = DispatchWorkItem { [weak self] in
            guard let self, self.busy,
                  self.currentKey == job.key else {
                return
            }
            DiagLog.shared.log(.warn,
                "MATH inline timeout '\(job.tex)'")
            self.finishCurrent(nil, reason: "timeout")
        }
        jobWatchdog = wd
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 6, execute: wd)
    }

    private func ensureWebView() -> WKWebView {
        if let wv = webView { return wv }
        let wv = WKWebView(frame: CGRect(
            x: 0, y: 0, width: 900, height: 300))
        wv.isOpaque = false
        wv.backgroundColor = .clear
        wv.scrollView.isScrollEnabled = false
        wv.navigationDelegate = self
        wv.isUserInteractionEnabled = false
        // 承载入树（fix_math_capture_device）：
        // 挂关键窗口根视图底层、alpha 恒 1、禁
        // 交互——与可见内容同一图层树（块公式
        // 的可见 webview 同树、真机 proven 能
        // 绘），被应用内容整幅覆住、视觉与命中
        // 均无感。两旧形态（离屏 -4000 / 窗底
        // 层 alpha 0）真机均产不出墨：不在可见
        // 合成树内的 WKWebView 不产出绘制帧
        // （inferred 主因、探针分判）。
        Self.hostInViewTree(wv)
        webView = wv
        return wv
    }

    static func keyWindow() -> UIWindow? {
        let scenes = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
        return scenes.flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })
            ?? scenes.flatMap { $0.windows }.first
    }

    /// 入树单点（产品承载与探针 rootAlpha1 格
    /// 共用）：根视图缺位（启动极早期）回落窗
    /// 口本体；已在目标宿主则只校 alpha。
    static func hostInViewTree(_ wv: WKWebView) {
        guard let win = keyWindow() else { return }
        let host = win.rootViewController?.view ?? win
        if wv.superview !== host {
            wv.removeFromSuperview()
            host.insertSubview(wv, at: 0)
        }
        wv.alpha = 1
    }

    /// 作业前承载复核：webview 脱树（窗口重建
    /// /根视图更换）即补挂 + 记行——承载脱树
    /// 从静默空白变为可判读事件。
    private func ensureHosted() {
        guard let wv = webView else { return }
        if wv.window == nil {
            DiagLog.shared.log(.warn,
                "MATH host reattach")
            Self.hostInViewTree(wv)
        }
    }

    /// 承载事实记行（每进程一次）：窗口/关键/
    /// alpha/入树深度——真机判读「承载是否真
    /// 在可见合成树」的账面（MATH host 行）。
    private func logHostFactsOnce() {
        guard let wv = webView else { return }
        var depth = 0
        var v: UIView? = wv.superview
        while v != nil {
            depth += 1
            v = v?.superview
        }
        DiagLog.shared.logOnce("math-host-facts",
            .info,
            "MATH host win=\(wv.window != nil ? 1 : 0) "
            + "key=\(wv.window?.isKeyWindow == true ? 1 : 0) "
            + "alpha=\(wv.alpha) depth=\(depth)")
    }

    /// 作业 HTML（探针 MathCaptureProbe 共用
    /// 同一构造——探针与产品同 HTML 才可分判）。
    static func html(_ ml: String,
                     size: CGFloat) -> String {
        """
        <meta name="viewport" content="width=device-width, \
        initial-scale=1">
        <style>
        :root { color-scheme: light dark; }
        body { margin: 0; font-size: \(size)px; }
        math { font-size: 1em; }
        </style>
        <span id="mnstrut" style="display:inline-block; \
        width:0; height:0; vertical-align:baseline"></span>\(ml)
        """
    }

    /// 量测 JS（产品 didFinish 与探针共用单
    /// 源）：math 元素矩形 + strut 基线位。
    static let measureJS = """
        (() => { const m = document.querySelector('math');
        const s = document.getElementById('mnstrut');
        if (!m || !s) return null;
        const r = m.getBoundingClientRect();
        const b = s.getBoundingClientRect();
        return {x: r.x, y: r.y, w: r.width, h: r.height,
                base: b.top - r.top}; })()
        """

    /// 作业收口单点：终态入缓存 + 记行（ready
    /// 记尺寸/下沉/墨迹/捕获面、failed 记
    /// reason）+ 看门狗取消 + version 发布 +
    /// 泵下一件。reason 只在失败时有意义（ffi
    /// 在 pump 内直记、不经本点；measure/nav/
    /// timeout/blank 经本点）。ready 只从
    /// captureSurfaces 的墨迹验证点进入（ink>0
    /// 由该点保证、随行入账）——本点是全仓唯
    /// 一的 ready 写入点（fix_math_display_
    /// link 验证式收口，断言 MD180 锁）。
    private func finishCurrent(_ entry: Entry?,
                               reason: String = "snapshot",
                               ink: Int = 0,
                               via: String = "snap") {
        guard let key = currentKey else { return }
        jobWatchdog?.cancel()
        jobWatchdog = nil
        let tex = currentTex ?? ""
        entries[key] = entry ?? .failed
        switch entry {
        case .ready(let img, let descent):
            DiagLog.shared.log(.info,
                "MATH inline ready '\(tex)' "
                + "\(Int(img.size.width))x"
                + "\(Int(img.size.height)) "
                + "d=\(String(format: "%.1f", descent)) "
                + "ink=\(ink) via=\(via)")
        case .failed, nil:
            DiagLog.shared.log(.warn,
                "MATH inline failed '\(tex)' "
                + "reason=\(reason)")
        case .pending:
            break
        }
        version += 1
        busy = false
        currentKey = nil
        currentTex = nil
        pump()
    }

    /// 验证式捕获（fix_math_display_link）：did-
    /// Finish 只保 DOM 就绪、合成绘制未必落图
    /// ——按次等待递增（0.15/0.4/0.9s，作业看
    /// 门狗 6s 兜底）后捕获并计墨；有墨才经
    /// finishCurrent 入 ready（ink 随行），无墨
    /// 记 blank 行重拍，3 次终败 reason=blank。
    /// 每次尝试内的捕获面级联见 captureSurfaces
    /// （fix_math_capture_device）。
    private func captureAttempt(_ webView: WKWebView,
                                key: String,
                                rect: CGRect,
                                descent: CGFloat,
                                attempt: Int) {
        let waits: [Double] = [0.15, 0.4, 0.9]
        let wait = waits[min(attempt - 1, waits.count - 1)]
        DispatchQueue.main.asyncAfter(
            deadline: .now() + wait) { [weak self] in
            guard let self, self.currentKey == key else {
                return
            }
            self.captureSurfaces(
                webView, key: key, rect: rect,
                descent: descent, attempt: attempt,
                inks: [:])
        }
    }

    /// 捕获面级联（fix_math_capture_device）：
    /// 单次尝试内依次走三面——① 快照原矩形
    /// （snap）② 快照整幅后按像素比裁原矩形
    /// （full：分判矩形坐标口径）③ drawHierarchy
    /// 强制一轮屏幕更新后绘制（draw：与快照的
    /// web 进程回图不同源）——每面过双口径墨
    /// 门，首个有墨面经 finishCurrent 入 ready
    /// （via= 记面名）；三面皆空才计本次 blank
    /// （三面墨量入行——真机分判「哪面有墨」的
    /// 账面），尝试间仍走等待递增。三面中单面
    /// 失败（img=nil/裁切失败）记 -1 续下一面，
    /// 不再整单收口（旧形态 snapshot 失败直终
    /// 败、与空白同形不可分）。
    private func captureSurfaces(
        _ webView: WKWebView, key: String,
        rect: CGRect, descent: CGFloat,
        attempt: Int, inks: [String: Int]) {
        guard currentKey == key else { return }
        var inks = inks
        let tex = currentTex ?? ""
        if inks["snap"] == nil {
            let cfg = WKSnapshotConfiguration()
            cfg.rect = rect
            webView.takeSnapshot(with: cfg) {
                [weak self] img, _ in
                guard let self,
                      self.currentKey == key else {
                    return
                }
                if let img {
                    let v = Self.inkVerdict(img,
                                            tex: tex)
                    if v.ink > 0 {
                        self.finishCurrent(
                            .ready(img,
                                   descent: descent),
                            ink: v.ink, via: "snap")
                        return
                    }
                    inks["snap"] = 0
                } else {
                    inks["snap"] = -1
                }
                self.captureSurfaces(
                    webView, key: key, rect: rect,
                    descent: descent, attempt: attempt,
                    inks: inks)
            }
            return
        }
        if inks["full"] == nil {
            let cfg = WKSnapshotConfiguration()
            cfg.rect = webView.bounds
            webView.takeSnapshot(with: cfg) {
                [weak self] img, _ in
                guard let self,
                      self.currentKey == key else {
                    return
                }
                if let img,
                   let cut = Self.cropToRect(
                       img, rect: rect,
                       viewSize: webView.bounds.size) {
                    let v = Self.inkVerdict(cut,
                                            tex: tex)
                    if v.ink > 0 {
                        self.finishCurrent(
                            .ready(cut,
                                   descent: descent),
                            ink: v.ink, via: "full")
                        return
                    }
                    inks["full"] = 0
                } else {
                    inks["full"] = -1
                }
                self.captureSurfaces(
                    webView, key: key, rect: rect,
                    descent: descent, attempt: attempt,
                    inks: inks)
            }
            return
        }
        if inks["draw"] == nil {
            if let img = Self.drawHierarchyImage(
                webView, rect: rect) {
                let v = Self.inkVerdict(img, tex: tex)
                if v.ink > 0 {
                    finishCurrent(
                        .ready(img, descent: descent),
                        ink: v.ink, via: "draw")
                    return
                }
                inks["draw"] = 0
            } else {
                inks["draw"] = -1
            }
        }
        if attempt < 3 {
            DiagLog.shared.log(.warn,
                "MATH inline blank '\(tex)' "
                + "try=\(attempt) "
                + "snap=\(inks["snap"] ?? -9) "
                + "full=\(inks["full"] ?? -9) "
                + "draw=\(inks["draw"] ?? -9)")
            captureAttempt(
                webView, key: key, rect: rect,
                descent: descent, attempt: attempt + 1)
        } else {
            finishCurrent(nil, reason: "blank")
        }
    }

    /// 整幅快照裁原矩形：像素比 = 整幅图实际
    /// 像素宽 / 视图点宽（设备倍率自动吸收），
    /// 裁后以该比为 scale 包回——image.size
    /// （点）恒 = 原矩形点尺寸，与原矩形快照
    /// 口径守恒（SvgRaster scale 回填同式）。
    static func cropToRect(_ img: UIImage,
                           rect: CGRect,
                           viewSize: CGSize)
        -> UIImage? {
        guard let cg = img.cgImage,
              viewSize.width > 0 else { return nil }
        let ratio = CGFloat(cg.width) / viewSize.width
        let px = CGRect(
            x: rect.origin.x * ratio,
            y: rect.origin.y * ratio,
            width: rect.width * ratio,
            height: rect.height * ratio)
        guard let cut = cg.cropping(to: px) else {
            return nil
        }
        return UIImage(cgImage: cut, scale: ratio,
                       orientation: .up)
    }

    /// drawHierarchy 面：渲染器内强制一轮屏幕
    /// 更新后绘制视图层级，原矩形经负偏移落入
    /// 画布——第三捕获面（与快照面不同源）。
    static func drawHierarchyImage(
        _ webView: WKWebView, rect: CGRect)
        -> UIImage? {
        let fmt = UIGraphicsImageRendererFormat()
        fmt.opaque = false
        let renderer = UIGraphicsImageRenderer(
            size: rect.size, format: fmt)
        return renderer.image { _ in
            webView.drawHierarchy(
                in: CGRect(
                    x: -rect.origin.x,
                    y: -rect.origin.y,
                    width: webView.bounds.width,
                    height: webView.bounds.height),
                afterScreenUpdates: true)
        }
    }

    /// 墨迹计数（主口径）：快照不透明像素数
    /// （alpha>16，预乘 RGBA 末通道，经
    /// CGContext 绘制归一）。ready 的内容证
    /// 明——无墨图不得入 ready（空白呈现从静
    /// 默终态变为重拍/可见失败）；判定取双口
    /// 径 max（inkVerdict），本函数为其一。
    static func inkPixels(_ img: UIImage) -> Int {
        guard let cg = img.cgImage else { return 0 }
        let w = cg.width, h = cg.height
        guard w > 0, h > 0 else { return 0 }
        var px = [UInt8](repeating: 0, count: w * h * 4)
        guard let ctx = CGContext(
            data: &px, width: w, height: h,
            bitsPerComponent: 8, bytesPerRow: w * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue) else {
            return 0
        }
        ctx.draw(cg, in: CGRect(x: 0, y: 0,
                                width: w, height: h))
        var n = 0
        var i = 3
        while i < px.count {
            if px[i] > 16 { n += 1 }
            i += 4
        }
        return n
    }

    /// alpha 平面直读（第二口径的底座）：直读
    /// CGImage 数据供给字节、按 alphaInfo 定
    /// alpha 偏移、按 bytesPerRow 步进——不行
    /// CGContext 绘制，与主口径实现独立。格
    /// 式不适用（无 alpha 通道/非 4 字节像素）
    /// 回 nil。
    static func alphaPlane(_ cg: CGImage)
        -> (w: Int, h: Int, px: [UInt8])? {
        guard let data = cg.dataProvider?.data,
              let ptr = CFDataGetBytePtr(data) else {
            return nil
        }
        let w = cg.width, h = cg.height
        guard w > 0, h > 0 else { return nil }
        let off: Int
        switch cg.alphaInfo {
        case .premultipliedLast, .last:
            off = 3
        case .premultipliedFirst, .first:
            off = 0
        default:
            return nil
        }
        let bpp = cg.bitsPerPixel / 8
        guard bpp == 4 else { return nil }
        let bpr = cg.bytesPerRow
        var px = [UInt8](repeating: 0, count: w * h)
        for y in 0..<h {
            let base = y * bpr
            for x in 0..<w {
                px[y * w + x] = ptr[base + x * bpp + off]
            }
        }
        return (w, h, px)
    }

    /// 墨迹计数（第二口径）：alpha 平面直读
    /// 版，与主口径在同一图上分判「图真空白
    /// vs 计数器假阴性」。格式不适用回 -1。
    static func inkPixelsRaw(_ img: UIImage) -> Int {
        guard let cg = img.cgImage,
              let plane = alphaPlane(cg) else {
            return -1
        }
        return plane.px.reduce(0) {
            $0 + ($1 > 16 ? 1 : 0)
        }
    }

    /// 双口径判定：门取两口径 max（任一见墨
    /// 即非空白——空白的定义 = 两口径同零）；
    /// 零/非零分歧记 inkdiverge 行（计数器假
    /// 阴性从此有行可判、不再与图空白同形）。
    /// raw=-1（格式不适用）时以主口径为准、
    /// 不记分歧。
    static func inkVerdict(_ img: UIImage,
                           tex: String)
        -> (ink: Int, raw: Int) {
        let a = inkPixels(img)
        let b = inkPixelsRaw(img)
        if b >= 0 && (a == 0) != (b == 0) {
            DiagLog.shared.log(.warn,
                "MATH inline inkdiverge '\(tex)' "
                + "ctx=\(a) raw=\(b)")
        }
        return (max(a, b >= 0 ? b : 0), b)
    }

    func webView(_ webView: WKWebView,
                 didFinish navigation: WKNavigation!) {
        guard let key = currentKey else { return }
        webView.evaluateJavaScript(Self.measureJS) {
            [weak self] res, _ in
            guard let self, self.currentKey == key else {
                return
            }
            func num(_ d: [String: Any], _ k: String)
                -> CGFloat? {
                (d[k] as? NSNumber).map {
                    CGFloat($0.doubleValue)
                }
            }
            guard let d = res as? [String: Any],
                  let x = num(d, "x"), let y = num(d, "y"),
                  let w = num(d, "w"), let h = num(d, "h"),
                  let base = num(d, "base"),
                  w > 0, h > 0 else {
                self.finishCurrent(nil, reason: "measure")
                return
            }
            let descent = min(max(h - base, 0), h)
            self.captureAttempt(
                webView, key: key,
                rect: CGRect(x: x, y: y, width: w,
                             height: h),
                descent: descent, attempt: 1)
        }
    }

    func webView(_ webView: WKWebView,
                 didFail navigation: WKNavigation!,
                 withError error: Error) {
        finishCurrent(nil, reason: "nav")
    }

    func webView(_ webView: WKWebView,
                 didFailProvisionalNavigation
                     navigation: WKNavigation!,
                 withError error: Error) {
        finishCurrent(nil, reason: "nav")
    }
}

/// 公式捕获真机探针（fix_math_capture_device）：
/// 场景 math_capture_probe 驱动，与产品库隔离
/// （独立 webview、用后离树）。同 tex 逐格跑：
/// 生产格（MathImageStore.entry 本体、场景语
/// 境内的生产路）+ 三种承载形态（winAlpha0 =
/// 0.9.90 产品形态：窗底层 alpha 0；rootAlpha1
/// = 本线新形态：根视图底层 alpha 1；topAlpha1
/// = 可见对照：窗顶层 alpha 1）× 三个捕获面
/// （snap 原矩形 / full 整幅 + 裁切，另记整幅
/// 全图墨量分判矩形口径 / draw drawHierarchy），
/// 每面双口径计数（绘制口径 + 原始字节直读），
/// snap 图另出 ASCII 墨图与 PNG 字节数入 Diag
/// ——「图真空白 vs 计数器假阴性 vs 承载形态
/// vs 捕获面」的分判从推断变真机账面。普通呈
/// 现语境由产品 MATH host/ready 行覆盖（主线
/// 装机后开任意含新公式备忘即同账可读）。
final class MathCaptureProbe: NSObject,
    WKNavigationDelegate {
    struct CellResult {
        var host: String = ""
        var snap: Int = -9
        var full: Int = -9
        var draw: Int = -9
    }
    struct Summary {
        var tex: String = ""
        var prodReady: Bool = false
        var prodInk: Int = 0
        var cells: [CellResult] = []
        var anyInk: Bool {
            cells.contains {
                $0.snap > 0 || $0.full > 0
                    || $0.draw > 0
            }
        }
    }

    private static var active: MathCaptureProbe?
    private var tex = ""
    private var size: CGFloat = 17
    private var done: ((Summary) -> Void)?
    private var summary = Summary()
    private var cellIndex = 0
    private var cellWV: WKWebView?
    private var cellRect = CGRect.zero
    private var cellSnapImg: UIImage?
    private var cellInks: [String: Int] = [:]

    private static let hosts: [(String, Int)] = [
        ("winAlpha0", 0), ("rootAlpha1", 1),
        ("topAlpha1", 2),
    ]

    static func run(tex: String, size: CGFloat,
                    done: @escaping (Summary) -> Void) {
        DispatchQueue.main.async {
            let p = MathCaptureProbe()
            p.tex = tex
            p.size = size
            p.done = done
            p.summary.tex = tex
            active = p
            p.runProductionCell()
        }
    }

    // 生产格：store 本体请求 + peek 终态轮询
    // （≤8s，链看门狗 6s 为其内界）。
    private func runProductionCell() {
        let store = MathImageStore.shared
        func stateName(_ e: MathImageStore.Entry?)
            -> String {
            switch e {
            case .ready: return "ready"
            case .failed: return "failed"
            case .pending: return "pending"
            case nil: return "nil"
            }
        }
        let pre = stateName(store.peek(
            tex: tex, fontSize: size))
        _ = store.entry(tex: tex, fontSize: size)
        var waited = 0.0
        func poll() {
            switch store.peek(tex: tex,
                              fontSize: size) {
            case .ready(let img, _):
                summary.prodReady = true
                summary.prodInk =
                    MathImageStore.inkPixels(img)
                DiagLog.shared.log(.info,
                    "MATH probe prod tex='\(tex)' "
                    + "pre=\(pre) "
                    + "end=ready "
                    + "ink=\(summary.prodInk)")
                runCell()
            case .failed:
                DiagLog.shared.log(.warn,
                    "MATH probe prod tex='\(tex)' "
                    + "pre=\(pre) end=failed")
                runCell()
            default:
                waited += 0.25
                if waited >= 8 {
                    DiagLog.shared.log(.warn,
                        "MATH probe prod "
                        + "tex='\(tex)' pre=\(pre) "
                        + "end=pending-timeout")
                    runCell()
                } else {
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.25) {
                        poll()
                    }
                }
            }
        }
        poll()
    }

    // 因子格：逐承载形态建独立 webview、同
    // HTML 同 tex 载入、量测后等待 0.4s（产
    // 品等待梯中值）再逐面捕获。
    private func runCell() {
        guard cellIndex < Self.hosts.count else {
            finishProbe()
            return
        }
        let (name, form) = Self.hosts[cellIndex]
        summary.cells.append(
            CellResult(host: name))
        cellInks = [:]
        cellSnapImg = nil
        let ml = renderMathml(tex: tex, display: false)
        guard !ml.isEmpty else {
            DiagLog.shared.log(.warn,
                "MATH probe cell host=\(name) "
                + "ffi-empty")
            cellIndex += 1
            runCell()
            return
        }
        // 探针 webview 以 cellView 命名分域：
        // winAlpha0 格故意复刻 0.9.90 产品形
        // 态（alpha 归零），与产品承载的 alpha
        // 纪律（MC182-2 锁：产品变量的 alpha
        // 归零赋值零残留）互不相扰。
        let cellView = WKWebView(frame: CGRect(
            x: 0, y: 0, width: 900, height: 300))
        cellView.isOpaque = false
        cellView.backgroundColor = .clear
        cellView.scrollView.isScrollEnabled = false
        cellView.navigationDelegate = self
        cellView.isUserInteractionEnabled = false
        switch form {
        case 0:
            cellView.alpha = 0
            MathImageStore.keyWindow()?
                .insertSubview(cellView, at: 0)
        case 1:
            MathImageStore.hostInViewTree(cellView)
        default:
            cellView.alpha = 1
            MathImageStore.keyWindow()?
                .addSubview(cellView)
        }
        cellWV = cellView
        cellView.loadHTMLString(
            MathImageStore.html(ml, size: size),
            baseURL: nil)
    }

    func webView(_ webView: WKWebView,
                 didFinish navigation: WKNavigation!) {
        guard webView === cellWV else { return }
        webView.evaluateJavaScript(
            MathImageStore.measureJS) {
            [weak self] res, _ in
            guard let self,
                  self.cellWV === webView else {
                return
            }
            func num(_ d: [String: Any], _ k: String)
                -> CGFloat? {
                (d[k] as? NSNumber).map {
                    CGFloat($0.doubleValue)
                }
            }
            guard let d = res as? [String: Any],
                  let x = num(d, "x"),
                  let y = num(d, "y"),
                  let w = num(d, "w"),
                  let h = num(d, "h"), w > 0, h > 0
            else {
                self.logCellLine(note: "measure-fail")
                self.nextCell()
                return
            }
            self.cellRect = CGRect(
                x: x, y: y, width: w, height: h)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.4) {
                [weak self] in
                guard let self,
                      self.cellWV === webView else {
                    return
                }
                self.cellSnapRect()
            }
        }
    }

    func webView(_ webView: WKWebView,
                 didFail navigation: WKNavigation!,
                 withError error: Error) {
        guard webView === cellWV else { return }
        logCellLine(note: "nav-fail")
        nextCell()
    }

    private func cellSnapRect() {
        guard let wv = cellWV else { return }
        let cfg = WKSnapshotConfiguration()
        cfg.rect = cellRect
        wv.takeSnapshot(with: cfg) {
            [weak self] img, _ in
            guard let self, self.cellWV === wv else {
                return
            }
            if let img {
                self.cellSnapImg = img
                self.cellInks["snap"] =
                    MathImageStore.inkPixels(img)
                self.cellInks["raw"] =
                    MathImageStore.inkPixelsRaw(img)
            } else {
                self.cellInks["snap"] = -1
                self.cellInks["raw"] = -1
            }
            self.cellSnapFull()
        }
    }

    private func cellSnapFull() {
        guard let wv = cellWV else { return }
        let cfg = WKSnapshotConfiguration()
        cfg.rect = wv.bounds
        wv.takeSnapshot(with: cfg) {
            [weak self] img, _ in
            guard let self, self.cellWV === wv else {
                return
            }
            if let img {
                self.cellInks["fullall"] =
                    MathImageStore.inkPixels(img)
                if let cut = MathImageStore
                    .cropToRect(
                        img, rect: self.cellRect,
                        viewSize: wv.bounds.size) {
                    self.cellInks["full"] =
                        MathImageStore.inkPixels(cut)
                } else {
                    self.cellInks["full"] = -1
                }
            } else {
                self.cellInks["fullall"] = -1
                self.cellInks["full"] = -1
            }
            self.cellDraw()
        }
    }

    private func cellDraw() {
        guard let wv = cellWV else { return }
        if let img = MathImageStore
            .drawHierarchyImage(wv, rect: cellRect) {
            cellInks["draw"] =
                MathImageStore.inkPixels(img)
        } else {
            cellInks["draw"] = -1
        }
        logCellLine(note: "")
        nextCell()
    }

    private func logCellLine(note: String) {
        let (name, _) = Self.hosts[cellIndex]
        let png = cellSnapImg?.pngData()?.count ?? -1
        let px = cellSnapImg.map {
            "\($0.cgImage?.width ?? 0)x"
                + "\($0.cgImage?.height ?? 0)"
        } ?? "-"
        DiagLog.shared.log(.info,
            "MATH probe cell host=\(name) "
            + "snap=\(cellInks["snap"] ?? -9) "
            + "raw=\(cellInks["raw"] ?? -9) "
            + "full=\(cellInks["full"] ?? -9) "
            + "fullall=\(cellInks["fullall"] ?? -9) "
            + "draw=\(cellInks["draw"] ?? -9) "
            + "png=\(png) px=\(px) \(note)")
        if let img = cellSnapImg {
            for row in Self.alphaMap(img) {
                DiagLog.shared.log(.info,
                    "MATH probe map \(name) |\(row)|")
            }
        }
        if !summary.cells.isEmpty {
            let i = summary.cells.count - 1
            summary.cells[i].snap =
                cellInks["snap"] ?? -9
            summary.cells[i].full =
                cellInks["full"] ?? -9
            summary.cells[i].draw =
                cellInks["draw"] ?? -9
        }
    }

    private func nextCell() {
        cellWV?.removeFromSuperview()
        cellWV = nil
        cellIndex += 1
        runCell()
    }

    private func finishProbe() {
        DiagLog.shared.log(.info,
            "MATH probe done tex='\(tex)' "
            + "prod=\(summary.prodReady ? 1 : 0) "
            + "any=\(summary.anyInk ? 1 : 0)")
        let d = done
        done = nil
        Self.active = nil
        d?(summary)
    }

    /// ASCII 墨图：alpha 平面分块（列 ≤36、
    /// 行按字形宽高比折半），块内任一 alpha
    /// >16 记 #——桥读 Diag 即可人眼核字形在
    /// 不在（导出的「人工核看」面）。
    static func alphaMap(_ img: UIImage) -> [String] {
        guard let cg = img.cgImage,
              let plane = MathImageStore
                .alphaPlane(cg) else {
            return []
        }
        let cols = min(plane.w, 36)
        guard cols > 0, plane.h > 0 else { return [] }
        let rows = max(1, min(10, Int(
            Double(cols) * Double(plane.h)
                / Double(plane.w) / 2.0)))
        var out: [String] = []
        for r in 0..<rows {
            var line = ""
            let y0 = r * plane.h / rows
            let y1 = max(y0 + 1,
                         (r + 1) * plane.h / rows)
            for c in 0..<cols {
                let x0 = c * plane.w / cols
                let x1 = max(x0 + 1,
                             (c + 1) * plane.w / cols)
                var hit = false
                outer: for y in y0..<min(y1, plane.h) {
                    for x in x0..<min(x1, plane.w) {
                        if plane.px[y * plane.w + x]
                            > 16 {
                            hit = true
                            break outer
                        }
                    }
                }
                line += hit ? "#" : "."
            }
            out.append(line)
        }
        return out
    }
}

/// 块级公式：core render_mathml 过 FFI 出 MathML，
/// WKWebView 渲染（透明底、随明暗配色、高度回读）；
/// 渲染失败（空串）回退红色源码（Web .math-source
/// 失败态语义）。
final class MathHeightBox: ObservableObject {
    @Published var height: CGFloat = 28
}

struct MdMathView: View {
    var tex: String
    @StateObject private var box = MathHeightBox()
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14

    var body: some View {
        let ml = renderMathml(tex: tex, display: true)
        if ml.isEmpty {
            Text(tex)
                .font(.system(size: f14, design: .monospaced))
                .foregroundStyle(T.mathFail)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 6)
        } else {
            MathWebView(mathml: ml, box: box)
                .frame(height: box.height)
                .frame(maxWidth: .infinity)
        }
    }
}

private struct MathWebView: UIViewRepresentable {
    var mathml: String
    var box: MathHeightBox

    final class Coordinator: NSObject, WKNavigationDelegate {
        var box: MathHeightBox
        init(_ b: MathHeightBox) { box = b }
        func webView(_ webView: WKWebView,
                     didFinish navigation: WKNavigation!) {
            webView.evaluateJavaScript(
                "document.body.scrollHeight") { r, _ in
                if let h = r as? CGFloat, h > 0 {
                    DispatchQueue.main.async {
                        if abs(self.box.height - (h + 4)) > 0.5 {
                            self.box.height = h + 4
                        }
                    }
                }
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(box)
    }

    func makeUIView(context: Context) -> WKWebView {
        let wv = WKWebView()
        wv.isOpaque = false
        wv.backgroundColor = .clear
        // 横滚开（Web .math-block overflow-x auto）：
        // 长公式可达；纵向由高度回读恰容、不滚。此
        // 前禁滚动把长公式截断不可达（二轮 E6）。
        wv.scrollView.isScrollEnabled = true
        wv.scrollView.showsHorizontalScrollIndicator = false
        wv.scrollView.showsVerticalScrollIndicator = false
        wv.navigationDelegate = context.coordinator
        wv.loadHTMLString(html, baseURL: nil)
        return wv
    }

    func updateUIView(_ wv: WKWebView, context: Context) {}

    private var html: String {
        """
        <meta name="viewport" content="width=device-width, \
        initial-scale=1">
        <style>
        :root { color-scheme: light dark; }
        body { margin: 0; font-size: 16px; }
        .mnwrap { width: max-content; min-width: 100%; \
        margin: 0 auto; padding: 2px 0; \
        box-sizing: border-box; text-align: center; }
        math { font-size: 1em; }
        </style>
        <div class="mnwrap">\(mathml)</div>
        """
    }
}

/// MD 源段落的预览面：整块点按回源码编辑。
struct MdPreviewView: View {
    @ObservedObject var editor: EditorModel
    var block: BlockState
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .callout)
    private var f16: CGFloat = 16

    /// 标题块的额外顶距（#46，J2-M07 补满）：标题
    /// margin-top 1.25em 按各级字号（28/23/20/17）
    /// 折净距 35/28.75/25/21.25，段下距 0.65em=10.4
    /// 被其压过；预览统一 spacing 10 之上按级补差
    /// 25/18.75/15/11.25（首块不补）。
    private func headingExtraTop(_ raw: Any, _ idx: Int)
        -> CGFloat {
        guard idx > 0, let d = raw as? [String: Any],
              let hv = d["Heading"] as? [String: Any]
        else { return 0 }
        let level = hv["level"] as? Int ?? 2
        return level <= 1 ? 25 : level == 2 ? 18.75
            : level == 3 ? 15 : level == 4 ? 11.25 : 7
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if editor.mdBlocks(for: block).isEmpty {
                // 解析为空（如全文是未被引用的定义行）：
                // 原文兜底呈现，避免空白块被误认内容
                // 丢失（审计 D-R1；Web 有原文兜底）。
                Text(block.text)
                    .font(FontFactory.font(size: f16, weight: .regular))
                    .foregroundStyle(T.textMain)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
            }
            ForEach(Array(editor.mdBlocks(for: block)
                .enumerated()), id: \.offset) { idx, raw in
                MdBlockView(raw: raw, block: block,
                            library: editor.library,
                            topLevel: true)
                    .padding(.top,
                             headingExtraTop(raw, idx))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture { editor.beginMdEdit(block) }
    }
}

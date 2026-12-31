// MD 渲染族（B8 拆分迁出）：MdRender+MdImageView+
// MdTextGroupView+MdSegsView+MdBlockView+
// MdCalloutView+MdPreviewView。公式成像族在
// MomentMathStore/Views/Engine/SvgRaster。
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
        // 三替身判定（core::substitute 经 FFI 单源）：
        // 首段 Strong 短领起 + 次段文本分隔 = run-in。
        var runinLead = false
        if segs.count >= 2,
           let d0 = segs[0] as? [String: Any],
           let strong = d0["Strong"] as? [Any],
           let d1 = segs[1] as? [String: Any],
           let next = d1["Text"] as? String {
            let lead = runs(strong).map {
                $0["text"] as? String ?? ""
            }.joined()
            runinLead = isRuninLeadText(lead: lead,
                                        next: next)
        }
        for (segIdx, s) in segs.enumerated() {
            guard let d = s as? [String: Any],
                  let k = d.keys.first, let v = d[k]
            else { continue }
            switch k {
            case "Text": push(v as? String ?? "")
            case "Code":
                let codeText = v as? String ?? ""
                push(codeText,
                     isKvChip(text: codeText)
                        ? ["code": true, "kvChip": true]
                        : ["code": true])
            case "Strong":
                if segIdx == 0 && runinLead {
                    for r in runs(v as? [Any] ?? []) {
                        var r = r
                        r["bold"] = true
                        r["runin"] = true
                        out.append(r)
                    }
                } else {
                    styled(v, key: "bold")
                }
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
                // 正文 [^n]（P1 双端对齐）：Web 是
                // <sup class="footnote-ref"><a href="#fn-x">
                // 的可点锚点，iOS 旧形态只有上标数字。
                // 现走恒有的链接通道（mnfn: + ref_id，
                // 与 wiki: 同构），点按由承载交
                // MdAnchorRegistry 滚到定义块；def id
                // 随 run 带出供查锚点。
                let lv = v as? [String: Any] ?? [:]
                let refId = lv["ref_id"] as? String ?? ""
                push("\(lv["number"] as? Int ?? 0)",
                     ["sup": true,
                      "_link": "mnfn:"
                          + (refId.isEmpty
                             ? (lv["id"] as? String ?? "")
                             : refId),
                      "footRef": refId,
                      "footDef": lv["id"] as? String ?? ""])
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
    /// lineHeightFactor 非 nil 时行高按 CSS 口径
    /// 恒 factor×字号（minimumLineHeight 兑现，
    /// 表格令牌 T.mdTableLineHeight 消费）：覆盖
    /// withRhythm 的倍数乘自然行高——同名 1.75
    /// 两口径不等值（自然行高 ≈1.19×字号，乘出
    /// 等效 ≈2.09），表格行高须与 Web 逐值同。
    /// 只设 minimum 不设 maximum：行内公式附件
    /// 等高内容仍可撑高行盒，与 Web line-height
    /// 的 strut 语义同构。
    static func attributed(_ segs: [Any], base: UIFont,
                           block: BlockState, dark: Bool,
                           baseColor: UIColor = T.textMainUI,
                           lineHeightFactor: CGFloat? = nil,
                           textAlignment: NSTextAlignment
                               = .natural,
                           textWidth: CGFloat = 0)
        -> NSAttributedString {
        // 基准色随串构建（fix_dark_mode_full）：与
        // 承载 MdTextGroupView 的 textColor 同值同
        // 喂——textColor 通道不达 attributedText
        // 渲染（见 Marks.attributed 头注），串内显
        // 式前景才是真源。表格头调用点传
        // quoteTextUI 与其视图面同账。
        let m = NSMutableAttributedString(
            attributedString: Marks.withRhythm(
                Marks.attributed(runs: runs(segs),
                                 base: base, dark: dark,
                                 baseColor: baseColor,
                                 // 文宽：调用面显式给（表
                                 // 格 cell/承载提案）优先，
                                 // 余认行宽量测。
                                 textWidth: textWidth > 0
                                     ? textWidth
                                     : block.rowW),
                block: block))
        if (lineHeightFactor != nil
            || textAlignment != .natural),
           m.length > 0 {
            let ps = NSMutableParagraphStyle()
            if let lineHeightFactor {
                ps.minimumLineHeight = base.pointSize
                    * lineHeightFactor
            }
            ps.alignment = textAlignment
            m.addAttribute(
                .paragraphStyle, value: ps,
                range: NSRange(location: 0,
                               length: m.length))
        }
        // 正文 hashtag 蓝字（④根治）：预览面旧形
        // 态只走 Marks 标记管线、字面派生族缺席
        // ——MD 段内 #标签 渲染与正文同色同字重
        // （模拟器实测），普通段经 InlineDerive.
        // build 涂装而预览段不涂、两面分叉。现同
        // 读 HashtagTagPaint 单点（资格守卫排除
        // 代码/链接段，Web .mn-tag-text 同口径）；
        // 显示层属性、数据零侵入。
        if block.type != "codeBlock" {
            let n = HashtagTagPaint.apply(
                to: m, baseColor: baseColor)
            if n > 0 {
                // 预览涂装达位记行（与 EDIT hash-
                // tag preview-kind 成链：改判行在
                // 而本行缺失 = 预览呈现未达涂装
                // 面）。同块只记一次（body 重演
                // 热路径防刷账）。
                DiagLog.shared.logOnce(
                    "hashtag-preview-paint-"
                    + block.id, .info,
                    "EDIT hashtag preview-paint "
                    + "\(block.id) n=\(n) src=md-view")
            }
        }
        return m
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
    /// 链接打开单点（P2 协议白名单，2026-12-07）：
    /// Web 对每个 href 过 core::safe_http_url（blocks.rs
    /// 六处消费），原生此前把 URL 直交 openURL——两端
    /// 协议面不等价（javascript:/data:/file: 在 Web 被
    /// 置空、在 iOS 仍进 open）。现经 FFI 同源判定
    /// （safeHttpUrl 单源直出、不另写第二份规则），空
    /// 串即拦下并留一行诊断。
    static func openLink(_ url: URL,
                         via open: OpenURLAction) {
        let s = safeHttpUrl(url: url.absoluteString)
        guard !s.isEmpty, let u = URL(string: s) else {
            DiagLog.shared.log(.info,
                "MD link blocked scheme="
                + (url.scheme ?? "- src=md-view"))
            return
        }
        open(u)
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
/// 宿主滚动面定位（P1 双端对齐 2026-12-07）：沿
/// superview 链找外层 UIScrollView。UITextView 自身
/// 是 UIScrollView 子类（承载恒 isScrollEnabled =
/// false），必须按类型排除，否则会拿到文本视图自身、
/// 滚动无效果。本工具同时服务自检驱动的程序化滚动
/// （UITestScrollAnchor 复用同一条链，此前各写一份）。
enum HostScroll {
    static func view(from v: UIView?) -> UIScrollView? {
        var cur = v?.superview
        while let c = cur {
            if let sv = c as? UIScrollView,
               !(c is UITextView) {
                return sv
            }
            cur = c.superview
        }
        return nil
    }
    /// 把 window 坐标矩形滚入视口顶部（Web 锚点跳转
    /// 语义：目标落顶部、留 12pt 呼吸距）；越界钳在
    /// 内容区间内。
    static func reveal(windowRect: CGRect, from host: UIView,
                       inset: CGFloat = 12) {
        guard let sv = view(from: host) else { return }
        let local = sv.convert(windowRect, from: nil)
        let want = local.minY + sv.contentOffset.y - inset
        let lo = -sv.adjustedContentInset.top
        let hi = max(lo, sv.contentSize.height
            - sv.bounds.height
            + sv.adjustedContentInset.bottom)
        sv.setContentOffset(
            CGPoint(x: sv.contentOffset.x,
                    y: min(max(want, lo), hi)),
            animated: true)
    }
}
/// MD 脚注锚点表（P1 双端对齐）：Web 的 `<a href="#fn-x">`
/// 与 `<a href="#fn-x-ref-1">` 是浏览器原生锚点，iOS
/// 无此机制——正文点按与回链点按各需一条落点：
///  · 定义侧：脚注 li 的 window frame（SwiftUI 登记，
///    与公式 store 无关，随渲染树存在）；
///  · 引用侧：ref_id → 活承载（弱引用），承载在串内
///    按 footRefKey 反查字符区间、经 TextKit 折算
///    行矩形，做到字符级落点（与 Web 锚点同精度，
///    不退化为块级近似）。
/// 生命周期由 MdTextGroupView 的 make/update/dismantle
/// 驱动，与 MdDisplayRegistry 同模式、不新挂钩子。
final class MdAnchorRegistry {
    static let shared = MdAnchorRegistry()
    private struct Host {
        weak var tv: UITextView?
        var blockId: String?
    }
    /// 定义 id（fn-x）→ 定义宿主视图（弱
    /// 引用，A 案删逐帧几何回调，滚到时
    /// 现 convert 窗坐标）。
    private final class WeakView {
        weak var view: UIView?
        init(_ v: UIView) { view = v }
    }
    private var defHosts: [String: WeakView] = [:]
    /// ref id（fn-x-ref-1）→ 活承载。
    private var hosts: [String: Host] = [:]
    /// ref id → 定义 id（同串属性反查缓存）。
    private var refDef: [String: String] = [:]
    /// 承载 → 其串内 ref id 集（解绑用）。
    private var owned: [ObjectIdentifier: [String]] = [:]
    /// 脚注定义 li 几何登记（MdBlockView 的 Footnotes
    /// 支每次几何变化调用；window 坐标跨栏唯一）。
    func setDefHost(_ id: String, _ view: UIView) {
        defHosts[id] = WeakView(view)
    }
    func clearDefFrame(_ id: String) {
        defHosts.removeValue(forKey: id)
    }

    func isBound(_ tv: UITextView) -> Bool {
        owned[ObjectIdentifier(tv)] != nil
    }

    /// 换串后重挂（先解绑旧 ref 集、再扫新串）。
    func rebind(_ tv: UITextView, blockId: String?) {
        unbind(tv)
        bind(tv, blockId: blockId)
    }
    func bind(_ tv: UITextView, blockId: String?) {
        guard let s = tv.attributedText, s.length > 0
        else { return }
        var ids: [String] = []
        s.enumerateAttribute(
            Marks.footRefKey,
            in: NSRange(location: 0, length: s.length),
            options: []) { v, range, _ in
            guard let rid = v as? String, !rid.isEmpty
            else { return }
            ids.append(rid)
            hosts[rid] = Host(tv: tv, blockId: blockId)
            if let def = s.attribute(
                Marks.footDefKey, at: range.location,
                effectiveRange: nil) as? String,
               !def.isEmpty {
                refDef[rid] = def
            }
        }
        if !ids.isEmpty {
            owned[ObjectIdentifier(tv)] = ids
        }
    }

    /// 承载拆除注销：只摘 hosts/owned（承载活体）。
    /// refDef 不摘——ref_id 由 core 按「定义 id + 引用
    /// 计数」生成、全文档唯一且不随承载重建而变，保留
    /// 即稳定映射；若未来出现同 rid 跨块复用，bind 时
    /// 会以新串属性覆盖。
    func unbind(_ tv: UITextView) {
        guard let ids = owned.removeValue(
            forKey: ObjectIdentifier(tv)) else { return }
        for rid in ids {
            if hosts[rid]?.tv === tv {
                hosts.removeValue(forKey: rid)
            }
        }
    }

    /// 正文 [^n] 点按：滚到脚注定义。定义块未上屏
    /// （解析为空/被折叠）时退化为承载所在组顶；
    /// 两种缺件都留一行诊断（带归属块便于定位）。
    func scrollToDef(refId: String) {
        guard let host = hosts[refId],
              let tv = host.tv else { return }
        if let def = refDef[refId],
           let v = defHosts[def]?.view {
            HostScroll.reveal(
                windowRect: v.convert(v.bounds,
                                      to: nil),
                from: tv)
            return
        }
        HostScroll.reveal(
            windowRect: tv.convert(tv.bounds, to: nil),
            from: tv)
        DiagLog.shared.log(.info,
            "MD footref \(refId) def anchor missing block="
            + (host.blockId ?? "- src=md-view"))
    }

    /// 脚注 ↩ 回链：在承载串内按字符区间定位引用点
    /// 本身（字符级，与 Web href="#ref" 同精度）。
    func scrollToRef(refId: String) {
        guard let tv = hosts[refId]?.tv,
              let s = tv.attributedText else {
            DiagLog.shared.log(.info,
                "MD footback \(refId) no carrier src=md-view")
            return
        }
        var hit: NSRange?
        s.enumerateAttribute(
            Marks.footRefKey,
            in: NSRange(location: 0, length: s.length),
            options: []) { v, r, stop in
            if (v as? String) == refId {
                hit = r
                stop.pointee = true
            }
        }
        guard let range = hit else {
            HostScroll.reveal(
                windowRect: tv.convert(tv.bounds, to: nil),
                from: tv)
            DiagLog.shared.log(.info,
                "MD footback \(refId) range missing src=md-view")
            return
        }
        let glyphs = tv.layoutManager.glyphRange(
            forCharacterRange: range,
            actualCharacterRange: nil)
        var rect = tv.layoutManager.boundingRect(
            forGlyphRange: glyphs, in: tv.textContainer)
        rect.origin.x += tv.textContainerInset.left
        rect.origin.y += tv.textContainerInset.top
        HostScroll.reveal(
            windowRect: tv.convert(rect, to: nil), from: tv)
    }
}
/// MD 文本组承载（deepdive_inline_math 定性）：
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
    /// MD 任务项完成态（fix_ios_todo_done_
    /// 20261209）：已勾选文字删除线+muted，
    /// 与真型 todo applyDoneStyle 同单点。
    var done: Bool = false
    var fitWidth: Bool = false // 任务21 收宽传播
    @Environment(\.wikiTap) private var wikiTap
    @Environment(\.openURL) private var openURL // 明暗下行
    @Environment(\.colorScheme) private var colorScheme // 明暗认env
    // 行内公式就绪交付已下沉承载（Coordinator
    // 直订 store，fix_math_display_link）——本
    // 视图不再观察 store，旧 @ObservedObject
    // 观察链退役删除。
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // 空正文（空标题/空列表项/空待办）组集
            // 为空、旧高 0：预览不可见且点按无命中
            // 面、再编辑卡住。占一基字行高，命中与
            // 视觉行同账。
            if groups.isEmpty {
                Color.clear
                    .frame(height: base.lineHeight)
            }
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
                            ? { w in
                                buildGroupAttr(
                                    g.segs,
                                    textWidth: w)
                            }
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
                            // 编辑宿主在位：链接/脚注点按
                            // 由字符回调开面板承接（统一
                            // 面板裁定），不打开/不滚动；
                            // 无宿主纯呈现维持打开/锚点。
                            if editor != nil {
                                return .handled
                            }
                            if url.scheme == "mnfn" {
                                let rid = String(
                                    url.absoluteString
                                        .dropFirst(5))
                                    .removingPercentEncoding
                                    ?? ""
                                MdAnchorRegistry.shared
                                    .scrollToDef(refId: rid)
                                return .handled
                            }
                            MdRender.openLink(url, via: openURL)
                            return .handled
                        }, fitWidth: fitWidth,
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
                            : nil,
                        onCharTap: editor != nil ? { idx in
                            editor?.handleMdPreviewCharTap(
                                block, segs: g.segs,
                                charIdx: idx, attr: builtAttr)
                        } : nil,
                        selectionEditor: editor)
                        .frame(maxWidth: fitWidth ? nil : .infinity,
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
    private func buildGroupAttr(
        _ segs: [Any], textWidth: CGFloat = 0)
        -> NSAttributedString {
        // churn 构造计数桶（308 扩桶）：组串
        // 构建次数+耗时，measure 起臂才计时、
        // 未起臂直通零时间读；输出逐值不变。
        return ScrollPerfBuckets.measure(
            "buildGroupAttr") {
            let attr = NSMutableAttributedString(
                attributedString: MdRender.attributed(
                    segs, base: base, block: block, dark: colorScheme == .dark,
                    textWidth: textWidth))
            InlineDerive.applyDoneStyle(attr, done: done)
            logBuildIfMath(segs, attr: attr)
            return attr
        }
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
                tex: tex, fontSize: base.pointSize, dark: colorScheme == .dark) {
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

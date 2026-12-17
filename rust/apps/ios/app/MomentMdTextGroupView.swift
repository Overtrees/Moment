// MomentMdTextGroupView.swift：MD 文本组承载（自 MomentMdViews.swift 按作用拆出，线 X 体量锁）。
import Combine
import Foundation
import SwiftUI
import UIKit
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
    var fitWidth: Bool = false // 任务21 预览面收宽
    var onMathTap: ((Int) -> Void)? = nil
    /// 组字符点按（预览标记面板）：下标=渲染串
    /// UTF16 位；非 nil 时承载开交互（不可选）。
    var onCharTap: ((Int) -> Void)? = nil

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
            || onCharTap != nil
        tv.attributedText = attr
        context.coordinator.attach(to: tv, parent: self)
        MdDisplayRegistry.shared.sync(
            blockId: displayBlockId,
            token: ObjectIdentifier(tv),
            attach: Self.attachmentCount(attr))
        // 脚注引用锚点（P1 双端对齐）：串内 footRefKey
        // → 本承载，回链点按据此反查字符区间。
        MdAnchorRegistry.shared.bind(
            tv, blockId: displayBlockId)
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
            || onCharTap != nil
        // 换串即重挂脚注锚点（新串可能带新 ref；
        // 未换串且已挂则不重复扫）。
        let changed = Self.swap(tv, to: attr, via: "ui")
        if changed || !MdAnchorRegistry.shared.isBound(tv) {
            MdAnchorRegistry.shared.rebind(
                tv, blockId: displayBlockId)
        }
        MdDisplayRegistry.shared.sync(
            blockId: displayBlockId,
            token: ObjectIdentifier(tv),
            attach: Self.attachmentCount(
                tv.attributedText))
    }
    static func dismantleUIView(_ tv: UITextView,
                                coordinator: Coordinator) {
        coordinator.detach()
        MdAnchorRegistry.shared.unbind(tv)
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
            DiagLog.shared.log(.trace,
                "MD textgroup attach "
                + "\(oldN)->\(newN) via=\(via)")
        }
        tv.attributedText = attr
        return true
    }

    /// 块级整盒点按转文本组同路（线 X 项5）：
    /// 窗点命中活承载（delegate 为本 Coordinator
    /// 的 UITextView，取面积最小者）即委托其
    /// 点按处理单点（字形守卫/公式/字符路由
    /// 全同路）；未命中或守卫未过回 false，块
    /// 级映射继续走子块回落。
    @discardableResult
    static func tapCarrier(atWindowPoint point: CGPoint)
        -> Bool {
        var best: (UITextView, Coordinator)? = nil
        var bestArea = CGFloat.greatestFiniteMagnitude
        func walk(_ v: UIView) {
            if let tv = v as? UITextView,
               let c = tv.delegate as? Coordinator,
               !tv.isHidden, tv.alpha > 0.01 {
                let f = tv.convert(tv.bounds, to: nil)
                if f.contains(point) {
                    let area = f.width * f.height
                    if area < bestArea {
                        bestArea = area
                        best = (tv, c)
                    }
                }
            }
            for s in v.subviews { walk(s) }
        }
        for scene in UIApplication.shared
            .connectedScenes {
            guard let ws = scene as? UIWindowScene
            else { continue }
            for w in ws.windows { walk(w) }
        }
        guard let (tv, c) = best else { return false }
        return c.handleTap(
            pointInTv: tv.convert(point, from: nil))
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
        if fitWidth {
            // 任务21：预览面收至最长行宽+内距。
            let maxW = w.isFinite ? w
                : UIScreen.main.bounds.width - 32
            let rect = attr.boundingRect(
                with: CGSize(width: maxW, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
            return CGSize(width: min(maxW, ceil(rect.width) + 1),
                          height: ceil(rect.height))
        }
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
            if parent.onMathTap != nil || parent.onCharTap != nil {
                guard mathTapRecognizer == nil
                else { return }
                let g = UITapGestureRecognizer(
                    target: self,
                    action: #selector(handleMathTap(_:)))
                g.cancelsTouchesInView =
                    parent.onCharTap != nil
                tv.addGestureRecognizer(g)
                mathTapRecognizer = g
            } else if let g = mathTapRecognizer {
                tv.removeGestureRecognizer(g)
                mathTapRecognizer = nil
            }
        }

        /// 点按落点：字符下标 → mathTapIndex 序号 → 回调；.link 字符不走公式面。
        @objc func handleMathTap(
            _ g: UITapGestureRecognizer) {
            guard let tv = textView else { return }
            _ = handleTap(pointInTv: g.location(in: tv))
        }

        /// 点按处理单点（识别器与块级整盒委托共
        /// 用，线 X 项5）：窗点先转承载坐标再入
        /// 本点；回 true = 已路由（公式/字符回
        /// 调已发），false = 字形守卫未命中/无回
        /// 调面（块级映射继续走子块回落）。
        @discardableResult
        func handleTap(pointInTv point: CGPoint)
            -> Bool {
            guard let tv = textView else { return false }
            var p = point
            p.x -= tv.textContainerInset.left
                - tv.textContainer.lineFragmentPadding
            p.y -= tv.textContainerInset.top
            let idx = tv.layoutManager.characterIndex(
                for: p, in: tv.textContainer,
                fractionOfDistanceBetweenInsertionPoints: nil)
            guard let s = tv.attributedText else { return false }
            guard idx < s.length else { return false }
            // 字形命中守卫（线G）：characterIndex 对空白点钳制最近字符，落点须在行片段外扩 8/6pt 内，防空白误映射进编辑劫持会话。
            var lineRect = tv.layoutManager.lineFragmentUsedRect(forGlyphAt: tv.layoutManager.glyphIndexForCharacter(at: idx), effectiveRange: nil)
            lineRect.origin.x += tv.textContainerInset.left - tv.textContainer.lineFragmentPadding; lineRect.origin.y += tv.textContainerInset.top
            guard lineRect.insetBy(dx: -8, dy: -6).contains(point) else { DiagLog.shared.log(.info, "EDIT md char tap miss idx=\(idx) src=md-view"); return false }
            if let n = s.attribute(
                Marks.mathTapIndexKey, at: idx,
                effectiveRange: nil) as? Int,
               let onMathTap = parent.onMathTap {
                onMathTap(n)
                return true
            } else if let onCharTap = parent.onCharTap {
                onCharTap(idx)
                return true
            }
            // 无字符回调的旧路：链接优先、余回编辑
            // （块级映射接管回落）。
            return false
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

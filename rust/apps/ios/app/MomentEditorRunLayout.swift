// ── 游程布局面（文本层原生化重构 S1/S2）──
// RunCoordinator 的布局扩展：EditorTextView.
// layoutSubviews 钩驱动——
//   · 段帧量测：TextKit 2 行片段并集 → 每段文
//     本矩形（segmentFrames）与行盒等价段盒
//     （segmentBoxes，间距账换算）；
//   · BlockState 量测回写：height/frameMinX/Y/
//     winMinX/Y/rowW/face* 逐块喂入（与 Block-
//     Row 的 GeometryReader 回报同口径、单喂
//     面换为本布局面）；
//   · 缘饰子视图：待办勾选钮（44×44、段盒垂
//     直居中）与提示标题行（段盒顶带内）定位；
//   · 拾起锚注册：成员块逐个向 DragPress-
//     Engine 注册（宿主 = 游程视图、命中帧 =
//     段盒），回调走 EditorModel 拖拽核心单点。

import Foundation
import SwiftUI
import UIKit

extension RunCoordinator {

    /// 装饰上下文刷新（reloadRun 尾段）：段表 +
    /// 列表标记账与 RunMap 同拍更新。
    func refreshDecorContext() {
        let ctx = RunDecorContext()
        ctx.segments = runMap.segments.map {
            ($0.block, $0.range)
        }
        if let host = parent.listHost {
            ctx.isList = true
            ctx.numbered = host.type == "numbered-list"
            ctx.listStart = editor?.listStart(of: host)
                ?? 1
            // 切片序号偏移：标记序号按宿主全项序
            // 计（切片首项在宿主中的下标）。
            if let firstId = runMap.segments
                .first?.block.id {
                ctx.indexOffset = host.itemStates
                    .firstIndex(where: {
                        $0.id == firstId
                    }) ?? 0
            }
        }
        layoutDelegate.context = ctx
    }

    /// 布局主入口（layoutSubviews 钩）：签名未
    /// 变（宽 + 文本哈希）则跳过全量量测（滚动
    /// 期零扰，与 sizeThatFits 的 laidOutSig 同
    /// 口径但独立账——量测面是段帧、非内容高）。
    func handleLayout() {
        guard let tv = tvRef, tv.bounds.width > 0,
              let lm = tv.textLayoutManager
        else { return }
        let sig = "L\(Int(tv.bounds.width))|"
            + "\(tv.textStorage.string.hashValue)"
        if sig == laidOutSig && !segmentFrames.isEmpty {
            return
        }
        laidOutSig = sig
        lm.ensureLayout(for: lm.documentRange)
        computeSegmentFrames(tv)
        computeSegmentBoxes(tv)
        feedMetrics(tv)
        layoutEdgeSubviews(tv)
        registerDragRows(tv)
        // 布局面决策记行（fix_run_decor_todo_
        // hashtag，红线 9）：首帧一行（段帧数 +
        // 缘饰钮数）定「布局面首达且量到帧」的
        // 真值；段帧空（成员非空时）记 warn、恢
        // 复时记 recover——首入缘饰缺失类判读以
        // 此三行对账断点（未达 / 空帧未恢复 /
        // 恢复晚于首显）。
        if !layoutFirstLogged {
            layoutFirstLogged = true
            DiagLog.shared.log(.info,
                "EDIT run layout first frames="
                + "\(segmentFrames.count) todos="
                + "\(edgeButtons.count)")
        }
        if segmentFrames.isEmpty, !runMap.isEmpty {
            if !layoutEmptyLogged {
                layoutEmptyLogged = true
                DiagLog.shared.log(.warn,
                    "EDIT run layout empty segs="
                    + "\(runMap.segments.count)")
            }
        } else if layoutEmptyLogged {
            layoutEmptyLogged = false
            DiagLog.shared.log(.info,
                "EDIT run layout recover frames="
                + "\(segmentFrames.count)")
        }
    }

    /// 段帧量测：行片段的字符区间归属段（RunMap
    /// locate 单点）、typographicBounds 并集为段
    /// 文本矩形（视图坐标 = 容器坐标 + 内距）。
    private func computeSegmentFrames(
        _ tv: EditorTextView) {
        guard let lm = tv.textLayoutManager
        else { return }
        var frames: [String: CGRect] = [:]
        let docStart = lm.documentRange.location
        lm.enumerateTextLayoutFragments(
            from: docStart, options: [.ensuresLayout]
        ) { frag in
            let fs = lm.offset(
                from: docStart,
                to: frag.rangeInElement.location)
            for line in frag.textLineFragments {
                let s = fs
                    + line.characterRange.location
                guard let loc = self.runMap.locate(s)
                else { continue }
                var r = line.typographicBounds
                r.origin.x += frag.layoutFragmentFrame
                    .origin.x + tv.textContainerInset.left
                r.origin.y += frag.layoutFragmentFrame
                    .origin.y + tv.textContainerInset.top
                let id = loc.block.id
                frames[id] = frames[id]
                    .map { $0.union(r) } ?? r
            }
            return true
        }
        segmentFrames = frames
    }

    /// 段盒换算：boxTop₀ = 0（行盒顶 = 视图
    /// 顶）；boxTop_k = 段帧顶 − 型别上附加 −
    /// 标题带（callout）；height_k 由相邻盒顶差
    /// − 6（VStack spacing 等值）得出、末段以段
    /// 帧底 + 下附加 + 底内距收口——Σ(height+6)
    /// 与视图高恒等（拖拽累加账的游程等价）。
    private func computeSegmentBoxes(
        _ tv: EditorTextView) {
        var boxes: [String: (top: CGFloat,
                             height: CGFloat)] = [:]
        let segs = runMap.segments
        var tops: [CGFloat] = []
        for (i, seg) in segs.enumerated() {
            guard let f = segmentFrames[seg.block.id]
            else {
                tops.append(tops.last ?? 0)
                continue
            }
            if i == 0 {
                tops.append(0)
            } else {
                let titleH = seg.block.type == "callout"
                    ? RunStyle.calloutTitleHeight() : 0
                tops.append(f.minY
                    - RunStyle.topPad(seg.block) - titleH)
            }
        }
        for (i, seg) in segs.enumerated() {
            let top = tops[i]
            let height: CGFloat
            if i + 1 < segs.count {
                height = tops[i + 1] - top - runGap
            } else if let f = segmentFrames[seg.block.id] {
                height = f.maxY
                    + RunStyle.bottomPad(seg.block)
                    - top + tv.textContainerInset.bottom
            } else {
                height = 0
            }
            boxes[seg.block.id] = (top, max(0, height))
        }
        segmentBoxes = boxes
    }

    /// BlockState 量测回写（BlockRow 的 Geo-
    /// metryReader 回报口径）：frameMin* 经祖先
    /// 滚动视图 convert（内容坐标系）、winMin*
    /// 经窗口 convert；face* = 段盒（纯文本段
    /// faceRadius 恒 0 = 无面哨兵，BlockState
    /// 字段注口径）。
    private func feedMetrics(_ tv: EditorTextView) {
        var sv: UIScrollView? = nil
        var cur: UIView? = tv.superview
        while let c = cur {
            if let s = c as? UIScrollView { sv = s; break }
            cur = c.superview
        }
        for seg in runMap.segments {
            guard let box = segmentBoxes[seg.block.id]
            else { continue }
            let b = seg.block
            let rect = CGRect(
                x: 0, y: box.top,
                width: tv.bounds.width,
                height: box.height)
            b.height = box.height
            b.rowW = tv.bounds.width
            if let sv {
                let f = tv.convert(rect, to: sv)
                b.frameMinX = f.minX
                b.frameMinY = f.minY
            }
            let w = tv.convert(rect, to: nil)
            b.winMinX = w.minX
            b.winMinY = w.minY
            b.faceRadius = 0
            b.faceMinX = b.frameMinX
            b.faceMinY = b.frameMinY
            b.faceW = tv.bounds.width
            b.faceH = box.height
        }
    }

    // ── 缘饰子视图 ─────────────────────────────

    /// 缘饰子视图定位（布局面）：待办勾选钮池 +
    /// 提示标题行池按段盒复位；成员/型别变更时
    /// 差分回收（视图随 RunTextView 生命周期、
    /// dismantle 时整池清）。
    private func layoutEdgeSubviews(
        _ tv: EditorTextView) {
        var wantedButtons: Set<String> = []
        var wantedTitles: Set<String> = []
        for seg in runMap.segments {
            let b = seg.block
            guard let box = segmentBoxes[b.id]
            else { continue }
            if b.type == "todo" {
                wantedButtons.insert(b.id)
                let btn = edgeButtons[b.id]
                    ?? makeTodoButton(id: b.id, tv: tv)
                edgeButtons[b.id] = btn
                btn.frame = CGRect(
                    x: 8,
                    y: box.top + max(0,
                        (box.height - 44) / 2),
                    width: 44, height: 44)
                refreshTodoButton(btn, block: b)
            }
            if b.type == "callout" {
                wantedTitles.insert(b.id)
                let v = edgeTitles[b.id]
                    ?? makeCalloutTitle(id: b.id, tv: tv)
                edgeTitles[b.id] = v
                let titleH = RunStyle
                    .calloutTitleHeight()
                v.frame = CGRect(
                    x: 14, y: box.top + 12,
                    width: max(0, tv.bounds.width - 28),
                    height: titleH - 5)
                refreshCalloutTitle(v, block: b)
            }
        }
        for (id, btn) in edgeButtons
        where !wantedButtons.contains(id) {
            btn.removeFromSuperview()
            edgeButtons[id] = nil
        }
        for (id, v) in edgeTitles
        where !wantedTitles.contains(id) {
            v.removeFromSuperview()
            edgeTitles[id] = nil
        }
    }

    // ── 待办勾选呈现直达刷新 ───────────────────

    /// 勾选呈现的显示层键全集（InlineDerive 派
    /// 生串可产出的属性键）：拼回前整段清此集、
    /// 再按派生串逐段写回——派生是全量函数，清
    /// + 写 = 精确重派生（不留旧键残段）。
    private static let displayKeys:
        [NSAttributedString.Key] = [
            .font, .foregroundColor, .backgroundColor,
            .underlineStyle, .strikethroughStyle,
            .link, .kern, .paragraphStyle,
            .baselineOffset, .attachment,
            .momentHashtag,
        ]

    /// 待办勾选呈现直达刷新（fix_run_decor_
    /// todo_hashtag）：勾选翻转是纯呈现态变更
    /// （文本/宽度/段长全不变）——旧面唯一刷新
    /// 路 = SwiftUI 重演算 → updateUIView 签名
    /// 门 → 整游程重建，任一环吞变更（签名在门
    /// 前被消费、组字期挡门）即呈现冻结至下次
    /// 文本变更；且缘饰钮呈现只在布局面（sig =
    /// 宽 + 文本哈希）复位、勾选变更恒不命中。
    /// 本点由状态变更单点（EditorModel.toggle-
    /// TodoChecked）直达调用：段派生串按当前
    /// checked 经 InlineDerive 单点重派生、属性
    /// 层拼回活存储（文本零触 ⇒ 不触发 did-
    /// Change、段长不变、RunMap/光标零扰），缘
    /// 饰钮呈现同点复位。记行 EDIT todo present
    /// 逐次落账（spliced/btn/why），装机判读以
    /// toggle 行 → present 行的时序对账定链。
    func refreshTodoPresentation(_ block: BlockState) {
        let checked = block.checked ? 1 : 0
        guard let tv = tvRef,
              tv.markedTextRange == nil,
              let seg = runMap.segment(
                forBlockId: block.id)
        else {
            DiagLog.shared.log(.info,
                "EDIT todo present \(block.id) "
                + "checked=\(checked) spliced=0 "
                + "btn=0 why=noview")
            return
        }
        let idx = runMap.segments.firstIndex {
            $0.block.id == block.id
        } ?? 0
        let style = RunStyle.paragraphStyle(
            for: block, isFirst: idx == 0, gap: runGap)
        let (built0, _) = InlineDerive.build(
            block: block, paragraphStyle: style)
        // 与 reloadRun 的段构成逐项同式：软换行
        // 子段的 spacingBefore 覆写同点同值。
        let built = NSMutableAttributedString(
            attributedString: built0)
        let text = block.text as NSString
        if text.length > 0 {
            let nl = text.range(of: "\n").location
            if nl != NSNotFound, nl + 1 < built.length {
                built.addAttribute(
                    .paragraphStyle,
                    value: RunStyle.styleWithoutBefore(
                        for: block),
                    range: NSRange(
                        location: nl + 1,
                        length: built.length - nl - 1))
            }
        }
        let storage = tv.textStorage
        var spliced = 0
        if built.length == seg.range.length,
           seg.range.location + seg.range.length
               <= storage.length {
            storage.beginEditing()
            for key in Self.displayKeys {
                storage.removeAttribute(
                    key, range: seg.range)
            }
            built.enumerateAttributes(
                in: NSRange(location: 0,
                            length: built.length),
                options: []
            ) { attrs, r, _ in
                storage.setAttributes(
                    attrs,
                    range: NSRange(
                        location: seg.range.location
                            + r.location,
                        length: r.length))
            }
            storage.endEditing()
            spliced = 1
        }
        var btn = 0
        if let b = edgeButtons[block.id] {
            refreshTodoButton(b, block: block)
            btn = 1
        }
        DiagLog.shared.log(.info,
            "EDIT todo present \(block.id) "
            + "checked=\(checked) spliced=\(spliced) "
            + "btn=\(btn)")
    }

    /// 缘饰呈现刷新（与布局量测分离，fix_run_
    /// decor_todo_hashtag）：池内既有缘饰子视图
    /// 的呈现（勾选图标/色、提示标题文/图）按模
    /// 型当前值复位——帧定位仍归布局面，本面只
    /// 刷呈现，使纯状态变更不依赖布局 sig 命中
    /// 即达。updateUIView 每轮调用、池空即空转。
    func refreshEdgePresentations() {
        for seg in runMap.segments {
            let b = seg.block
            if b.type == "todo",
               let btn = edgeButtons[b.id] {
                refreshTodoButton(btn, block: b)
            }
            if b.type == "callout",
               let v = edgeTitles[b.id] {
                refreshCalloutTitle(v, block: b)
            }
        }
    }

    private func makeTodoButton(
        id: String, tv: EditorTextView) -> UIButton {
        let btn = UIButton(type: .custom)
        btn.accessibilityIdentifier = id
        btn.addTarget(self,
                      action: #selector(todoTapped(_:)),
                      for: .touchUpInside)
        tv.addSubview(btn)
        return btn
    }

    /// 勾选钮呈现刷新（BlockRow 待办钮同值）：
    /// 图标 = checked ? checkmark.circle.fill :
    /// circle、字号 = min(scaled 22, 30)、色 =
    /// checked ? checkChecked : checkBorder。
    private func refreshTodoButton(
        _ btn: UIButton, block: BlockState) {
        let size = min(
            FontFactory.scaledSize(22, style: .body), 30)
        let cfg = UIImage.SymbolConfiguration(
            pointSize: size, weight: .regular)
        btn.setImage(UIImage(
            systemName: block.checked
                ? Icons.checkmarkCircleFill
                : Icons.circle,
            withConfiguration: cfg), for: .normal)
        btn.tintColor = UIColor(block.checked
            ? T.checkChecked : T.checkBorder)
        btn.accessibilityLabel = Lang.t("a11y.todo")
        btn.accessibilityValue = Lang.t(block.checked
            ? "a11y.todo_done" : "a11y.todo_pending")
    }

    @objc private func todoTapped(_ btn: UIButton) {
        guard let id = btn.accessibilityIdentifier,
              let ed = editor,
              let seg = runMap.segment(forBlockId: id)
        else { return }
        ed.toggleTodoChecked(seg.block)
    }

    private func makeCalloutTitle(
        id: String, tv: EditorTextView) -> UIView {
        let v = UIView()
        v.isUserInteractionEnabled = false
        let icon = UIImageView()
        icon.tag = 101
        icon.contentMode = .scaleAspectFit
        let label = UILabel()
        label.tag = 102
        v.addSubview(icon)
        v.addSubview(label)
        tv.addSubview(v)
        return v
    }

    /// 标题行呈现刷新（BlockRow callout 标题行
    /// 同值）：图标 f18 粗 + calloutAccent 色、
    /// 标题 f15 粗 + textMain、间距 8。
    private func refreshCalloutTitle(
        _ v: UIView, block: BlockState) {
        guard let icon = v.viewWithTag(101)
                  as? UIImageView,
              let label = v.viewWithTag(102) as? UILabel
        else { return }
        let iconSize = FontFactory.scaledSize(
            18, style: .body)
        let cfg = UIImage.SymbolConfiguration(
            pointSize: iconSize, weight: .bold)
        icon.image = UIImage(
            systemName: block.calloutIcon,
            withConfiguration: cfg)
        icon.tintColor = UIColor(
            T.calloutAccent(block.calloutVariant))
        icon.frame = CGRect(
            x: 0, y: 0, width: iconSize,
            height: v.bounds.height)
        label.font = FontFactory.uiFont(
            size: 15, weight: .bold,
            style: .subheadline)
        label.textColor = UIColor(T.textMain)
        label.text = block.calloutTitle
        label.frame = CGRect(
            x: iconSize + 8, y: 0,
            width: max(0, v.bounds.width - iconSize - 8),
            height: v.bounds.height)
    }

    // ── 拾起锚注册 ─────────────────────────────

    /// 成员块拾起锚注册（DragPressAnchor 的游程
    /// 版）：宿主 = 游程视图、命中帧 = 段盒（滚
    /// 动坐标系）、武装口径与 BlockRow.drag-
    /// Allowed 逐字同值；回调走 EditorModel 拖
    /// 拽核心单点。成员差分注销防孤儿行。
    func registerDragRows(_ tv: EditorTextView) {
        guard let ed = editor, tv.window != nil
        else { return }
        var sv: UIScrollView? = nil
        var cur: UIView? = tv.superview
        while let c = cur {
            if let s = c as? UIScrollView { sv = s; break }
            cur = c.superview
        }
        guard let sv else { return }
        let engine = DragPressEngine.engine(for: sv)
        let current = Set(members.map { $0.id })
        for stale in registeredDragIds
            .subtracting(current) {
            engine.unregister(id: stale)
        }
        registeredDragIds = current
        for seg in runMap.segments {
            let block = seg.block
            let id = block.id
            engine.register(id: id, row: DragPressEngine
                .Row(
                    hostView: tv,
                    enabled: { [weak ed, weak block] in
                        guard let ed, let block
                        else { return false }
                        return !ed.isEditingTextBlock(
                            block.id,
                            isText: block.isText)
                            && !ed.isCardEditing(block.id)
                    },
                    hitFrameInScroll: {
                        [weak self, weak tv] in
                        guard let self, let tv,
                              let box = self
                                  .segmentBoxes[id]
                        else { return nil }
                        var scroll: UIScrollView? = nil
                        var c2: UIView? = tv.superview
                        while let c = c2 {
                            if let s = c
                                as? UIScrollView {
                                scroll = s
                                break
                            }
                            c2 = c.superview
                        }
                        guard let scroll else {
                            return nil
                        }
                        return tv.convert(
                            CGRect(
                                x: 0, y: box.top,
                                width: tv.bounds.width,
                                height: box.height),
                            to: scroll)
                    },
                    onPickup: { [weak self] point in
                        self?.pickup(id: id, at: point)
                    },
                    onDrag: { [weak self] dx, dy in
                        self?.dragMove(
                            id: id, dx: dx, dy: dy)
                    },
                    onDrop: { [weak self] in
                        self?.dragDrop(id: id)
                    },
                    onCancel: { [weak self] in
                        self?.dragCancel(id: id)
                    }))
        }
    }

    /// 拾起四回调（EditorModel 拖拽核心的成员
    /// 路由；落位回弹的 reduceMotion 取行面环境
    /// 值 parent.reduceMotion）。
    private func pickup(id: String, at point: CGPoint) {
        guard let ed = editor,
              let seg = runMap.segment(forBlockId: id)
        else { return }
        ed.dragPickupCore(block: seg.block, at: point)
    }

    private func dragMove(id: String, dx: CGFloat,
                          dy: CGFloat) {
        guard let ed = editor,
              let seg = runMap.segment(forBlockId: id)
        else { return }
        ed.dragMoveCore(block: seg.block, dx: dx, dy: dy)
    }

    private func dragDrop(id: String) {
        guard let ed = editor,
              let seg = runMap.segment(forBlockId: id)
        else { return }
        ed.dragDropCore(block: seg.block,
                        reduceMotion: parent.reduceMotion)
    }

    private func dragCancel(id: String) {
        editor?.clearDragState(for: id)
    }

    /// 锚注销（dismantle 面）：引擎按滚动视图取
    /// （视图尚在层级时）；取不到时引擎行以宿主
    /// 弱引用 nil 自失效（shouldReceive 跳过）。
    func unregisterDragRows(_ tv: EditorTextView) {
        var sv: UIScrollView? = nil
        var cur: UIView? = tv.superview
        while let c = cur {
            if let s = c as? UIScrollView { sv = s; break }
            cur = c.superview
        }
        if let sv {
            let engine = DragPressEngine.engine(for: sv)
            for id in registeredDragIds {
                engine.unregister(id: id)
            }
        }
        registeredDragIds = []
    }
}

extension RunCoordinator {

    /// 段快照（拾起呈现面，设计稿 §3.6）：段盒
    /// 区域的文本视图层渲染图（段面饰/缘饰子视
    /// 图同入镜、页面底透明）——RunRow 在拾起
    /// 瞬间捕获、跟手期作浮层呈现（原位段以页
    /// 面底覆盖保留段高）。
    func snapshot(forBlockId id: String)
        -> (image: UIImage, box: CGRect)? {
        guard let tv = tvRef,
              let box = segmentBoxes[id]
        else { return nil }
        let rect = CGRect(
            x: 0, y: box.top, width: tv.bounds.width,
            height: box.height)
        guard rect.height > 0, rect.width > 0
        else { return nil }
        // 捕获原语换机制（fix_run_decor_todo_
        // hashtag）：旧形态 = UIGraphicsImage-
        // Renderer(bounds: 非零原点 rect) +
        // 手工 translate + layer.render——渲染
        // 器对 bounds 原点的坐标约定与手工平移
        // 叠加后捕获域不可证（装机实报快照空白/
        // 尺寸错位），且 layer.render 对 TextKit
        // 2 文本画布的覆盖无保证。改判规范形：
        // 零原点渲染器（尺寸 = 段盒）+ 显式
        // scale + drawHierarchy（系统屏幕快照
        // 同路、含文本画布与缘饰子视图），坐标
        // 换算只剩一处平移、无二义。
        let format = UIGraphicsImageRendererFormat()
        format.scale = tv.window?.screen.scale
            ?? UIScreen.main.scale
        let renderer = UIGraphicsImageRenderer(
            size: rect.size, format: format)
        let img = renderer.image { ctx in
            ctx.cgContext.translateBy(
                x: -rect.minX, y: -rect.minY)
            tv.drawHierarchy(
                in: tv.bounds, afterScreenUpdates: true)
        }
        return (img, rect)
    }
}

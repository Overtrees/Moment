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
    /// 布局主入口（layoutSubviews 钩）：签名未
    /// 变（宽 + 文本哈希）则跳过全量量测（滚动
    /// 期零扰，与 sizeThatFits 的 laidOutSig 同
    /// 口径但独立账——量测面是段帧、非内容高）。
    func handleLayout() {
        // 组字期 defer（221，RunSig 调度注）。
        if tvRef?.markedTextRange != nil, !composeFlushBypass {
            scheduleComposeFlush(); return
        }
        guard let tv = tvRef, tv.bounds.width > 0,
              let lm = tv.textLayoutManager
        else { return }
        // 签名含 bounds 高：present 同拍在旧高
        // 度量测（容器未扩、尾行片段未入帧），
        // 高度落定后须重算——旧签名只认宽+文
        // 本，面帧截断首行后缓存命中永不收敛
        // （公式/代码首次插入面只裹首行、闭合
        // 行落面外真机实证）。
        let sig = RunLayoutSig.make(
            width: tv.bounds.width,
            height: tv.bounds.height,
            textHash: textGen,
            style: tv.traitCollection
                .userInterfaceStyle.rawValue,
            attrGen: attrGen,
            epoch: FontHub.shared.epoch)
        if sig == laidOutSig && !segmentFrames.isEmpty {
            // 手势引擎未武装（首帧早于入窗）时
            // 签名命中也重试注册：入窗后首拍布
            // 局即补武装，不等内容/宽度变化。
            if !gestureEnginesArmed {
                registerDragRows(tv)
            }
            return
        }
        laidOutSig = sig
        layoutMeasureCount &+= 1
        lm.ensureLayout(for: lm.documentRange)
        computeSegmentFrames(tv)
        computeSegmentBoxes(tv)
        layoutFaceLayers(tv)
        feedMetrics(tv)
        // 原子封顶随文宽：宽落定后封顶变即异步重建（组字期 handleLayout 已 defer）；builtAtomCap 在 reloadRun 落账防循环。
        if parent.memberBlocks.contains(where: { $0.hasAtomRun }), abs(InlineAtomFace.cap(textWidth: tv.bounds.width) - builtAtomCap) > 0.5 { DispatchQueue.main.async { [weak self] in self?.presentFromModel(reason: "atom-cap", deliverCaret: false) } }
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
            DiagLog.shared.log(
                .info, layerCensusLine(tv))
        }
        if segmentFrames.isEmpty, !runMap.isEmpty {
            if !layoutEmptyLogged {
                layoutEmptyLogged = true
                DiagLog.shared.log(.warn,
                    "EDIT run layout empty segs="
                    + "\(runMap.segments.count) src=editor-run")
            }
        } else if layoutEmptyLogged {
            layoutEmptyLogged = false
            DiagLog.shared.log(.trace,
                "EDIT run layout recover frames="
                + "\(segmentFrames.count)")
        }
    }
    /// 段首字体读单点（CR258 守卫）：偏移以存
    /// 储长度为界——尾随空行片段起点 == 长度
    /// 时 attribute(at:) 必陷阱（0.9.123 闪退
    /// 根因），越界回落视图字体；主量测与零
    /// 长段补帧共用本点。
    func segmentFont(at s: Int,
                             tv: EditorTextView)
        -> UIFont? {
        (s < tv.textStorage.length
            ? tv.textStorage
                .attribute(.font, at: s,
                           effectiveRange: nil)
                as? UIFont
            : nil) ?? tv.font
    }

    /// 段帧量测：行片段的字符区间归属段（RunMap
    /// locate 单点）、typographicBounds 并集为段
    /// 文本矩形（视图坐标 = 容器坐标 + 内距）。
    private func computeSegmentFrames(
        _ tv: EditorTextView) {
        guard let lm = tv.textLayoutManager
        else { return }
        var frames: [String: CGRect] = [:]
        var centers: [String: CGFloat] = [:]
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
                // 行归属按与段区间重叠取大（行首
                // locate 在段界/分隔符位误归邻段，
                // 多行面段尾行帧丢失）；零长行回
                // locate 钳制。
                let lineRange = NSRange(
                    location: s,
                    length: line.characterRange.length)
                let owner = self.runMap.segments
                    .max(by: {
                        NSIntersectionRange(
                            $0.range, lineRange).length
                        < NSIntersectionRange(
                            $1.range, lineRange).length
                    })
                let loc: (block: BlockState,
                          local: Int)?
                if let owner,
                   NSIntersectionRange(
                       owner.range, lineRange).length > 0 {
                    loc = (owner.block,
                           s - owner.range.location)
                } else {
                    loc = self.runMap.locate(s)
                }
                guard let loc else { continue }
                var r = line.typographicBounds
                r.origin.x += frag.layoutFragmentFrame
                    .origin.x + tv.textContainerInset.left
                r.origin.y += frag.layoutFragmentFrame
                    .origin.y + tv.textContainerInset.top
                let id = loc.block.id
                frames[id] = frames[id]
                    .map { $0.union(r) } ?? r
                // 首行字形中心（件 4 锚量测）：段内
                // 首个行片段的基线（片段坐标 →
                // 视图坐标：片段原点 + 容器顶内
                // 距 + 行字形原点 y）减字体上下伸
                // 半距——字形墨迹的几何中心，与行
                // 高倍数（Marks.rhythmStyle 1.75）
                // 分配的行盒中心解耦（行距分配不
                // 进字形中心）。字体取段首字字体、
                // 缺失回落视图字体。
                if centers[id] == nil {
                    // s 可达存储末尾（尾随空行片段起
                    // 点 == 长度，locate 钳制回末段）：
                    // attribute(at: 长度) 必陷阱——
                    // 0.9.123 装机点开编辑页闪退根因；
                    // 越界走既有回落链（视图字体）。
                    let font = segmentFont(at: s,
                                           tv: tv)
                    if let font {
                        // glyphOrigin 相对行 typographic
                        // Bounds 原点，bounds 在片段内的
                        // 纵偏移（段前距 spacingBefore，
                        // 实测 6）须一并计入——旧账漏计
                        // 使圆心恒高 6pt、文本相对图标
                        // 下沉（2026-12-09 模拟器插桩：
                        // typoY=6.0，修正后圆心与字形
                        // 墨迹中心差 <0.2pt）。
                        let baseline = frag
                            .layoutFragmentFrame.origin.y
                            + tv.textContainerInset.top
                            + line.typographicBounds.origin.y
                            + line.glyphOrigin.y
                        centers[id] = baseline
                            - (font.ascender
                               + font.descender) / 2
                    }
                }
            }
            return true
        }
        // 零长段补帧（线 W，2026-12-18 真机日志）：
        fillMissingSegmentFrames(
            tv: tv, lm: lm, docStart: docStart,
            frames: &frames, centers: &centers)
        segmentFrames = frames
        segmentFirstLineCenters = centers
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
            // 同值不发布（fix_ios_panel129_
            // freeze）：height 为 @Published，
            // 布局轮内无条件写同值自激 body 环。
            if abs(b.height - box.height) > 0.5 {
                b.height = box.height
            }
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
                // 纵向锚 = 段首行字形中心（fix_
                // native_123_verdicts_20261205
                // 件 4，整替 F-4 段帧中心锚）：
                // F-4 的量测对象是段内全部行
                // typographicBounds 的并集中点
                // ——多行段即全段中间行（截图二
                // 行项实证）、单行段的 bounds 中
                // 心含行高倍数 1.75 的行距分配、
                // 与字形墨迹中心系统性偏离（装
                // 机判读：文本相对图标下移）。
                // 字形中心由基线与字体上下伸直
                // 接派生（computeSegmentFrames
                // 同遍量测）、与行距分配解耦；
                // 未量到（空段等）回落段帧中
                // 点、再回落段盒中心（确定性回
                // 落链、语义恒为中心）。
                let centerY = segmentFirstLineCenters[
                        b.id]
                    ?? segmentFrames[b.id]?.midY
                    ?? (box.top + box.height / 2)
                btn.frame = CGRect(
                    x: TodoGeom.leading,
                    y: centerY - TodoGeom.slot / 2,
                    width: TodoGeom.slot,
                    height: TodoGeom.slot)
                refreshTodoButton(btn, block: b)
                // 锚判读记行（首达帧每钮一行）：
                // glyph = 钮中心的设计真值、
                // btn = 落帧后的实际中心、segmid
                // = 旧锚（段帧并集中点）对照值
                // ——装机读数三值定锚达位与旧锚
                // 偏差量（红线 9 决策记行）。
                if !todoAnchorLogged {
                    let segMid = segmentFrames[b.id]?
                        .midY ?? -1
                    DiagLog.shared.log(.info,
                        "EDIT run todo anchor id="
                        + "\(b.id) glyph="
                        + "\(Int(centerY.rounded())) "
                        + "btn="
                        + "\(Int(btn.frame.midY.rounded())) "
                        + "segmid="
                        + "\(Int(segMid.rounded()))")
                }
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
        if !todoAnchorLogged, !wantedButtons.isEmpty {
            todoAnchorLogged = true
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
    // ── 模型驱动呈现单点 ─────────────────────
    /// 游程呈现收敛的唯一执行体（fix_run_decor_
    /// carrier_20261205，普查 P-1/P-2 整替）：
    /// 模型侧结构/状态 op（splitBlock/insert-
    /// Lines/merge*/exit*/headingEnter/replace-
    /// RunSpan/toggleTodoChecked）与收敛面
    /// （updateUIView 签名门、didEndEditing 字
    /// 体补刷）共用本点——锚捕获 → 成员集自模
    /// 型真值解析（fix_run_present_residuals_
    /// 20261205 F-1：回填 parent.blocks，治
    /// op 同步直达时缓存 struct 的陈旧成员）
    /// → 整游程重建（reloadRun，派生经
    /// InlineDerive 单点、整串赋值落位）→ 签名/代次同拍落账 →
    /// 锚还原 → 按 focus 意图投递落点 → 布局
    /// 面强刷（型别变更的缘饰成员差分不依赖
    /// 文本哈希命中）→ present 记行落账。
    /// 旧三路（门内联执行体 / didEndEditing 内
    /// 联 / toggle 的属性 splice 旁路）整段退
    /// 役：splice 的属性拼回在真机丢 done 前
    /// 景色（F-2：派生与算法 proven 无误、丢
    /// 失环在 TK2 存储内部不可见），整串重建
    /// 与初载同原语、属性全量落位有真机实证。
    /// 组字中不重建（变更归收敛网、记 deferred
    /// 行留账）。
    func presentFromModel(reason: String,
                          deliverCaret: Bool = true) {
        guard let tv = tvRef else { return }
        guard tv.markedTextRange == nil else {
            DiagLog.shared.log(.trace,
                "EDIT run present \(reason) "
                + "deferred=composing")
            return
        }
        presentingFromModel = true; defer { presentingFromModel = false }
        let anchor = captureAnchorRun(tv)
        resolveMembersFromModel()
        parent.reloadRun(tv)
        lastSignature = parent.signature()
        fontEpoch = FontHub.shared.epoch
        pendingFontRefresh = false
        // 单次落点（fix_ios_caret_enter_20261208）：
        // focus 意图将迁他块（拆块落新段）时跳过锚
        // 还原、只投递一次——旧形态同拍两次
        // selectedRange 赋值（先回旧文末小条、再落
        // 新空行大条），两帧 caret 同屏并见成双蓝
        // 条。无迁移意图时锚还原照旧（toggle 等零
        // 扰口径不变）。
        let willMigrate = deliverCaret
            && tv.isFirstResponder
            && editor?.focusBlockId != nil
            && editor?.focusBlockId != anchor?.startId
        if let anchor, !willMigrate {
            restoreAnchorRun(tv, anchor: anchor)
        }
        if deliverCaret {
            deliverFocusCaret(tv)
        }
        if willMigrate {
            DiagLog.shared.log(.trace,
                "EDIT caret present \(reason) "
                + "single=1 to="
                + "\(editor?.focusBlockId ?? "")")
        }
        laidOutSig = ""
        handleLayout()
        noteCaretWinBottom(tv)
        DiagLog.shared.log(.trace,
            "EDIT run present \(reason) "
            + "members=\(runMap.segments.count)")
    }
    /// 成员集自模型真值解析（fix_run_present_
    /// residuals_20261205 F-1）：op 在委托回调
    /// 内同步直达 presentFromModel 时，协调器
    /// 缓存的 parent（SwiftUI struct）仍是上一
    /// 演算轮的成员集——split 刚入的新块不在
    /// 其中（真机 Diag present split members
    /// =1）、merge 删去的块仍在其中（删块被
    /// 旧成员「复活」进 storage），陈旧双向。
    /// 重建前以编辑器模型为真值源解析本游程
    /// 当前成员并回填 parent.blocks：锚 = 现
    /// 成员首个仍存活块（op 的锚块经视图注册
    /// 表定位到本协调器、其同游程成员身份由
    /// 构造保证）；顶层游程经 RunFormation.
    /// units 取含锚的 .run 单元，列表游程经
    /// RunFormation.listSlices 取含锚切片（与
    /// RunRow 呈现切分共用单点）。解析不出
    /// （游程已解散、行将由 SwiftUI 拆除）维
    /// 持现成员收敛。成员集变化记 resolve 决
    /// 策行（红线 9）；签名随回填后 parent 同
    /// 拍落新值、收敛门退化为无变更轮。
    private func resolveMembersFromModel() {
        guard let ed = editor else { return }
        let current = parent.blocks
        let resolved: [BlockState]?
        // 身份按 id（线X-C2 景实证）：快照换实例时 === 锚失配致旧文本重建。
        if let staleHost = parent.listHost {
            let host = ed.blocks.first(
                where: { $0.id == staleHost.id }) ?? staleHost
            parent.listHost = host
            guard let anchor = current.first(where: { b in
                host.itemStates.contains(where: { $0.id == b.id })
            }) else { return }
            resolved = RunFormation.listSlices(host: host).first(where: { $0.contains(where: { $0.id == anchor.id }) })
        } else {
            guard let anchor = current.first(where: { b in
                ed.blocks.contains(where: { $0.id == b.id })
            }) else { return }
            resolved = RunFormation.units(
                for: ed.blocks, editor: ed)
                .compactMap { unit -> [BlockState]? in
                    guard case .run(let bs) = unit
                    else { return nil }
                    return bs.contains(
                        where: { $0.id == anchor.id }) ? bs : nil
                }.first
        }
        guard let resolved else { return }
        let idsChanged = resolved.map(\.id) != current.map(\.id)
        // 实例已换同样回填（旧文本即旧文档）。
        let instancesChanged = resolved.count != current.count
            || zip(resolved, current).contains(where: { $0 !== $1 })
        guard idsChanged || instancesChanged else { return }
        if idsChanged {
            DiagLog.shared.log(.info,
                "EDIT run members resolve "
                + "\(current.count)->\(resolved.count) src=editor-run")
        }
        parent.blocks = resolved
    }
    /// 重建前选区锚捕获（块身份 + 块内偏移）：
    /// RunTextView 私有本下沉至此为单点（P-7），
    /// 语义逐字同旧（重建后按新映射还原、成员
    /// 已并失的锚由落点投递面收口）。
    private func captureAnchorRun(
        _ tv: UITextView
    ) -> (startId: String, startLocal: Int,
          endId: String, endLocal: Int)? {
        guard let s = runMap.locate(
                tv.selectedRange.location),
              let e = runMap.locate(
                tv.selectedRange.location
                    + tv.selectedRange.length)
        else { return nil }
        return (s.block.id, s.local, e.block.id, e.local)
    }
    private func restoreAnchorRun(
        _ tv: UITextView,
        anchor: (startId: String, startLocal: Int,
                 endId: String, endLocal: Int)) {
        // 组字期零自研选区写入（221 census）。
        guard tv.markedTextRange == nil, let start = runMap.offset(
                blockId: anchor.startId,
                local: anchor.startLocal),
              let end = runMap.offset(
                blockId: anchor.endId,
                local: anchor.endLocal)
        else { return }
        tv.selectedRange = NSRange(
            location: start,
            length: max(0, end - start))
    }
    /// 落点投递（focus 意图消费，RunTextView.
    /// deliverCaret 的协调器形态）：持焦才投；
    /// pendingCaretOffset 在位恒优先按其投递；
    /// 无 pending 时仅当光标现属他块才按意图
    /// （focusCaretEnd ? 块末 : 块首）迁入焦
    /// 点块——光标已在焦点块内且无 pending 则
    /// 不扰（toggle 等纯状态 op 的零扰口径）。
    /// 消费面恰二、同语义：presentFromModel 的
    /// op 同拍投递与 updateUIView 的已持焦站立
    /// 投递（fix_run_present_residuals_
    /// 20261205 F-6，后者补 focusBlockId-only
    /// 意图在已持焦时的无消费方洞）。
    func deliverFocusCaret(_ tv: UITextView) {
        guard let ed = editor,
              tv.markedTextRange == nil,
              tv.isFirstResponder,
              let fid = ed.focusBlockId,
              let seg = runMap.segment(forBlockId: fid)
        else { return }
        let block = seg.block
        let caretChar: Int
        if let off = ed.pendingCaretOffset {
            caretChar = min(off, block.text.count)
        } else {
            let caretBlockId = runMap.locate(
                tv.selectedRange.location)?.block.id
            guard caretBlockId != fid else {
                DiagLog.shared.logOnce("deliver-hold-\(fid)", .info, "EDIT deliver hold \(fid) sel=\(tv.selectedRange.location) src=editor-run")
                // 光标已在落点段（重建选区复位
                // 入新段）亦须同拍迁移会话：
                // 程序化落点无选区回调、editing-
                // BlockId 不自随光标（fix_plain_
                // text_enter_sync）。
                ed.landEditingSession(to: fid, via: "deliver")
                retireDeliveredFocus(ed, fid)
                return
            }
            caretChar = ed.focusCaretEnd
                ? block.text.count : 0
        }
        let loc = seg.range.location
            + EditorModel.utf16Offset(
                text: block.text,
                charOffset: caretChar)
        let endLoc = seg.range.location
            + EditorModel.utf16Offset(
                text: block.text,
                charOffset: min(
                    caretChar + ed.pendingSelectionLength,
                    block.text.count))
        DiagLog.shared.crumb("EDIT deliver-step \(fid) caret=\(loc) pending=\(ed.pendingCaretOffset ?? -1)")
        tv.selectedRange = NSRange(location: loc, length: max(0, endLoc - loc))
        DiagLog.shared.crumb("EDIT deliver-step done")
        // 落点同拍迁移会话（fix_plain_text_
        // enter_sync）：split 等结构 op 已在
        // 模型面迁移，本面兜其余 focus 意图
        // 落点（桥 focus/插图/斜杠锻造），
        // 会话恒随光标段、不滞留源段认错
        // 组字/同步目标。
        ed.landEditingSession(to: fid, via: "deliver")
        (tv as? EditorTextView)?.navBlockId = fid
        // 程序化落点不触发选区回调：输入属性随落
        // 点同拍刷新（refreshTypingAttributes 单
        // 点注），防上一段 spacingBefore 残留致新
        // 行步长 33/45 不均。
        refreshTypingAttributes(tv, for: block, reason: "deliver")
        noteCaretWinBottom(tv)
        // pending 同拍消费清零（fix_ios_panel129_
        // freeze）：旧 async 清除在 body 更新环内
        // 被饿死，pending 永在位使 updateUIView
        // 每轮重投递、noteCaretWinBottom 每轮发
        // 布，环自持整页卡死。投递即消费，同步
        // 清零是消费语义本身；Diag 记决策。
        retireDeliveredFocus(ed, fid)
        if ed.pendingCaretOffset != nil {
            ed.pendingCaretOffset = nil
            ed.pendingSelectionLength = 0
            DiagLog.shared.log(.trace,
                "EDIT caret deliver consumed "
                + "pending block=\(fid)")
        }
        // 跨段选区恢复收尾（线X C2）：恒为最后一笔。
        ed.applyPendingSpanRestore()
    }
    /// 投递成功退役 focus 意图（公式后光标修复）：旧路 focus 长驻致 didEnd 误判转移、辞焦无光标。
    private func retireDeliveredFocus(
        _ ed: EditorModel, _ fid: String) {
        if ed.focusBlockId == fid {
            ed.focusBlockId = nil
            DiagLog.shared.log(.info,
                "EDIT focus retire delivered \(fid)")
        }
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
            FontFactory.scaledSize(TodoGeom.icon, style: .body),
            TodoGeom.iconCap)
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
        // 图标玻璃 chip 底（任务39，与
        // MdCalloutIconChip 同值）。
        let chip = UIView()
        chip.tag = 100
        chip.layer.borderWidth = 0.5
        v.addSubview(chip)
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
    /// 同值）：24 玻璃 chip 内 13 粗图标 +
    /// calloutAccent 色、标题 f15 粗、间距 8。
    private func refreshCalloutTitle(
        _ v: UIView, block: BlockState) {
        guard let icon = v.viewWithTag(101)
                  as? UIImageView,
              let label = v.viewWithTag(102) as? UILabel
        else { return }
        let chipSize = FontFactory.scaledSize(
            T.mdFaceCalloutChip, style: .body)
        let glyphSize = FontFactory.scaledSize(
            T.mdFaceCalloutGlyph, style: .body)
        let cfg = UIImage.SymbolConfiguration(
            pointSize: glyphSize, weight: .bold)
        icon.image = UIImage(
            systemName: block.calloutIcon,
            withConfiguration: cfg)
        icon.tintColor = UIColor(
            T.calloutAccent(block.calloutVariant))
        let chipY = (v.bounds.height - chipSize) / 2
        if let chip = v.viewWithTag(100) {
            chip.frame = CGRect(
                x: 0, y: chipY, width: chipSize,
                height: chipSize)
            chip.layer.cornerRadius = chipSize / 2
            chip.backgroundColor =
                T.mdFaceCalloutChipBgUI
            chip.layer.borderColor =
                T.glassBorderUI.cgColor
        }
        icon.frame = CGRect(
            x: 0, y: chipY, width: chipSize,
            height: chipSize)
        label.font = FontFactory.uiFont(
            size: T.mdFaceCalloutTitleSize, weight: .bold,
            style: .subheadline)
        label.textColor = UIColor(T.textMain)
        label.text = block.calloutTitle
        label.frame = CGRect(
            x: chipSize + 8, y: 0,
            width: max(0, v.bounds.width - chipSize - 8),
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
        // 三指撤销/提示条同点绑定（fix_ios_
        // three_finger_undo）：文本层原生化后文
        // 本块全入游程行、不再经 DragPress-
        // Anchor.attach——旧绑定点只剩非游程块
        // 行，纯文本篇三指引擎从未创建/绑定、
        // 手势投进虚空（用户 2026-12-09 实
        // 报）。与拾起注册共用同一祖先滚动视
        // 图发现点、在席编辑器同体绑定，引擎
        // 单实例幂等（与锚点路并存不双投：识
        // 别器恒一对、bind 同体无副作用）。
        UndoSwipeEngine.engine(for: sv)
            .bind(editor: ed)
        UndoGestureBar.bar(for: sv)
            .bind(editor: ed)
        gestureEnginesArmed = true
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
                        return ed.pickupAllowed(block)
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
                    onPressArm: { [weak ed] in
                        ed?.pressArm(id: id)
                    },
                    onPressEnd: { [weak ed] in
                        ed?.pressEnd(id: id)
                    },
                    onPickup: { [weak self] point,
                                pressStart in
                        self?.pickup(id: id, at: point,
                                     pressStart: pressStart)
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
    private func pickup(id: String, at point: CGPoint,
                        pressStart: CFAbsoluteTime) {
        guard let ed = editor,
              let seg = runMap.segment(forBlockId: id)
        else { return }
        ed.dragPickupCore(block: seg.block, at: point,
                          pressStart: pressStart)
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
        // 任务34：取消回落弹簧（与 BlockRow
        // 同核心）；块已不在成员表时瞬时复位。
        guard let ed = editor,
              let seg = runMap.segment(forBlockId: id)
        else {
            editor?.clearDragState(for: id)
            return
        }
        ed.dragCancelCore(
            block: seg.block,
            reduceMotion: parent.reduceMotion)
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
        gestureEnginesArmed = false
    }
}

extension RunCoordinator {
    /// 段快照（拾起呈现面，设计稿 §3.6）：段盒
    /// 区域的文本图（段面饰/缘饰子视图同入镜、
    /// 页面底透明）——RunRow 在拾起瞬间捕获、
    /// 跟手期作浮层呈现（原位段以页面底覆盖保
    /// 留段高）。返回三元组含内容墨量 ink（采
    /// 样非透明像素计数）：消费面以 ink 定成
    /// 败（见 RunRow.captureSnapshot），「尺寸
    /// 对内容空」不再冒充成功（R51）。
    /// 捕获原语整替（fix_run_decor_carrier_
    /// 20261205，F-3 定案）：两代重放式原语
    /// （layer.render → drawHierarchy）只重放
    /// 图层已提交内容、永不调用 NSTextLayout-
    /// Fragment.draw，TK2 字形只存在于片段
    /// draw 中——尺寸对而内容恒空的代码级定
    /// 因。整替为片段直绘：枚举与段盒相交的
    /// 默认布局片段（可达性由 computeSegment-
    /// Frames 的同路枚举 proven）逐个 draw
    /// (at:in:) 渲入图像上下文（片段自带面
    /// 饰/胶囊/字形全量绘制）；缘饰子视图
    /// （勾选钮/提示标题）以其 layer 随后合
    /// 成（层序 = 片段 → 缘饰，与活视图同序）。
    func snapshot(forBlockId id: String)
        -> (image: UIImage, box: CGRect, ink: Int,
            inkRect: CGRect?)? {
        guard let tv = tvRef,
              let box = segmentBoxes[id],
              let lm = tv.textLayoutManager
        else { return nil }
        let rect = CGRect(
            x: 0, y: box.top, width: tv.bounds.width,
            height: box.height)
        guard rect.height > 0, rect.width > 0
        else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = tv.window?.screen.scale
            ?? UIScreen.main.scale
        let renderer = UIGraphicsImageRenderer(
            size: rect.size, format: format)
        let inset = tv.textContainerInset
        let img = renderer.image { ctx in
            let cg = ctx.cgContext
            // 编辑面层先行（层序 = 面 → 片段字
            // 形 → 缘饰，与活视图同序）。
            for (_, layer) in faceLayers
            where layer.frame.intersects(rect) {
                cg.saveGState()
                cg.translateBy(
                    x: -rect.minX, y: -rect.minY)
                layer.render(in: cg)
                cg.restoreGState()
            }
            let docStart = lm.documentRange.location
            lm.enumerateTextLayoutFragments(
                from: docStart, options: [.ensuresLayout]
            ) { frag in
                let fr = frag.layoutFragmentFrame
                let viewRect = CGRect(
                    x: fr.origin.x + inset.left,
                    y: fr.origin.y + inset.top,
                    width: fr.width, height: fr.height)
                if viewRect.intersects(rect) {
                    frag.draw(at: CGPoint(
                        x: viewRect.minX - rect.minX,
                        y: viewRect.minY - rect.minY),
                        in: cg)
                }
                return true
            }
            for pool in [edgeButtons, edgeTitles] {
                for (_, v) in pool
                where v.frame.intersects(rect) {
                    cg.saveGState()
                    cg.translateBy(
                        x: v.frame.minX - rect.minX,
                        y: v.frame.minY - rect.minY)
                    v.layer.render(in: cg)
                    cg.restoreGState()
                }
            }
        }
        let scan = Self.inkScan(img)
        return (img, rect, scan.count, scan.rect)
    }
}

// MomentEditorModelMdHandoff.swift：EditorModel 作用域拆分（MD 编辑→预览交接面 + 行面判读面（math/display/video surface，2026-12-10 SZ216 体量锁迁入））
// 体量锁 [216] 合流拆分·纯搬移、行为等价；自 MomentEditorModelMd.swift 迁出。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    /// 编辑→预览同拍交接单点（fix_ios_h3_
    /// flash）：清 editing（分型 run→single、
    /// 宿主换 BlockRow 预览）与尾随空段物化
    /// 必须在同一无动画事务内完成——辞焦引
    /// 发的键盘收起动画事务若被行插入/移除
    /// 继承，标题行与尾随行两行淡入闪白条；
    /// disablesAnimations 使交接恒同帧落定、
    /// 无中间空白/淡入帧。两协调器失焦链与
    /// commitMdEdit 兜底三路同调本点，决策
    /// 记行（锚块/尾随增量）供 Diag 对账：
    /// handoff 行在而 branch preview 不至 =
    /// 行重评断，trails 增量与物化行互证。
    func endEditingToPreview(_ blockId: String) {
        // 提交边界物化（混排扩大 F2）：含原子段
        // 交接前物化字面 MD（手打/粘贴/导入存量
        // 懒物化统一承接），预取/尾随判据读物化
        // 后真值；纯文本段不物化保双态。
        if let block = blocks.first(
            where: { $0.id == blockId }) {
            commitMaterializeMixSegment(
                block, via: "handoff")
        }
        // 公式预取（fix_ios_formula_trait_flash）：
        // 交接前按预览同键请图（块级 16/display、
        // 行内正文档），渲染与辞焦/行换面并行，
        // 预览挂载常态直达 ready、不闪 pending
        // 空面。entry 幂等（在飞/已落定零重发）。
        if let block = blocks.first(
            where: { $0.id == blockId }) {
            var maths: [(tex: String,
                         display: Bool)] = []
            Self.mdCollectMathPairs(
                mdBlocks(for: block), into: &maths)
            let size = Marks.dynFont(size: 16)
                .pointSize
            // 明暗认 key window trait（呈现面真
            // 值），不认 ambient current。
            let dark = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })?
                .traitCollection.userInterfaceStyle
                == .dark
            for m in maths {
                _ = MathImageStore.shared.entry(
                    tex: m.tex,
                    fontSize: m.display ? 16 : size,
                    display: m.display, dark: dark)
            }
            if !maths.isEmpty {
                DiagLog.shared.log(.trace,
                    "EDIT md math prefetch "
                    + "\(blockId) n=\(maths.count)")
            }
        }
        var trails = 0
        var txn = Transaction()
        txn.disablesAnimations = true
        withTransaction(txn) {
            editingBlockId = nil
            trails = materializeMdTrails()
        }
        DiagLog.shared.log(.info,
            "EDIT md handoff \(blockId) "
            + "key=\(blockId) anim=off "
            + "trails=+\(trails)")
    }

    /// 尾随空段物化（Web materialize_trails 口径）：块级
    /// 预览段（列表段除外）之后接文末/原子块/列表段/另
    /// 一预览段时，补一真实空段落（会落盘）；编辑中块
    /// 跳过、失焦时再补。重复调用幂等。
    /// 返回本次物化增量（交接记行对账用）。
    @discardableResult
    func materializeMdTrails() -> Int {
        var inserted = 0
        var i = 0
        while i < blocks.count {
            let b = blocks[i]
            if isBlockPreviewPara(b),
               mdKind(for: b) != "list",
               editingBlockId != b.id {
                var need = false
                if i + 1 >= blocks.count {
                    need = true
                } else {
                    let next = blocks[i + 1]
                    need = BlockKind.trailAfterAtomic
                        .contains(next.type)
                        || next.isList
                        || mdKind(for: next) == "list"
                        || isBlockPreviewPara(next)
                }
                if need {
                    blocks.insert(BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "paragraph",
                        "children": [["text": ""]],
                    ]), at: i + 1)
                    inserted += 1
                    i += 2
                    continue
                }
            }
            i += 1
        }
        if inserted > 0 {
            scheduleSave()
            // 物化是真实改文档（会落盘）：补一行可稽
            // （audit_full_20261129 A-6）——同类物化
            // （空篇种子/落锚）皆有 Diag 行，独此路旧
            // 形态无行，空段去向无从对账。
            DiagLog.shared.log(.info,
                "EDIT md trails materialized +\(inserted)" + " src=editor-mix")
        }
        return inserted
    }

    /// 行面 math 判读（fix_math_render_chain，
    /// editor.blockRow 的 math 状态源）：解析树
    /// 内每个公式段的呈现态——行内与块级均走
    /// MathImageStore 的 peek（无副作用、不触
    /// 发渲染请求：unrequested = 预览从未请求
    /// 过、pending = 已请求未落定、ready/
    /// failed = 终态）。块级支改判沿革
    /// （refactor_math_jsc_svg E16）：块级随
    /// 行内同换入 store（display 维度、字号恒
    /// 16 与块级呈现面同值）后，旧「块级恒记
    /// display」退役、改读 peek 三态。无公式
    /// 段回 "-"。判读面与呈现面分开：读态不
    /// 改态，场景/桥据此分清断点在哪一环。
    func mdMathSurfaceState(for block: BlockState)
        -> String {
        var maths: [(tex: String, display: Bool)] = []
        Self.mdCollectMathPairs(mdBlocks(for: block),
                                into: &maths)
        if maths.isEmpty { return "-" }
        let size = Marks.dynFont(size: 16).pointSize
        let dark = UIApplication.shared.windows
            .first(where: { $0.isKeyWindow })?
            .traitCollection.userInterfaceStyle
            == .dark
        return maths.map { m in
            let st: String
            if m.display {
                switch MathImageStore.shared.peek(
                    tex: m.tex, fontSize: 16,
                    display: true, dark: dark) {
                case .ready: st = "ready"
                case .failed: st = "failed"
                case .pending: st = "pending"
                case nil: st = "unrequested"
                }
            } else {
                switch MathImageStore.shared.peek(
                    tex: m.tex, fontSize: size,
                    dark: dark) {
                case .ready: st = "ready"
                case .failed: st = "failed"
                case .pending: st = "pending"
                case nil: st = "unrequested"
                }
            }
            return "\(m.tex)=\(st)"
        }.joined(separator: ",")
    }

    /// 行面 display 判读（fix_math_display_
    /// link，editor.blockRow 的 display 状态
    /// 源）：活承载实际入串的附件合计（MdDis-
    /// playRegistry，只由承载从其活 UITextView
    /// 同步）——与 math 键（store 态）成对区分
    /// 「图已生成」与「图已入串上屏」：math=
    /// ready 而 display=-/attach:0 = 呈现环
    /// 断。无活承载（编辑态/未挂载/纯块级公式
    /// 块）回 "-"。
    func mdDisplaySurfaceState(for block: BlockState)
        -> String {
        guard mdKind(for: block) != "none" else {
            return "-"
        }
        if let n = MdDisplayRegistry.shared
            .attachTotal(blockId: block.id) {
            return "attach:\(n)"
        }
        return "-"
    }

    /// 行面 video 判读（diag_gaps_fill，
    /// editor.blockRow 的 video 状态源）：视频
    /// 块活承载的呈现态（VideoPresentRegistry，
    /// 只由 VideoBlockView 登记/注销、读时从活
    /// holder 派生 poster/ready/playing/
    /// buffering/failed/nosource）。非视频块与
    /// 无活承载（未挂载）回 "-"，与 math/
    /// display 键同口径；与 VIDEO prepare/
    /// present 记行成对区分「备源成」与「呈
    /// 现达」。
    func videoSurfaceState(for block: BlockState)
        -> String {
        guard block.type == "video" else {
            return "-"
        }
        return VideoPresentRegistry.shared.state(
            blockId: block.id) ?? "-"
    }

    private static func mdCollectMathPairs(
        _ node: Any,
        into out: inout [(tex: String, display: Bool)]) {
        if let d = node as? [String: Any] {
            if let mv = d["Math"] as? [String: Any],
               let tex = mv["tex"] as? String {
                // display 缺键 = 顶层块级（见
                // mdCollectMath 同注）。
                out.append((tex: tex,
                            display: (mv["display"]
                                as? Bool) ?? true))
            }
            for v in d.values {
                mdCollectMathPairs(v, into: &out)
            }
        } else if let a = node as? [Any] {
            for v in a { mdCollectMathPairs(v, into: &out) }
        }
    }
}

extension EditorModel {
    // ── 混排物化接入面（F2 扩大根治）：物化本体
    // 单点在 MomentAtomKind.materializeMixSegment，
    // 本面只管何时物化（提交边界/forge 守卫/卡
    // 拆段保文本），不另写第二份物化文法。

    /// 含行内原子段判定单点（接入面共读；mdKind
    /// 原子门同判据，不另立型集）。
    func segmentHasInlineAtom(
        _ b: BlockState) -> Bool {
        b.runs.contains {
            ($0["_atom"] as? [String: Any])
                .map(BlockState.isInlineAtom) == true
        }
    }

    /// 含原子段先物化（斜杠缺口/forge/拆段共用）：
    /// 纯文本段回 nil 零改动保双态，含原子段物化
    /// 字面 MD 并回结构化映射供落点/选区换算
    /// （映射读面在 MomentEditorModelMixMap）。
    func materializeAtomSegment(
        _ b: BlockState) -> MixMap? {
        guard segmentHasInlineAtom(b)
        else { return nil }
        return materializeMixSegment(b)
    }

    /// 卡块拆段保文本（F2-4，比照 table 拆段）：
    /// imgTextCard/musicCard 无行内原子形，段内
    /// 有文时整段换卡吞文——改按落点拆前后段
    /// （原文 runs 逐字保、原子身份随段、含原子
    /// +字面先物化），卡插中间，空侧不留空段。
    /// token 已由 executeSlash 剥离、落点为
    /// slashTokenStart；选区文不吞、随前后段保
    /// 留。仅顶层 paragraph/todo 宿主，余回
    /// false 走既有整段换卡（空段本体）。
    func splitSegmentForCard(
        _ act: String, on b: BlockState) -> Bool {
        guard b.type == "paragraph"
                || b.type == "todo",
              let idx = blocks.firstIndex(
                where: { $0 === b })
        else { return false }
        var cut = slashTokenStart
        if let map = materializeAtomSegment(b) {
            cut = mapMixOffset(map, cut)
        }
        let total = b.text.count
        cut = max(0, min(cut, total))
        let before = sliceRuns(b.runs, from: 0,
                               to: cut)
        let after = sliceRuns(b.runs, from: cut,
                              to: total)
        func nonEmpty(_ runs: [[String: Any]])
            -> Bool {
            runs.contains {
                !(($0["text"] as? String ?? "")
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines)
                    .isEmpty)
                    || $0["_atom"] != nil
            }
        }
        guard nonEmpty(before) || nonEmpty(after)
        else { return false }
        let cardId = "b-" + UUID().uuidString
            .prefix(8).lowercased()
        let card: BlockState
        if act == "musicCard" {
            card = BlockState(node: [
                "id": cardId, "type": "musicCard",
                "status": "input", "url": "",
            ])
        } else {
            let ph = Lang.t(
                SlashCmds.spec(act)?.seedKey ?? "")
            card = BlockState(node: [
                "id": cardId, "type": act,
                "text": ph,
            ])
            card.text = ph
        }
        func paraBlock(
            _ runs: [[String: Any]]) -> BlockState {
            let p = BlockState(node: [
                "id": "b-" + UUID().uuidString
                    .prefix(8).lowercased(),
                "type": "paragraph",
                "children": BlockState
                    .childrenFrom(runs: runs),
            ])
            p.runs = runs
            p.text = runs.compactMap {
                $0["text"] as? String }.joined()
            return p
        }
        var afterBlock: BlockState?
        if nonEmpty(before) {
            // 触发块留作前段（型别/勾选保真）。
            b.runs = before
            b.text = before.compactMap {
                $0["text"] as? String }.joined()
            b.node = ["id": b.id, "type": b.type,
                      "children": BlockState
                        .childrenFrom(runs: before)]
            b.nodeVersion += 1
            var insert = [card]
            if nonEmpty(after) {
                afterBlock = paraBlock(after)
                insert.append(afterBlock!)
            }
            blocks.insert(contentsOf: insert,
                          at: idx + 1)
        } else {
            // 无前段：卡插触发块前，触发块留作
            // 后段（身份/落点账不断）。
            b.runs = after
            b.text = after.compactMap {
                $0["text"] as? String }.joined()
            b.node = ["id": b.id, "type": b.type,
                      "children": BlockState
                        .childrenFrom(runs: after)]
            b.nodeVersion += 1
            afterBlock = b
            blocks.insert(card, at: idx)
        }
        if act == "musicCard" {
            if afterBlock == nil {
                _ = trailingParagraph(after: card)
            }
            focusMusicId = card.id
        } else {
            let focus = afterBlock
                ?? trailingParagraph(after: card)
            noteFocusSessionBegan(focus.id)
            focusBlockId = focus.id
            focusCaretEnd = false
            pendingCaretOffset = 0
            pendingSelectionLength = 0
        }
        DiagLog.shared.log(.info,
            "EDIT card split \(act) \(b.id) "
            + "before=\(nonEmpty(before) ? 1 : 0) "
            + "after=\(nonEmpty(after) ? 1 : 0)")
        return true
    }
}

extension EditorModel {
    /// 原子段行内标记落 runs 标记（混排加粗显原始
    /// 骨架根治）：含原子段永不进 MD 预览、字面定
    /// 界符恒源码面——五标记型改落 runs 标记（选
    /// 区 markRunRange、无选区标记种子选中），段
    /// 内既有字面 MD 先物化；余回 false 走字面双态。
    func applyInlineMarkInAtomSegment( _ act: String, on b: BlockState, selStart: Int, selLen: Int) -> Bool {
        let markKeys: Set<String> = ["bold", "italic", "code", "strikethrough", "highlight"]
        // formula 选区含原子否决保身份（I4）：字面
        // $…$ 包原子占位恒骨架残留，选区原文全保、
        // 落点回选区首（Web formula veto 同口径）。
        if act == "formula",
           selContainsAtom(b, start: selStart,
                           len: selLen) {
            focusBlockId = b.id; focusCaretEnd = false
            pendingCaretOffset = selStart
            pendingSelectionLength = selLen
            DiagLog.shared.log(.info,
                "EDIT slash formula veto "
                + "sel-atom-preserve \(b.id) src=editor-md")
            return true
        }
        guard markKeys.contains(act), b.runs.contains(where: {
            ($0["_atom"] as? [String: Any]).map(BlockState.isInlineAtom) == true
        }) else { return false }
        var s = selStart, l = selLen
        var at = slashTokenStart
        if let map = materializeMixSegment(b) {
            if l > 0 {
                (s, l) = mapMixRange(
                    map, start: s, len: l)
            }
            at = mapMixOffset(map, at)
        }
        if l > 0 {
            pendingSelectionLength = 0
            markRunRange(b, start: s, len: l, key: act)
            // 真实套用区间回写（F2-6）：物化映射
            // 后区间，选区入口回投只读本面。
            slashSession.appliedStart = s
            slashSession.appliedLen = l
            pendingCaretOffset = s + l
        } else {
            let seed = Lang.t(SlashCmds.spec(act)? .seedKey ?? "")
            insertRun(b, at: at, run: ["text": seed, act: true])
            pendingCaretOffset = at
            pendingSelectionLength = seed.count
            DiagLog.shared.log(.info, "EDIT slash inline seed selected act=\(act) len=\(seed.count) src=0 \(b.id)")
        }
        focusBlockId = b.id
        focusCaretEnd = false
        return true
    }
}

// 混排物化本体（线 I3 自 MomentAtomKind 迁入，
// 体量锁 1000 行）：文法读 core mark_grammar
// 单源跨度、升格正文经 markedChildren 构造。
extension EditorModel {
    /// 混排物化单点（fix_ios_mix_head_bold）：含
    /// 原子段永不进 MD 预览，字面 MD 转真混排——
    /// 块骨架行逐行升格原子（标题/引用/callout/
    /// 单行围栏/待办/列表/分隔线/单行 $$）、行内
    /// 标记剥定界符落 runs 标记（formula 升原子），
    /// 既有原子/runs 标记原样保留。表格组/多行围
    /// 栏逐行豁免逐字保留（F2-5）、余行照常；表
    /// 格判据 core 同源 mdClassify 双行验分隔行
    /// （table_aligns），未闭合围栏按段尾闭合。
    /// 回结构化映射（偏移表 + 组跨度表，线X
    /// 项2），无可物化回 nil 零改动。
    func materializeMixSegment( _ b: BlockState) -> MixMap? {
        struct Cell {
            var ch: Character
            var run: [String: Any]
            var old: Int
        }
        var cells: [Cell] = []
        var pos = 0
        for r in b.runs {
            for ch in (r["text"] as? String ?? "") {
                cells.append(Cell(ch: ch, run: r, old: pos))
                pos += 1
            }
        }
        guard !cells.isEmpty else { return nil }
        let oldLen = pos
        // 按行切（换行格独立保留）。
        var lines: [[Cell]] = [[]]
        var breaks: [Cell] = []
        for c in cells {
            if c.ch == "\n" {
                breaks.append(c)
                lines.append([])
            } else {
                lines[lines.count - 1].append(c)
            }
        }
        func lineText(_ l: [Cell]) -> String {
            String(l.map { $0.ch })
        }
        func hasAtom(_ l: [Cell]) -> Bool {
            l.contains {
                ($0.run["_atom"] as? [String: Any]) .map(BlockState.isInlineAtom)
                    == true
            }
        }
        // 升格正文标记构造（线 I3）：core
        // marked_children 落带标记 children，
        // 整替 stripDelims 剥定界丢语义。
        func markedKids(_ t: String)
            -> [[String: Any]] {
            Self.markedChildren(t)
        }
        func markedLinesKids(_ lines: [String])
            -> [[String: Any]] {
            var out: [[String: Any]] = []
            for (idx, line) in lines.enumerated() {
                if idx > 0 {
                    out.append(["text": "\n"])
                }
                out += markedKids(line)
            }
            return out.isEmpty ? [["text": ""]] : out
        }
        var outCells: [Cell] = []
        var map = [Int](repeating: -1, count: oldLen + 1)
        var groups: [MixMap.Group] = []
        var changed = false
        var lineAtoms = 0
        var markCount = 0
        var exemptLines = 0
        var codeLangs = 0
        // 发射一格：旧偏移映射落新位。
        func emit(_ c: Cell) {
            map[c.old] = outCells.count
            outCells.append(c)
        }
        // 整组升格原子（线X项2 正文首感知）：
        // 旧偏移 ≤ 正文首落原子前、> 正文首落
        // 原子后——旧单值右吸附（组首前、余全
        // 后）使组内选区起点塌零长、正文首光
        // 标跳至原子后不连续。组跨度入表供区
        // 间扩张（mapMixRange）。
        func emitAtom(_ group: [Cell], node: [String: Any], bodyStart: Int) {
            let at = outCells.count
            for c in group {
                map[c.old] = c.old <= bodyStart ? at : at + 1
            }
            groups.append(MixMap.Group( oldStart: group.first?.old ?? oldLen, oldEnd: (group.last?.old ?? oldLen - 1) + 1, bodyStart: bodyStart, newPos: at))
            outCells.append(Cell( ch: Character( BlockState.atomPlaceholder), run: BlockState.inlineAtomRun(node), old: group.first?.old ?? oldLen))
            changed = true
            lineAtoms += 1
        }
        // 豁免行逐字发射（表格组/多行围栏，含行
        // 后换行格；组内标记不物化）。
        func emitVerbatim(_ idx: Int) {
            lines[idx].forEach(emit)
            if idx < breaks.count {
                emit(breaks[idx])
            }
            exemptLines += 1
        }
        // 普通行：字面标记物化（线 I3 core 文法
        // 单源跨度逐格叠加：嵌套标记同格叠键、
        // 定界符格映射落内文首/尾、formula 升公式
        // 原子、link 落 _link、escape 剥反斜杠；
        // 脚注/图片/引用式链接无字段面保字面；
        // 含原子占位的跨度不物化）。
        func emitPlain(_ l: [Cell]) {
            let text = lineText(l)
            let ns = text as NSString
            let spans = Self.inlineMarkSpans(text)
                .filter { sp in
                    !ns.substring(with: sp.full)
                        .contains(BlockState
                            .atomPlaceholder)
                }
            func literal(_ sp: InlineMarkSpan) -> Bool {
                sp.kind == "footnote"
                    || sp.kind == "image"
                    || (sp.kind == "link"
                        && sp.href == nil)
            }
            let material = spans.filter { !literal($0) }
            guard !material.isEmpty else {
                l.forEach(emit)
                return
            }
            // UTF16 偏移→行内格序。
            func cellIdx(_ u: Int) -> Int {
                ns.substring(to: u).count
            }
            struct SpanCells {
                var sp: InlineMarkSpan
                var fs: Int; var fe: Int
                var is_: Int; var ie: Int
            }
            let scs = spans.map { sp in
                SpanCells(
                    sp: sp,
                    fs: cellIdx(sp.full.location),
                    fe: cellIdx(sp.full.location
                        + sp.full.length),
                    is_: cellIdx(sp.inner.location),
                    ie: cellIdx(sp.inner.location
                        + sp.inner.length))
            }
            var i = 0
            while i < l.count {
                // formula 整跨升原子（嵌套外层标记
                // 不入原子 run，与旧口径同）。
                if let f = scs.first(where: {
                    $0.sp.kind == "formula"
                        && $0.fs == i
                }) {
                    let tex = ns.substring(
                        with: f.sp.inner)
                    emitAtom(
                        Array(l[f.fs..<f.fe]),
                        node: BlockState
                            .makeInlineAtom(
                                type: "formula",
                                text: tex),
                        bodyStart: l[f.fs].old
                            + (f.is_ - f.fs))
                    markCount += 1
                    i = f.fe
                    continue
                }
                var drop = false
                var marks: [String] = []
                var link: String? = nil
                for sc in scs
                where i >= sc.fs && i < sc.fe
                    && !literal(sc.sp) {
                    if i < sc.is_ || i >= sc.ie {
                        drop = true
                        continue
                    }
                    switch sc.sp.kind {
                    case "bold", "italic",
                         "strikethrough", "code",
                         "highlight":
                        marks.append(sc.sp.kind)
                    case "boldItalic":
                        marks += ["bold", "italic"]
                    case "link":
                        link = sc.sp.href
                    default:
                        break
                    }
                }
                if drop {
                    map[l[i].old] = outCells.count
                    i += 1
                    continue
                }
                var c = l[i]
                var r = c.run
                for m in marks { r[m] = true }
                if let link {
                    r["_link"] = link
                    r["underline"] = true
                }
                c.run = r
                emit(c)
                i += 1
            }
            changed = true
            markCount += material.filter {
                $0.kind != "formula"
            }.count
        }
        let mdLines = b.type == "paragraph"
        var i = 0
        while i < lines.count {
            let l = lines[i]
            let text = lineText(l)
            let trimmed = text.trimmingCharacters( in: .whitespaces)
            // 表格组逐行豁免（F2-5）：表头+分隔
            // 行经 core 同源 mdClassify 双行判
            // table（table_aligns 验分隔行/列数，
            // 无分隔行 | 行非表格照常物化）；组行
            // （表头/分隔/含 | 数据行）逐字保留。
            if mdLines, !hasAtom(l),
               i + 1 < lines.count,
               !hasAtom(lines[i + 1]),
               text.contains("|"),
               mdClassify(text: text + "\n"
                   + lineText(lines[i + 1]))
                   == "table" {
                var j = i
                while j < lines.count,
                      !hasAtom(lines[j]),
                      lineText(lines[j])
                          .contains("|") {
                    emitVerbatim(j)
                    j += 1
                }
                i = j
                continue
            }
            // 代码围栏组：单行正文升代码原子；多
            // 行/空围栏逐行豁免逐字保留（围栏内不
            // 物化标记）、余行照常；未闭合围栏按
            // 段尾闭合（组至段尾）。
            if mdLines, !hasAtom(l),
               trimmed.hasPrefix("```")
                || trimmed.hasPrefix("~~~") {
                var j = i + 1
                var body: [String] = []
                var group = l
                var closed = false
                while j < lines.count {
                    group += [breaks[j - 1]]
                        + lines[j]
                    let t = lineText(lines[j])
                        .trimmingCharacters(
                            in: .whitespaces)
                    if t.hasPrefix("```")
                        || t.hasPrefix("~~~") {
                        closed = true
                        break
                    }
                    body.append(lineText(lines[j]))
                    j += 1
                }
                let last = closed
                    ? j : lines.count - 1
                var eff = body
                // 未闭合尾随空行是段尾换行伪影，
                // 不计正文行；闭合围栏空行是正文。
                while !closed,
                      eff.last?.trimmingCharacters(
                        in: .whitespaces).isEmpty
                        == true {
                    eff.removeLast()
                }
                // 围栏语言收字段（I2，F1 登记收口）：
                // 开行 info 首词归一入 attrs.lang。
                if eff.count == 1 {
                    let lang = BlockState
                        .normalizeCodeLang(String(
                            trimmed.drop(while: {
                                $0 == "`" || $0 == "~"
                            })))
                    if lang != nil { codeLangs += 1 }
                    // 正文首 = 开行后首行首（围栏
                    // 正文逐字保，行首空白属正文）。
                    emitAtom(group, node: BlockState
                        .makeInlineAtom(
                            type: "codeBlock",
                            text: eff[0], lang: lang),
                        bodyStart: (group.first?.old
                            ?? oldLen) + l.count + 1)
                    if last < breaks.count {
                        emit(breaks[last])
                    }
                } else {
                    for k in i...last {
                        emitVerbatim(k)
                    }
                }
                i = last + 1
                continue
            }
            // 引用组（286 混排直打）：连续引用
            // 行升一 quote 原子（多行正文保行
            // 界），旧逐行单原子把多行引用拆碎。
            if mdLines, !hasAtom(l),
               trimmed.hasPrefix(">"),
               !trimmed.hasPrefix("> [!") {
                var group = l
                var body: [String] = []
                var j = i
                while j < lines.count,
                      !hasAtom(lines[j]) {
                    let lt = lineText(lines[j])
                        .trimmingCharacters(
                            in: .whitespaces)
                    guard lt.hasPrefix(">"),
                          !lt.hasPrefix("> [!")
                    else { break }
                    if j > i {
                        group += [breaks[j - 1]]
                            + lines[j]
                    }
                    var bt = String(lt.dropFirst())
                    if bt.hasPrefix(" ") {
                        bt = String(bt.dropFirst())
                    }
                    body.append(bt)
                    j += 1
                }
                // 完整骨架才升格（286）：">" 单
                // 字/空引用体不完整恒普通文本，
                // 不产破损空 chip。
                if body.contains(where: {
                    !$0.trimmingCharacters(
                        in: .whitespaces).isEmpty
                }) {
                    // 正文首认首行真形（MIXMAP-3）：
                    // old+lead+1+(空格?1:0)——缩进
                    // 引用 lead 入账、">甲" 无空格
                    // 不多吞正文首字；旧硬编码 +2
                    // 两形皆错位。
                    let old = l.first?.old ?? oldLen
                    let lead = text.prefix(
                        while: { $0 == " "
                            || $0 == "\t" }).count
                    let tc = Array(text)
                    let gtSpace = lead + 1 < tc.count
                        && tc[lead + 1] == " "
                        ? 1 : 0
                    emitAtom(group, node: BlockState
                        .makeInlineAtom(
                            type: "quote",
                            children:
                                markedLinesKids(body)),
                        bodyStart: old + lead + 1
                            + gtSpace)
                } else {
                    group.forEach(emit)
                }
                i = j - 1
                if i < breaks.count {
                    emit(breaks[i])
                }
                i += 1
                continue
            }
            // callout 组：头行 + 续引用行升一原子。
            if mdLines, !hasAtom(l), trimmed.hasPrefix("> [!"), let close = trimmed.firstIndex( of: "]") {
                let variant = String(trimmed[ trimmed.index( trimmed.startIndex, offsetBy: 4)..<close]) .lowercased()
                var group = l
                // 头行正文入 body 首行（F1）：core 头行尾巴=自定义标题，callout 节点无标题字段（calloutTitle 只回变体默认）不入 attrs 冒充，首行保真不丢字（种子 mx7/st8 单行形）；折叠符 +/- 同 core 剥。
                var tail = String(trimmed[trimmed.index(after: close)...])
                if tail.hasPrefix("+") || tail.hasPrefix("-") { tail = String(tail.dropFirst()) }
                tail = tail.trimmingCharacters(in: .whitespaces)
                var body: [String] = tail.isEmpty ? [] : [tail]
                var j = i + 1
                while j < lines.count, lineText(lines[j]) .trimmingCharacters( in: .whitespaces) .hasPrefix(">") {
                    group += [breaks[j - 1]]
                        + lines[j]
                    var t = lineText(lines[j]) .trimmingCharacters( in: .whitespaces)
                    t = String(t.dropFirst())
                    if t.hasPrefix(" ") {
                        t = String(t.dropFirst())
                    }
                    body.append(t)
                    j += 1
                }
                // 正文首：头行尾巴首字；尾巴空则
                // 续行正文首（无续行回组止）。
                var calloutBody = (group.last?.old
                    ?? oldLen - 1) + 1
                if !tail.isEmpty {
                    let tc = Array(text)
                    if let closeIdx = tc
                        .firstIndex(of: "]") {
                        var k = closeIdx + 1
                        if k < tc.count,
                           tc[k] == "+"
                            || tc[k] == "-" {
                            k += 1
                        }
                        while k < tc.count,
                              tc[k] == " " {
                            k += 1
                        }
                        calloutBody = (l.first?.old
                            ?? oldLen) + k
                    }
                } else if i + 1 < lines.count,
                          let nl = lines[i + 1].first {
                    let nc = Array(
                        lineText(lines[i + 1]))
                    var k = 0
                    while k < nc.count,
                          nc[k] == " "
                            || nc[k] == "\t" {
                        k += 1
                    }
                    if k < nc.count, nc[k] == ">" {
                        k += 1
                        if k < nc.count,
                           nc[k] == " " {
                            k += 1
                        }
                    }
                    calloutBody = nl.old + k
                }
                if ["note", "tip", "important", "warning", "caution"].contains(variant), body.contains(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
                    emitAtom(group, node: BlockState .makeInlineAtom( type: "callout", variant: variant, children: markedLinesKids(body)), bodyStart: calloutBody)
                } else {
                    group.forEach(emit)
                }
                i = j - 1
                if i < breaks.count { emit(breaks[i]) }
                i += 1; continue
            }
            // 单行骨架升格（逐型；正文首随型传
            // emitAtom，divider 无正文回组止）。
            var node: [String: Any]?
            var bodyStart = (l.last?.old
                ?? oldLen - 1) + 1
            if mdLines, !hasAtom(l) {
                let base = l.first?.old ?? oldLen
                let lead = text.prefix(
                    while: { $0 == " "
                        || $0 == "\t" }).count
                let hashes = text.prefix( while: { $0 == "#" }).count
                // 完整骨架才升格（286）：空体骨架
                // 行（"# "/"- [ ] "/"> " 等）不完
                // 整恒普通文本，不产空 chip。
                if (1...3).contains(hashes), text.dropFirst(hashes) .hasPrefix(" "), !text.dropFirst(hashes + 1).trimmingCharacters(in: .whitespaces).isEmpty {
                    node = BlockState.makeInlineAtom( type: "heading\(hashes)", children: markedKids(String( text.dropFirst( hashes + 1))))
                    bodyStart = base + hashes + 1
                } else if trimmed.hasPrefix("> "), !trimmed.hasPrefix( "> [!"), !trimmed.dropFirst(2).trimmingCharacters(in: .whitespaces).isEmpty {
                    node = BlockState.makeInlineAtom( type: "quote", children: markedKids(String( trimmed.dropFirst(2))))
                    bodyStart = base + lead + 2
                } else if (trimmed.hasPrefix( "- [ ] ")
                    || trimmed.hasPrefix( "- [x] ")
                    || trimmed.hasPrefix( "- [X] ")),
                    !trimmed.dropFirst(6).trimmingCharacters(in: .whitespaces).isEmpty {
                    var n = BlockState.makeInlineAtom( type: "todo", children: markedKids(String( trimmed.dropFirst(6))))
                    if !trimmed.hasPrefix("- [ ]") {
                        var attrs = n["attrs"]
                            as? [String: Any] ?? [:]
                        attrs["checked"] = true
                        n["attrs"] = attrs
                    }
                    node = n
                    bodyStart = base + lead + 6
                } else if (trimmed.hasPrefix("- ")
                    || trimmed.hasPrefix("+ ")),
                    !trimmed.dropFirst(2).trimmingCharacters(in: .whitespaces).isEmpty {
                    node = BlockState.makeInlineAtom( type: "bulletList", children: markedKids(String( trimmed.dropFirst(2))))
                    bodyStart = base + lead + 2
                } else if let dot = trimmed .firstIndex(of: "."), dot > trimmed.startIndex, trimmed[..<dot].allSatisfy( { $0.isNumber }), trimmed[trimmed.index( after: dot)...] .hasPrefix(" "), !trimmed[trimmed.index( dot, offsetBy: 2)...].trimmingCharacters(in: .whitespaces).isEmpty {
                    var n = BlockState.makeInlineAtom( type: "numberList", children: markedKids(String( trimmed[trimmed.index( dot, offsetBy: 2)...])))
                    let start = Int(trimmed[..<dot]) ?? 1 // 起始号入 attrs.start 保真（F1，>1 才落键同 core/atomWithBody）
                    if start > 1 { var a = n["attrs"] as? [String: Any] ?? [:]; a["start"] = start; n["attrs"] = a }
                    node = n
                    bodyStart = base + lead
                        + trimmed[..<dot].count + 2
                } else if ["---", "***", "___"] .contains(trimmed) {
                    node = BlockState.makeInlineAtom( type: "divider", text: "")
                } else if trimmed.hasPrefix("$$"), trimmed.hasSuffix("$$"), trimmed.count > 4 {
                    node = BlockState.makeInlineAtom( type: "mathBlock", text: String(trimmed .dropFirst(2) .dropLast(2)))
                    bodyStart = base + lead + 2
                }
            }
            if let node, !l.isEmpty { emitAtom(l, node: node, bodyStart: bodyStart) } else { emitPlain(l) }
            if i < breaks.count { emit(breaks[i]) }
            i += 1
        }
        guard changed else { return nil }
        map[oldLen] = outCells.count
        // 相邻同属性格合并 runs（原子格恒独立）。
        var runs: [[String: Any]] = []
        for c in outCells {
            if var last = runs.last, last["_atom"] == nil, c.run["_atom"] == nil, NSDictionary(dictionary: last) .isEqual(to: {
                       var r = c.run
                       r["text"] = last["text"]
                       return r
                   }()) {
                last["text"] = (last["text"]
                    as? String ?? "")
                    + String(c.ch)
                runs[runs.count - 1] = last
            } else {
                var r = c.run
                r["text"] = String(c.ch)
                runs.append(r)
            }
        }
        b.runs = runs
        b.text = String(outCells.map { $0.ch })
        b.node = ["id": b.id, "type": b.type, "children": BlockState .childrenFrom(runs: runs)]
        b.nodeVersion += 1
        DiagLog.shared.log(.info, "EDIT mix materialize \(b.id) "
            + "lineAtoms=\(lineAtoms) "
            + "groups=\(groups.count) "
            + "marks=\(markCount) "
            + "exempt=\(exemptLines) langs=\(codeLangs) "
            + "grammar=core-mark "
            + "len=\(oldLen)->\(outCells.count)")
        return MixMap(offsets: map, groups: groups)
    }
}

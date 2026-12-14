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
                "EDIT md trails materialized +\(inserted)")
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

    /// 物化偏移映射读面（旧偏移钳制后查表）。
    func mapMixOffset(_ map: [Int],
                      _ x: Int) -> Int {
        map[max(0, min(x, map.count - 1))]
    }

    /// 含原子段先物化（斜杠缺口/forge/拆段共用）：
    /// 纯文本段回 nil 零改动保双态，含原子段物化
    /// 字面 MD 并回偏移表供落点/选区换算。
    func materializeAtomSegment(
        _ b: BlockState) -> [Int]? {
        guard segmentHasInlineAtom(b)
        else { return nil }
        return materializeMixSegment(b)
    }

    /// 提交边界物化（F2-1）：含原子段在交接时
    /// （endEditingToPreview/commitMdEdit/会话
    /// 转移 landEditingSession）物化字面 MD——
    /// 手打定界符/粘贴/导入存量懒物化统一承接，
    /// 不再只靠斜杠两调用点。组字 marked 未提交
    /// 不物化（组字文非正文事实，下次交接再承
    /// 接）；交接后本段无 caret，焦点转移落他段
    /// 时他段落点按块身份+块内偏移锚还原、本段
    /// 长度变化不扰。撤销不另压步（undo=fold）：
    /// 文本爆发/结构 op 的返回点快照恒在物化前，
    /// 物化并入既有步一次撤销同回；无编辑的存量
    /// 懒物化与尾随段物化同口径不设步（语义等价
    /// 归一、非用户编辑）。纯文本段不物化保双态。
    @discardableResult
    func commitMaterializeMixSegment(
        _ b: BlockState, via: String) -> Bool {
        guard b.type == "paragraph"
                || b.type == "todo",
              segmentHasInlineAtom(b)
        else { return false }
        if let tv = tvForBlock(b.id),
           tv.markedTextRange != nil {
            DiagLog.shared.log(.info,
                "EDIT mix commit skip marked "
                + "\(b.id) via=\(via)")
            return false
        }
        guard materializeMixSegment(b) != nil
        else { return false }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT mix commit materialize \(b.id) "
            + "via=\(via) undo=fold")
        return true
    }

    /// forge 含原子段守卫（F2-3/I4，forgeMd 首
    /// 判单点）：整段选区/多段套用入含原子段时
    /// 骨架包原子恒字面残留、整段原子化压平内
    /// 层原子身份。裁决：paragraph 先物化即脱
    /// 骨架；余项一律否决保原文与原子身份（Web
    /// op_md_apply veto 同口径，table/divider 单
    /// 段入口先行分流拆段/原子插入）。回 true =
    /// 已处理/已否决。token 已剥离、落点映射。
    func forgeAtomSegmentGuard(
        _ act: String, on b: BlockState) -> Bool {
        guard segmentHasInlineAtom(b)
        else { return false }
        var caret = slashTokenStart
        if let map = materializeMixSegment(b) {
            caret = mapMixOffset(map, caret)
        }
        func focusAtomSegment(at: Int) {
            noteFocusSessionBegan(b.id)
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = at
            pendingSelectionLength = 0
        }
        switch act {
        case "paragraph":
            focusAtomSegment(
                at: max(0, min(caret, b.text.count)))
            DiagLog.shared.log(.info,
                "EDIT md forge paragraph "
                + "atom-materialize \(b.id)")
            return true
        default:
            focusAtomSegment(
                at: max(0, min(caret, b.text.count)))
            DiagLog.shared.log(.info,
                "EDIT md forge veto \(act) "
                + "atom-identity \(b.id)")
            return true
        }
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
                + "sel-atom-preserve \(b.id)")
            return true
        }
        guard markKeys.contains(act), b.runs.contains(where: {
            ($0["_atom"] as? [String: Any]).map(BlockState.isInlineAtom) == true
        }) else { return false }
        var s = selStart, l = selLen
        var at = slashTokenStart
        if let map = materializeMixSegment(b) {
            func m(_ x: Int) -> Int {
                map[max(0, min(x, map.count - 1))]
            }
            if l > 0 {
                let e = m(s + l)
                s = m(s)
                l = max(0, e - s)
            }
            at = m(at)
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

extension BlockState {
    /// 文本型原子集（core is_text_atom_type 同
    /// 口径）：children 为行内标记节点、子编辑
    /// 草稿走字面标记形；字面型/无内文型草稿
    /// 恒纯文本不解标记。
    static func isTextAtom(_ c: [String: Any]) -> Bool {
        ["quote", "callout", "heading", "todo",
         "bulleted-list", "numbered-list",
         "imageTextRow"].contains(
            BlockKind.canonicalAtomType(c) ?? "")
    }

    /// 原子子编辑草稿单点（I4，core atom_body_
    /// draft 同口径）：文本型 children 标记折字
    /// 面形（**粗**/*斜*/~~删~~/`码`/<u>线</u>/
    /// [链](url)，高亮 == 原样），旧口径草稿 =
    /// 纯文本、提交单文本节点回写压平标记。列
    /// 表取首项 children，余型回 atomBodyText。
    static func atomDraftText(_ c: [String: Any])
        -> String {
        let ty = BlockKind.canonicalAtomType(c) ?? ""
        if ty == "bulleted-list"
            || ty == "numbered-list",
           let first = (c["children"]
               as? [[String: Any]])?.first,
           first["type"] as? String == "list-item" {
            return draftFromChildren(
                first["children"]
                    as? [[String: Any]] ?? [])
        }
        if isTextAtom(c),
           let kids = c["children"]
               as? [[String: Any]], !kids.isEmpty {
            return draftFromChildren(kids)
        }
        return atomBodyText(c)
    }

    private static func draftFromChildren(
        _ kids: [[String: Any]]) -> String {
        var out = ""
        for n in kids { draftNode(n, into: &out) }
        return out
    }

    private static func draftNode(
        _ n: [String: Any], into out: inout String) {
        if n["type"] as? String == "link" {
            var inner = ""
            for k in n["children"]
                as? [[String: Any]] ?? [] {
                draftNode(k, into: &inner)
            }
            if inner.isEmpty {
                inner = atomPlainText(n)
            }
            let url = n["url"] as? String
                ?? (n["attrs"] as? [String: Any])?[
                    "url"] as? String ?? ""
            let wrapped = url.contains(
                where: { ") \t\n".contains($0) })
                ? "<\(url)>" : url
            out += "[\(inner)](\(wrapped))"
            return
        }
        if let text = n["text"] as? String {
            if text.isEmpty { return }
            // highlight 键折 == 字面（core 无字段、
            // 字面存储同口径，I1 合流对账）。
            var marks: [(String, String)] = []
            if n["underline"] as? Bool == true {
                marks.append(("<u>", "</u>"))
            }
            if n["bold"] as? Bool == true {
                marks.append(("**", "**"))
            }
            if n["italic"] as? Bool == true {
                marks.append(("*", "*"))
            }
            if n["strikethrough"] as? Bool == true {
                marks.append(("~~", "~~"))
            }
            if n["highlight"] as? Bool == true {
                marks.append(("==", "=="))
            }
            let isCode = n["code"] as? Bool == true
            for (i, line) in text.split(
                separator: "\n",
                omittingEmptySubsequences: false
            ).enumerated() {
                if i > 0 { out += "\n" }
                let s = String(line)
                let core = s.trimmingCharacters(
                    in: .whitespaces)
                if core.isEmpty
                    || (marks.isEmpty && !isCode) {
                    out += s
                    continue
                }
                let lead = String(s.prefix(
                    while: { $0.isWhitespace }))
                let trail = String(s.reversed().prefix(
                    while: { $0.isWhitespace })
                    .reversed())
                // code 逐行定界（core draft_wrapped
                // 同口径）：含反引号双定界，core 以
                // 反引号起止再加空格 padding。
                var lineMarks = marks
                if isCode {
                    if core.contains("`") {
                        let pad = core.hasPrefix("`")
                            || core.hasSuffix("`")
                        lineMarks.append(pad
                            ? ("`` ", " ``")
                            : ("``", "``"))
                    } else {
                        lineMarks.append(("`", "`"))
                    }
                }
                out += lead
                    + lineMarks.map { $0.0 }.joined()
                    + core
                    + lineMarks.reversed()
                        .map { $0.1 }.joined()
                    + trail
            }
            return
        }
        for k in n["children"]
            as? [[String: Any]] ?? [] {
            draftNode(k, into: &out)
        }
    }

    /// 草稿 → 原子 children（core draft_to_atom_
    /// children 同口径）：逐行经 core MD 行内解
    /// 析 FFI 物化标记/link，手打标记同路成形；
    /// 解析出嵌套 typed 节点（[[moment-…]] 不
    /// 许嵌套）或整行被骨架吞没（# 题/> 引）
    /// 时该行回字面文本，不吞字不嵌套。
    static func atomChildrenFromDraft(
        _ draft: String) -> [[String: Any]] {
        var out: [[String: Any]] = []
        func pushText(_ t: String) {
            if t.isEmpty { return }
            if var last = out.last,
               last["type"] == nil,
               last.count == 1,
               let lt = last["text"] as? String {
                last["text"] = lt + t
                out[out.count - 1] = last
            } else {
                out.append(["text": t])
            }
        }
        for (i, line) in draft.split(
            separator: "\n",
            omittingEmptySubsequences: false
        ).enumerated() {
            if i > 0 { pushText("\n") }
            let s = String(line)
            if s.isEmpty { continue }
            let json = inlineAtomMdLineChildrenJson(
                line: s)
            let parsed = (try? JSONSerialization
                .jsonObject(with: Data(json.utf8)))
                as? [[String: Any]] ?? []
            let nested = parsed.contains {
                let t = $0["type"] as? String
                return t != nil && t != "link"
            }
            if nested || parsed.isEmpty {
                pushText(s)
            } else {
                for n in parsed {
                    if n["type"] == nil,
                       n.count == 1,
                       let t = n["text"] as? String {
                        pushText(t)
                    } else {
                        out.append(n)
                    }
                }
            }
        }
        return out.isEmpty ? [["text": ""]] : out
    }
}

extension EditorModel {
    /// 选区含既有原子判据（I4 套用保身份单点）：
    /// 字符区间内任一 _atom run 即真。
    func selContainsAtom(_ b: BlockState,
                         start: Int, len: Int) -> Bool {
        len > 0 && sliceRuns(b.runs, from: start,
                             to: start + len)
            .contains { $0["_atom"] != nil }
    }

    /// 子编辑写回节点（I4）：未改草稿原 children
    /// 逐字保（只换变体/级别/勾选/起始号），改
    /// 过的文本型草稿物化标记 children，字面型
    /// 纯文本回写。决策记行供 Diag 对账。
    func atomEditNode(orig: [String: Any],
                      draft: String, origDraft: String,
                      level: Int, checked: Bool,
                      start: Int, variant: String)
        -> [String: Any] {
        let unchanged = draft == origDraft
        let kids: [[String: Any]]? = unchanged
            ? (orig["children"] as? [[String: Any]])
            : (BlockState.isTextAtom(orig)
               ? BlockState.atomChildrenFromDraft(draft)
               : nil)
        DiagLog.shared.log(.info,
            "EDIT atom draft commit type="
            + "\(BlockKind.canonicalAtomType(orig) ?? "")"
            + " unchanged=\(unchanged ? 1 : 0)"
            + " kids=\(kids?.count ?? -1)")
        // 列表未改：children 为 list-item 集，
        // atomWithBody 会把 kids 落首项内——未改
        // 时传首项 children 保形。
        var effKids = kids
        let ty = BlockKind.canonicalAtomType(orig)
        if unchanged,
           ty == "bulleted-list"
               || ty == "numbered-list",
           let first = kids?.first,
           first["type"] as? String == "list-item" {
            effKids = first["children"]
                as? [[String: Any]]
        }
        return BlockState.atomWithBody(
            orig, body: draft, level: level,
            checked: checked, start: start,
            variant: variant, children: effKids)
    }
}

extension BlockState {
    /// 物化升格原子构造（I4）：骨架行正文原始字
    /// 面标记经草稿物化落标记 children，不再
    /// stripDelims 剥定界丢标记语义（登记项同
    /// 机制收口）。
    static func atomFromDraft(type: String,
                              raw: String,
                              variant: String = "note")
        -> [String: Any] {
        let base = makeInlineAtom(
            type: type, text: raw, variant: variant)
        return atomWithBody(
            base, body: raw, variant: variant,
            children: atomChildrenFromDraft(raw))
    }
}

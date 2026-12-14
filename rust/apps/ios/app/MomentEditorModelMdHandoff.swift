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

    /// forge 含原子段守卫（F2-3，forgeMd 首判单
    /// 点）：整段选区/多段套用入含原子段时骨架
    /// 包原子恒字面残留、table/divider forge 压
    /// 平丢原子。裁决：paragraph 先物化即脱骨架
    /// （不套骨架）；heading/quote/callout/todo/
    /// 列表先物化再整段原子化套用（内层原子压平
    /// 入正文、文本全保，与选区包原子同口径）；
    /// codeBlock/mathBlock 多行无原子形明确否决
    /// 保原文；table/divider 否决骨架路（单段入
    /// 口先行分流拆段/原子插入保内容，本守卫兜
    /// 多段套用与直调）。回 true = 已处理/已否
    /// 决，forgeMd 不再套骨架。token 已由调用方
    /// 剥离，落点按物化映射换算。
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
        case "table", "divider":
            DiagLog.shared.log(.info,
                "EDIT md forge veto \(act) "
                + "atom-segment \(b.id)")
            return true
        default:
            let body = b.expandedText
                .trimmingCharacters(
                    in: .whitespacesAndNewlines)
            if (act == "codeBlock"
                    || act == "mathBlock"),
               body.contains("\n") {
                DiagLog.shared.log(.info,
                    "EDIT md forge veto \(act) "
                    + "atom-multiline \(b.id)")
                return true
            }
            // forge codeBlock 保既有代码原子语言
            // （I2：expandedText 压平不丢 lang）。
            let keepLang = act == "codeBlock"
                ? b.runs.compactMap {
                    ($0["_atom"] as? [String: Any])
                        .flatMap(BlockState.atomLang)
                }.first : nil
            var node = BlockState.makeInlineAtom(
                type: act, text: body, lang: keepLang)
            if act == "todo", b.checked {
                var attrs = node["attrs"]
                    as? [String: Any] ?? [:]
                attrs["checked"] = true
                node["attrs"] = attrs
            }
            b.runs = [BlockState.inlineAtomRun(node)]
            b.text = BlockState.atomPlaceholder
            b.node = ["id": b.id, "type": "paragraph",
                      "children": BlockState
                        .childrenFrom(runs: b.runs)]
            b.checked = false
            b.nodeVersion += 1
            focusAtomSegment(at: 1)
            DiagLog.shared.log(.info,
                "EDIT md forge atomize \(act) "
                + "\(b.id) bodyLen=\(body.count)")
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

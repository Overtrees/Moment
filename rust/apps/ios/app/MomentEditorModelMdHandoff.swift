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

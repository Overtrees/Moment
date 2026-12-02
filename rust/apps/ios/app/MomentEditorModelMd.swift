// MomentEditorModelMd.swift：EditorModel 作用域拆分（MD 预览解析面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    // ── MD 预览（E16 接线；解析走 core 同一解析器） ──
    /// 段落的 MD 分类（FFI md_classify；仅 paragraph
    /// 入判据，结果按文本缓存）。
    func mdKind(for block: BlockState) -> String {
        guard block.type == "paragraph" else { return "none" }
        if block.mdCacheText == block.text {
            return block.mdCacheKind
        }
        let kind = mdClassify(text: block.text)
        // 文本已变：先经失效单点作废旧解析树（清树与
        // 复位 done 同点，fix_md_cache_stale），再回
        // 填新文本与分类。漏复位 done 时，其后 mdBlocks
        // 会以「文本已对齐 + done 为真」命中空树。
        block.invalidateMdCache()
        block.mdCacheText = block.text
        block.mdCacheKind = kind
        return kind
    }

    /// 段落的 MD 解析树（FFI md_parse_json；元素为单键
    /// dict 或单元变体字符串如 "Divider"）。
    func mdBlocks(for block: BlockState) -> [Any] {
        if block.mdCacheText == block.text,
           block.mdCacheDone {
            return block.mdCacheBlocks
        }
        let json = mdParseJson(text: block.text)
        let arr = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        block.mdCacheText = block.text
        block.mdCacheBlocks = arr
        block.mdCacheDone = true
        // 解析实发记行（fix_math_render_chain）：
        // 只在真解析（缓存未命中）时记——块种类
        // 与公式段清单入账，预览呈现异常时据此
        // 分清「解析没出 Math 段」与「出了段但呈
        // 现链断」。缓存命中不记（呈现侧另有
        // branch/math 面判读）。
        var kinds: [String] = []
        var maths: [String] = []
        Self.mdParseSummary(arr, kinds: &kinds,
                            maths: &maths)
        DiagLog.shared.log(.info,
            "MD parse \(block.id) n=\(arr.count) "
            + "kinds=\(kinds.joined(separator: ",")) "
            + "math=[\(maths.joined(separator: ","))]")
        return arr
    }

    /// 解析树摘要收集（MD parse 记行与行面 math
    /// 判读共用）：顶层块种类 + 全树 Math 段
    /// （tex 截 40 字、:i 行内 / :d 块级）。
    static func mdParseSummary(
        _ nodes: [Any], kinds: inout [String],
        maths: inout [String]) {
        for n in nodes {
            if let s = n as? String {
                kinds.append(s)
            } else if let d = n as? [String: Any],
                      let k = d.keys.first {
                kinds.append(k)
            }
            mdCollectMath(n, maths: &maths)
        }
    }

    private static func mdCollectMath(
        _ node: Any, maths: inout [String]) {
        if let d = node as? [String: Any] {
            if let mv = d["Math"] as? [String: Any],
               let tex = mv["tex"] as? String {
                // display 判别：行内段（InlineSeg）
                // 恒带 display 键；顶层块级 Math
                // （MdBlock::Math）无此键、语义恒
                // 块级——缺键即按块级计。
                let disp = (mv["display"] as? Bool)
                    ?? true
                maths.append(
                    String(tex.prefix(40))
                    + (disp ? ":d" : ":i"))
            }
            for v in d.values {
                mdCollectMath(v, maths: &maths)
            }
        } else if let a = node as? [Any] {
            for v in a { mdCollectMath(v, maths: &maths) }
        }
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
        return maths.map { m in
            let st: String
            if m.display {
                switch MathImageStore.shared.peek(
                    tex: m.tex, fontSize: 16,
                    display: true) {
                case .ready: st = "ready"
                case .failed: st = "failed"
                case .pending: st = "pending"
                case nil: st = "unrequested"
                }
            } else {
                switch MathImageStore.shared.peek(
                    tex: m.tex, fontSize: size) {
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

    /// 点按预览回源码（Web 口径）：光标恒落源码末尾。
    func beginMdEdit(_ block: BlockState) {
        // 预览→编辑迁移记行（fix_math_render_
        // chain）：与 EDIT md leave / branch 行
        // 成链——点按预览回源码的唯一具名入口，
        // 在此记行即全覆盖（含行面驱动同体）。
        DiagLog.shared.log(.info,
            "EDIT md enter \(block.id)")
        editingBlockId = block.id
        focusBlockId = block.id
        focusCaretEnd = true
    }

    /// 块级预览段判据（Web trail_judges 口径）。
    private func isBlockPreviewPara(_ b: BlockState)
        -> Bool {
        b.type == "paragraph" && mdKind(for: b) != "none"
            && mdIsBlockPreview(text: b.text)
    }

    /// 尾随空段物化（Web materialize_trails 口径）：块级
    /// 预览段（列表段除外）之后接文末/原子块/列表段/另
    /// 一预览段时，补一真实空段落（会落盘）；编辑中块
    /// 跳过、失焦时再补。重复调用幂等。
    func materializeMdTrails() {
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
    }

    /// 双栏开关（Web toggle_twopane 口径）：翻转模式、
    /// 写用户级默认、按当前分界把 layout 重写为带新
    /// mode 的名单落库（切 flow 也写锚）。
    func toggleTwoPane() {
        pushHistory()
        let b = columnBoundaryIndex
        twoPaneIndependent.toggle()
        UserDefaults.standard.set(
            twoPaneIndependent,
            forKey: "editorIndependentScroll")
        let ids = blocks.map { $0.id }
        let bb = min(b, ids.count)
        layout = ["version": 1,
                  "mode": twoPaneIndependent
                      ? "independent" : "flow",
                  "left": Array(ids[..<bb]),
                  "right": Array(ids[bb...])]
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT twoPane toggled -> "
            + (twoPaneIndependent ? "independent" : "flow"))
    }

}

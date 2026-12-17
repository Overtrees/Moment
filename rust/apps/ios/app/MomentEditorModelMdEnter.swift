// MomentEditorModelMdEnter.swift：MD 预览进入面（自 MomentEditorModelMd.swift 按作用拆出，线 X 体量锁；点按去向判据 + beginMdEdit 入口族 + 公式源区间扫描同族）。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    /// 预览点按去向判据单点（线G，用户
    /// 2026-12-15 真机：加粗后光标跳首行引用
    /// 自动进编辑）：旧形态整盒 contentShape
    /// 任意点（尾部/间隙空白、内容底缘上方的
    /// 空带）恒 beginMdEdit，空白点按劫持他段
    /// 编辑会话跳首行。现认墨迹帧：落点须在
    /// 任一子块帧外扩 8/6pt 内才进编辑；内容
    /// 底缘下尾带走 below；余空白 miss 不动作
    /// （不劫持会话）。帧账未达（空）回落旧
    /// 底缘判据，不误杀首拍点按。
    enum MdPreviewTapVerdict: String {
        case edit, below, miss
    }
    static func mdPreviewTapVerdict(
        location: CGPoint, frames: [CGRect],
        boxH: CGFloat) -> MdPreviewTapVerdict {
        let bottom = frames.map(\.maxY).max() ?? boxH
        if bottom > 0, location.y > bottom {
            return .below
        }
        guard !frames.isEmpty else { return .edit }
        let hit = frames.contains {
            $0.insetBy(dx: -8, dy: -6)
                .contains(location)
        }
        return hit ? .edit : .miss
    }

    /// 点按预览回源码·无坐标入口：光标恒落源码
    /// 末尾。只留无坐标面用（无障碍动作/键盘
    /// 激活/对账失败回落，线 X 项5）；有坐标的
    /// 点按面经 beginMdEdit(caretChar:) 落被点
    /// 簇位，不再恒段尾。
    func beginMdEdit(_ block: BlockState) {
        // 预览→编辑迁移记行（fix_math_render_
        // chain）：与 EDIT md leave / branch 行
        // 成链——点按预览回源码的唯一具名入口，
        // 在此记行即全覆盖（含行面驱动同体）。
        DiagLog.shared.log(.info,
            "EDIT md enter \(block.id) caret=end"
            + " src=fallback")
        noteFocusSessionBegan(block.id)
        focusBlockId = block.id
        focusCaretEnd = true
    }

    /// 点按预览回源码·坐标入口（线 X 项5）：
    /// caretChar 为块全文簇偏移（映射单点
    /// mdPreviewSourceCaret / 块级映射的产物），
    /// 写 pending 意图落被点簇位。src 记来源面
    /// （L1 决策行分面字段：char=文本组字符
    /// 点按、block=块级整盒映射、code=代码行
    /// 列、table=表格 cell、head=子块首回落），
    /// 真机日志可逐面读断点。
    func beginMdEdit(_ block: BlockState,
                     caretChar: Int,
                     src: String = "char") {
        let caret = min(max(caretChar, 0),
                        block.text.count)
        DiagLog.shared.log(.info,
            "EDIT md enter \(block.id) "
            + "caret=\(caret) src=\(src)")
        noteFocusSessionBegan(block.id)
        focusBlockId = block.id
        focusCaretEnd = false
        pendingCaretOffset = caret
        pendingSelectionLength = 0
    }

    /// 渲染态点公式回编辑态·源区间精确口径
    /// （§5.9② + 公式源区间线 2026-12-05）：解
    /// 析树 Math 段自带 start（相对块全文的标量
    /// 偏移、含开定界符，core chars() 口径），
    /// 点按面以区间直入——光标落 start + openLen
    /// （定界符之后、TeX 首字位）。落点赋值单
    /// 点：扫描口径（下）与区间口径共用本入口，
    /// 同 tex 重复出现时区间口径命中被点段本
    /// 身、无首命中歧义。mathStart 入参契约恒
    /// 标量口径（线 X 项3）：入口经折算单点转
    /// 簇再落 pending（openLen 为 $ 定界符长、
    /// 标量与簇同值）；扫描口径的簇位命中先经
    /// scalarOffset 回标量再入本点，不双折。
    func beginMdEdit(_ block: BlockState,
                     mathStart: Int, openLen: Int,
                     tex: String) {
        let caret = min(
            Self.graphemeOffset(
                text: block.text,
                scalarOffset: mathStart) + openLen,
            block.text.count)
        DiagLog.shared.log(.info,
            "EDIT md enter \(block.id) "
            + "math@\(mathStart)+\(openLen) "
            + "caret=\(caret) src=formula "
            + "tex=\(String(tex.prefix(24)))")
        noteFocusSessionBegan(block.id)
        focusBlockId = block.id
        focusCaretEnd = false
        pendingCaretOffset = caret
        pendingSelectionLength = 0
    }

    /// 渲染态点公式图回编辑态（§5.9②）：光标
    /// 落该公式 TeX 区间内（开定界符之后、TeX
    /// 首字位）。源区间由源文本定界符扫描派生
    /// （块级 MdBlock::Math 无段区间面，tex 即
    /// 匹配键；同名公式取首个命中）；命中后经
    /// 区间入口落点，未命中回落 beginMdEdit
    /// 末尾口径。
    func beginMdEdit(_ block: BlockState,
                     mathTex tex: String) {
        if let span = Self.mathSourceSpan(
            tex: tex, in: block.text) {
            // 扫描命中为簇位，区间入口契约标量：
            // 经折算单点回标量再入（线 X 项3）。
            beginMdEdit(block, mathStart: Self
                .scalarOffset(text: block.text,
                              graphemeOffset: span.start),
                        openLen: span.openLen, tex: tex)
            return
        }
        beginMdEdit(block)
    }

    /// 公式源区间扫描：$$…$$ 优先、$…$ 次之，
    /// 返回开定界符的字符起点与长度（字符口
    /// 径，与 pendingCaretOffset 同口径）。
    static func mathSourceSpan(
        tex: String, in text: String)
        -> (start: Int, openLen: Int)? {
        guard !tex.isEmpty else { return nil }
        let chars = Array(text)
        for delim in ["$$", "$"] {
            let pat = Array(delim + tex + delim)
            guard pat.count <= chars.count
            else { continue }
            var i = 0
            while i + pat.count <= chars.count {
                if Array(chars[i..<(i + pat.count)])
                    == pat {
                    return (i, delim.count)
                }
                i += 1
            }
        }
        return nil
    }
}

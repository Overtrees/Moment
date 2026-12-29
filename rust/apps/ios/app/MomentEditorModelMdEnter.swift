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

extension EditorModel {
    // ── 语法骨架直打（286，用户 22:05/22:07
    // 定版）：同行/同段混排输入骨架 → 行内原子；
    // 非混排独占行 → 既有双态单行样式（预览
    // 派生）。覆盖全斜杠菜单语法/拓展项，卡片
    // 块不入（卡块机制冻结）。本面只判形态与
    // 回车补全，物化本体认 materializeMixSegment
    // 单点、提交门认 commitMaterializeMixSegment。

    /// 光标行是否骨架构造行（分类 none 的待成
    /// 形骨架：空围栏/短引用/表头行/空列表项
    /// 等 forge 与直打同形）：回车资格判据，
    /// 普通文本行恒假、回车照常拆块不劫持。
    static func mdSkeletonCaretLine(
        _ line: String) -> Bool {
        let t = line.trimmingCharacters(
            in: .whitespaces)
        if t.hasPrefix("```") || t.hasPrefix("~~~")
            || t == "$$" { return true }
        // 完整骨架才触发样式（286 照片定版）：
        // ">" 单字不完整恒普通文本，"> " 起才
        // 是引用骨架在途。
        if line.hasPrefix("> ") || t == ">" {
            return line.hasPrefix("> ")
        }
        if skeletonPrefixLen(line) != nil {
            return true
        }
        return mdTableHeaderCells(line) != nil
    }

    /// 表头行候选：含竖线且至少一格非空、非
    /// 分隔行；回列数。普通含 | 文本（无首尾
    /// 竖线且单竖线）不入，防误判劫持回车。
    static func mdTableHeaderCells(
        _ line: String) -> Int? {
        let t = line.trimmingCharacters(
            in: .whitespaces)
        guard t.contains("|") else { return nil }
        let cells = t.split(
            separator: "|",
            omittingEmptySubsequences: false)
            .map {
                $0.trimmingCharacters(
                    in: .whitespaces)
            }
        var body = cells
        if body.first?.isEmpty == true {
            body.removeFirst()
        }
        if body.last?.isEmpty == true {
            body.removeLast()
        }
        guard body.count >= 2,
              body.contains(where: {
                  !$0.isEmpty
              }),
              !body.allSatisfy({
                  $0.allSatisfy {
                      $0 == "-" || $0 == ":"
                  } && !$0.isEmpty
              })
        else { return nil }
        return body.count
    }

    /// MD 回车资格单点：双态编辑中恒入；分类
    /// none 的待成形骨架（直打围栏首行/短引
    /// 用/表头行）光标行认骨架亦入——旧门只认
    /// isMdEditing，空骨架回车拆块、围栏/表格/
    /// 多行引用直打被拆块或提交打断（286 定
    /// 因）。两协调器同调本点。
    func isMdEnterEligible(
        _ block: BlockState,
        caretLine: String) -> Bool {
        if isMdEditing(block) { return true }
        return block.type == "paragraph"
            && mdSessionState(for: block)
                == .editing
            && Self.mdSkeletonCaretLine(caretLine)
    }

    /// 混排判定单点：段内骨架行与普通正文行
    /// 并存 = 混排（提交物化行内原子）；全骨
    /// 架行（独占引用/列表/围栏/表格/标题等）
    /// = 非混排，保双态单行样式不物化。围栏/
    /// 表格组内行不计普通行；行内标记行计普
    /// 通行（与骨架并存时标记落 runs、骨架升
    /// 原子）。含原子段恒混排（既有门同账）。
    func isMixedSkeletonSegment(
        _ b: BlockState) -> Bool {
        if segmentHasInlineAtom(b) { return true }
        guard b.type == "paragraph" else {
            return false
        }
        var skeleton = 0
        var plain = 0
        var inFence = false
        let lines = b.text.components(
            separatedBy: "\n")
        for (i, line) in lines.enumerated() {
            let t = line.trimmingCharacters(
                in: .whitespaces)
            if t.isEmpty { continue }
            if t.hasPrefix("```")
                || t.hasPrefix("~~~")
                || t == "$$" {
                skeleton += 1
                inFence.toggle()
                continue
            }
            if inFence { skeleton += 1; continue }
            if Self.skeletonPrefixLen(line) != nil
                || t.hasPrefix(">") {
                skeleton += 1
                continue
            }
            // 表格组：表头+分隔行成组计骨架，
            // 数据行（含 |）随组计骨架。
            if Self.mdTableHeaderCells(line) != nil,
               i + 1 < lines.count,
               mdClassify(text: line + "\n"
                   + lines[i + 1]) == "table" {
                skeleton += 1
                continue
            }
            if t.contains("|"), skeleton > 0,
               lines[..<i].contains(where: {
                   mdClassify(
                       text: $0 + "\n" + line)
                       == "table"
               }) {
                skeleton += 1
                continue
            }
            plain += 1
        }
        return skeleton > 0 && plain > 0
    }

    /// 多行粘贴骨架构造判定：粘贴文本本身是
    /// 围栏/表格/引用/列表构造时整段留字面入
    /// 本块（空段粘表格旧路逐行拆块毁形）；
    /// 普通多行文本照常拆块不劫持。
    static func pasteIsSkeletonConstruct(
        _ lines: [String]) -> Bool {
        guard lines.count > 1 else { return false }
        let first = lines[0].trimmingCharacters(
            in: .whitespaces)
        if first.hasPrefix("```")
            || first.hasPrefix("~~~")
            || first == "$$" { return true }
        if mdTableHeaderCells(lines[0]) != nil,
           mdClassify(text: lines[0] + "\n"
               + lines[1]) == "table" {
            return true
        }
        let ne = lines.filter {
            !$0.trimmingCharacters(
                in: .whitespaces).isEmpty
        }
        return !ne.isEmpty && ne.allSatisfy {
            skeletonPrefixLen($0) != nil
                || $0.trimmingCharacters(
                    in: .whitespaces)
                    .hasPrefix(">")
        }
    }

    /// 表头行回车补全（直打表格）：光标行下
    /// 补分隔行 + 空数据行、光标落首数据格；
    /// 已有分隔行时不重复补（走 tableRow）。
    func mdEnterTableHeader(
        _ block: BlockState, caretChar: Int,
        cols: Int) {
        let chars = Array(block.text)
        let c = max(0, min(caretChar, chars.count))
        var lineEnd = c
        while lineEnd < chars.count,
              chars[lineEnd] != "\n" {
            lineEnd += 1
        }
        let sep = "|" + String(
            repeating: " --- |", count: cols)
        let row = "|" + String(
            repeating: "  |", count: cols)
        pushHistory()
        mdSpliceText(
            block,
            charRange: lineEnd..<lineEnd,
            replacement: "\n" + sep + "\n" + row)
        block.nodeVersion += 1
        focusBlockId = block.id
        focusCaretEnd = false
        pendingCaretOffset = lineEnd
            + sep.count + 4
        pendingSelectionLength = 0
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT md table-header \(block.id) "
            + "cols=\(cols) src=editor-md")
        presentRun(anchorId: block.id,
                   reason: "md-table-header")
    }
}

extension EditorModel {
    /// 骨架回车路由支（286 直打补全，ModelMd
    /// mdEnterRoute 的 quote/callout 与 default
    /// 两臂共用）：引用/callout 非空续 "> "、
    /// 空行删行提交；围栏首行续行、闭合行提
    /// 交；表头行补分隔行；列表项续项；余整
    /// 块提交（标题/行内 rich 既有口径不变）。
    func mdSkeletonEnterRoute(
        kind: String, block: BlockState,
        caretLine: String)
        -> (MdEnterRoute, String, String) {
        let t = caretLine.trimmingCharacters(
            in: .whitespaces)
        if t.hasPrefix(">") {
            var body = String(t.dropFirst())
            if body.hasPrefix(" ") {
                body = String(body.dropFirst())
            }
            if body.trimmingCharacters(
                in: .whitespaces).isEmpty {
                return (.dropItem, "drop-item",
                        "quote-line-empty")
            }
            return (.nextItem(prefix: "> "),
                    "next-item",
                    "quote-line-nonempty")
        }
        if kind == "quote" || kind == "callout" {
            return (.commit, "commit",
                    "kind-commit")
        }
        if t.hasPrefix("```") || t.hasPrefix("~~~")
            || t == "$$" {
            let opens = block.text.components(
                separatedBy: "\n").filter {
                let lt = $0.trimmingCharacters(
                    in: .whitespaces)
                return lt.hasPrefix("```")
                    || lt.hasPrefix("~~~")
                    || lt == "$$"
            }.count
            return opens >= 2
                ? (.commit, "commit",
                   "fence-close-commit")
                : (.newline, "newline",
                   "fence-open-newline")
        }
        if let cols = Self.mdTableHeaderCells(
            caretLine) {
            return (.tableHeader(cols: cols),
                    "table-header",
                    "table-header-complete")
        }
        // 完整分隔线骨架显式提交（forge-divider
        // 根治）：---/***/___ 是完整骨架、回车
        // 提交转渲染，恒在列表支前判——旧路
        // mdListItem 过宽把 --- 认子弹项续
        // 「- 」、分隔线永不提交。
        if ["---", "***", "___"].contains(t) {
            return (.commit, "commit",
                    "divider-commit")
        }
        if let item = Self.mdListItem(
            of: caretLine) {
            if item.body.trimmingCharacters(
                in: .whitespaces).isEmpty {
                return (.dropItem, "drop-item",
                        "item-body-empty")
            }
            return (.nextItem(
                        prefix: item.nextPrefix),
                    "next-item",
                    "item-body-nonempty")
        }
        return (.commit, "commit", "kind-commit")
    }
}

extension EditorModel {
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
        // 286 混排直打：骨架行与正文行并存的
        // 纯文本段提交同样物化行内原子（旧门只
        // 认已有原子段，手打混排骨架恒留字面）；
        // 独占骨架段 isMixed 恒假、保双态单行
        // 样式（用户 22:05 定版）。
        guard b.type == "paragraph"
                || b.type == "todo",
              segmentHasInlineAtom(b)
                || isMixedSkeletonSegment(b)
        else { return false }
        if let tv = tvForBlock(b.id),
           tv.markedTextRange != nil {
            DiagLog.shared.log(.info,
                "EDIT mix commit skip marked "
                + "\(b.id) via=\(via) src=editor-md")
            return false
        }
        guard materializeMixSegment(b) != nil
        else { return false }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT mix commit materialize \(b.id) "
            + "via=\(via) undo=fold" + " src=editor-mix")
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
                + "atom-identity \(b.id) src=editor-md")
            return true
        }
    }

}

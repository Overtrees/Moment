// MomentEditorModelBlocks.swift：EditorModel 作用域拆分（块结构编辑面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    // ── 块型转换单点（E3，Web apply_type +
    // clear_type_fields 等价） ──
    /// 旧类型字段清理（Web clear_type_fields 等
    /// 价）：摘 attrs 的 level/checked 两键。attrs
    /// 清空后整键摘除（不留空壳，与 Web 序列化省
    /// 略空 attrs 同果）。calloutType 不清——Web
    /// clear 同口径（变体字段转出保留、转回提示
    /// 时复活，两侧一致，审计定案登记）。
    private func clearTypeFields(_ n: inout [String: Any]) {
        guard var attrs = n["attrs"] as? [String: Any]
        else { return }
        attrs.removeValue(forKey: "level")
        attrs.removeValue(forKey: "checked")
        n["attrs"] = attrs.isEmpty ? nil : attrs
    }

    /// 块型转换单点（Web apply_type 口径）：斜
    /// 杠 applySlash 的 convert 与智能前缀
    /// convertSmartPrefix 两路径共用——先清旧
    /// 类型字段、再按目标设新字段（heading 设
    /// level、todo 恒设 checked=false），根除
    /// checked/level 残留落盘与「转回待办勾选
    /// 复活」（F-03）；待办重转两路径 checked
    /// 口径随之收敛一致（m-02）。菜单直入路径
    /// setBlockType 已随样式菜单退役整段去除
    /// （2026-12-04 用户裁：无消费方即去除）。
    /// calloutType 不设：重转提示保留既有变体
    /// （M-04），新转入缺省呈现 note 与斜杠路
    /// 径同果。children 不在此动（两路径各有口
    /// 径：斜杠以当前 runs 重组后调用本点、智
    /// 能前缀以捕获纯文本重组后调用本点）；
    /// checked 镜像同步（转入 todo 恒 false）；
    /// nodeVersion 由调用方 bump。
    func convertNodeType(_ b: BlockState, type: String,
                         level: Int = 2) {
        var n = b.node
        n["type"] = type
        clearTypeFields(&n)
        if type == "heading" || type == "todo" {
            var attrs = n["attrs"] as? [String: Any]
                ?? [:]
            if type == "heading" {
                attrs["level"] = level
            } else {
                attrs["checked"] = false
            }
            n["attrs"] = attrs
        }
        b.node = n
        if type == "todo" { b.checked = false }
    }

    /// 尾随空段补插（Web needsTrailingParagraph
    /// 口径）：转 todo/callout 后下一块不是现成
    /// 空段就补一段（M-03，斜杠顶层路径 todo/
    /// callout 两臂共用；两臂同系 Web op_convert
    /// 顶层口径，斜杠审计 S7）；焦点不动。现成
    /// 空段判定与 Web is_empty_para 同式
    /// （paragraph 且纯文本 trim 后为空）。
    func ensureTrailingEmptyPara(
        after b: BlockState) {
        if let i = blocks.firstIndex(where: { $0 === b }),
           i + 1 < blocks.count,
           blocks[i + 1].type == "paragraph",
           blocks[i + 1].text.trimmingCharacters(
               in: .whitespaces).isEmpty {
            return
        }
        _ = trailingParagraph(after: b)
    }

    /// 有序列表起始号读取（Web list_start 口
    /// 径）：非 numbered 恒 1；字段缺失/非法
    /// （<1）读 1（存量无 start 按 1，读取不回写）。
    /// 有序列表起始号单点：非 numbered 恒 1、<1
    /// 钳 1。可见性为内部级（audit_full_20261129
    /// A-5）：呈现面 marker（MomentBlockViews）与
    /// promoteListItem 尾表共用此单点——旧形态两
    /// 处手写直读 attrs 无钳制，异常存量（start
    /// ≤0）下呈现显 0./-1.、尾表把未钳值写回落
    /// 盘，与模型运算口径分叉。与 shiftListStart
    /// 跨文件共用同式。
    func listStart(of list: BlockState) -> Int {
        guard list.type == "numbered-list" else { return 1 }
        let attrs = list.node["attrs"] as? [String: Any]
        let s = attrs?["start"] as? Int ?? 1
        return s >= 1 ? s : 1
    }

    /// 有序列表起始号写入（Web set_list_start
    /// 口径）：仅 numbered 生效；start ≤ 1 删字
    /// 段（常态不落冗余字节）。
    private func setListStart(_ list: BlockState,
                              _ start: Int) {
        guard list.type == "numbered-list" else { return }
        var n = list.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        if start <= 1 {
            attrs.removeValue(forKey: "start")
        } else {
            attrs["start"] = start
        }
        n["attrs"] = attrs.isEmpty ? nil : attrs
        list.node = n
    }

    /// 列表头部摘除 removed 项后 start 递增
    /// （Web shift_list_start 口径）：存续项显示
    /// 号不变（F-05）。可见性为内部级：跨文件
    /// 消费方（ModelCards 等）共用此单点，不另
    /// 写一份。
    func shiftListStart(_ list: BlockState,
                        by removed: Int) {
        guard removed > 0 else { return }
        setListStart(list, listStart(of: list) + removed)
    }

    /// 待办勾选切换（具名入口，U4a 抽取）：勾选钮
    /// 与自检驱动共用同一体——压历史、翻转、回写
    /// node attrs、版本自增、排保存，五步恒同序。
    /// 呈现收口（fix_run_decor_carrier 改判）：
    /// 翻转记行 EDIT todo toggle 后经 present-
    /// Run 直达游程呈现单点（presentFromModel
    /// 整游程重建，不经 SwiftUI 重演算/签名门
    /// 中转）；旧 refreshTodoPresentation 的属
    /// 性 splice 旁路已整段退役（F-2）。单块面
    /// 成员由 BlockRow 的 @ObservedObject
    /// block 自刷、不经此路（present 行缺失即
    /// 读作单块面，判读口径见 DiagCoverage）。
    func toggleTodoChecked(_ b: BlockState) {
        pushHistory()
        b.checked.toggle()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        attrs["checked"] = b.checked
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT todo toggle \(b.id) "
            + "checked=\(b.checked ? 1 : 0)")
        presentRun(anchorId: b.id, reason: "toggle")
    }

    /// 游程呈现直达转接（fix_run_decor_carrier_
    /// 20261205，普查 P-1）：结构/状态 op 的呈
    /// 现收口单点——经视图注册表定位锚块的游
    /// 程视图、调其协调器 presentFromModel 同
    /// 步重建（执行体在 RunCoordinator 布局
    /// 面）。锚块不在游程（单块面成员/行形成
    /// 变化面）时无操作：单块面由 BlockRow 直
    /// 观察 block 自收敛、行形成变化由行重建
    /// + makeUIView 承接。锚为游程型却无协调
    /// 器（视图未注册）记 miss 行留账（红线
    /// 9：非事件可读）。
    func presentRun(anchorId: String, reason: String) {
        if let tv = tvForBlock(anchorId),
           let rc = tv.runCoordinator {
            rc.presentFromModel(reason: reason)
        } else if let b = blocks.first(
            where: { $0.id == anchorId }),
            RunFormation.isRunType(b) {
            DiagLog.shared.log(.warn,
                "EDIT run present \(reason) "
                + "miss \(anchorId)")
        }
    }

    /// 智能前缀命中（F-02，Web ops.rs smart_prefix_
    /// match 逐条镜像）：只看首行（多行文本首行之外
    /// 的内容在 Web 转换时一并丢弃、同口径）；捕获
    /// 正文为 trim 后文本（rest 仅空白时正文为空串
    /// 仍命中，与 Web 同式）。
    private enum SmartPrefixHit {
        case heading(Int, String)
        case quote(String)
        case todo(String)
        case divider
    }

    private static func smartPrefixMatch(
        _ raw: String) -> SmartPrefixHit? {
        if raw.isEmpty { return nil }
        let firstLine = raw.prefix(while: { $0 != "\n" })
        // ### / ## / # + 字面空格 + 至少一字符。
        for (prefix, level) in [("### ", 3), ("## ", 2),
                                ("# ", 1)] {
            if firstLine.hasPrefix(prefix) {
                let rest = firstLine.dropFirst(prefix.count)
                if !rest.isEmpty {
                    return .heading(level, String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // > + 至少一字符；> [!TYPE] 是标注源段、不
        // 转引用（与 md_classify 的 Callout 同界）。
        if firstLine.hasPrefix(">") {
            let rest = firstLine.dropFirst()
            if !rest.isEmpty {
                let t = rest.drop(while: { c in
                    c.unicodeScalars.allSatisfy({
                        CharacterSet.whitespaces
                            .contains($0)
                    })
                })
                var callout = false
                if t.hasPrefix("[!") {
                    let after = t.dropFirst(2)
                    if let c = after.first,
                       !c.unicodeScalars.allSatisfy({
                           CharacterSet.whitespaces
                               .contains($0)
                       }) {
                        callout = true
                    }
                }
                if !callout {
                    return .quote(String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // [ ] / [] + 字面空格 + 至少一字符 → 待办。
        for prefix in ["[ ] ", "[] "] {
            if firstLine.hasPrefix(prefix) {
                let rest = firstLine.dropFirst(prefix.count)
                if !rest.isEmpty {
                    return .todo(String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // 分隔线：全文恰为 ---（不 trim、全串相等）。
        if raw == "---" { return .divider }
        return nil
    }

    /// 智能前缀尾扫（F-02，Web apply_smart_prefix
    /// 口径）：扫全 doc 顶层段落（文档序），首个命
    /// 中者转块型、每次只转一处；转换形态与斜杠转
    /// 换同构（同 id、单文本子节点、类型字段走转
    /// 换单点 convertNodeType 先清后设、正文为捕
    /// 获的纯文本——行内格式随 Web 同口径不保
    /// 留）；焦点落新块文末。divider 只原地替换、
    /// 不补尾随段，焦点落 divider 本身（caret 0）。
    /// 斜杠面板/链接表单打开时跳过（Web showSlash
    /// 守卫）。调用点与 Web 文本类消息尾一一对应：
    /// didChange（inputSync）、insertLines（paste
    /// Text）、splitBlock（split）、merge 两路
    /// （merge）；组字期由 didChange 守卫天然不到
    /// 此处。
    func applySmartPrefixIfNeeded() {
        guard slashBlockId == nil,
              linkFormBlockId == nil else { return }
        for b in blocks where b.type == "paragraph" {
            guard let hit = Self.smartPrefixMatch(b.text)
            else { continue }
            pushHistory()
            switch hit {
            case .divider:
                b.node = ["id": b.id, "type": "divider"]
                b.nodeVersion += 1
                if editingBlockId == b.id {
                    editingBlockId = nil
                }
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> divider "
                    + "\(b.id)")
            case .heading(let level, let text):
                convertSmartPrefix(b, type: "heading",
                                   level: level, text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> heading"
                    + "\(level) \(b.id)")
            case .quote(let text):
                convertSmartPrefix(b, type: "quote",
                                   text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> quote \(b.id)")
            case .todo(let text):
                convertSmartPrefix(b, type: "todo",
                                   text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> todo \(b.id)")
            }
            scheduleSave()
            return
        }
    }

    /// 智能前缀的文本类转换落点（与 applySlash 的
    /// convert 同形：children 以新 runs 重组后走转
    /// 换单点，焦点落转换后文本末尾）。
    private func convertSmartPrefix(_ b: BlockState,
                                    type: String,
                                    level: Int = 2,
                                    text: String) {
        b.runs = text.isEmpty ? [] : [["text": text]]
        var n = b.node
        n["children"] = BlockState.childrenFrom(
            runs: b.runs)
        b.node = n
        convertNodeType(b, type: type, level: level)
        b.text = text
        b.nodeVersion += 1
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset = text.count
        presentRun(anchorId: b.id, reason: "smart")
    }

    func addImageBlock(fileId: String) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "image",
            "attrs": ["fileId": fileId],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT add image block \(fileId)")
    }

    /// 视频块新建（F-15，2026-11-27 裁定原生增强；
    /// Web 无插入路、仅存量呈现）：节点形与 image 块
    /// 同位（attrs.fileId 为规范位——Web blocks.rs 的
    /// video 分支正是按 file_id 渲染 BlobMedia、原生
    /// VideoBlockView 亦按 block.fileId 取数），入块
    /// 路由在附件/选片两处按 UTType.movie 分流。
    func addVideoBlock(fileId: String) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "video",
            "attrs": ["fileId": fileId],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT add video block \(fileId)")
    }

    /// 粘贴图片成块（E17）：存附件后在当前块后插图片
    /// 块；图后非文本块则补尾随空段并落焦（原子块收尾
    /// 口径），是文本块则落焦其首。
    func insertPastedImage(block: BlockState, data: Data) {
        let fid = "att-" + UUID().uuidString
            .prefix(12).lowercased()
        // 写失败不成块：不留引用空附件的死块。
        guard library.putAttachment(fid, data) else {
            DiagLog.shared.log(.error,
                "粘贴图片未成块（附件写入失败）fid=\(fid)")
            return
        }
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "image",
            "attrs": ["fileId": fid],
            "children": [],
        ])
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            blocks.insert(b, at: i + 1)
            if i + 2 < blocks.count, blocks[i + 2].isText {
                focusBlockId = blocks[i + 2].id
                focusCaretEnd = false
            } else {
                let p = trailingParagraph(after: b)
                focusBlockId = p.id
                focusCaretEnd = false
            }
        } else {
            blocks.append(b)
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT paste image -> block \(fid)")
    }

    func addAttachmentBlock(fileId: String, name: String,
                            size: Int) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "attachment",
            "attrs": ["fileId": fileId, "name": name,
                      "size": size],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT attach \(fileId) \(name)")
    }

    func deleteBlock(_ b: BlockState) {
        pushHistory()
        // 卡状态机卫生（fix_card_edit_chrome_
        // lifecycle）：删的正是编辑/菜单在席块时
        // 在本单点收口——旧形态只有卡菜单删除项
        // 一处手动预清，经其他路径删块（撤销链/
        // 块菜单）后 cardEditBlockId 悬空指向已删
        // 块：框无处呈现而状态非空、撤销复活该块
        // 时框无由重现。收口后菜单项不再手动预清。
        if cardEditBlockId == b.id {
            exitCardEdit(via: "delete")
        }
        if cardMenuBlockId == b.id {
            cardMenuBlockId = nil
        }
        if selectedBlockId == b.id {
            selectedBlockId = nil
        }
        // 聚焦请求收口（fix_focus_request_
        // revoke）：待投递请求指向被删块时在删
        // 除同点撤销——目标块消失后无视图可消费
        // 请求，旧形态 focusBlockId 永久悬空
        // （mdBranch/currentSel 读面被陈旧值
        // 污染）。经撤销单点、目标限定形。
        revokePendingFocusRequest(
            target: b.id, via: "delete")
        blocks.removeAll { $0.id == b.id }
        if blocks.isEmpty {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT delete block \(b.id) type=\(b.type)")
    }

    /// 回车拆块（Web 口径）：当前块留 before，新块承
    /// after 并聚焦（光标落新块首）。
    func splitBlock(_ b: BlockState,
                    before: NSAttributedString,
                    after: NSAttributedString) {
        var before = before
        var after = after
        // 定界符内回车自动闭合（feat_delim_
        // autoclose，原生增强、Web 无同面）：段
        // 落块拆分前在单点裁定——光标在公式段内
        // 侧/未闭合开定界符后时先补闭合/重开再
        // 拆，两块公式各自成立；裁定与调整皆纯
        // 函数（MomentDelimClose），本处只落
        // Diag 与串替换。pushHistory 在调整后
        // 单点压栈——补定界符与拆块同属一步撤
        // 销（撤销一步可回）。非段落块（待办/
        // 引用等 MD 不入判据者）不经此面。
        if b.type == "paragraph" {
            let full = before.string + after.string
            let verdict = DelimAutoclose.evaluate(
                text: full,
                caret: before.string.unicodeScalars
                    .count)
            if let plan = verdict.plan {
                let adjusted = DelimAutoclose.apply(
                    plan, before: before, after: after)
                before = adjusted.0
                after = adjusted.1
                DiagLog.shared.log(.info,
                    "EDIT delim autoclose \(b.id) "
                    + "kind=\(plan.kind) "
                    + "delim=\(plan.delim)")
            } else if full.contains("$"),
                      let reason = verdict.reason {
                DiagLog.shared.log(.info,
                    "EDIT delim autoclose \(b.id) "
                    + "skip reason=\(reason)")
            }
        }
        pushHistory()
        let base = Marks.baseFont(for: b)
        b.runs = Marks.runs(from: before, base: base)
        b.text = before.string
        b.nodeVersion += 1
        var node: [String: Any] = [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": b.type == "heading" ? "paragraph" : b.type,
            "children": [["text": after.string]],
        ]
        if b.type == "todo" {
            node["attrs"] = ["checked": false]
        }
        let nb = BlockState(node: node)
        nb.runs = Marks.runs(from: after, base: base)
        nb.text = after.string
        if let i = blocks.firstIndex(where: { $0.id == b.id }) {
            blocks.insert(nb, at: i + 1)
        } else {
            blocks.append(nb)
        }
        focusBlockId = nb.id
        focusCaretEnd = false
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT split \(b.type) \(b.id) -> \(nb.id)")
        presentRun(anchorId: b.id, reason: "split")
        // 智能前缀尾扫（F-02，Web split 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// T-4：空待办/空引用回车——自身转段落退出该类
    /// 型（摘 todo 的 checked 属性），不拆块、光标留
    /// 原块。非空时不走此路（回车仍拆块产同型新块）。
    func exitEmptyBlock(_ b: BlockState) {
        pushHistory()
        var n = b.node
        n["type"] = "paragraph"
        n.removeValue(forKey: "attrs")
        b.node = n
        b.nodeVersion += 1
        focusBlockId = b.id
        focusCaretEnd = true
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT split-exit-styled \(b.id)")
        presentRun(anchorId: b.id, reason: "exit-empty")
    }


    /// 向前找最近的文本块（跳过原子块，T-11 口径）。
    func nearestTextBlock(before i: Int) -> BlockState? {
        var j = i - 1
        while j >= 0 {
            if blocks[j].isText { return blocks[j] }
            j -= 1
        }
        return nil
    }

    /// 段首退格并块（Web 口径）：并入上一文本块，光标
    /// 落接合处；当前块为空时删块并向前跳过原子块落
    /// 最近文本块末尾（T-11，无目标则保留空块）；prev
    /// 为列表块时并入其末项（T-13）。结构守卫成员
    /// （isStructuralAtomic，卡片机制）两向例外：自身
    /// 为成员时不并入前块、prev 为成员时落 F-08 选
    /// 中支（impl_card_guard_unify；Web 文本流口径的
    /// 有意偏离，仅限成员集）。
    func mergeBlockBackward(_ b: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0.id == b.id }), i > 0 else { return }
        let prev = blocks[i - 1]
        if b.text.isEmpty {
            guard let target = nearestTextBlock(before: i)
            else {
                // 无更早文本块：保留空块、无动作
                // （Web 同口径，Diag 对齐其 kept 行）。
                DiagLog.shared.log(.info,
                    "EDIT merge empty \(b.id) kept "
                    + "(only atomics before)")
                return
            }
            pushHistory()
            blocks.remove(at: i)
            focusBlockId = target.id
            focusCaretEnd = true
            DiagLog.shared.log(.info,
                "EDIT merge empty \(b.id) -> \(target.id)")
            presentRun(anchorId: target.id,
                       reason: "merge-back")
        } else if b.isStructuralAtomic {
            // 结构守卫·自身支（卡片机制，
            // impl_card_guard_unify）：成员（代码块）
            // 段首退格不并入前块——并入即块身份与字
            // 面内容一并溶解（卡片无文本、天然无此
            // 路）。按键已在 shouldChange 吞掉，此处
            // 只落 Diag、不动数据，与 F-08 原子支同
            // 为「键盘无结构动作」收口。空成员自删走
            // 上方空支（无内容可失，不在守卫面内）。
            DiagLog.shared.log(.info,
                "EDIT merge backspace guarded self "
                + "\(b.id) kept (no merge)")
        } else if prev.isText && !prev.isStructuralAtomic {
            pushHistory()
            let junction = prev.text.count
            prev.runs = prev.runs + b.runs
            prev.text = prev.text + b.text
            prev.nodeVersion += 1
            blocks.remove(at: i)
            focusBlockId = prev.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge \(b.id) -> \(prev.id) "
                + "at \(junction)")
            presentRun(anchorId: prev.id,
                       reason: "merge-back")
        } else if prev.type == "bulleted-list"
            || prev.type == "numbered-list",
            let last = prev.itemStates.last {
            // T-13：段落并入列表末项，光标落接合处。
            pushHistory()
            let junction = last.text.count
            last.runs = last.runs + b.runs
            last.text = last.text + b.text
            last.nodeVersion += 1
            prev.nodeVersion += 1
            blocks.remove(at: i)
            focusBlockId = last.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge \(b.id) -> list-item "
                + "\(last.id)")
            presentRun(anchorId: last.id,
                       reason: "merge-back")
        } else {
            // F-08：非空块段首退格撞原子前驱——Web
            // op_merge 原子支口径：不删原子块、不并
            // 文本，只把原子块带入选中态（sel_block
            // 同位），两块与文本全保留；键盘永不删
            // 非文本块（删除走卡菜单明路）。此前三
            // 分支全不命中、按键已被 shouldChange
            // 吞掉，是无效果、无 Diag 的死键。
            selectedBlockId = prev.id
            DiagLog.shared.log(.info,
                "EDIT merge backspace before atomic "
                + "\(prev.id) selected (kept)")
        }
        scheduleSave()
        // 智能前缀尾扫（F-02，Web merge 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// 向后找最近的文本块（跳过原子块与列表，
    /// nearestTextBlock(before:) 的镜像）。
    func nearestTextBlock(after i: Int)
        -> BlockState? {
        var j = i + 1
        while j < blocks.count {
            if blocks[j].isText { return blocks[j] }
            j += 1
        }
        return nil
    }

    /// 块末前向删除并块（B-05，Web op_merge_forward
    /// 同口径）：与段首退格严格对称——内容恒并入
    /// 较早的存活块、光标落接合处。当前块为空时删
    /// 块、向后跳过原子块落最近文本块块首（无目标
    /// 保留空块）；下一块为列表时其首项并入当前
    /// 块；下一块为原子块时不删、只带入选中态。结
    /// 构守卫成员两向例外与退格镜像：自身为成员时
    /// 不吸收后块、next 为成员时落选中支
    /// （impl_card_guard_unify）。
    func mergeBlockForward(_ b: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0.id == b.id }) else { return }
        if b.text.isEmpty {
            guard let target = nearestTextBlock(
                after: i) else {
                // 无更晚文本块：保留空块、无动作
                // （退格空支镜像，Diag 对齐其 kept
                // 行）。
                DiagLog.shared.log(.info,
                    "EDIT merge fwd empty \(b.id) kept "
                    + "(only atomics after)")
                return
            }
            pushHistory()
            blocks.remove(at: i)
            focusBlockId = target.id
            focusCaretEnd = false
            pendingCaretOffset = 0
            DiagLog.shared.log(.info,
                "EDIT merge fwd empty \(b.id) "
                + "-> \(target.id)")
            presentRun(anchorId: target.id,
                       reason: "merge-fwd")
        } else if i < blocks.count - 1 {
            let next = blocks[i + 1]
            if b.isStructuralAtomic {
                // 结构守卫·自身支（段首退格自守卫的
                // 镜像）：成员（代码块）块末前向删除
                // 不吸收后块入内，只落 Diag、不动数据。
                DiagLog.shared.log(.info,
                    "EDIT merge fwd guarded self "
                    + "\(b.id) kept (no merge)")
            } else if next.isText && !next.isStructuralAtomic {
                pushHistory()
                let junction = b.text.count
                b.runs = b.runs + next.runs
                b.text = b.text + next.text
                b.nodeVersion += 1
                blocks.remove(at: i + 1)
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge fwd \(next.id) "
                    + "-> \(b.id) at \(junction)")
                presentRun(anchorId: b.id,
                           reason: "merge-fwd")
            } else if next.isList,
                      let first = next.itemStates.first {
                // T-13 镜像：下一列表首项并入当前
                // 块，存续首项原号不变 → start +1；
                // 表空删表。
                pushHistory()
                let junction = b.text.count
                b.runs = b.runs + first.runs
                b.text = b.text + first.text
                b.nodeVersion += 1
                next.itemStates.remove(at: 0)
                if next.itemStates.isEmpty {
                    blocks.remove(at: i + 1)
                } else {
                    shiftListStart(next, by: 1)
                }
                next.nodeVersion += 1
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge fwd list-item "
                    + "\(first.id) -> \(b.id) "
                    + "at \(junction)")
                presentRun(anchorId: b.id,
                           reason: "merge-fwd")
            } else {
                // 原子后继（F-08 镜像）：不删原子
                // 块、不并文本，只带入选中态，两块
                // 全保留；删卡走卡菜单明路。
                selectedBlockId = next.id
                DiagLog.shared.log(.info,
                    "EDIT merge fwd before atomic "
                    + "\(next.id) selected (kept)")
            }
        } else {
            // 末块块末：无下一块、无动作。
            return
        }
        scheduleSave()
        // 智能前缀尾扫（F-02，merge 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// 前向删除并块的按键面入口：按 blockId 定位
    /// 编辑单元——顶层文本块走 mergeBlockForward、
    /// 列表项（含嵌套）走 mergeListItemForward；
    /// 定位不到放行原生（理论不可达）。
    func mergeForwardFromKey(blockId: String) -> Bool {
        if let b = blocks.first(
            where: { $0.id == blockId }), b.isText {
            mergeBlockForward(b)
            return true
        }
        for list in blocks where list.isList {
            if let hit = findItem(blockId, in: list) {
                mergeListItemForward(list: hit.list,
                                     item: hit.item)
                return true
            }
        }
        return false
    }

    /// 在列表（含嵌套子表）内按 id 找列表项。
    private func findItem(
        _ id: String, in list: BlockState
    ) -> (list: BlockState, item: BlockState)? {
        for item in list.itemStates {
            if item.id == id { return (list, item) }
            if let nested = item.nestedList,
               let hit = findItem(id, in: nested) {
                return hit
            }
        }
        return nil
    }

    /// 多行文本插入（回车于列表项 / 粘贴多行共用，E17）：
    /// 当前块保留 before+首行，其余行逐行成新块（列表项
    /// 或同类文本块，heading 降段落），末行拼 after。
    func insertLines(_ b: BlockState,
                     listParent: BlockState?,
                     before: NSAttributedString,
                     lines: [String],
                     after: NSAttributedString) {
        guard !lines.isEmpty else { return }
        pushHistory()
        let base = Marks.baseFont(for: b)
        func plainRuns(_ s: String) -> [[String: Any]] {
            s.isEmpty ? [] : [["text": s]]
        }
        let beforeRuns = Marks.runs(from: before, base: base)
        let afterRuns = Marks.runs(from: after, base: base)
        b.runs = beforeRuns + plainRuns(lines[0])
        b.text = before.string + lines[0]
        b.nodeVersion += 1
        var lastBlock = b
        if lines.count > 1 {
            for k in 1..<lines.count {
                let isLast = k == lines.count - 1
                let segRuns = plainRuns(lines[k])
                    + (isLast ? afterRuns : [])
                let segText = lines[k]
                    + (isLast ? after.string : "")
                if let list = listParent {
                    let node: [String: Any] = [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "list-item",
                        "children": [["text": segText]],
                    ]
                    let nb = BlockState(node: node)
                    nb.runs = segRuns
                    nb.text = segText
                    if let i = list.itemStates.firstIndex(
                        where: { $0 === lastBlock }) {
                        list.itemStates.insert(nb, at: i + 1)
                    } else {
                        list.itemStates.append(nb)
                    }
                    lastBlock = nb
                } else {
                    var node: [String: Any] = [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": b.type == "heading"
                            ? "paragraph" : b.type,
                        "children": [["text": segText]],
                    ]
                    if b.type == "todo" {
                        node["attrs"] = ["checked": false]
                    }
                    let nb = BlockState(node: node)
                    nb.runs = segRuns
                    nb.text = segText
                    if let i = blocks.firstIndex(
                        where: { $0 === lastBlock }) {
                        blocks.insert(nb, at: i + 1)
                    } else {
                        blocks.append(nb)
                    }
                    lastBlock = nb
                }
            }
        } else {
            b.runs = b.runs + afterRuns
            b.text = b.text + after.string
            b.nodeVersion += 1
        }
        listParent?.nodeVersion += 1
        focusBlockId = lastBlock.id
        focusCaretEnd = lines.count == 1
        if lines.count > 1 {
            pendingCaretOffset = nil
            focusCaretEnd = false
            // 光标落末块 = 末行文本长度（不含 after 时为行末）
            pendingCaretOffset = lines[lines.count - 1].count
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT insert lines \(lines.count) into \(b.id)")
        presentRun(anchorId: b.id, reason: "insert")
        // 智能前缀尾扫（F-02，Web pasteText 消息尾
        // 同位：「# 标题行\n正文」首块成标题）。
        applySmartPrefixIfNeeded()
    }

    /// 空项回车退出列表（Web 口径）：该项转空段落落到
    /// 列表后，其后子项自成新列表（列表被劈开）。
    func exitListItem(list: BlockState, item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        pushHistory()
        let trailing = Array(
            list.itemStates.dropFirst(idx + 1))
        list.itemStates.removeSubrange(idx...)
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let li = blocks.firstIndex(where: { $0 === list }) {
            if list.itemStates.isEmpty && trailing.isEmpty {
                blocks[li] = p
            } else if list.itemStates.isEmpty {
                blocks[li] = p
                let nl = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": list.type,
                    "children": [],
                ])
                nl.itemStates = trailing
                // 尾表 start 按首项号传递（F-05，
                // Web op_split 同式：原 start +
                // idx + 1，被退出项占一号）。
                setListStart(nl, listStart(of: list)
                             + idx + 1)
                blocks.insert(nl, at: li + 1)
            } else {
                blocks.insert(p, at: li + 1)
                if !trailing.isEmpty {
                    let nl = BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": list.type,
                        "children": [],
                    ])
                    nl.itemStates = trailing
                    setListStart(nl, listStart(of: list)
                                 + idx + 1)
                    blocks.insert(nl, at: li + 2)
                }
            }
        }
        list.nodeVersion += 1
        focusBlockId = p.id
        focusCaretEnd = false
        scheduleSave()
        // 列表侧呈现直达（锚 = 存续首项；新段落
        // 的行形成走行重建承接）。
        if let survivor = list.itemStates.first {
            presentRun(anchorId: survivor.id,
                       reason: "exit-list")
        }
    }

}

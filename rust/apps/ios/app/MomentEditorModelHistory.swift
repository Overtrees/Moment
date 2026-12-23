// MomentEditorModelHistory.swift：EditorModel 作用域拆分（撤销历史与落盘面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    func snapshot() -> [String: Any] {
        // 快照全集（fix_ios_undo_blocks）：背景色/图
        // 此前不在快照内，applyBgSheetColor/
        // setBgImage 虽 pushHistory，撤销步进同态
        // 跳步恒无事发生——背景撤销无效即此因。
        ["title": title,
         "doc": blocks.map { $0.flushedNode() },
         "layout": layout ?? NSNull(),
         "bgColor": bgColor ?? NSNull(),
         "bgImage": bgImageFileId ?? NSNull()]
    }

    /// 快照规范键（去重判等）：JSONSerialization
    /// sortedKeys 规范序列化——同一文档恒同键。
    /// 序列化失败（理论不可达，快照全为 JSON 形）
    /// 以唯一串兜底：去重永不误并、仅退化为不去重。
    func snapshotKey(_ s: [String: Any])
        -> String {
        guard let data = try? JSONSerialization.data(
            withJSONObject: s, options: [.sortedKeys]),
              let str = String(data: data,
                               encoding: .utf8)
        else { return UUID().uuidString }
        return str
    }

    /// 快照载荷 → 文本单元文本表（fix_redo_
    /// caret_real_path 派生面）：递归 doc 节点
    /// 树，凡带 id 的节点记其「自有文本」= 直属
    /// run 子项的 text 拼接（link 子项取其内层
    /// text；带 id 的子节点是列表项/嵌套列表、
    /// 不计入父文本、各自成条）。与 textUnit
    /// 的单元口径同集（顶层文本块 + 各层列表
    /// 项）；非文本节点自有文本恒空串、两态恒
    /// 等不入差分。
    static func payloadTextUnits(
        _ payload: [String: Any]) -> [String: String] {
        var out: [String: String] = [:]
        for u in payloadTextUnitList(payload) {
            out[u.id] = u.text
        }
        return out
    }

    /// 载荷文本单元有序表（线X C2 项6 跨段派生
    /// 面）：与 payloadTextUnits 同集同文本口
    /// 径，另保文档序——多单元差分按序对齐前
    /// 后缀单元、中间区即变更区。
    private static func payloadTextUnitList(
        _ payload: [String: Any])
        -> [(id: String, text: String)] {
        var out: [(id: String, text: String)] = []
        func ownText(_ node: [String: Any]) -> String {
            var s = ""
            for c in node["children"]
                    as? [[String: Any]] ?? [] {
                if let t = c["text"] as? String {
                    s += t
                } else if c["id"] != nil,
                          !["list-item", "bulleted-list",
                            "numbered-list"].contains(
                                c["type"] as? String ?? "") {
                    // 行内原子在块文本占 1 格占位符，
                    // 派生落点同账（线X B3）。
                    s += "\u{FFFC}"
                } else if c["type"] as? String
                            == "link" {
                    for k in c["children"]
                            as? [[String: Any]] ?? [] {
                        if let t = k["text"] as? String {
                            s += t
                        }
                    }
                }
            }
            return s
        }
        func walk(_ node: [String: Any]) {
            if let id = node["id"] as? String {
                out.append((id, ownText(node)))
            }
            for c in node["children"]
                    as? [[String: Any]] ?? []
            where ["list-item", "bulleted-list",
                   "numbered-list"].contains(
                    c["type"] as? String ?? "") {
                walk(c)
            }
        }
        for n in payload["doc"]
                as? [[String: Any]] ?? [] {
            walk(n)
        }
        return out
    }

    /// 步进落点派生（fix_redo_caret_real_path）：
    /// 两快照间恰一个文本单元的文本不同（且标
    /// 题相同、单元 id 集相同——无结构增删）时，
    /// 以该单元前后文本的差分落点为重做落点；
    /// 其余形态（结构变更/多单元变更/标题变
    /// 更）返回 nil，落点交回核心的记录 → 抓
    /// 取次序。派生值与忠实馈入的 selAfter 逐
    /// 值等价（undoDerivedSels），场景路径行为
    /// 不变；组字提交等馈入面未见的变更则由此
    /// 得真——整行落点恒为提交后文末。
    static func deriveAfterSel(
        before: [String: Any],
        after: [String: Any]) -> UndoSel? {
        guard (before["title"] as? String)
                == (after["title"] as? String)
        else { return nil }
        let b = payloadTextUnits(before)
        let a = payloadTextUnits(after)
        guard Set(b.keys) == Set(a.keys)
        else { return nil }
        var hit: (id: String, b: String, a: String)?
        for (id, bt) in b {
            guard let at = a[id] else { return nil }
            if bt != at {
                if hit != nil { return nil }
                hit = (id, bt, at)
            }
        }
        guard let hit else { return nil }
        return undoDerivedSels(
            blockId: hit.id, before: hit.b,
            after: hit.a)?.after
    }

    /// 多单元步进落点派生（线X C2 项6）：两快照
    /// 文本单元按文档序对齐——同 id 同文本的前
    /// 后缀单元之外即变更区。before = 前态变更
    /// 区选区（首单元以与后态首单元的公共字符
    /// 前缀定起点、尾单元以与后态尾单元的公共
    /// 字符后缀定终点，跨多单元即跨段选区）；
    /// after = 后态变更区之末的接合光标。单单
    /// 元同 id 变更委托 undoDerivedSels，与
    /// deriveAfterSel 逐值等价（重做落点行为不
    /// 变）；纯增删单元时 before/after 落变更区
    /// 相邻存活单元的接合位。标题变更不派生
    /// （与 deriveAfterSel 同守卫）。消费面恰
    /// 二：selDeriver 取 after 作重做落点（跨段
    /// 粘贴无实时抓取时仍落接合处）；统一事务
    /// 捕获取 before 作未注册跨段变更的撤销选
    /// 区（捕获时刻实时选区已是变更后态、不可
    /// 作操作前选区）。
    static func deriveSpanSels(
        before: [String: Any],
        after: [String: Any]) -> UndoDerivedSels? {
        guard (before["title"] as? String)
                == (after["title"] as? String)
        else { return nil }
        let b = payloadTextUnitList(before)
        let a = payloadTextUnitList(after)
        let m = min(b.count, a.count)
        var p = 0
        while p < m, b[p].id == a[p].id,
              b[p].text == a[p].text { p += 1 }
        var s = 0
        while s < m - p,
              b[b.count - 1 - s].id
                == a[a.count - 1 - s].id,
              b[b.count - 1 - s].text
                == a[a.count - 1 - s].text { s += 1 }
        let bm = Array(b[p..<(b.count - s)])
        let am = Array(a[p..<(a.count - s)])
        if bm.isEmpty && am.isEmpty { return nil }
        if bm.count == 1, am.count == 1,
           bm[0].id == am[0].id {
            return undoDerivedSels(
                blockId: bm[0].id, before: bm[0].text,
                after: am[0].text)
        }
        func charPrefix(_ x: String,
                        _ y: String) -> Int {
            let xc = Array(x), yc = Array(y)
            var n = 0
            while n < min(xc.count, yc.count),
                  xc[n] == yc[n] { n += 1 }
            return n
        }
        func charSuffix(_ x: String, _ y: String,
                        cap: Int) -> Int {
            let xc = Array(x), yc = Array(y)
            var n = 0
            while n < min(xc.count, yc.count, cap),
                  xc[xc.count - 1 - n]
                    == yc[yc.count - 1 - n] { n += 1 }
            return n
        }
        // before 选区：前态变更区全跨。
        let beforeSel: UndoSel?
        if let bf = bm.first, let bl = bm.last {
            let start = am.first.map {
                charPrefix(bf.text, $0.text)
            } ?? 0
            if bl.id != bf.id {
                let end = bl.text.count - (am.last
                    .map {
                        charSuffix(bl.text, $0.text,
                                   cap: bl.text.count)
                    } ?? 0)
                beforeSel = UndoSel(
                    blockId: bf.id, location: start,
                    endBlockId: bl.id,
                    endLocation: max(0, end))
            } else {
                let end = bf.text.count - (am.last
                    .map {
                        charSuffix(bf.text, $0.text,
                                   cap: bf.text.count
                                       - start)
                    } ?? 0)
                beforeSel = UndoSel(
                    blockId: bf.id, location: start,
                    length: max(0, end - start))
            }
        } else if p > 0 {
            beforeSel = UndoSel(
                blockId: b[p - 1].id,
                location: b[p - 1].text.count,
                length: 0)
        } else if p < b.count {
            beforeSel = UndoSel(
                blockId: b[p].id, location: 0,
                length: 0)
        } else {
            beforeSel = nil
        }
        // after 光标：后态变更区之末（接合处）。
        let afterSel: UndoSel?
        if let al = am.last {
            let loc = al.text.count - (bm.last.map {
                charSuffix(al.text, $0.text,
                           cap: al.text.count)
            } ?? 0)
            afterSel = UndoSel(
                blockId: al.id,
                location: max(0, loc), length: 0)
        } else if p < a.count {
            afterSel = UndoSel(
                blockId: a[p].id, location: 0,
                length: 0)
        } else if p > 0 {
            afterSel = UndoSel(
                blockId: a[p - 1].id,
                location: a[p - 1].text.count,
                length: 0)
        } else {
            afterSel = nil
        }
        return UndoDerivedSels(before: beforeSel,
                               after: afterSel)
    }

    /// 字符口径偏移 → UTF-16 偏移（charOffset 的
    /// 逆，audit_full_20261129 A-1）：pendingCaret-
    /// Offset/pendingSelectionLength 全链为字符计
    /// 数，消费面 NSRange 为 UTF-16 单位——旧形态
    /// 消费面直用字符值作 NSRange，落点之前出现
    /// astral（emoji）/ZWJ 序列/分解型组合字符时
    /// 落点按差值提前、甚至落进代理对中间由系统
    /// 自行钳制。经 prefix 的 utf16.count 求值
    /// （钳制在全文界内），BMP 文本恒等。
    static func utf16Offset(text: String,
                            charOffset: Int) -> Int {
        ScalarGrapheme.utf16Offset(
            text: text, graphemeOffset: charOffset)
    }

    /// UTF-16 偏移 → 字符口径偏移（与 pendingCaret-
    /// Offset 消费面 tv.text.count 同单位；越界钳
    /// 制；切代理对/落簇内向下吸附最近簇界——线
    /// X 项3 整替旧「切代理对回退原值」形态，该
    /// 形态把 UTF-16 数冒充簇数、落点可差数簇）。
    static func charOffset(text: String,
                           utf16Offset: Int) -> Int {
        ScalarGrapheme.graphemeOffset(
            text: text, utf16Offset: utf16Offset)
    }

    /// 当前选区（历史条目附带，F-11）：编辑中块视
    /// 图的实时选区优先（字符口径）；其次焦点请求
    /// 在飞（其落点即选区，文末请求记 Int.max、恢
    /// 复时按目标单元长度钳制）；皆无则 nil（恢复
    /// 走兜底落点）。
    private func currentSel() -> UndoSel? {
        if let bid = editingBlockId,
           let tv = tvForBlock(bid) {
            // 游程视图（文本层原生化重构）：选区为
            // 游程坐标——两端各经 RunMap locate 归
            // 属到块、再以各块文本做字符换算（线X
            // C2 项6：跨段选区两端分属两块，旧形
            // 以编辑块段界钳制尾端、撤销恢复恒丢
            // 跨段尾；UndoSel 恒块内字符口径）。
            if let rc = tv.delegate as? RunCoordinator {
                let r = tv.selectedRange
                if let s = rc.runMap.locate(r.location),
                   let e = rc.runMap.locate(
                       r.location + r.length) {
                    let loc = Self.charOffset(
                        text: s.block.text,
                        utf16Offset: s.local)
                    let end = Self.charOffset(
                        text: e.block.text,
                        utf16Offset: e.local)
                    if s.block.id == e.block.id {
                        return UndoSel(
                            blockId: s.block.id,
                            location: loc,
                            length: max(0, end - loc))
                    }
                    return UndoSel(
                        blockId: s.block.id,
                        location: loc,
                        endBlockId: e.block.id,
                        endLocation: end)
                }
            }
            let text = tv.text ?? ""
            let r = tv.selectedRange
            let loc = Self.charOffset(
                text: text, utf16Offset: r.location)
            let end = Self.charOffset(
                text: text,
                utf16Offset: r.location + r.length)
            return UndoSel(blockId: bid,
                           location: loc,
                           length: end - loc)
        }
        if let fid = focusBlockId {
            return UndoSel(
                blockId: fid,
                location: pendingCaretOffset
                    ?? (focusCaretEnd ? Int.max : 0),
                length: 0)
        }
        return nil
    }

    /// 操作边界记录（结构 op 的全部调用点共用单
    /// 点，签名沿旧 pushHistory、调用点零改动）：
    /// 变更前把当前状态记为返回点——去重（幻影
    /// 步根治）、上限 100、恒清重做尾、断文本合
    /// 并链。语义全在 UndoHistoryCore（E2/F-10）。
    /// 焦点事件不记账（refactor_undo_history_
    /// core）：didBeginEditing 曾在每次落焦时压
    /// 「会话锚」，锚与屏障（historyBarrierKey，
    /// 一轮 fix_undo_redo_apply 立、二轮以同态跳
    /// 步在消费侧收口）构成的生产侧污染——焦点
    /// 抖动即压栈、recordOpBoundary 顺带清重做
    /// 尾/断合并链——在 0.9.78 真机坐实（dedup
    /// 一秒暴涨、重做尾无步进消失、merged 恒
    /// 0）；本轮整组退役：会话的返回点由首键馈
    /// 入（noteTextWillChange 的变更前快照）本
    /// 身给出，粒度不缺，焦点面零历史副作用。
    func pushHistory() {
        let s = snapshot()
        // 基线随显式事务推进（fix_ios_undo_blocks）：
        // 漏斗捕获以本快照为差分起点，不与先行文本
        // 爆发合并成一步。
        history.baseline = s
        history.baselineKey = snapshotKey(s)
        history.baselineFeedCovered = false
        let r = history.recordOpBoundary(
            payload: s, key: snapshotKey(s),
            sel: currentSel())
        if r == .pushed {
            DiagLog.shared.log(.trace,
                "EDIT undo feed push depth="
                + "\(history.undoDepth) src=op")
        }
        syncHistoryFlags()
    }

    /// 文本变更前馈入（F-10 爆发合并）：should-
    /// ChangeTextIn 的普通文本放行点（代码块换行/
    /// 软换行/末尾兜底三处）在变更落模型前调——
    /// 600ms 内连续键入合并为一个返回点，撤销一
    /// 次回到爆发前（Web hist_push coalesce 同口
    /// 径）。快照取调用时刻的模型态（本键 runs 尚
    /// 未同步 = 变更前态），选区取被替换范围。非
    /// 空范围被非空文本替换（选区替换）恒起新返
    /// 回点、不被先行爆发链吞并（breaksBurst，
    /// EDT-14 步 5 定案，fix_undo_step5_selection
    /// .md）；纯删除（replacement 为空、含退格）
    /// 不置位、仍走爆发合并。
    func noteTextWillChange(blockId: String,
                            text: String,
                            range: NSRange,
                            replacement: String) {
        let loc = Self.charOffset(
            text: text, utf16Offset: range.location)
        let end = Self.charOffset(
            text: text,
            utf16Offset: range.location + range.length)
        // 快照经惰性工厂传入：窗内合并的逐键馈入
        // 不求值（不付全量快照 + 规范序列化成本）。
        // 编辑后选区（fix_undo_step7_adjudicate）：
        // 本键落定后的光标 = 替换起点 + 插入文本
        // 字符数（字符口径，与 sel 同面）——随守卫
        // 条目记入 selAfter，重做恢复据此落点，不
        // 再依赖撤销时刻的实时选区抓取（无抓取时
        // 旧形态走兜底 @0，真机实证重做后光标落
        // 开头）。
        history.lastTextFeedAt =
            ProcessInfo.processInfo.systemUptime
        history.baselineFeedCovered = true
        let r = history.noteTextWillChange(
            entry: { let s = snapshot()
                     return (s, snapshotKey(s)) },
            sel: UndoSel(blockId: blockId,
                         location: loc,
                         length: end - loc),
            selAfter: UndoSel(
                blockId: blockId,
                location: loc + replacement.count,
                length: 0),
            now: ProcessInfo.processInfo.systemUptime,
            breaksBurst: range.length > 0
                && !replacement.isEmpty)
        // 馈入全结果打点（fix_redo_caret_real_
        // path）：真实馈入的记录生成此前仅
        // pushed 一面有行、碎片馈入与静默提交
        // 无从判读（0.9.81 复报定界时无证据可
        // 读）——现三结果同格落行，sel/after
        // 与核心记账同值；组字提交不经本面，
        // 其缺席由此成可判读证据、步进派生面
        // （core derive 行）接续证据链。
        let feedWord = r == .pushed ? "push"
            : r == .deduped ? "dedup" : "burst"
        DiagLog.shared.log(.trace,
            "EDIT undo feed text block=\(blockId) "
            + "r=\(feedWord) "
            + "sel=@\(loc)+\(end - loc) "
            + "after=@\(loc + replacement.count)+0 "
            + "depth=\(history.undoDepth)")
        if r == .pushed {
            DiagLog.shared.log(.trace,
                "EDIT undo feed push depth="
                + "\(history.undoDepth) src=text")
        }
        if r != .withinBurst { syncHistoryFlags() }
    }

    func syncHistoryFlags() {
        canUndo = history.canUndo
        canRedo = history.canRedo
    }

    /// 良性差分（不设撤销步、基线直接认领）：
    /// ①尾随空段物化（打开/原子收尾补段）；
    /// ②卡片解析 status/meta 异步回填（非用户
    /// 编辑，记账会清重做尾且撤销回 loading 态）。
    private func historyDiffBenign(
        _ base: [String: Any],
        _ cur: [String: Any]) -> Bool {
        func strip(_ v: Any) -> Any {
            if var d = v as? [String: Any] {
                d.removeValue(forKey: "status")
                d.removeValue(forKey: "meta")
                return d.mapValues { strip($0) }
            }
            if let a = v as? [Any] {
                return a.map { strip($0) }
            }
            return v
        }
        if snapshotKey(strip(base) as? [String: Any]
                       ?? [:])
            == snapshotKey(strip(cur) as? [String: Any]
                           ?? [:]) {
            return true
        }
        guard (base["title"] as? String)
                == (cur["title"] as? String),
              snapshotKey(["l": base["layout"]
                           ?? NSNull()])
                == snapshotKey(["l": cur["layout"]
                                ?? NSNull()]),
              let bd = base["doc"] as? [[String: Any]],
              let cd = cur["doc"] as? [[String: Any]],
              cd.count == bd.count + 1,
              let last = cd.last,
              last["type"] as? String == "paragraph"
        else { return false }
        let kids = last["children"]
            as? [[String: Any]] ?? []
        let empty = kids.allSatisfy {
            ($0["text"] as? String ?? "").isEmpty
                && $0["type"] == nil
        }
        return empty && snapshotKey(["d": bd])
            == snapshotKey(["d": Array(cd.dropLast())])
    }

    /// 统一事务捕获（fix_ios_undo_blocks 根治单
    /// 源）：全部模型变更最终经 scheduleSave/
    /// saveNow 落盘漏斗。漏斗以基线差分记账——
    /// 显式 pushHistory 的 op 其基线即栈顶同键、
    /// 核心去重不双步；未显式注册的变更（图文
    /// sheet 直改 node、物化承接、卡片子编辑等）
    /// 在此补记变更前基线为返回点。纯单单元文
    /// 本差分：基线以来文本馈入（noteTextWill-
    /// Change）已记返回点时不在此重复记步、只
    /// 推进基线；无馈入覆盖（程序化 delete-
    /// Backward/剪切等 UIKeyInput 直写不经
    /// shouldChange 馈入面，select-all-doc
    /// undo 真红实证 depth 恒 0）则以基线补记
    /// 返回点，删除/直写恒有撤销步。
    func captureHistoryBaseline(via: String) {
        // 爆发窗内逐键 scheduleSave 不付全量快照
        // 成本：文本馈入已记返回点，基线在窗后
        // 首个漏斗调用以文本差分认领推进。
        if via == "scheduleSave",
           history.baseline != nil,
           ProcessInfo.processInfo.systemUptime
            - history.lastTextFeedAt < undoBurstWindow {
            return
        }
        let cur = snapshot()
        let key = snapshotKey(cur)
        guard let base = history.baseline,
              let baseKey = history.baselineKey else {
            history.baseline = cur
            history.baselineKey = key
            history.baselineFeedCovered = false
            return
        }
        if key == baseKey { return }
        defer {
            history.baseline = cur
            history.baselineKey = key
            history.baselineFeedCovered = false
        }
        if history.captureSuppress { return }
        if Self.deriveAfterSel(before: base,
                               after: cur) != nil {
            if history.baselineFeedCovered {
                DiagLog.shared.log(.trace,
                    "EDIT undo capture adopt text via="
                    + via)
                return
            }
            // 无馈入覆盖的单单元文本变更：基线即
            // 变更前态，补记返回点（sel 取差分
            // before 选区，撤销恰恢复被删范围）；
            // 与栈顶同键时核心去重不双步。
            let beforeSel = Self.deriveSpanSels(
                before: base, after: cur)?.before
            let r = history.recordOpBoundary(
                payload: base, key: baseKey,
                sel: beforeSel ?? currentSel())
            DiagLog.shared.log(.info,
                "EDIT undo capture text-unfed via="
                + via
                + " r=\(r == .pushed ? "push" : "dedup")"
                + " depth=\(history.undoDepth)"
                + " src=editor-undo")
            syncHistoryFlags()
            return
        }
        if historyDiffBenign(base, cur) {
            DiagLog.shared.log(.trace,
                "EDIT undo capture adopt benign via="
                + via)
            return
        }
        // 未注册跨段变更（线X C2 项6）：捕获时刻
        // 实时选区已是变更后态，作操作前选区恒
        // 错位——多单元差分派生的 before 跨段选
        // 区才是变更前选区真值，派生在位时以之
        // 记账（显式 pushHistory 的 op 基线同键
        // 去重、不受此面影响）。
        let spanSel = Self.deriveSpanSels(
            before: base, after: cur)?.before
        let r = history.recordOpBoundary(
            payload: base, key: baseKey,
            sel: spanSel ?? currentSel())
        DiagLog.shared.log(.info,
            "EDIT undo capture via=" + via
            + " r=\(r == .pushed ? "push" : "dedup")"
            + " depth=\(history.undoDepth)")
        syncHistoryFlags()
    }

    /// 快照应用的版本承接（fix_undo_redo_apply）：
    /// applySnapshot 整表换实例时新 BlockState 的
    /// nodeVersion 恒自 0 起——与协调器 lastVersion
    /// （旧实例的版本、纯打字块恒 0）相等时 update-
    /// UIView 的 versionChanged 判假，持焦块的外部
    /// 变更重载门落空（撤销已落模型、视图须等失焦
    /// 才刷新，0.9.75 真机实证）。按 id 承接旧版本
    /// +1（列表项/嵌套列表递归同规），使每个存活
    /// 块在视图侧恰呈一次「版本已变」、重载门按既
    /// 有口径放行；快照外新出现的块保持 0。
    private static func carryVersions(
        into newBlocks: [BlockState],
        from oldBlocks: [BlockState]) {
        var old: [String: Int] = [:]
        func collect(_ bs: [BlockState]) {
            for b in bs {
                old[b.id] = b.nodeVersion
                collect(b.itemStates)
                if let n = b.nestedList { collect([n]) }
            }
        }
        func apply(_ bs: [BlockState]) {
            for b in bs {
                if let v = old[b.id] {
                    b.nodeVersion = v + 1
                }
                apply(b.itemStates)
                if let n = b.nestedList { apply([n]) }
            }
        }
        collect(oldBlocks)
        apply(newBlocks)
    }

    private func applySnapshot(_ s: [String: Any]) {
        title = s["title"] as? String ?? title
        let doc = s["doc"] as? [[String: Any]] ?? []
        let fresh = doc.map { BlockState(node: $0) }
        Self.carryVersions(into: fresh, from: blocks)
        blocks = fresh
        // 历史与 doc+layout 成对回退（Web 口径）：锚随
        // 快照恢复；模式开关状态本身不入历史。
        layout = s["layout"] as? [String: Any]
        if s["bgColor"] != nil {
            bgColor = s["bgColor"] as? String
        }
        if s["bgImage"] != nil {
            bgImageFileId = s["bgImage"] as? String
        }
        // 步进自身不捕获（fix_ios_undo_blocks）：
        // applySnapshot 的 scheduleSave 若走基线差分
        // 会把撤销当新变更记账并清重做尾。抑制一拍
        // 并把基线重置为步进后态。
        history.captureSuppress = true
        scheduleSave()
        history.captureSuppress = false
        history.baseline = snapshot()
        history.baselineKey = history.baseline.map {
            snapshotKey($0)
        }
        history.baselineFeedCovered = false
    }

    /// 按 id 找文本单元（顶层文本块或列表项）：返
    /// 回 id + 字符数（选区恢复的钳制口径）。
    private func textUnit(
        id: String) -> (id: String, chars: Int)? {
        func find(_ b: BlockState)
            -> (id: String, chars: Int)? {
            // 文本单元判据含列表项（线X C2 景实
            // 证）：isText 不含 list-item，撤销选
            // 区恢复对列表项恒落空走 fallback @0
            // （单块/跨段双支同病）；列表项在
            // firstTextUnit/payload 单元表/runMap
            // 段三面本就是文本单元，本判据对齐。
            if b.id == id,
               b.isText || b.type == "list-item" {
                return (b.id, b.text.count)
            }
            for item in b.itemStates {
                if let r = find(item) { return r }
                if let n = item.nestedList,
                   let r = find(n) { return r }
            }
            if let n = b.nestedList { return find(n) }
            return nil
        }
        for b in blocks {
            if let r = find(b) { return r }
        }
        return nil
    }

    /// 第一个文本单元（恢复兜底落点，Web restore_
    /// focus 的 first_editable 同口径）。
    private func firstTextUnit()
        -> (id: String, chars: Int)? {
        for b in blocks {
            if b.isText { return (b.id, b.text.count) }
            if let item = b.itemStates.first {
                return (item.id, item.text.count)
            }
        }
        return nil
    }

    /// 撤销/重做后选区恢复（F-11）：优先回到条目
    /// 所附选区——块在恢复后文档中仍为文本单元
    /// 时，落点按该单元字符数钳制、选区长度随附
    /// （经 focusBlockId/pendingCaretOffset/
    /// pendingSelectionLength 既有消费面投递）；
    /// 块已不存在则落第一个文本单元首；全文无文
    /// 本单元则清焦点请求。返回判读串供 Diag。
    private func restoreSelection(_ sel: UndoSel?)
        -> String {
        // 跨段选区（线X C2 项6）：单块 pending 投
        // 递表达不了双端——首端经既有投递落光标
        // 与会话，尾端随 pendingSpanRestore 在
        // presentRun 后由协调器按新 runMap 双端
        // 偏移直设 selectedRange（applySpan-
        // Selection）。任一端在恢复后文档中不存
        // 在则落下方单块恢复（首端优先）。
        if let sel, sel.isCrossSegment,
           let startUnit = textUnit(id: sel.blockId),
           let endUnit = textUnit(
               id: sel.endBlockId) {
            let loc = min(max(sel.location, 0),
                          startUnit.chars)
            let endLoc = min(max(sel.endLocation, 0),
                             endUnit.chars)
            focusBlockId = startUnit.id
            focusCaretEnd = false
            pendingCaretOffset = loc
            pendingSelectionLength = 0
            pendingSpanRestore = UndoSel(
                blockId: startUnit.id, location: loc,
                endBlockId: endUnit.id,
                endLocation: endLoc)
            return "\(startUnit.id)@\(loc).."
                + "\(endUnit.id)@\(endLoc)"
        }
        pendingSpanRestore = nil
        if let sel, let unit = textUnit(id: sel.blockId) {
            let loc = min(max(sel.location, 0),
                          unit.chars)
            focusBlockId = unit.id
            pendingCaretOffset = loc
            pendingSelectionLength = min(
                max(sel.length, 0), unit.chars - loc)
            return "\(unit.id)@\(loc)"
                + "+\(pendingSelectionLength)"
        }
        if let first = firstTextUnit() {
            focusBlockId = first.id
            pendingCaretOffset = 0
            pendingSelectionLength = 0
            return "\(first.id)@0(fallback)"
        }
        focusBlockId = nil
        pendingCaretOffset = nil
        pendingSelectionLength = 0
        return "none"
    }

    /// 聚焦请求撤销单点（fix_focus_request_
    /// revoke）：聚焦请求（focusBlockId +
    /// pendingCaretOffset + pendingSelection-
    /// Length 三元组）的生命周期收口——投递成功
    /// 后的清账在消费面异步块内（consumeFocus-
    /// Request / 已聚焦落点支），done/失焦若落在
    /// 「已置下未清账」窗口内，残留的 focusBlockId
    /// 会在辞焦后的更新轮被消费面重新投递、把已
    /// leave 的块拉回编辑（0.9.92 装机判读 §1.3
    /// 定罪：done 后 donecapsule expand 键盘重现、
    /// branch 恒 editing、须第二次 done 才落定）。
    /// 收口事件在此单点撤销待投递请求：
    /// - 无条件形（target=nil）：「完成」done——
    ///   编辑会话收口，任何待投递请求皆与之相悖；
    /// - 目标限定形：textViewDidEndEditing 与
    ///   deleteBlock——只撤销指向该块的请求。
    ///   目标限定是构造前提：拆/并/撤销的焦点迁移
    ///   中，旧块失焦恒发生在新请求投递之后（新
    ///   块 becomeFirstResponder 使旧块辞焦），无
    ///   条件撤销会误杀迁移目标的新请求（撤销/
    ///   重做的 restoreSelection 请求即此形）。
    /// focusCaretEnd 不在此清：它是落点模式旗、
    /// 由全部置下点逐次显式写（A-4 口径），且读
    /// 点恒被在飞请求门控（restoreSelection 恒
    /// 配套非空 pendingCaretOffset），残留无消费
    /// 面。撤销实际发生（有请求在飞）才记行，
    /// 常态收口零噪音。
    func revokePendingFocusRequest(
        target: String? = nil, via: String) {
        if let target, focusBlockId != target {
            return
        }
        guard focusBlockId != nil
                || pendingCaretOffset != nil else {
            return
        }
        let revoked = focusBlockId ?? "-"
        focusBlockId = nil
        pendingCaretOffset = nil
        pendingSelectionLength = 0
        pendingSpanRestore = nil
        DiagLog.shared.log(.info,
            "EDIT focus revoke \(revoked) via=\(via) src=editor-focus")
    }

    /// 跨段选区恢复投递（线X C2 项6）：present-
    /// Run 同拍重建 runMap 并把光标/会话落到选
    /// 区首端后，按新映射双端偏移直设 tv 选区
    /// ——不经 pending 单块投递（其长度口径只
    /// 达本块）。投递序（景实证）：首端 tv 未
    /// 持焦时光标投递在后续认领拍才落（成卡/
    /// 图片撤销后首端行未持焦、尾段行持焦），
    /// 本拍直设选区会被认领投递的光标覆写——
    /// 未持焦/协调器缺席/双端段未齐时不消费、
    /// 留 pending，由光标投递单点（deliver-
    /// FocusCaret / deliverCaret）收尾同拍消费，
    /// 跨段选区恒为投递链最后一笔。撤销聚焦
    /// 请求（done/失焦收口）仍清 pending。
    func applyPendingSpanRestore() {
        guard let span = pendingSpanRestore
        else { return }
        guard let tv = tvForBlock(span.blockId),
              let rc = tv.runCoordinator,
              tv.isFirstResponder,
              rc.runMap.segment(
                  forBlockId: span.blockId) != nil,
              rc.runMap.segment(
                  forBlockId: span.endBlockId) != nil
        else {
            DiagLog.shared.log(.trace,
                "EDIT undo span-restore defer "
                + "\(span.blockId)..\(span.endBlockId)")
            return
        }
        pendingSpanRestore = nil
        rc.applySpanSelection(span, tv: tv)
    }

    /// 撤销漏斗单点（F-12）：菜单 / Cmd+Z / 三指
    /// 手势 / 标题字段 Cmd+Z 四入口只经此二函数。
    func undo() {
        captureHistoryBaseline(via: "undo")
        let cur = snapshot()
        guard let target = history.performUndo(
            currentPayload: cur,
            currentKey: snapshotKey(cur),
            currentSel: currentSel()) else { return }
        // 面板在位撤销整关（线X项1）：撤销后快
        // 照坐标已失效，残留面板不得再执行。
        invalidateSlashSession(reason: "undo")
        applySnapshot(target.payload)
        let restored = restoreSelection(target.sel)
        // 步进呈现直达（fix_ios_undo_blocks）：
        // 原子/MD/卡片面不靠签名门被动收敛，撤销
        // 后整游程同步重建，模型与呈现同拍一致。
        if let anchor = focusBlockId
            ?? blocks.first?.id {
            presentRun(anchorId: anchor,
                       reason: "undo")
        }
        applyPendingSpanRestore()
        syncHistoryFlags()
        DiagLog.shared.log(.trace,
            "EDIT undo 余栈 undo=\(history.undoDepth) "
            + "redo=\(history.redoDepth) "
            + "merged=\(history.mergedCount) "
            + "dedup=\(history.dedupedCount) "
            + "focus=\(restored)")
    }

    func redo() {
        captureHistoryBaseline(via: "redo")
        let cur = snapshot()
        guard let target = history.performRedo(
            currentPayload: cur,
            currentKey: snapshotKey(cur),
            currentSel: currentSel()) else { return }
        // 面板在位重做整关（线X项1，同撤销）。
        invalidateSlashSession(reason: "redo")
        applySnapshot(target.payload)
        let restored = restoreSelection(target.sel)
        if let anchor = focusBlockId
            ?? blocks.first?.id {
            presentRun(anchorId: anchor,
                       reason: "redo")
        }
        applyPendingSpanRestore()
        syncHistoryFlags()
        DiagLog.shared.log(.trace,
            "EDIT redo 余栈 undo=\(history.undoDepth) "
            + "redo=\(history.redoDepth) "
            + "merged=\(history.mergedCount) "
            + "dedup=\(history.dedupedCount) "
            + "focus=\(restored)")
    }

    /// 正文字数（2026-12-05 用户改判口径，
    /// 双端同规、定义全文见报告
    /// fix_wordcount_all_text_20261205）：
    /// 计入全部文本块——paragraph / heading /
    /// quote / todo / callout / codeBlock 与
    /// 列表项（嵌套列表递归）；原子/卡片块
    /// （image/gallery/video/musicCard/
    /// link-card/imgTextCard/imageTextRow/
    /// attachment/divider 等）不计；callout
    /// 型式标题是 i18n 固定文案、非用户文本，
    /// 不计。取文本 = 块纯文本（列表项取自身
    /// 行内文本、嵌套列表另行递归），算法沿
    /// 旧规：去 \n、按 UTF-16 码元计长（JS
    /// String.length 口径，星光平面字符算 2）。
    /// 旧口径只计顶层 paragraph（原版
    /// editor.js:2454 同源、F7 A-2），全待办
    /// 篇恒 0 字即本次改判缘起；旧注「首叶子」
    /// 余差随双端统一整段纯文本一并销账。
    var wordCount: Int {
        Self.wordCount(of: blocks)
    }

    /// 字数派生单点（实例面与首页多选导出共用：
    /// 导出不构造 EditorModel，字数口径恒经此点，
    /// impl_list_multiselect）。
    static func wordCount(
        of blocks: [BlockState]) -> Int {
        func len(_ text: String) -> Int {
            text.replacingOccurrences(
                of: "\n", with: "").utf16.count
        }
        func count(_ block: BlockState) -> Int {
            if block.isList {
                return block.itemStates.reduce(0) {
                    $0 + count($1)
                }
            }
            if block.type == "list-item" {
                var n = len(block.text)
                if let nested = block.nestedList {
                    n += count(nested)
                }
                return n
            }
            guard block.isText else { return 0 }
            return len(block.text)
        }
        return blocks.reduce(0) { $0 + count($1) }
    }

    private func preparedItem() -> MemoItem {
        var it = item
        it.title = title
        it.blocks = blocks
        // 背景落盘认暂存意图（线 N）：暂存生效时
        // 色与清图按 apply 语义写（选色恒清图），
        // 渲染仍认 bgColor 至生效时点——落盘面与
        // 渲染面分工，意图在任一落盘点不丢。
        let effBg = stagedBgApply
            ? stagedBgColor : bgColor
        if let bg = effBg {
            it.raw["bgColor"] = bg
        } else {
            it.raw.removeValue(forKey: "bgColor")
        }
        if !stagedBgApply, let fid = bgImageFileId {
            it.raw["bgImage"] = ["fileId": fid]
        } else {
            it.raw.removeValue(forKey: "bgImage")
        }
        if let l = layout {
            it.raw["layout"] = l
        } else {
            it.raw.removeValue(forKey: "layout")
        }
        return it
    }

    func scheduleSave() {
        // 已丢弃的新建空笔记封死复活保存
        // （onDisappear/防抖迟到工作项同守）。
        if emptyNewNote?.discarded == true { return }
        captureHistoryBaseline(via: "scheduleSave")
        saveWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self,
                  self.emptyNewNote?.discarded != true
            else { return }
            self.library.persist(self.preparedItem())
            self.refreshLiveUpdatedAt()
        }
        saveWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6,
                                      execute: work)
    }

    func saveNow() {
        if emptyNewNote?.discarded == true { return }
        captureHistoryBaseline(via: "saveNow")
        saveWork?.cancel()
        let item = preparedItem()
        library.persist(item)
        refreshLiveUpdatedAt()
        // 活动补捐（线 CO）：保存后内容落定即捐
        // 赠搜索活动——新建篇出现时为空被捐赠守
        // 卫跳过，此处补齐；既有篇编辑后活动属
        // 性集随新内容刷新。
        SpotlightIndexer.shared
            .donateViewNoteActivity(memo: item)
    }


}

// ── 撤销历史状态机（E2 撤销体系根治，审计
// F-10/F-11/F-12；定案 impl_editor_undo_e2.md）──
// 编辑器撤销的全部记账单点：返回点记录（去重 +
// 上限 100）、文本爆发合并（600ms 窗）、撤销/重
// 做步进与条目所附选区。纯状态机（仅 Foundation、
// 无 UIKit/SwiftUI 依赖）：载荷由调用方泛型注入
// （应用侧 = doc 快照字典 + 其规范键），时刻由调
// 用方传入——故可独立编译做表驱动断言（verify
// [47] E47-3），规则与 Web hist_push/step_undo
// 逐项对齐（diagnose_batch4_undo：600ms 合并/
// 上限 100/去重/撤销后断链）。
//
// 模型口径（原生既有两栈「返回点」形态，与 Web
// 后态快照 + 指针模型同构）：undoStack 内存各步
// 的「变更前状态」，undo 弹栈顶应用之、当前态压
// redoStack。条目以 key（快照规范序列化）判等。

import Foundation

/// 选区记录（F-11）：历史条目所附的操作前选区，
/// 偏移为字符口径（与 EditorModel.pendingCaret-
/// Offset 的消费面 tv.text.count 同单位）。
struct UndoSel: Equatable {
    var blockId: String
    var location: Int
    var length: Int
}

/// 历史条目：载荷 + 规范键 + 附带选区。
struct UndoEntry<Payload> {
    var payload: Payload
    var key: String
    var sel: UndoSel?
}

/// 馈入结果（Diag 与调用方分流用）。
enum UndoFeedResult: Equatable {
    /// 新返回点已入栈。
    case pushed
    /// 与栈顶同键、未入栈（幻影步去重）。
    case deduped
    /// 爆发窗内连续键入、只更新合并时钟。
    case withinBurst
}

/// 爆发合并窗（Web hist_push coalesce 600ms 同值）。
let undoBurstWindow: Double = 0.6
/// 栈深上限（Web 上限 100 同值；旧原生 50 退役）。
let undoStackCap = 100

struct UndoHistoryCore<Payload> {
    private(set) var undoStack: [UndoEntry<Payload>] = []
    private(set) var redoStack: [UndoEntry<Payload>] = []
    /// 合并链时钟：最近一次文本馈入的时刻（调用方
    /// 时钟口径，秒）；nil = 无链（结构记录/撤销/
    /// 重做后恒断链，Web hist_clock 归零同义）。
    private var lastTextAt: Double?
    private var chainLive = false
    /// 结果量计数（Diag 判读面）：窗内合并的键入
    /// 馈入数、去重跳过的记录数、上限钳制逐出的
    /// 条目数。
    private(set) var mergedCount = 0
    private(set) var dedupedCount = 0
    private(set) var clampedCount = 0

    /// 引擎本体事件出口（AUD-E-05）：去重/钳制/
    /// 空栈步进等引擎内部分支在此自记，不再靠消
    /// 费方代记。引擎保持 Foundation-only——只回
    /// 吐分支事实短文，Diag 词形与落盘由注入方
    /// （EditorModel）承接；nil = 不记（宿主测试
    /// 捕获本出口断言分支事件序列）。
    var eventSink: ((String) -> Void)?

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }
    var undoDepth: Int { undoStack.count }
    var redoDepth: Int { redoStack.count }

    /// 入撤销栈（去重 + 钳制单点）：与栈顶同键不
    /// 入栈（连续重复返回点 = 幻影步，见定案报告
    /// 的同构论证）；超上限逐最旧。
    @discardableResult
    private mutating func appendUndo(
        _ e: UndoEntry<Payload>) -> Bool {
        if undoStack.last?.key == e.key {
            dedupedCount += 1
            eventSink?("dedup side=undo total="
                       + "\(dedupedCount)")
            return false
        }
        undoStack.append(e)
        if undoStack.count > undoStackCap {
            let n = undoStack.count - undoStackCap
            undoStack.removeFirst(n)
            clampedCount += n
            eventSink?("clamp side=undo n=\(n) "
                       + "total=\(clampedCount) "
                       + "depth=\(undoStack.count)")
        }
        return true
    }

    /// 入重做栈（同去重 + 钳制单点）。
    @discardableResult
    private mutating func appendRedo(
        _ e: UndoEntry<Payload>) -> Bool {
        if redoStack.last?.key == e.key {
            dedupedCount += 1
            eventSink?("dedup side=redo total="
                       + "\(dedupedCount)")
            return false
        }
        redoStack.append(e)
        if redoStack.count > undoStackCap {
            let n = redoStack.count - undoStackCap
            redoStack.removeFirst(n)
            clampedCount += n
            eventSink?("clamp side=redo n=\(n) "
                       + "total=\(clampedCount) "
                       + "depth=\(redoStack.count)")
        }
        return true
    }

    private mutating func breakChain() {
        chainLive = false
        lastTextAt = nil
    }

    /// 操作边界记录（结构 op 与文本编辑会话开始，
    /// 一律在变更前调）：恒清重做尾（新分支起步，
    /// 与旧 pushHistory 口径一致）、断合并链、去
    /// 重入栈。
    mutating func recordOpBoundary(
        payload: Payload, key: String,
        sel: UndoSel?) -> UndoFeedResult {
        redoStack.removeAll()
        breakChain()
        return appendUndo(UndoEntry(
            payload: payload, key: key, sel: sel))
            ? .pushed : .deduped
    }

    /// 文本变更前馈入（爆发合并）：链活着且距上一
    /// 键 <600ms 时只续链（本键的变更前态已被爆发
    /// 起点的返回点覆盖）；否则落一个新返回点
    /// （= 本次爆发开始前的文档态）、起链。去重
    /// 同 appendUndo（与栈顶同键不起新步，但链照
    /// 起——后续键入据此合并）。entry 为惰性工
    /// 厂：仅在真要落返回点时求值一次——窗内合
    /// 并的逐键馈入不付快照/序列化成本。
    ///
    /// breaksBurst（选区替换断链，EDT-14 步 5 定
    /// 案，fix_undo_step5_selection.md）：馈入面
    /// 按「非空范围被非空文本替换」置位——选区
    /// 替换是独立编辑操作，不属先行键入爆发的
    /// 延续（纯删除不置位、仍走爆发合并）——恒
    /// 跳过窗内合并、落新返回点（sel = 被替换范
    /// 围，撤销恰回替换前态并恢复该选区），并以
    /// 本馈入重启合并链（其后连续键入并入替换
    /// 步）。否则撤销粒度与选区恢复随「替换是否
    /// 恰在上一键 600ms 内」翻转（0.9.63 桥上实
    /// 跑实证：窗内替换被吞入先行爆发，一撤多退
    /// 一层、选区落到爆发锚点）。
    mutating func noteTextWillChange(
        entry: () -> (payload: Payload, key: String),
        sel: UndoSel?, now: Double,
        breaksBurst: Bool = false) -> UndoFeedResult {
        if !breaksBurst, chainLive,
           let last = lastTextAt,
           now - last < undoBurstWindow {
            lastTextAt = now
            mergedCount += 1
            return .withinBurst
        }
        redoStack.removeAll()
        let e = entry()
        let r = appendUndo(UndoEntry(
            payload: e.payload, key: e.key, sel: sel))
            ? UndoFeedResult.pushed : .deduped
        // 去重命中时选区刷新（fix_undo_redo_apply）：
        // 与栈顶同键 = 本次爆发的返回点已在栈（多
        // 为编辑会话开始时由 didBeginEditing 抢先
        // 压入）——其 sel 捕获于会话开始瞬间，可能
        // 早于点按落点落位（实测恒 @0+0）；本馈入
        // 的 sel 是爆发首键的被替换范围 = 变更前
        // 选区的真值，故以之刷新栈顶条目 sel（载
        // 荷/键不动，去重语义不变），撤销恢复的落
        // 点据此归真。sel 为 nil 时不刷新（不以空
        // 覆有）。
        if r == .deduped, let sel,
           !undoStack.isEmpty {
            undoStack[undoStack.count - 1].sel = sel
            eventSink?("selrefresh side=undo")
        }
        lastTextAt = now
        chainLive = true
        return r
    }

    /// 撤销一步：弹撤销栈顶为应用目标，当前态压
    /// 重做栈（去重/钳制同 appendRedo）；断链。
    /// 栈空返回 nil（调用方无操作）。
    ///
    /// 同态前缀跳步（fix_undo_view_sync_step7
    /// 立、refactor_undo_history_core 沿革更
    /// 正）：栈顶条目键 == 当前键时应用它无任何
    /// 变化。原主产源为会话锚（「编辑后辞焦再
    /// 入」以当前态入栈、其后无新编辑即成栈顶，
    /// 下一次撤销先消费它呈「无事发生」，0.9.76
    /// 真机实证）——锚已随本轮重构在生产侧整
    /// 组退役（焦点不记账），本跳步自此只兜
    /// 「记账后变更未落地/净零变更」的 op 边界
    /// 条目。步进前整段丢弃同态前缀（step-skip
    /// 行留痕），只对第一个异态条目走既有步进
    /// 口径：一次调用恰一步可见变化、当前态只
    /// 压 redo 一次；全同态则栈抽干返回 nil、
    /// redo 不动（无事发生不伪造重做尾）。判
    /// 据 = 规范键相等（与去重同源），不看载荷。
    mutating func performUndo(
        currentPayload: Payload, currentKey: String,
        currentSel: UndoSel?) -> UndoEntry<Payload>? {
        var skipped = 0
        while let top = undoStack.last,
              top.key == currentKey {
            undoStack.removeLast()
            skipped += 1
        }
        if skipped > 0 {
            eventSink?("step-skip side=undo "
                       + "n=\(skipped)")
        }
        guard let target = undoStack.popLast()
        else {
            if skipped == 0 {
                eventSink?("step-empty side=undo")
            }
            return nil
        }
        appendRedo(UndoEntry(payload: currentPayload,
                             key: currentKey,
                             sel: currentSel))
        breakChain()
        return target
    }

    /// 重做一步：弹重做栈顶为应用目标，当前态压
    /// 撤销栈（去重/钳制同 appendUndo）；断链。
    /// 同态前缀跳步同 performUndo（重做侧镜像：
    /// 键 == 当前键的重做条目应用无变化、整段丢
    /// 弃后只走第一个异态条目，全同态返回 nil、
    /// undo 不动）。
    mutating func performRedo(
        currentPayload: Payload, currentKey: String,
        currentSel: UndoSel?) -> UndoEntry<Payload>? {
        var skipped = 0
        while let top = redoStack.last,
              top.key == currentKey {
            redoStack.removeLast()
            skipped += 1
        }
        if skipped > 0 {
            eventSink?("step-skip side=redo "
                       + "n=\(skipped)")
        }
        guard let target = redoStack.popLast()
        else {
            if skipped == 0 {
                eventSink?("step-empty side=redo")
            }
            return nil
        }
        appendUndo(UndoEntry(payload: currentPayload,
                             key: currentKey,
                             sel: currentSel))
        breakChain()
        return target
    }
}

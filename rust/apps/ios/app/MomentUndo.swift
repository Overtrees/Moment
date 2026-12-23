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
/// 跨段形（线X C2 项6）：endBlockId/endLocation
/// 记选区尾端（块 + 块内字符偏移）；单段选区
/// endBlockId == blockId、endLocation ==
/// location + length（旧三参构造经便利 init 同
/// 值填充，向后兼容全部既有构造点）。跨段选区
/// length 无单块语义、恒记 0，恢复面认
/// isCrossSegment 走双端投递。
struct UndoSel: Equatable {
    var blockId: String
    var location: Int
    var length: Int
    var endBlockId: String
    var endLocation: Int

    init(blockId: String, location: Int,
         length: Int) {
        self.blockId = blockId
        self.location = location
        self.length = length
        self.endBlockId = blockId
        self.endLocation = location + length
    }

    init(blockId: String, location: Int,
         endBlockId: String, endLocation: Int) {
        self.blockId = blockId
        self.location = location
        self.length = 0
        self.endBlockId = endBlockId
        self.endLocation = endLocation
    }

    /// 跨段判据：尾端块异于首端块。
    var isCrossSegment: Bool {
        endBlockId != blockId
    }
}

/// 历史条目：载荷 + 规范键 + 附带选区。
/// sel = 本条目载荷态自身的选区（本条目被应用
/// 为目标时恢复它）。selAfter / selBefore 为步
/// 进时的选区传递面（fix_undo_step7_adjudicate
/// 根治）：selAfter = 本载荷态在重做方向的后继
/// 态选区（守卫编辑的「编辑后选区」，馈入方在
/// 编辑发生前即可算定）；selBefore = 前驱态选
/// 区（仅重做条目携带，performUndo 自被弹条目
/// 的 sel 转存）。旧形态下重做条目的 sel 只能
/// 靠 performUndo 时刻的实时选区抓取——撤销在
/// 无实时编辑视图时被调用（辞焦后/菜单/手势路
/// 径视图未注册）即抓空 nil、重做恢复走兜底落
/// 点 @0（真机实证：重做后文本回来、光标落开
/// 头）；改由条目记录传递后，重做落点由编辑事
/// 实决定、与调用情境无关，实时抓取降为无记
/// 录时的兜底（结构 op 等未提供 selAfter 者）。
/// 沿革（fix_redo_caret_real_path，0.9.81 真
/// 机复报）：记录传递在场景路径全过、真实路径
/// 仍落 @1——真实馈入面见到的可能只是组字会
/// 话开头的单字符碎片（selAfter=1 被忠实记
/// 录、忠实传递），整行提交不经馈入面、记录
/// 无从修正。故重做落点改以步进时刻的载荷差
/// 分派生为首选（见 UndoDerivedSels），本记
/// 录面降为派生不可得时的第二顺位；sel（编
/// 辑前选区）一面不动——碎片馈入的 range 恰
/// 是编辑起点真值、步 5 选区恢复定案所锁。
struct UndoEntry<Payload> {
    var payload: Payload
    var key: String
    var sel: UndoSel?
    var selAfter: UndoSel? = nil
    var selBefore: UndoSel? = nil
}

/// 步进落点派生对（fix_redo_caret_real_path 重
/// 构）：由载荷前后态的文本差分算出——before =
/// 前态内变更区间的选区、after = 后态内变更区
/// 间之末的光标。派生与忠实馈入记录逐值等价
/// （before == 馈入 sel 的被替换范围、after ==
/// selAfter 的「替换起点 + 插入字符数」），但
/// 不依赖馈入面是否见过这次编辑：真实路径上
/// 决定性的文本变更（拼音组字提交）只经
/// didChange 入模型、根本不经 shouldChange 馈
/// 入面，存储偏移至多是组字会话开头一个单字
/// 符碎片的落点（0.9.81 真机实证：整行重做落
/// @1）——落点改由条目的 after 态在步进时刻
/// 派生，存储记录与实时抓取依次降为兜底。
struct UndoDerivedSels {
    var before: UndoSel?
    var after: UndoSel?
}

/// 单文本单元前后态 → 派生落点对（纯函数）：
/// 公共前缀 p 与公共后缀 s（字符口径）之外的
/// 区间即本次编辑的变更区间。两态相等 → 无文
/// 本编辑 → nil（落点不由文本事实决定、交回
/// 记录面裁量）。
func undoDerivedSels(blockId: String,
                     before: String,
                     after: String) -> UndoDerivedSels? {
    if before == after { return nil }
    let b = Array(before), a = Array(after)
    let m = min(b.count, a.count)
    var p = 0
    while p < m, b[p] == a[p] { p += 1 }
    var s = 0
    while s < m - p,
          b[b.count - 1 - s] == a[a.count - 1 - s] {
        s += 1
    }
    return UndoDerivedSels(
        before: UndoSel(blockId: blockId,
                        location: p,
                        length: b.count - s - p),
        after: UndoSel(blockId: blockId,
                       location: a.count - s,
                       length: 0))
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

    /// 步进落点派生面（fix_redo_caret_real_
    /// path）：宿主注入的载荷差分器——入参为
    /// （变更前载荷, 变更后载荷)，返回后态内
    /// 的落点（重做方向）；nil = 本步进不可由
    /// 文本事实派生（结构变更/多单元变更等），
    /// 落点交回存储记录 → 实时抓取的既有次序。
    /// performUndo 在步进时刻以（被弹条目载
    /// 荷, 当前载荷）调用：两态同在手边、差分
    /// 即编辑事实本身，与编辑是否经馈入面到达
    /// 无关（组字提交不经馈入面、其整行变更仍
    /// 在两态之间完整可见）。
    var selDeriver: ((Payload, Payload) -> UndoSel?)?

    /// 统一事务基线（fix_ios_undo_blocks）：最近
    /// 已记账/已认领快照，落盘漏斗差分捕获未显式
    /// 注册的结构变更；captureSuppress = 步进自身
    /// 不捕获；lastTextFeedAt = 爆发窗免快照判据。
    var baseline: Payload?
    var baselineKey: String?
    var captureSuppress = false
    var lastTextFeedAt: Double = 0
    /// 基线以来是否有文本馈入记过返回点
    /// （select-all-doc undo 真红根治）：漏斗
    /// 捕获单单元文本差分时，馈入覆盖在位才
    /// 认领推进基线；无覆盖 = 变更未经常规馈
    /// 入面到达（程序化 deleteBackward/剪切
    /// 等 UIKeyInput 直写不经 shouldChange），
    /// 捕获须以基线补记返回点，否则删除无撤
    /// 销步。基线每次推进/重置恒清零，文本馈
    /// 入恒置位。
    var baselineFeedCovered = false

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
        sel: UndoSel?,
        selAfter: UndoSel? = nil) -> UndoFeedResult {
        redoStack.removeAll()
        breakChain()
        return appendUndo(UndoEntry(
            payload: payload, key: key, sel: sel,
            selAfter: selAfter))
            ? .pushed : .deduped
    }

    /// 整块边界记录（线 BM 斜杠令牌撤销整块）：
    /// 入栈前自栈顶起逐条弹出「令牌生长态」返回
    /// 点（collapseWhile 认载荷与目标返回点仅差
    /// 令牌插入），再以目标返回点（令牌剥离态）
    /// 入栈——令牌逐字键入的中间态永不成为撤销
    /// 步，一次撤销整块退回令牌前态。弹出数经
    /// eventSink 留痕（Diag 判读面）。
    mutating func recordOpBoundaryCollapsing(
        payload: Payload, key: String,
        sel: UndoSel?,
        collapseWhile: (Payload) -> Bool)
        -> UndoFeedResult {
        redoStack.removeAll()
        breakChain()
        var popped = 0
        while let top = undoStack.last,
              collapseWhile(top.payload) {
            undoStack.removeLast()
            popped += 1
        }
        if popped > 0 {
            eventSink?("collapse n=\(popped) "
                       + "depth=\(undoStack.count)")
        }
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
        sel: UndoSel?,
        selAfter: UndoSel? = nil,
        now: Double,
        breaksBurst: Bool = false) -> UndoFeedResult {
        if !breaksBurst, chainLive,
           let last = lastTextAt,
           now - last < undoBurstWindow {
            lastTextAt = now
            mergedCount += 1
            // 爆发续键：守卫条目恒在栈顶（链活期
            // 间无其他入栈面——结构记录/步进恒断
            // 链），其 selAfter 随每键刷新为最新
            // 编辑后选区（爆发整体重做时落爆发末
            // 位，而非首键后位置）。
            if let selAfter, !undoStack.isEmpty {
                undoStack[undoStack.count - 1]
                    .selAfter = selAfter
            }
            return .withinBurst
        }
        redoStack.removeAll()
        let e = entry()
        let r = appendUndo(UndoEntry(
            payload: e.payload, key: e.key, sel: sel,
            selAfter: selAfter))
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
        // 去重命中时 selAfter 同步刷新（与 sel 同
        // 理：栈顶即本爆发的守卫条目，其后继态选
        // 区以本馈入的编辑后选区为准；nil 不覆有）。
        if r == .deduped, let selAfter,
           !undoStack.isEmpty {
            undoStack[undoStack.count - 1]
                .selAfter = selAfter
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
        // 重做条目的 sel = 本步进的后态落点，
        // 取值次序（fix_redo_caret_real_path 重
        // 构）：① 步进时刻以（被弹条目载荷, 当
        // 前载荷）差分派生（selDeriver）——当前
        // 态正是该编辑的产物态，差分即编辑事实，
        // 组字提交等不经馈入面的变更同样成立；
        // ② 被弹条目记录的编辑后选区（selAfter，
        // [155] 记录传递）——派生不可得（结构/
        // 多单元变更）时的记录面；③ 实时抓取
        // （currentSel）——旧兜底。0.9.81 真机
        // 实证存储面单独作主不可靠：真实馈入可
        // 能只见组字会话开头的单字符碎片（sel-
        // After=1），整行提交在其后静默入模型。
        // selBefore 转存被弹条目的 sel，供
        // performRedo 把当前态压回撤销栈时仍按
        // 记录落点（往返对称，不再依赖重做时刻
        // 的实时抓取）。
        let derivedAfter = selDeriver?(target.payload,
                                       currentPayload)
        if derivedAfter != nil {
            eventSink?("derive side=undo")
        }
        appendRedo(UndoEntry(payload: currentPayload,
                             key: currentKey,
                             sel: derivedAfter
                                 ?? target.selAfter
                                 ?? currentSel,
                             selBefore: target.sel))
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
        // 镜像 performUndo 的记录传递：压回撤销
        // 栈的当前态条目 sel 取重做条目转存的前驱
        // 选区（selBefore）、selAfter 取重做条目
        // 自身的 sel（后继态选区）——撤销/重做往
        // 返的落点全程由条目记录决定。
        appendUndo(UndoEntry(payload: currentPayload,
                             key: currentKey,
                             sel: target.selBefore
                                 ?? currentSel,
                             selAfter: target.sel))
        breakChain()
        return target
    }
}

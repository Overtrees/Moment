// ── 在席注册表 + 桥导航通道（U0 地基）──
// 自 MomentEditorTransition.swift 按作用拆分迁出（只移不改）：
// EditorSeatSnapshot / EditorSeatRegistry / BridgeNavError / BridgeNavigationChannel。

import SwiftUI
import UIKit
import Combine

// ── 在席注册表 + 桥导航通道（U0 地基）──────────────
// 桥 M2 §7.1 的接线待办与 UI 自检驱动方案（plan_ui
// _selftest_driver.md）U0 共用的地基：编辑器会话的
// 在席事实只此一处登记——转场宿主在 push/替换时登
// 记、会话收口时注销；桥侧据此判 memo_busy、读在
// 席状态、经导航通道请求开/关编辑器。导航请求走
// 宿主 pushEditor 的正规呈现路径，不另起呈现栈；
// 通道未接线（安全模式下 ListView 不在层级、根视
// 图不构建）时请求一律明确拒绝，不假成功。

/// 在席状态快照（在席类工具的地基读数）：只出结
/// 构与状态键，不出正文（块只出 id/type 序）。
struct EditorSeatSnapshot {
    let memoId: String
    let title: String
    let focusBlockId: String?
    let editingBlockId: String?
    let draggingId: String?
    let blockIds: [String]
    let blockTypes: [String]
    let columnsActive: Bool
}

/// 在席注册表：当前编辑器会话的 (memoId, 模型弱引
/// 用)。登记/注销只由转场宿主在会话点调用；注销
/// 须带会话令牌——关联替换的收口序是新会话先登
/// 记、旧会话后注销，无令牌会误清新在席。
final class EditorSeatRegistry {
    static let shared = EditorSeatRegistry()

    private var token: ObjectIdentifier?
    private weak var editor: EditorModel?
    private var memoId: String?

    /// 在席变更钩子（fix_home_regressions_0957）：
    /// seat/unseat 是全部编辑器会话开始/结束的单
    /// 一收口（宿主 pushEditor/replaceTopEditor 均
    /// 经 seat），钩子在此处发出即覆盖手指/桥/关联
    /// 全部呈现路径。首页据此在会话边界收敛搜索焦
    /// 点：桥路径直调宿主 push、不经首页各辞焦点，
    /// 「搜索焦点不与编辑器会话共存」的不变量只能
    /// 在此边界成立，逐路径补辞焦必漏。由 ListView
    /// 在探针接线点登记（幂等覆盖写、恒指向现行
    /// ListView 实例）。
    var onSeatChange: ((Bool) -> Void)?

    /// 在席等待者（补丁债偿还批一 A-4）：变更发布
    /// 的订阅面——每次 seat/unseat 落定后经发布单
    /// 点逐个询问，返回 true 表示已满足、自动注
    /// 销。桥导航通道的等在席/等注销经此事件驱
    /// 动（旧 100ms 递归轮询已删）。注册时不立即
    /// 询问：调用方恒先自查现状、未定论才注册。
    private var seatWaiters: [UUID: () -> Bool] = [:]

    @discardableResult
    func addSeatWaiter(
        _ waiter: @escaping () -> Bool) -> UUID {
        let id = UUID()
        seatWaiters[id] = waiter
        return id
    }

    func removeSeatWaiter(_ id: UUID) {
        seatWaiters.removeValue(forKey: id)
    }

    /// 变更发布单点：seat/unseat 的对外通知（首
    /// 页辞焦钩子 + 等待者询问）只此一处发出——
    /// 在席事实的变化只经 seat/unseat 两点产生、
    /// 只经本点发布。
    private func publishSeatChange(_ seated: Bool) {
        onSeatChange?(seated)
        // 快照后逐个询问：等待者回调内可注销他人/
        // 自身（完成收口），不与迭代中的原表相撞。
        let pending = seatWaiters
        for (id, waiter) in pending where waiter() {
            seatWaiters.removeValue(forKey: id)
        }
    }

    func seat(editor: EditorModel,
              token: ObjectIdentifier) {
        self.editor = editor
        self.token = token
        memoId = editor.item.id
        DiagLog.shared.log(.info,
            "BRIDGE seat register memo=\(editor.item.id)")
        publishSeatChange(true)
    }

    func unseat(token: ObjectIdentifier) {
        guard self.token == token else { return }
        if let memoId {
            DiagLog.shared.log(.info,
                "BRIDGE seat unregister memo=\(memoId)")
        }
        self.token = nil
        editor = nil
        memoId = nil
        publishSeatChange(false)
    }

    /// 在席模型（弱引用已释放即视为退席）。
    var currentEditor: EditorModel? { editor }

    var currentMemoId: String? {
        editor != nil ? memoId : nil
    }

    func isSeated(_ id: String) -> Bool {
        currentMemoId == id
    }

    /// 在席快照（editor_get_state 的地基读数）。
    func snapshot() -> EditorSeatSnapshot? {
        guard let editor, let memoId else { return nil }
        return EditorSeatSnapshot(
            memoId: memoId,
            title: editor.title,
            focusBlockId: editor.focusBlockId,
            editingBlockId: editor.editingBlockId,
            draggingId: editor.draggingId,
            blockIds: editor.blocks.map { $0.id },
            blockTypes: editor.blocks.map { $0.type },
            columnsActive: editor.columnsActive)
    }

    /// 落焦地基（editor_focus_block 的消费点）：目
    /// 标块须在在席篇内存在才置 focusBlockId（置焦
    /// 语义与编辑器内既有落焦同路，如插图后落焦）。
    @discardableResult
    func focusBlock(_ blockId: String,
                    caretEnd: Bool) -> Bool {
        guard let editor,
              editor.blocks.contains(
                where: { $0.id == blockId })
        else { return false }
        editor.focusCaretEnd = caretEnd
        editor.focusBlockId = blockId
        return true
    }

    /// 立即落盘地基（editor_save_now 的消费点）。
    @discardableResult
    func saveNow() -> Bool {
        guard let editor else { return false }
        editor.saveNow()
        return true
    }
}

/// 桥导航拒绝口径（U0）：memo_not_found /
/// memo_busy / read_only_mode 为桥方案错误表的既
/// 有码；nav_unavailable / nav_timeout 为通道内
/// 部码——在席类工具入册批须先把这两码登记进错
/// 误表才可对外（本批只在 App 内与 Diag 中用）。
enum BridgeNavError: Error {
    /// 通道未接线（安全模式/列表不在位）。
    case navUnavailable
    /// 只读打开态（R2）：编辑器落不了盘，不开。
    case readOnlyMode
    /// 目标不存在或已软删/待删。
    case memoNotFound(String)
    /// 在席被他篇占用（带在席 memoId）：不抢导航、
    /// 不代关用户的编辑器。
    case seatOccupied(String)
    /// 等在席登记/注销超时（呈现事实未落定）。
    case seatTimeout

    var code: String {
        switch self {
        case .navUnavailable: return "nav_unavailable"
        case .readOnlyMode: return "read_only_mode"
        case .memoNotFound: return "memo_not_found"
        case .seatOccupied: return "memo_busy"
        case .seatTimeout: return "nav_timeout"
        }
    }
}

/// 桥导航通道：桥侧请求开/关编辑器的唯一入口。
/// 由根视图（ListView）在探针 attach 同点位接线
/// （宿主 + 库 + 关联打开回调，幂等）；请求-应答
/// 式：打开等在席登记对上号才回成功（方案
/// editor_open 口径「等模型 id 对上或超时」），
/// 关闭等注销落定才回成功。全程主队列（桥分发
/// 本就在主队列，等待经注册表变更事件驱动、
/// 见 awaitSeat）。
final class BridgeNavigationChannel {
    static let shared = BridgeNavigationChannel()

    private weak var host: EditorTransitionHost?
    private weak var library: Library?
    private var openLinked: ((MemoItem) -> Void)?
    private var wired = false

    func wire(host: EditorTransitionHost,
              library: Library,
              openLinked: @escaping (MemoItem) -> Void) {
        self.host = host
        self.library = library
        self.openLinked = openLinked
        if !wired {
            wired = true
            DiagLog.shared.log(.info, "BRIDGE nav wire")
        }
    }

    /// 请求打开指定篇的编辑器。已在席同篇 = 现状
    /// 成功（already）；在席他篇 = memo_busy 拒
    /// 绝；软删/待删篇按不存在处理。
    func requestOpen(
        memoId: String,
        completion: @escaping
            (Result<EditorSeatSnapshot, BridgeNavError>)
            -> Void) {
        DiagLog.shared.log(.info,
            "BRIDGE nav request open memo=\(memoId)")
        func reject(_ e: BridgeNavError) {
            DiagLog.shared.log(.warn,
                "BRIDGE nav open rejected memo=\(memoId) "
                + "code=\(e.code)")
            completion(.failure(e))
        }
        guard let host, let library, let openLinked
        else { reject(.navUnavailable); return }
        if library.isReadOnly {
            reject(.readOnlyMode); return
        }
        let seat = EditorSeatRegistry.shared
        if let cur = seat.currentMemoId {
            if cur == memoId, let snap = seat.snapshot() {
                DiagLog.shared.log(.info,
                    "BRIDGE nav open ok memo=\(memoId) "
                    + "already=1")
                completion(.success(snap))
            } else {
                reject(.seatOccupied(cur))
            }
            return
        }
        guard let memo = library.memos.first(where: {
                  $0.id == memoId && $0.deletedAtMs == nil
              }),
              library.pendingDeletions[memoId] == nil
        else { reject(.memoNotFound(memoId)); return }
        host.pushEditor(
            EditorModel(item: memo, library: library),
            kind: "open", onOpenMemo: openLinked)
        waitForSeat(memoId: memoId, deadline: 2.5) {
            result in
            switch result {
            case .success(let snap):
                DiagLog.shared.log(.info,
                    "BRIDGE nav open ok memo=\(memoId)")
                completion(.success(snap))
            case .failure(let e):
                reject(e)
            }
        }
    }

    /// 请求关闭编辑器回首页。无在席 = 现状成功；
    /// 在席时经宿主 pop 回根，关闭收口走视图既有
    /// onDisappear（saveNow），与手势返回同路——
    /// 标题草稿未经 commitTitle 的部分同手势返回
    /// 同命运（commit 链是页眉返回钮的动作体，通
    /// 道不代按、不代存）。
    func requestClose(
        completion: @escaping
            (Result<EditorSeatSnapshot?, BridgeNavError>)
            -> Void) {
        DiagLog.shared.log(.info,
            "BRIDGE nav request close")
        func reject(_ e: BridgeNavError) {
            DiagLog.shared.log(.warn,
                "BRIDGE nav close rejected code=\(e.code)")
            completion(.failure(e))
        }
        guard let host else {
            reject(.navUnavailable); return
        }
        let seat = EditorSeatRegistry.shared
        guard let cur = seat.currentMemoId else {
            DiagLog.shared.log(.info,
                "BRIDGE nav close ok memo=- already=1")
            completion(.success(nil))
            return
        }
        if !host.dismissSeatedEditor() {
            // 注册表称在席、宿主栈内却无此会话：内
            // 部不一致留痕，结论仍以等注销的结果为
            // 准（超时即 nav_timeout，不假成功）。
            DiagLog.shared.log(.error,
                "BRIDGE nav error seat_inconsistent "
                + "memo=\(cur)")
        }
        waitForUnseat(memoId: cur, deadline: 2.5) {
            result in
            switch result {
            case .success:
                DiagLog.shared.log(.info,
                    "BRIDGE nav close ok memo=\(cur)")
                completion(.success(nil))
            case .failure(let e):
                reject(e)
            }
        }
    }

    /// 在席等待骨架（补丁债偿还批一 A-4）：先自
    /// 查 evaluate（非 nil = 现状已定论、立即完
    /// 成）；未定论则双路等待——注册表等待者经
    /// 变更发布事件驱动重查 + 一枚到期定时（到
    /// 期即 seatTimeout，属设计内超时语义、非轮
    /// 询）。完成恒一次：finish 内等待者与定时
    /// 互清。旧 100ms 递归轮询（两等待各一份）
    /// 已删。
    private func awaitSeat<T>(
        deadline: TimeInterval,
        evaluate: @escaping () -> Result<T, BridgeNavError>?,
        completion: @escaping
            (Result<T, BridgeNavError>) -> Void) {
        if let r = evaluate() {
            completion(r)
            return
        }
        let seat = EditorSeatRegistry.shared
        var waiterId: UUID?
        var timer: DispatchWorkItem?
        var finished = false
        func finish(_ r: Result<T, BridgeNavError>) {
            guard !finished else { return }
            finished = true
            if let waiterId {
                seat.removeSeatWaiter(waiterId)
            }
            timer?.cancel()
            completion(r)
        }
        waiterId = seat.addSeatWaiter {
            guard let r = evaluate() else { return false }
            finish(r)
            return true
        }
        let item = DispatchWorkItem {
            finish(.failure(.seatTimeout))
        }
        timer = item
        DispatchQueue.main.asyncAfter(
            deadline: .now() + deadline, execute: item)
    }

    /// 等在席对上号：呈现是异步的（探针未登记时
    /// 宿主经入树等待重入），请求-应答以登记事
    /// 实为准，不以 push 已调用为准；等期间在席
    /// 被他篇占走即 memo_busy。
    private func waitForSeat(
        memoId: String, deadline: TimeInterval,
        completion: @escaping
            (Result<EditorSeatSnapshot, BridgeNavError>)
            -> Void) {
        awaitSeat(deadline: deadline, evaluate: {
            let seat = EditorSeatRegistry.shared
            if seat.currentMemoId == memoId,
               let snap = seat.snapshot() {
                return .success(snap)
            }
            if let cur = seat.currentMemoId {
                return .failure(.seatOccupied(cur))
            }
            return nil
        }, completion: completion)
    }

    /// 等注销落定（在席不再是目标篇即成：注销或
    /// 被替换都算关闭已生效）。
    private func waitForUnseat(
        memoId: String, deadline: TimeInterval,
        completion: @escaping
            (Result<Void, BridgeNavError>) -> Void) {
        awaitSeat(deadline: deadline, evaluate: {
            if EditorSeatRegistry.shared.currentMemoId
                != memoId {
                return .success(())
            }
            return nil
        }, completion: completion)
    }
}

// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动（U 批，方案
// plan_ui_selftest_driver.md）──
// 桥住在 App 进程内：驱动在主线程走与手指相同
// 的 handler 路径执行编译期内置场景，把状态、
// 几何量测与 Diag 证据经桥回传判读。口径钉
// 死：不构造 UITouch、不注入 UIKit 事件、不
// 碰私有 API——可驱动面的前提是其手势/按钮动
// 作体已抽成具名入口，手指与驱动共用同一闭包
// （单一来源规则，方案 §3.2）。等价面是
// handler 以内的状态机与呈现；命中投递与识别
// 器仲裁不在证据面（方案 §3.5/§6，报告不得
// 升级表述）。
//
// 本文件：注册表 + 注册锚点 + 步进引擎 + S1
// 场景 + 夹具卫生链 + 并发门/复原链 + 桥工
// 具面（uitest 四件）。注册纪律照 DragPress-
// Anchor 已实证模式：0 尺寸寄生锚点、
// updateUIView 刷新注册、dismantle 注销。

import Foundation
import SwiftUI
import UIKit

// ── 视图注册表 ──

/// 可测面条目：闭包只捕获视图状态对象（编辑
/// 器模型/UI 状态/字段控制面），不捕获视图本
/// 体；frame 闭包返回 nil = 面已离场，驱动据
/// 此判 surface_missing，不拿陈旧 frame 下结
/// 论。同 id+instance 重复注册以后到为准；注
/// 销只认注册属主，防行回收误注销新实例。
struct UITestSurfaceEntry {
    let id: String
    let kind: String
    let instance: String
    /// frame 来源：条目自带（编辑器/菜单面读
    /// UI 量测）或由注册锚点的宿主视图几何填
    /// 充（胶囊面，DragPress Row.hostView 先
    /// 例）——由 UITestAnchor 的 providesFrame
    /// 标志决定，见锚点 updateUIView。
    var frameInWindow: () -> CGRect? = { nil }
    /// 具名动作：参数为可选数值（胶囊 tap 的
    /// atX），其余动作忽略。
    var actions: [String: (Double?) -> Void] = [:]
    var state: [String: () -> String] = [:]
    var setText: ((String) -> Void)?
}

final class UITestRegistry {
    static let shared = UITestRegistry()

    private var entries: [String: UITestSurfaceEntry] = [:]
    private var owners: [String: UUID] = [:]
    private var ownedKey: [UUID: String] = [:]

    private func key(_ id: String,
                     _ instance: String) -> String {
        id + "\u{1}" + instance
    }

    func register(_ entry: UITestSurfaceEntry,
                  owner: UUID) {
        let k = key(entry.id, entry.instance)
        if let prev = owners[k], prev != owner {
            ownedKey[prev] = nil
        }
        if let old = ownedKey[owner], old != k {
            entries[old] = nil
            owners[old] = nil
        }
        entries[k] = entry
        owners[k] = owner
        ownedKey[owner] = k
    }

    func unregister(owner: UUID) {
        guard let k = ownedKey[owner] else { return }
        ownedKey[owner] = nil
        if owners[k] == owner {
            owners[k] = nil
            entries[k] = nil
        }
    }

    func entry(id: String,
               instance: String) -> UITestSurfaceEntry? {
        entries[key(id, instance)]
    }

    func all() -> [UITestSurfaceEntry] {
        Array(entries.values)
    }
}

/// 注册锚点（DragPressAnchor 同构）：0 尺寸、
/// 不参与命中；updateUIView 以当轮 body 闭包
/// 刷新注册（回调随渲染保鲜），dismantle 按属
/// 主注销。
struct UITestAnchor: UIViewRepresentable {
    var providesFrame = false
    var makeEntry: () -> UITestSurfaceEntry

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ v: UIView,
                      context: Context) {
        var entry = makeEntry()
        if !providesFrame {
            entry.frameInWindow = { [weak v] in
                guard let v else { return nil }
                return v.convert(v.bounds, to: nil)
            }
        }
        context.coordinator.register(entry)
    }

    static func dismantleUIView(
        _ v: UIView, coordinator: Coordinator) {
        coordinator.unregister()
    }

    final class Coordinator {
        private let owner = UUID()
        func register(_ entry: UITestSurfaceEntry) {
            UITestRegistry.shared.register(
                entry, owner: owner)
        }
        func unregister() {
            UITestRegistry.shared.unregister(
                owner: owner)
        }
    }
}

/// 多条目注册锚点（滚动结构线）：一宿主视图
/// 注册 N 条目，替逐成员一锚——游程成员逐个
/// 0 尺寸锚在生产包亦各建一 UIView，一万字
/// 游程约 400 成员即约 400 个常驻视图随滚动
/// 内容层树逐帧遍历；合并后恒 1 个。注册纪
/// 律同 UITestAnchor：updateUIView 以当轮闭
/// 包刷新、成员集变化剪除消失条目、dismantle
/// 全注销；每条目独立属主（注册表属主只认
/// 单键，共用属主会互 evict）。frameInWindow
/// 认宿主整行帧（旧逐成员锚为行原点 0 尺寸，
/// 消费方只作在位标记、几何判读走 BlockState
/// 量测通道，见 BlockRow 注）。
struct UITestAnchorMulti: UIViewRepresentable {
    var makeEntries: () -> [UITestSurfaceEntry]

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ v: UIView,
                      context: Context) {
        context.coordinator.register(
            makeEntries(), host: v)
    }

    static func dismantleUIView(
        _ v: UIView, coordinator: Coordinator) {
        coordinator.unregisterAll()
    }

    final class Coordinator {
        private var owners: [String: UUID] = [:]
        func register(
            _ entries: [UITestSurfaceEntry],
            host: UIView
        ) {
            var seen: Set<String> = []
            for var entry in entries {
                let k = entry.id + "\u{1}"
                    + entry.instance
                seen.insert(k)
                entry.frameInWindow = { [weak host] in
                    guard let host else { return nil }
                    return host.convert(
                        host.bounds, to: nil)
                }
                let owner = owners[k] ?? UUID()
                owners[k] = owner
                UITestRegistry.shared.register(
                    entry, owner: owner)
            }
            for (k, owner) in owners
            where !seen.contains(k) {
                UITestRegistry.shared.unregister(
                    owner: owner)
                owners[k] = nil
            }
        }
        func unregisterAll() {
            for (_, owner) in owners {
                UITestRegistry.shared.unregister(
                    owner: owner)
            }
            owners = [:]
        }
    }
}

/// 滚动锚点（U4a）：与 UITestAnchor 同注册纪
/// 律，另持宿主视图弱引用——动作/量测沿
/// superview 链找承载的 UIScrollView（编辑器
/// 单列 ScrollView 的 UIKit 本体），程序化设
/// contentOffset 驱动滚动。app 的 scrollY 由
/// 内容内探针派生（非 contentOffset 直读），
/// 两量各有 state 键分开回报，场景据探针量判
/// 落定、据 offsetY 判驱动到达。
struct UITestScrollAnchor: UIViewRepresentable {
    var makeEntry: () -> UITestSurfaceEntry

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ v: UIView,
                      context: Context) {
        context.coordinator.host = v
        var entry = makeEntry()
        entry.frameInWindow = { [weak v] in
            guard let v else { return nil }
            return v.convert(v.bounds, to: nil)
        }
        let coord = context.coordinator
        entry.actions["to"] = { [weak coord] y in
            coord?.scrollTo(y ?? 0)
        }
        entry.state["offsetY"] = { [weak coord] in
            coord?.offsetY().map { "\($0)" } ?? ""
        }
        context.coordinator.register(entry)
    }

    static func dismantleUIView(
        _ v: UIView, coordinator: Coordinator) {
        coordinator.unregister()
    }

    final class Coordinator {
        private let owner = UUID()
        weak var host: UIView?

        func register(_ entry: UITestSurfaceEntry) {
            UITestRegistry.shared.register(
                entry, owner: owner)
        }
        func unregister() {
            UITestRegistry.shared.unregister(
                owner: owner)
        }
        func scrollView() -> UIScrollView? {
            // 链查找单源（P1 双端对齐）：与 MD 脚注锚点
            // 共用 HostScroll（同排除 UITextView 自身）。
            HostScroll.view(from: host)
        }
        func scrollTo(_ y: Double) {
            guard let sv = scrollView() else { return }
            sv.setContentOffset(
                CGPoint(x: sv.contentOffset.x,
                        y: CGFloat(y)),
                animated: false)
        }
        func offsetY() -> CGFloat? {
            scrollView()?.contentOffset.y
        }
    }
}

// ── 夹具登记与残留扫描 ──

/// 夹具双标记（方案 §5.1）：标题前缀「自检」
/// 肉眼可辨 + 进程内登记集程序只认。驱动的一
/// 切写路径先验目标 id ∈ 登记集，不在集内即
/// 拒（fixture_guard）——结构上够不到用户既
/// 有笔记。
enum UITestFixture {
    static let titleMark = "「自检」"
    private static var ids: Set<String> = []

    static func register(_ id: String) {
        ids.insert(id)
    }
    static func unregister(_ id: String) {
        ids.remove(id)
    }
    static func isFixture(_ id: String) -> Bool {
        ids.contains(id)
    }
}

/// 残留兜底（方案 §5.1）：进程在运行中被杀时
/// 夹具可能残留——标题带自检标记且不在活动
/// run 登记集内的篇即孤儿。只报不删：启动链/
/// app_state 顺手扫一遍记行 + 计数，删除由助
/// 手侧以桥工具按受限形态处理或用户手动删。
enum UITestFixtureSweep {
    static func orphans(
        in library: Library) -> [MemoItem] {
        library.memos.filter {
            $0.deletedAtMs == nil
                && $0.title.hasPrefix(
                    UITestFixture.titleMark)
                && !UITestFixture.isFixture($0.id)
        }
    }

    static func noteOrphans(in library: Library) {
        for m in orphans(in: library) {
            DiagLog.shared.logOnce(
                "uitest-orphan-\(m.id)", .warn,
                "UITEST fixture orphan id=\(m.id)")
        }
    }
}

// ── 步进引擎 ──

struct UITestAssertion {
    let name: String
    let pass: Bool
    let expected: String
    let actual: String

    var dict: [String: Any] {
        ["name": name, "pass": pass,
         "expected": expected, "actual": actual]
    }
}

struct UITestStepOutcome {
    var ok = true
    var assertions: [UITestAssertion] = []
    var note: String?
}

struct UITestStep {
    let kind: String
    let label: String
    /// 失败后续跑（fix_math_display_link）：多
    /// 路独立门禁场景置 true——单路失败只记首
    /// 败步、终码仍 step_failed，后续路照跑不
    /// 被掩盖。默认 false = 旧语义（一步败即
    /// 止），既有场景逐值不变。
    var continueOnFailure: Bool = false
    let body: (UITestRunContext,
               @escaping (UITestStepOutcome) -> Void)
        -> Void
}

/// 运行上下文：场景步的共享面（夹具、窗口、
/// 等待原语）。等待一律走落定判据（方案
/// §3.4）：Diag 行入环可见、状态谓词连续两轮
/// 成立、布局量测连续两次差 ≤0.5pt——不许写
/// 死睡眠冒充落定。
final class UITestRunContext {
    let runId: String
    let library: Library
    let fixtureId: String
    let preLibraryHash: String
    let shortTitle: String
    let longTitle: String
    let shortTitle2: String
    let deadline: Date
    var stepStart = Date()
    /// 主动作锚（fix_roundtrip_adjudicate_
    /// 0992）：本步主动作的执行时刻，计数窗
    /// 口以此为起点（见 actionEntries）；run-
    /// ner 每步起始清锚，未标锚时回落步窗。
    var actionStart: Date?
    var expectSeat = false
    var aborted = false
    var timedOut = false
    var hygieneFailed = false
    /// 跨步存储（U4a 泛化）：场景步间传递量测与
    /// 预期值（落点预期标量、夹具块 id 表等），
    /// 不再靠场景专属字段逐个加进 ctx。
    var store: [String: Any] = [:]

    init(runId: String, library: Library,
         fixtureId: String, preLibraryHash: String,
         hash4: String) {
        self.runId = runId
        self.library = library
        self.fixtureId = fixtureId
        self.preLibraryHash = preLibraryHash
        self.deadline = Date()
            .addingTimeInterval(90)
        // 标题模板（App 内生成，不由桥参数传入
        // 正文）：短 ≤10 标量（非截断态）、长
        // >10 标量（截断态），全程带自检前缀。
        shortTitle = UITestFixture.titleMark
            + hash4 + "短"
        shortTitle2 = UITestFixture.titleMark
            + hash4 + "短二"
        longTitle = UITestFixture.titleMark
            + hash4 + "这是一个用于自检的长标题文本"
    }

    var shortId: String { String(runId.prefix(8)) }

    /// 步边界漂移检测（方案 §5.2）：在席篇被
    /// 用户切走/关掉即判漂移，作业转
    /// aborted_user_active 走复原链，不与用户
    /// 抢 UI（步边界级，非逐帧抢占——诚实标
    /// 注见方案）。
    func drifted() -> Bool {
        if expectSeat,
           EditorSeatRegistry.shared.currentMemoId
            != fixtureId {
            aborted = true
            return true
        }
        return false
    }

    /// 轮询原语：100ms 一轮；漂移/总超时在此
    /// 收口（cond 不再被调用，直接回 false）。
    func poll(timeoutMs: Int,
              _ cond: @escaping () -> Bool,
              done: @escaping (Bool) -> Void) {
        let limit = Date().addingTimeInterval(
            Double(timeoutMs) / 1000)
        func tick() {
            if drifted() { done(false); return }
            if Date() > deadline {
                timedOut = true
                done(false)
                return
            }
            if cond() { done(true); return }
            if Date() >= limit { done(false); return }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.1) { tick() }
        }
        tick()
    }

    func surface(_ id: String)
        -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: id, instance: "-")
    }

    func state(_ surface: String,
               _ key: String) -> String? {
        self.surface(surface)?.state[key]?()
    }

    /// 本步窗口内的 Diag 行（ts ≥ 步起始）。
    func windowEntries() -> [DiagEntry] {
        let from = stepStart.timeIntervalSince1970
        return DiagLog.shared.today.filter {
            $0.ts >= from
        }
    }

    /// 标锚：本步主动作（如 done 按下）执行
    /// 前调用，计数窗口自此起算。
    func markAction() {
        actionStart = Date()
    }

    /// 本步主动作之后的 Diag 行（ts ≥ 动作
    /// 时刻；未标锚时 = 本步窗口）：步内前置
    /// 交互（斜杠选单步进等）的耗时不再占动
    /// 作后的事件窗，动作前的同名旧行（如
    /// apply 自身的 branch editing 行）也不
    /// 入本动作的计数（fix_roundtrip_
    /// adjudicate_0992）。
    func actionEntries() -> [DiagEntry] {
        let from = (actionStart ?? stepStart)
            .timeIntervalSince1970
        return DiagLog.shared.today.filter {
            $0.ts >= from
        }
    }

    /// 等 Diag 行出现（窗口内包含 pattern）。
    func waitDiag(
        pattern: String, timeoutMs: Int,
        done: @escaping ([DiagEntry]) -> Void) {
        var found: [DiagEntry] = []
        poll(timeoutMs: timeoutMs) {
            found = self.windowEntries().filter {
                $0.text.contains(pattern)
            }
            return !found.isEmpty
        } done: { _ in done(found) }
    }

    /// 等状态谓词（连续两轮成立才算落定）。
    func waitState(
        surface: String, key: String,
        equals: String, timeoutMs: Int,
        done: @escaping (Bool, String?) -> Void) {
        var streak = 0
        var last: String?
        poll(timeoutMs: timeoutMs) {
            last = self.state(surface, key)
            if last == equals {
                streak += 1
            } else {
                streak = 0
            }
            return streak >= 2
        } done: { ok in done(ok, last) }
    }

    /// 等布局落定：同一量测连续两次（≥100ms
    /// 间隔）差 ≤0.5pt 且量测非空。
    func waitLayout(
        probe: @escaping () -> Double?,
        timeoutMs: Int,
        done: @escaping (Bool, Double?) -> Void) {
        var last: Double?
        poll(timeoutMs: timeoutMs) {
            let v = probe()
            defer { last = v }
            guard let v, let l = last else {
                return false
            }
            return abs(v - l) <= 0.5
        } done: { ok in done(ok, last) }
    }
}

/// 作业留存：进程内最近 5 个 runId 供轮询；
/// 进程重启即失（证据真源是 Diag 与
/// operations 流水，作业结果只是呈现层）。
final class UITestJob {
    let runId: String
    let scenario: String
    let startedAt = Date()
    var status = "running"
    var code = "running"
    var finishedAt: Date?
    var stepRecords: [[String: Any]] = []
    /// 实况 activityId（权限批挂点）：begin 起、
    /// finish 收口，非实况环境为 nil。
    var liveId: String?
    var fixtureInfo: [String: Any] = [:]
    var measurements: [String: Any] = [:]
    var grades: [String: Any] = [:]

    init(runId: String, scenario: String) {
        self.runId = runId
        self.scenario = scenario
    }

    func payload() -> [String: Any] {
        var p: [String: Any] = [
            "runId": runId,
            "scenario": scenario,
            "status": status,
            "code": code,
            "startedAtMs": Int64(
                startedAt.timeIntervalSince1970
                    * 1000),
            "fixture": fixtureInfo,
            "steps": stepRecords,
            "measurements": measurements,
            "grades": grades,
        ]
        if let f = finishedAt {
            p["finishedAtMs"] = Int64(
                f.timeIntervalSince1970 * 1000)
        }
        return p
    }
}

#else
import Foundation
import SwiftUI
import UIKit

// 生产桩（Bridge 测试面隔离）：产品视图挂的注册
// 锚点在生产包为同形空锚（0 尺寸、不参与命中、
// 不注册），夹具残留扫描保留真实现（内部包残留
// 夹具在生产包启动链仍可清，见 Launch sweep）。
struct UITestSurfaceEntry {
    let id: String
    let kind: String
    let instance: String
    var frameInWindow: () -> CGRect? = { nil }
    var actions: [String: (Double?) -> Void] = [:]
    var state: [String: () -> String] = [:]
    var setText: ((String) -> Void)?
}

final class UITestRegistry {
    static let shared = UITestRegistry()
    func register(_ entry: UITestSurfaceEntry,
                  owner: UUID) {}
    func unregister(owner: UUID) {}
    func entry(id: String,
               instance: String) -> UITestSurfaceEntry? {
        nil
    }
    func all() -> [UITestSurfaceEntry] { [] }
}

struct UITestAnchor: UIViewRepresentable {
    var providesFrame = false
    var makeEntry: () -> UITestSurfaceEntry
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }
    func updateUIView(_ v: UIView,
                      context: Context) {}
}

struct UITestScrollAnchor: UIViewRepresentable {
    var makeEntry: () -> UITestSurfaceEntry
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }
    func updateUIView(_ v: UIView,
                      context: Context) {}
}

// 生产桩同形：恒一宿主视图、不注册、不调用
// makeEntries（逐成员条目闭包零构建）。
struct UITestAnchorMulti: UIViewRepresentable {
    var makeEntries: () -> [UITestSurfaceEntry]
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }
    func updateUIView(_ v: UIView,
                      context: Context) {}
}

enum UITestFixture {
    static let titleMark = "「自检」"
    static func register(_ id: String) {}
    static func unregister(_ id: String) {}
    static func isFixture(_ id: String) -> Bool {
        false
    }
}

enum UITestFixtureSweep {
    static func orphans(
        in library: Library) -> [MemoItem] {
        library.memos.filter {
            $0.deletedAtMs == nil
                && $0.title.hasPrefix(
                    UITestFixture.titleMark)
        }
    }

    static func noteOrphans(in library: Library) {
        for m in orphans(in: library) {
            DiagLog.shared.logOnce(
                "uitest-orphan-\(m.id)", .warn,
                "UITEST fixture orphan id=\(m.id)")
        }
    }
}
#endif

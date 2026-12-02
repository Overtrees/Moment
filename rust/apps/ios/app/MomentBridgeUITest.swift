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
            var v = host?.superview
            while let cur = v {
                if let sv = cur as? UIScrollView {
                    return sv
                }
                v = cur.superview
            }
            return nil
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

/// 夹具形态（U4a 目录化）：title = 单空段（标
/// 题景）；blocks = 全块型矩阵 + 填充段（块矩
/// 阵/斜杠景，填充保内容可滚）；tall = 多段高
/// 内容（紧凑坞景，保 scrollY 可越 30）。
enum UITestFixtureKind {
    case title, blocks, tall, media
    /// 图片页入口夹具（fix_image_tap_regression）：
    /// 图块（fid 形 + URL 形）+ 图文卡，与 .media
    /// 分开——.media 的 gallery 首位决定首页封面
    /// 派生，五景共用、不容入口景改动其块序。
    case mediaOpen
    /// 图区点按矩阵夹具（fix_image_area_tap_
    /// matrix，EDT-65）：六面 × 空/成图/失败三
    /// 态的块集（失败 = 从未落库的 fid、loader
    /// 恒失败；加载态为时序态、由结构锁覆盖、
    /// 不入夹具）。与 .mediaOpen 分开——矩阵景
    /// 逐块设卡编辑态、块集与块序自有口径。
    case tapMatrix
    /// MD 公式渲染链夹具（fix_math_render_
    /// chain，EDT-21 呈现面兑现）：行内单式 /
    /// 混排行内 / 块级式 / 非公式 MD / 纯文本
    /// 五段 + 填充——对照段定「非聚焦块行内公
    /// 式是否渲染」，三路（Done/回车/斜杠）定
    /// 编辑→预览迁移与公式终态。无附件（公式
    /// 图为进程内快照、不落附件库）。
    case math
    /// 大图集篇（EDT-67，fix_img_skeleton_
    /// audit）：12 张 2048×1536 纯色图分布在
    /// 图块/图文卡/画廊/图文行全图面——整集
    /// 解码成本约 151MB 构造性溢出共享解码
    /// 缓存 96MB 上限，会话驻留层（在席篇整
    /// 集保证）是唯一能全集直达的机制，本篇
    /// 即其判读台。
    case mediaBig
    /// 种子占位文覆盖篇（feat_seed_placeholder_
    /// coverage）：38 个空段落作斜杠新建的消耗
    /// 池——每语言轮 7 段（图文卡/图文行/高亮/
    /// 加粗/链接/callout 负覆盖/列表负覆盖），
    /// 五轮共 35 段、余 3 段备荒；空段即用户新
    /// 建时的真实起点形态，无预置正文可污染
    /// 写入值判读。
    case seedBank
}

/// 场景定义（目录条目）：名、夹具形态、证据分
/// 级、步表构造。begin() 只查目录，不再逐景硬
/// 编码（U4a 泛化，代 S1 单景特判）。
struct UITestScenarioDef {
    let name: String
    let fixture: UITestFixtureKind
    let grades: [String: Any]
    let steps: () -> [UITestStep]
}

/// 夹具模板（App 内建、桥参数不传正文）：块节
/// 点构造与 Library.create() 同式（id 前缀 +
/// type/children/attrs 键集）；未知类型块用虚
/// 构 type 验降级呈现与再保存保真（EDT-17）。
enum UITestFixtureTemplate {

    /// 媒体夹具（EDT-60/61）附件 id 与纯色：场
    /// 景以 1x1 平均色（imgToneHex）判图身份，
    /// 三色互不混淆；字节由驱动 setup 经
    /// Library.putAttachment 正式写面落库。
    static let mediaFids = ["att-uitest-ga",
                            "att-uitest-gb",
                            "att-uitest-gc"]
    static let mediaColors: [(Int, Int, Int)] = [
        (255, 0, 0), (0, 255, 0), (0, 0, 255),
    ]
    static let mediaTones = ["ff0000", "00ff00",
                             "0000ff"]

    /// 大图集篇图源（EDT-67）：12 fid、12 色
    /// 互异（tone 逐 fid 可判）；图面 2048×
    /// 1536 → 块桶解码成本 12.6MB/张、整集
    /// 约 151MB > 共享缓存 96MB 上限（构造
    /// 溢出量）；字节由驱动 setup 落库。
    static let bigFids: [String] =
        (0..<12).map { "att-uitest-b\($0)" }
    static let bigColors: [(Int, Int, Int)] = [
        (255, 0, 0), (0, 255, 0), (0, 0, 255),
        (255, 255, 0), (255, 0, 255),
        (0, 255, 255), (255, 128, 0),
        (128, 0, 255), (0, 128, 255),
        (128, 255, 0), (255, 0, 128),
        (0, 255, 128),
    ]
    static var bigTones: [String] {
        bigColors.map {
            String(format: "%02x%02x%02x",
                   $0.0, $0.1, $0.2)
        }
    }

    /// 取色身份容差（fix_scenario_adjudicate）：
    /// imgToneHex 以 1x1 上下文重采样整图，解码/
    /// 色彩转换管线对纯色面有实测 ≤2/通道的舍入
    /// （0.9.89 真机 ff0000→fd0100、0000ff→
    /// 0001fd）；逐值相等把舍入误判为串色。身份
    /// 判读改逐通道 ±8 容差带：夹具色板（media-
    /// Colors/bigColors）最小通道距 ≥127，带宽
    /// 远小于色距、绝不跨色命中；Web 封面探针
    /// 逐通道 ≤4 先例同向（彼为单像素直读、本面
    /// 为整图重采样，故带放宽一档）。解析失败
    /// （空串/nil）恒不命中。
    static func toneMatches(_ actual: String?,
                            _ expected: String) -> Bool {
        guard let actual,
              let a = toneRGB(actual),
              let e = toneRGB(expected)
        else { return false }
        return abs(a.0 - e.0) <= 8
            && abs(a.1 - e.1) <= 8
            && abs(a.2 - e.2) <= 8
    }

    private static func toneRGB(
        _ hex: String) -> (Int, Int, Int)? {
        guard hex.count == 6,
              let v = Int(hex, radix: 16)
        else { return nil }
        return ((v >> 16) & 0xff, (v >> 8) & 0xff,
                v & 0xff)
    }
    static func bigPNG(_ r: Int, _ g: Int,
                       _ b: Int) -> Data? {
        let size = CGSize(width: 2048,
                          height: 1536)
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        let img = UIGraphicsImageRenderer(
            size: size, format: fmt).image { _ in
            UIColor(red: CGFloat(r) / 255,
                    green: CGFloat(g) / 255,
                    blue: CGFloat(b) / 255,
                    alpha: 1).setFill()
            UIRectFill(CGRect(origin: .zero,
                              size: size))
        }
        return img.pngData()
    }

    /// 纯色 PNG 夹具图（默认 8x8 足够 tone 判
    /// 读；背景景 bg_apply_instant 传显式尺寸
    /// ——填充三态由宽高比决定，须真尺寸）。
    static func solidPNG(_ r: Int, _ g: Int,
                         _ b: Int,
                         width: Int = 8,
                         height: Int = 8) -> Data? {
        let size = CGSize(width: width,
                          height: height)
        let img = UIGraphicsImageRenderer(
            size: size).image { _ in
            UIColor(red: CGFloat(r) / 255,
                    green: CGFloat(g) / 255,
                    blue: CGFloat(b) / 255,
                    alpha: 1).setFill()
            UIRectFill(CGRect(origin: .zero,
                              size: size))
        }
        return img.pngData()
    }

    private static func nid() -> String {
        "b-" + UUID().uuidString.prefix(8)
            .lowercased()
    }

    private static func node(
        _ type: String, text: String? = nil,
        attrs: [String: Any]? = nil,
        children: [[String: Any]]? = nil
    ) -> [String: Any] {
        var n: [String: Any] = [
            "id": nid(), "type": type,
        ]
        if let children {
            n["children"] = children
        } else if let text {
            n["children"] = [["text": text]]
        } else {
            n["children"] = [[String: Any]]()
        }
        if let attrs { n["attrs"] = attrs }
        return n
    }

    /// 返回 (块集, 类型→首块 id, 顶层类型序）。
    static func build(
        _ kind: UITestFixtureKind
    ) -> (blocks: [BlockState],
          byType: [String: String],
          types: [String])? {
        let nodes: [[String: Any]]
        switch kind {
        case .title:
            return nil
        case .blocks:
            let item = { (t: String) in
                node("list-item", text: t)
            }
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("heading", text: "自检标题",
                     attrs: ["level": 1]),
                node("todo", text: "自检待办",
                     attrs: ["checked": false]),
                node("quote", text: "自检引用"),
                node("callout", text: "自检提示",
                     attrs: ["calloutType": "note"]),
                node("codeBlock", text: "let a = 1"),
                node("divider"),
                node("bulleted-list",
                     children: [item("自检项一"),
                                item("自检项二")]),
                node("numbered-list",
                     attrs: ["start": 1],
                     children: [item("自检序一"),
                                item("自检序二")]),
                node("futureWidget",
                     text: "自检未知块正文"),
                node("paragraph", text: "自检段落乙"),
            ] + (1...10).map {
                node("paragraph",
                     text: "自检填充 \($0)")
            }
        case .tall:
            nodes = [node("paragraph",
                          text: "自检段落甲")]
                + (1...14).map {
                    node("paragraph",
                         text: "自检填充 \($0)")
                }
        case .media:
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("gallery",
                     attrs: ["items": mediaFids.map {
                         ["fileId": $0]
                     }]),
                node("paragraph", text: "自检段落乙"),
            ]
        case .mediaOpen:
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("image",
                     attrs: ["fileId": mediaFids[0]]),
                node("image",
                     attrs: ["url":
                        "https://example.com/uitest.png"]),
                node("imgTextCard", text: "自检图文",
                     attrs: ["fileId": mediaFids[1]]),
                node("paragraph", text: "自检段落乙"),
            ]
        case .tapMatrix:
            // 附件单图：node 顶层 image=true +
            // attrs 单 fid（CardFace.derive 单图
            // 判别口径、与产线导入形态同构）。
            var tmAtt = node("attachment",
                             attrs: ["fileId":
                                mediaFids[0]])
            tmAtt["image"] = true
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("image",
                     attrs: ["fileId": mediaFids[0]]),
                node("image"),
                node("image",
                     attrs: ["fileId":
                        "att-uitest-missing"]),
                node("gallery",
                     attrs: ["items":
                        mediaFids.prefix(2).map {
                            ["fileId": $0]
                        }]),
                node("gallery",
                     attrs: ["items":
                        [[String: Any]]()]),
                node("imgTextCard", text: "自检图文卡",
                     attrs: ["fileId": mediaFids[1]]),
                node("imgTextCard", text: "自检图文卡空"),
                node("imgTextCard", text: "自检图文卡坏",
                     attrs: ["fileId":
                        "att-uitest-missing"]),
                node("imageTextRow", text: "自检图文行",
                     attrs: ["fileId": mediaFids[2]]),
                node("imageTextRow",
                     text: "自检图文行空"),
                node("imageTextRow",
                     text: "自检图文行坏",
                     attrs: ["fileId":
                        "att-uitest-missing"]),
                tmAtt,
                node("paragraph", text: "自检段落乙"),
            ]
        case .math:
            // 五段对照 + 填充：$q$ 单式（Done 路
            // 标的、tex 与斜杠占位 $x$ 错开保记
            // 行新鲜度）、混排行内（回车路）、块
            // 级式（对照：块级 store 路）、
            // 非公式 MD（预览分支对照）、纯文本
            // （source 分支对照 + 斜杠路标的）。
            nodes = [
                node("paragraph", text: "$q$"),
                node("paragraph",
                     text: "自检混排 前文 $E=mc^2$ 后文"),
                node("paragraph",
                     text: "$$\n\\frac{a}{b}\n$$"),
                node("paragraph",
                     text: "**自检粗体** 与 ==自检高亮=="),
                node("paragraph", text: "自检普通段落"),
                // 自动闭合格（feat_delim_autoclose）：
                // 已闭合对行内/块级、未闭合行内/块
                // 级四格 + 不触发对照三格（定界符
                // 外/代码段内/门控不过），文本互不
                // 重复、按原文逐字定位。
                node("paragraph", text: "$x+y$"),
                node("paragraph", text: "$$a+b$$"),
                node("paragraph", text: "$x+y"),
                node("paragraph", text: "$$a+b"),
                node("paragraph", text: "价 $a$ 后"),
                node("paragraph", text: "码 `$a$` 尾"),
                node("paragraph", text: "$a b$"),
            ] + (1...3).map {
                node("paragraph",
                     text: "自检填充 \($0)")
            }
        case .mediaBig:
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("image",
                     attrs: ["fileId": bigFids[0]]),
                node("image",
                     attrs: ["fileId": bigFids[1]]),
                node("imgTextCard", text: "自检图文甲",
                     attrs: ["fileId": bigFids[2]]),
                node("gallery",
                     attrs: ["items":
                        bigFids[3...6].map {
                            ["fileId": $0]
                        }]),
                node("image",
                     attrs: ["fileId": bigFids[7]]),
                node("imageTextRow",
                     text: "自检图文行",
                     attrs: ["fileId": bigFids[8]]),
                node("imgTextCard", text: "自检图文乙",
                     attrs: ["fileId": bigFids[9]]),
                node("gallery",
                     attrs: ["items":
                        bigFids[10...11].map {
                            ["fileId": $0]
                        }]),
                node("paragraph", text: "自检段落乙"),
            ]
        case .seedBank:
            nodes = (1...38).map { _ in
                node("paragraph", text: "")
            }
        }
        let blocks = nodes.map { BlockState(node: $0) }
        var byType: [String: String] = [:]
        for b in blocks where byType[b.type] == nil {
            byType[b.type] = b.id
        }
        return (blocks, byType, blocks.map { $0.type })
    }
}

final class UITestDriver {
    static let shared = UITestDriver()

    private var jobs: [String: UITestJob] = [:]
    private var jobOrder: [String] = []
    private var activeRunId: String?

    var isBusy: Bool { activeRunId != nil }

    /// 场景目录：S1 + U4a 六景 + U4b 撤销景 + 媒体
    /// 两景（EDT-60/61）+ U3 拖拽景 + U5 五景。
    /// grades 口径恒守方案 §3.5——驱动证状态机/
    /// 几何/落盘，触摸投递与键盘呈现不升级表述。
    static let catalog: [String: UITestScenarioDef] = {
        func grades(_ note: String)
            -> [String: Any] {
            [
                "stateMachine": "proven",
                "persistence": "proven",
                "hitDelivery": "unknown",
                "keyboard": "unknown",
                "note": note,
            ]
        }
        let defs: [UITestScenarioDef] = [
            UITestScenarioDef(
                name: "title_capsule_reedit",
                fixture: .title,
                grades: grades(
                    "S1 证标题胶囊二次编辑的状态"
                    + "机回路与落盘回读（handler 以"
                    + "内）；手指点按能否到达入口、键"
                    + "盘呈现与光标落点不在证据面，仍"
                    + "以真机点按 + Diag 成对行终判。"),
                steps: UITestScenarioS1.steps),
            UITestScenarioDef(
                name: "title_capsule_reedit_compact",
                fixture: .tall,
                grades: grades(
                    "EDT-06：紧凑坞（横排）态下截断"
                    + "标题二次进入 + 会话期坞态锁存"
                    + "零翻转；滚动由驱动程序化驱动，"
                    + "滚动手感不在证据面。"),
                steps: UITestScenarioCompact.steps),
            UITestScenarioDef(
                name: "title_caret_assert",
                fixture: .title,
                grades: grades(
                    "EDT-07：落点算式与记号先行/施"
                    + "加回读在驱动面内对账；坐标投"
                    + "递到真机字段的精度仍一例真机"
                    + "终判。"),
                steps: UITestScenarioCaret.steps),
            UITestScenarioDef(
                name: "title_commit_escape",
                fixture: .title,
                grades: grades(
                    "EDT-08：标题提交口径（trim/空"
                    + "回退）与 Esc 还原草稿的状态机"
                    + "回路；硬件键盘 Esc 实键不在证"
                    + "据面。"),
                steps: UITestScenarioCommitEscape
                    .steps),
            UITestScenarioDef(
                name: "title_center_geometry",
                fixture: .title,
                grades: grades(
                    "标题居中设备量测（fix_title_"
                    + "center_short_text）：字段帧与"
                    + "字形块两缘为设备布局真读"
                    + "（caretRect/convert 窗口坐"
                    + "标），中心偏差数值即证据；字"
                    + "形像素栅格不在证据面，占位墨"
                    + "迹经帧偏差 + 插入点 + 段落样"
                    + "式（T24-11）合成判读。"),
                steps: UITestScenarioTitleCenter
                    .steps),
            UITestScenarioDef(
                name: "done_capsule_cycle",
                fixture: .title,
                grades: grades(
                    "EDT-09：完成胶囊两轮升降循环 + "
                    + "kb/done/collapse 三行序（键盘"
                    + "通知单点喂入口径）；键盘呈现"
                    + "手感不在证据面。"),
                steps: UITestScenarioDoneCapsule
                    .steps),
            UITestScenarioDef(
                name: "slash_menu_flow",
                fixture: .blocks,
                grades: grades(
                    "EDT-18/19：斜杠触发/过滤/导航/"
                    + "执行的状态机（模型层 handler);"
                    + "逐字输入与 IME 不等价、行内命"
                    + "令抽样待 U4b 块面 setText。"),
                steps: UITestScenarioSlash.steps),
            UITestScenarioDef(
                name: "math_render_roundtrip",
                fixture: .math,
                grades: grades(
                    "EDT-21 呈现面兑现（fix_math_"
                    + "render_chain）：MD 公式链的"
                    + "状态机/Diag/注册面回路——对"
                    + "照段（非聚焦块行内/块级/非公"
                    + "式 MD/纯文本五态）与 Done/回"
                    + "车/斜杠三路 × 编辑→预览迁移"
                    + "与公式终态；驱动经具名入口"
                    + "（beginMdEdit/finishEditing/"
                    + "splitBlock/slashApply"
                    + "Selected）与手势同体，触摸"
                    + "投递与键盘呈现不在证据面，"
                    + "像素形态归真机终判。"),
                steps: UITestScenarioMathRender
                    .steps),
            UITestScenarioDef(
                name: "math_capture_probe",
                fixture: .math,
                grades: grades(
                    "EDT-21 捕获层分判（fix_math_"
                    + "capture_device）：生产路新 "
                    + "tex 捕获终态 + 三承载 × 三"
                    + "捕获面双口径墨量 + ASCII "
                    + "墨图入 Diag——图空白/计数"
                    + "器/承载/捕获面的真机分判"
                    + "面；像素形态由墨图与墨量入"
                    + "账判读、非人眼直读原图。"),
                steps: UITestScenarioMathProbe
                    .steps),
            UITestScenarioDef(
                name: "block_type_matrix",
                fixture: .blocks,
                grades: grades(
                    "EDT-16/17：全块型在位/帧落定/"
                    + "待办勾选落盘/未知块保真（模型"
                    + "与回读面）；未知块降级呈现的"
                    + "像素形态不在证据面。转换清字"
                    + "段断言对齐 E3 落码后语义，E3 "
                    + "未落前该步预期红。"),
                steps: UITestScenarioBlockMatrix
                    .steps),
            UITestScenarioDef(
                name: "undo_redo_roundtrip",
                fixture: .blocks,
                grades: grades(
                    "EDT-14 撤销回路：漏斗合并/去重/"
                    + "钳制/选区恢复/清重做尾/单消费"
                    + "以模型与 Diag 面 proven；"
                    + "Cmd+Z 与三指的物理投递、识别"
                    + "器仲裁不在证据面（单轨接线由"
                    + "构建期 [47] 锁），选区在真实"
                    + "字段内的落点像素不在证据面。"),
                steps: UITestScenarioUndoRedo.steps),
            UITestScenarioDef(
                name: "image_block_seated_load",
                fixture: .media,
                grades: grades(
                    "EDT-60：斜杠建空图片块 → "
                    + "replaceImage 塞图后键控重载"
                    + "当场出图（全程不重进备忘）；"
                    + "状态机/注册面/Diag 面 proven，"
                    + "选图器内操作与像素呈现不在"
                    + "证据面。"),
                steps: UITestScenarioImageSeated
                    .steps),
            UITestScenarioDef(
                name: "gallery_items_follow",
                fixture: .media,
                grades: grades(
                    "EDT-61：gallery 删首项/换图后"
                    + "逐瓦图随项（项键身份 + 源键"
                    + "重载）；注册面 tone 判图身"
                    + "份，瓦面像素与点按投递不在"
                    + "证据面。"),
                steps: UITestScenarioGalleryFollow
                    .steps),
            UITestScenarioDef(
                name: "gallery_add_append",
                fixture: .media,
                grades: grades(
                    "EDT-63：gallery 有图态追加回路"
                    + "（fix_native_gallery_batch）："
                    + "夹具三项摘至 1 项 → 经选图 "
                    + "sheet 消费同路（putAttachment "
                    + "+ applyGalleryAdd 本体）追加 "
                    + "2 项，尾附序/新瓦出图/落盘回读"
                    + "/重进仍在以模型与注册面 "
                    + "proven；PHPicker 系统面与添加"
                    + "瓦点按投递不在证据面（瓦面接"
                    + "线由 verify [77] 源码锁、点按"
                    + "归真机终判）。"),
                steps: UITestScenarioGalleryAddAppend
                    .steps),
            UITestScenarioDef(
                name: "drag_pickup_statemachine",
                fixture: .blocks,
                grades: {
                    var g = grades(
                        "EDT-24/25/26/30 + EDT-27 "
                        + "景内段：拾起状态机/让位量/"
                        + "落位块序/取消复位以模型与"
                        + "注册面 proven；驱动经行面"
                        + "调 DragPress 四入口本体（与"
                        + "识别器回调同一组方法），但"
                        + "触摸投递与识别器仲裁不在证"
                        + "据面——长按触发/并行豁免/选"
                        + "区互斥恒归真机（EDT-28）。")
                    g["recognizer"] =
                        "unknown (by construction)"
                    g["geometry"] = "proven"
                    return g
                }(),
                steps: UITestScenarioDragPickup
                    .steps),
            UITestScenarioDef(
                name: "home_search_cycle",
                fixture: .title,
                grades: grades(
                    "HOM-03/04 + HOM-18 扩展：搜索"
                    + "胶囊展开/提交回缩/辞焦退出与"
                    + "命中集回读以注册面 proven；"
                    + "键盘呈现与字段命中不在证据"
                    + "面。HOM-18 段断言编辑返回后"
                    + "命中集即时重算——若红即该缺"
                    + "陷的运行级证据（矩阵行口"
                    + "径），非场景自身失效。"),
                steps: UITestScenarioHomeSearch
                    .steps),
            UITestScenarioDef(
                name: "home_surface_roundtrip",
                fixture: .media,
                grades: grades(
                    "HOM-01/02/13/14：头像入口/紧"
                    + "凑派生一致性/行点开在席/无命"
                    + "中空态以注册面 proven；滚动"
                    + "手感与命中形状不在证据面。"
                    + "全库空态不可由夹具制造，本"
                    + "景只验无命中空态 + 结构在位"
                    + "（矩阵 §4.13 口径差登记）。"),
                steps: UITestScenarioHomeSurface
                    .steps),
            UITestScenarioDef(
                name: "home_list_actions",
                fixture: .media,
                grades: grades(
                    "HOM-07/09/10 UI 腿 + HOM-17 "
                    + "采样：封面派生呈现/置顶/删"
                    + "除撤销链以注册面与模型回读 "
                    + "proven（动作与左滑菜单同"
                    + "体）；左滑手势本身与 toast "
                    + "像素呈现不在证据面。"),
                steps: UITestScenarioHomeActions
                    .steps),
            UITestScenarioDef(
                name: "home_row_delete_sync",
                fixture: .title,
                grades: grades(
                    "单删呈现同步回归（fix_single_"
                    + "delete_crash）：文本夹具行经"
                    + " home.row delete 动作（与左"
                    + "滑删除钮同一 softRemove 漏"
                    + "斗、仅快照新旧之差——身份键"
                    + "控后无语义差）删除后，判据"
                    + " = 待删登记在位 + 行注册摘"
                    + "除 + 注册行集与可见行集全"
                    + "集对账一致（呈现同步完成的"
                    + "应用内可观测等价物：2026-"
                    + "11-30 事故正是 rows sync 未"
                    + "及落行进程即死亡）；撤销恢"
                    + "复后再删 + 直提真删、计数"
                    + "回基线。左滑手势投递与像素"
                    + "呈现不在证据面。"),
                steps: UITestScenarioHomeRowDelete
                    .steps),
            UITestScenarioDef(
                name: "image_page_open",
                fixture: .media,
                grades: grades(
                    "IMG-01/02/03/06：gallery 项入"
                    + "口（路由单点 presentImagePage"
                    + "同体调用）→标题/适配几何/返"
                    + "回后在席未清以注册面 proven；"
                    + "返回恢复深度（焦点/光标/滚"
                    + "动）恒归人工（§7），瓦面点按"
                    + "投递不在证据面。"),
                steps: UITestScenarioImagePage
                    .steps),
            UITestScenarioDef(
                name: "image_page_open_cards",
                fixture: .mediaOpen,
                grades: grades(
                    "IMG-01 余入口（fix_image_tap_"
                    + "regression）：图块 fid 形/URL"
                    + "形 + 图文卡图区三腿经路由单点"
                    + "presentImagePage 与点按同体开"
                    + "页，呈页/标题/返回在席以注册"
                    + "面 proven；点按命中投递不在"
                    + "证据面——命中形由 verify [70]"
                    + "源码锁 + 真机真实 tap 终判"
                    + "（§7 命中类口径）。"),
                steps: UITestScenarioImageCards
                    .steps),
            UITestScenarioDef(
                name: "image_reentry_cache_direct",
                fixture: .mediaOpen,
                grades: grades(
                    "EDT-62（fix_image_card_"
                    + "skeleton_flash）：含本地图备忘"
                    + "首进预热后关篇重进——图块与图"
                    + "文卡两面 hasImage + viaCache"
                    + "（解码缓存同步直达机制键）+ "
                    + "tone 判身份，注册面 proven；"
                    + "首帧像素呈现（骨架可见帧数）"
                    + "不在证据面——机制键锁直达路"
                    + "径、可见帧由真机装机格终判。"
                    + "扩相（fix_editor_image_face_"
                    + "refactor）：整表逐出内存解码"
                    + "缓存后（内存冷、磁盘热的跨开"
                    + "篇条件）再重进——两面 hasImage"
                    + " + tone + 窗口内 IMG disk hit"
                    + "逐 fid 在位，派生层机制面 "
                    + "proven；磁盘解析耗时与可见帧"
                    + "同不在证据面。"),
                steps: UITestScenarioImageReentry
                    .steps),
            UITestScenarioDef(
                name: "image_bigset_pin_direct",
                fixture: .mediaBig,
                grades: grades(
                    "EDT-67（fix_img_skeleton_"
                    + "audit）：12 图大集（整集解"
                    + "码约 151MB、溢出共享缓存 "
                    + "96MB 上限）开篇——会话驻留"
                    + "层整集保证以呈现层同点探针"
                    + "（MediaDecode.cachedImage、"
                    + "探针先驻留后共享缓存）全集"
                    + "判读：温相（首进解析落定后）"
                    + "12/12 驻留 + 关篇重进后注册"
                    + "面经驻留/缓存同步直达（via "
                    + "∈ pin/cache）+ tone 判身"
                    + "份；逐出相（整表逐出后重进）"
                    + "磁盘层逐 fid 服务 + 落定后"
                    + "驻留回填全集，注册面 + Diag "
                    + "窗口 proven；首帧像素呈现"
                    + "（骨架可见帧数）不在证据面"
                    + "——机制键锁直达路径、可见帧"
                    + "由真机装机格（IMG present "
                    + "行）终判。"),
                steps: UITestScenarioBigsetPin
                    .steps),
            UITestScenarioDef(
                name: "cover_bucket_direct",
                fixture: .mediaBig,
                grades: grades(
                    "EDT-68（fix_cover_bucket）："
                    + "首页封面专用桶/池判读——夹具"
                    + "大图集篇封面（数据序首图 "
                    + "bigFids[0]）落定相探针命中"
                    + "层 = cover（池身份判读）+ "
                    + "开篇洪流（12 图约 151MB 块桶"
                    + "解码灌满共享池）后封面驻留"
                    + "不落 + 回首页封面面 hasImage"
                    + "/tone（±8/通道）+ 面重挂时 "
                    + "via=cover 同步直达；像素零闪"
                    + "的可见帧不在证据面——机制键"
                    + "锁驻留与直达路径、可见帧由"
                    + "真机装机格（IMG present 行）"
                    + "终判。"),
                steps: UITestScenarioCoverBucket
                    .steps),
            UITestScenarioDef(
                name: "bg_transition_flash",
                fixture: .blocks,
                grades: grades(
                    "fix_bg_transition_flash：自"
                    + "定义背景图笔记开/关过渡帧级"
                    + "判读——extend/fill 两形态深"
                    + "色夹具图 × 多轮双向转场，显"
                    + "示链逐 tick 采样背景层（渲"
                    + "染层亮度轮采 + 条带就绪/al"
                    + "pha 状态直读），苍白 tick "
                    + "恒零为门；量法负对照 = 校准"
                    + "步合成层摘盖恰一 tick 必须"
                    + "被抓 + 节拍中位 ≤10.5ms 自"
                    + "证（前提 = 目标机 120Hz）；"
                    + "渲染服务器合成帧本身不在证"
                    + "据面，可见帧终判归真机装机"
                    + "格。"),
                steps: UITestScenarioBgFlash.steps),
            UITestScenarioDef(
                name: "bg_first_entry_flash",
                fixture: .blocks,
                grades: grades(
                    "fix_bg_first_entry_flash："
                    + "图背景篇冷首入帧级判读——"
                    + "派生缓存经 invalidate 全层"
                    + "摘除造冷态（跨会话冷启等"
                    + "价），大幅深色夹具图冷轮/"
                    + "热轮开/关转场逐 tick 采样"
                    + "背景层，苍白恒零为门；量级"
                    + "面 = BGTIME 分段账（冷派生"
                    + "窗口 total>0 实测在位）+ "
                    + "BGPREP 两路（async/cache）"
                    + "证就绪门真被走到；量法负"
                    + "对照 = 校准步合成一 tick "
                    + "缺口必被抓。渲染服务器合"
                    + "成帧本身不在证据面，可见"
                    + "帧终判归真机装机格。"),
                steps: UITestScenarioBgFirstEntry
                    .steps),
            UITestScenarioDef(
                name: "image_area_tap_matrix",
                fixture: .tapMatrix,
                grades: grades(
                    "EDT-65（fix_image_area_tap_"
                    + "matrix）：六图面 × 空/成图/"
                    + "失败 × 常态/卡编辑态共 24 "
                    + "腿，经 editor.blockRow 驱动"
                    + "面与手指同调分流入口（单一"
                    + "来源），断言选图旗/图片页在"
                    + "席/惰性三类可观测锚；命中投"
                    + "递不在证据面——命中形由 "
                    + "verify [85] TM85 源码锁 + "
                    + "真机逐格真实 tap 终判（§7 "
                    + "命中类口径）；加载态为时序"
                    + "态、与失败同容器同声明、由"
                    + "结构锁覆盖不入本景。"),
                steps: UITestScenarioTapMatrix
                    .steps),
            UITestScenarioDef(
                name: "card_edit_chrome_lifecycle",
                fixture: .mediaOpen,
                grades: grades(
                    "EDT-66（fix_card_edit_"
                    + "chrome_lifecycle）：卡编辑"
                    + "态三轴——进入真链（拾起→卡"
                    + "菜单 edit 同体）/蓝框出现谓"
                    + "词与实际半径回读（同心派生"
                    + "同源）/点他行退出（行面 tap "
                    + "与 simultaneousGesture 同"
                    + "体 noteRowTap），注册面 "
                    + "proven；手指点按的物理投递"
                    + "（手势越子面命中）不在证据"
                    + "面，归真机终判（§7）。"),
                steps: UITestScenarioCardEditChrome
                    .steps),
            UITestScenarioDef(
                name: "card_edit_chrome_gallery",
                fixture: .media,
                grades: grades(
                    "EDT-66 图库格：同主景步序"
                    + "（夹具仅 gallery 一卡，切"
                    + "换格不适用、步内注明），蓝"
                    + "框半径 25（格网面 22 + 同"
                    + "心 3）回读 proven；投递面"
                    + "同主景归真机终判。"),
                steps: UITestScenarioCardEditChrome
                    .steps),
            UITestScenarioDef(
                name: "avatar_longpress_gate",
                fixture: .blocks,
                grades: grades(
                    "fix_avatar_longpress_dead："
                    + "头像门禁全链——常态点按 "
                    + "gated/长按进入（与 UIKit "
                    + "识别器 .began 同体 "
                    + "avatarLongPressFired）/蓝"
                    + "环与哨兵回读/收尾窗后点按"
                    + "达选图器呈现旗/点他行退出"
                    + "/复归 gated，注册面 "
                    + "proven；手指在真实触摸下"
                    + "的识别器 began 投递不在证"
                    + "据面——由识别器全程 Diag "
                    + "打点（EDIT avatar press "
                    + "target/state 行）+ 真机终"
                    + "判覆盖。"),
                steps: UITestScenarioAvatarGate
                    .steps),
            UITestScenarioDef(
                name: "settings_surface_roundtrip",
                fixture: .title,
                grades: grades(
                    "SET-01/03/04/05/06/07/09/10/"
                    + "11/12 + GLB-04 抽样：分组/"
                    + "天气 UI 路径/开关 UI 腿/桥"
                    + "区/桥调用限高三态几何/语言"
                    + "呈现腿/备份状态腿/手"
                    + "势/诊断/日志结构读以注册面 "
                    + "proven；分享面与系统面板归"
                    + "人工。GLB-04 只抽设备现档"
                    + "（档位切换不可驱动）。天气"
                    + "自填腿在用户已有自填 key 时"
                    + "跳过写入段（不毁用户 key）。"),
                steps: UITestScenarioSettings
                    .steps),
            UITestScenarioDef(
                name: "seed_placeholder_roundtrip",
                fixture: .seedBank,
                grades: grades(
                    "feat_seed_placeholder_"
                    + "coverage：六串种子占位文"
                    + "的「新建写入值 == 当前语"
                    + "言包解析值」可执行面——夹"
                    + "具空段经斜杠面板具名动作"
                    + "（moveSel/applySelected，"
                    + "与键盘导航/回车同体）+ 链"
                    + "接表单提交同体 applyLink "
                    + "逐语言（五语 zh-CN/zh-"
                    + "TW/en-US/ja-JP/ko-KR）"
                    + "新建图文卡/图文行/高"
                    + "亮/加粗/链接，落盘镜像回"
                    + "读逐串对 Lang.t(键) proven；"
                    + "callout/list 原生无写点走"
                    + "负覆盖（转换保 runs/空项、"
                    + "不写种子串）proven；逐字"
                    + "输入/IME 与手指点按投递不"
                    + "在证据面，归真机终判。"),
                steps: UITestScenarioSeedPlaceholder
                    .steps),
            UITestScenarioDef(
                name: "media_content_convergence",
                fixture: .mediaOpen,
                grades: grades(
                    "feat_media_scheduling_4dim "
                    + "头号验收例实跑锚：同 fid "
                    + "换字节（编辑不关、块面红→"
                    + "蓝同会话收敛 + IMG "
                    + "invalidate 行）/换 fid 更"
                    + "新（黄）/删块后封面派生跟"
                    + "随（顺位 URL 图块、rowcover "
                    + "+ 登记在位）/定删回收后三 fid "
                    + "解码探针全 miss + 派生盘"
                    + "全无，注册面 proven；手指"
                    + "点按的物理投递不在证据"
                    + "面，归真机终判。"),
                steps: UITestScenarioMediaConvergence
                    .steps),
        ]
        var d: [String: UITestScenarioDef] = [:]
        for def in defs { d[def.name] = def }
        return d
    }()

    func job(_ runId: String) -> UITestJob? {
        jobs[runId]
    }

    /// 场景引擎共用互斥（M3a，plan_bridge_m3
    /// §4.2/§8.5）：run 互斥锁归先落地的驱动核
    /// 持有（activeRunId 单点），场景引擎经此
    /// 占/放，不另造第二把锁。引擎 run 在位时
    /// uitest_run 的 begin() 以 isBusy 回
    /// driver_busy，同口径互斥。
    func tryClaimExternalRun(_ runId: String) -> Bool {
        guard activeRunId == nil else { return false }
        activeRunId = runId
        return true
    }

    func releaseExternalRun(_ runId: String) {
        if activeRunId == runId {
            activeRunId = nil
        }
    }

    /// 受理：并发门（方案 §5.2）在此逐项查——
    /// 安全/只读/OPS 门已由分发器与工具面先行
    /// （检查序见 B25-9），此处只查呈现面并发：
    /// 前台 active、无在席编辑器（用户正编辑真
    /// 实笔记时绝不抢导航、不代保存）、浮层静
    /// 默、无其他 run。
    func begin(scenario: String,
               library: Library)
        -> Result<String, BridgeToolError> {
        guard let def = Self.catalog[scenario]
        else {
            return .failure(.invalidParams(
                "unknown scenario: \(scenario) "
                + "(registered: "
                + Self.catalog.keys.sorted()
                    .joined(separator: ", ")
                + ")"))
        }
        if isBusy {
            return .failure(BridgeToolError(
                code: "driver_busy",
                message: "another uitest run is "
                    + "in progress"))
        }
        guard UIApplication.shared.applicationState
                == .active else {
            return .failure(BridgeToolError(
                code: "device_busy",
                message: "app is not in the "
                    + "foreground-active state"))
        }
        if let seat = EditorSeatRegistry.shared
            .currentMemoId {
            return .failure(BridgeToolError(
                code: "device_busy",
                message: "memo \(seat) is open in "
                    + "the editor; the driver does "
                    + "not preempt user editing"))
        }
        if let menu = UITestRegistry.shared.entry(
            id: "editor.menuPanel", instance: "-"),
           menu.state["open"]?() == "true" {
            return .failure(BridgeToolError(
                code: "device_busy",
                message: "an editor overlay is open"))
        }
        let runId = UUID().uuidString
            .prefix(8).lowercased()
            + "-" + String(UUID().uuidString
                .prefix(4)).lowercased()
        let job = UITestJob(
            runId: runId, scenario: scenario)
        job.grades = def.grades
        jobs[runId] = job
        jobOrder.append(runId)
        while jobOrder.count > 5 {
            let old = jobOrder.removeFirst()
            if old != runId { jobs[old] = nil }
        }
        activeRunId = runId
        DiagLog.shared.log(.info,
            "UITEST run begin run=\(jobShort(runId)) "
            + "scenario=\(scenario)")
        // 实况挂点（权限批 §5.3）：驱动核执行开始
        // 起实况（非两段提交发 token 时），步进在
        // runSteps 更新、终态在 finish 收口。
        job.liveId = MomentLiveOps.shared.start(
            kind: .scenario,
            title: Lang.t("liveops.scenario"),
            step: scenario,
            total: def.steps().count)
        // 桥实况调度钩子（fix_live_activity_
        // scheduling）：UITest 作业是异步工作区
        // 间——受理点记 began、finish 入口记
        // ended（与场景引擎同例），桥实况覆盖
        // 作业全程而非 uitest_run 调用的一瞬。
        MomentLiveOps.shared.bridgeWorkBegan(
            label: "uitest:\(scenario)",
            title: Lang.t("liveops.bridge_session"),
            detail: BridgeCoordinator.shared
                .bridgeLiveDetail)
        setup(job: job, library: library, def: def)
        return .success(runId)
    }

    private func jobShort(_ runId: String) -> String {
        String(runId.prefix(8))
    }

    /// 场景前置（方案 §5.1）：先快照（失败即中
    /// 止），记创建前库哈希，再由 App 内
    /// Library.create() 建夹具篇（内置模板、不
    /// 经中继、不经 notes_create 工具面）。
    private func setup(job: UITestJob,
                       library: Library,
                       def: UITestScenarioDef) {
        switch BridgeWriteSupport.shared
            .takeSnapshot(
                library: library,
                reason: "uitest_run") {
        case .failure:
            finish(job: job, ctx: nil,
                   failedStep: nil,
                   code: "snapshot_failed",
                   unrestored: [])
            return
        case .success(let snapId):
            let preHash = library.libraryHash()
            let item = library.create()
            guard library.memos.contains(
                where: { $0.id == item.id }) else {
                finish(job: job, ctx: nil,
                       failedStep: nil,
                       code: "library_unavailable",
                       unrestored: [])
                return
            }
            UITestFixture.register(item.id)
            let hash4 = String(job.runId
                .prefix(4))
            var titled = item
            titled.title = UITestFixture.titleMark
                + hash4 + "短"
            // 夹具形态（目录声明）：非 title 形
            // 态以模板块集替换 create() 的单空段
            // 后同路 persist（写面仍只夹具自篇）。
            let built = UITestFixtureTemplate
                .build(def.fixture)
            if let built {
                titled.blocks = built.blocks
            }
            library.persist(titled)
            // 媒体夹具（EDT-60/61）：纯色图字节经
            // Library 正式写面落附件库（与选图入
            // 口同路），场景以 tone 判图身份；字
            // 节留存与 app 既有「只摘引用」口径
            // 同，不另清理。
            if def.fixture == .media
                || def.fixture == .mediaOpen
                || def.fixture == .tapMatrix {
                for (fid, rgb) in zip(
                    UITestFixtureTemplate.mediaFids,
                    UITestFixtureTemplate.mediaColors) {
                    guard let png =
                        UITestFixtureTemplate.solidPNG(
                            rgb.0, rgb.1, rgb.2)
                    else { continue }
                    let okPut = library.putAttachment(
                        fid, png, name: fid + ".png")
                    DiagLog.shared.log(.info,
                        "UITEST fixture media "
                        + "fid=\(fid) "
                        + "put=\(okPut ? 1 : 0)")
                }
            }
            // 大图集夹具（EDT-67）：12 张大图同
            // 路落库（图面 2048×1536、整集解码
            // 成本溢出共享缓存上限，见夹具注）。
            if def.fixture == .mediaBig {
                for (fid, rgb) in zip(
                    UITestFixtureTemplate.bigFids,
                    UITestFixtureTemplate.bigColors) {
                    guard let png =
                        UITestFixtureTemplate.bigPNG(
                            rgb.0, rgb.1, rgb.2)
                    else { continue }
                    let okPut = library.putAttachment(
                        fid, png, name: fid + ".png")
                    DiagLog.shared.log(.info,
                        "UITEST fixture media "
                        + "fid=\(fid) "
                        + "put=\(okPut ? 1 : 0)")
                }
            }
            DiagLog.shared.log(.info,
                "UITEST fixture create id=\(item.id)")
            job.fixtureInfo = [
                "memoId": item.id,
                "preLibraryHash": preHash,
                "snapshotId": snapId,
            ]
            let ctx = UITestRunContext(
                runId: job.runId, library: library,
                fixtureId: item.id,
                preLibraryHash: preHash,
                hash4: hash4)
            if let built {
                ctx.store["blockIdByType"] =
                    built.byType
                ctx.store["blockTypes"] =
                    built.types
                ctx.store["paragraphIds"] =
                    built.blocks.filter {
                        $0.type == "paragraph"
                    }.map { $0.id }
            }
            runSteps(job: job, ctx: ctx,
                     steps: def.steps(),
                     index: 0, failedStep: nil)
        }
    }

    /// 串行步进：每步后让出 runloop 再续（引擎
    /// 与步进都在主队列，async 续跑不长占主线
    /// 程）。步失败即停步转收尾（复原链在
    /// finish 内）。
    private func runSteps(
        job: UITestJob, ctx: UITestRunContext,
        steps: [UITestStep], index: Int,
        failedStep: Int?) {
        // failedStep 自 fix_math_display_link 起
        // 为「首败步」累计值：continueOnFailure
        // 步失败后由此带入后续步、终局仍以它收
        // step_failed；非续跑步失败仍在完成回调
        // 内即时收尾（旧语义）。
        guard index < steps.count else {
            finish(job: job, ctx: ctx,
                   failedStep: failedStep,
                   code: nil, unrestored: nil)
            return
        }
        if ctx.drifted() || ctx.timedOut {
            finish(job: job, ctx: ctx,
                   failedStep: failedStep ?? index + 1,
                   code: nil, unrestored: nil)
            return
        }
        let step = steps[index]
        ctx.stepStart = Date()
        ctx.actionStart = nil
        let t0 = Date()
        step.body(ctx) { outcome in
            let ms = Int(Date()
                .timeIntervalSince(t0) * 1000)
            var record: [String: Any] = [
                "n": index + 1,
                "kind": step.kind,
                "label": step.label,
                "waitMs": ms,
                "ok": outcome.ok,
                "assertions": outcome.assertions
                    .map { $0.dict },
                "diag": ctx.windowEntries()
                    .filter { e in
                        e.text.hasPrefix("EDIT ")
                            || e.text.hasPrefix(
                                "MATH ")
                            || e.text.hasPrefix(
                                "MD ")
                            || e.text.hasPrefix(
                                "UITEST ")
                            || e.text.hasPrefix(
                                "TRANSITION ")
                            || e.text.hasPrefix(
                                "BRIDGE nav")
                            || e.text.hasPrefix(
                                "BRIDGE seat")
                            || e.text.hasPrefix(
                                "SLASH ")
                            || e.text.hasPrefix(
                                "SCROLL ")
                    }
                    .map { $0.line },
            ]
            if let note = outcome.note {
                record["note"] = note
            }
            job.stepRecords.append(record)
            for a in outcome.assertions where !a.pass {
                DiagLog.shared.log(.warn,
                    "UITEST assert fail "
                    + "name=\(a.name)")
            }
            DiagLog.shared.log(.info,
                "UITEST step n=\(index + 1) "
                + "kind=\(step.kind) "
                + "ok=\(outcome.ok ? 1 : 0) "
                + "ms=\(ms)")
            MomentLiveOps.shared.update(
                id: job.liveId, step: step.label,
                done: index + 1, total: steps.count)
            let firstFailed = failedStep
                ?? (outcome.ok ? nil : index + 1)
            DispatchQueue.main.async {
                if !outcome.ok && !step.continueOnFailure {
                    self.finish(
                        job: job, ctx: ctx,
                        failedStep: firstFailed,
                        code: nil, unrestored: nil)
                } else {
                    self.runSteps(
                        job: job, ctx: ctx, steps: steps,
                        index: index + 1,
                        failedStep: firstFailed)
                }
            }
        }
    }

    /// 收尾：任何非 ok 结束必须回到 run 前呈现
    /// 态——复原链（方案 §5.3）后做卫生对账；
    /// 结果码优先级：restore_failed >
    /// hygiene_failed > aborted_user_active >
    /// run_timeout > step_failed > ok。
    /// setup 阶段失败（ctx 为 nil）无呈现面可
    /// 复原，直接以给定码收尾。
    private func finish(
        job: UITestJob, ctx: UITestRunContext?,
        failedStep: Int?, code: String?,
        unrestored: [String]?) {
        // 桥实况调度钩子出口（与 run 受理点成
        // 对）：finish 是作业终局单点（两形态出
        // 口都在本函数内），工作区间到此为止。
        MomentLiveOps.shared.bridgeWorkEnded()
        guard let ctx else {
            job.code = code ?? "step_failed"
            job.status = "failed"
            job.finishedAt = Date()
            activeRunId = nil
            MomentLiveOps.shared.end(
                id: job.liveId, result: .failed,
                step: Lang.t("liveops.failed"))
            DiagLog.shared.log(.info,
                "UITEST run end "
                + "run=\(jobShort(job.runId)) "
                + "code=\(job.code)")
            return
        }
        restore(ctx: ctx) { unrestored in
            let postHash = ctx.library
                .libraryHash()
            let hashMatch = postHash
                == ctx.preLibraryHash
            DiagLog.shared.log(.info,
                "UITEST hygiene "
                + "hashMatch=\(hashMatch ? 1 : 0)")
            job.fixtureInfo["postLibraryHash"] =
                postHash
            job.fixtureInfo["cleaned"] =
                unrestored.isEmpty
            BridgeWriteSupport.shared
                .recordCompletion(
                    tool: "uitest_run",
                    idemKey: nil, idemHash: "",
                    payload: [
                        "targetId": ctx.fixtureId,
                        "preDocHash":
                            ctx.preLibraryHash,
                        "postDocHash": postHash,
                    ])
            let finalCode: String
            if !unrestored.isEmpty {
                finalCode = "restore_failed"
            } else if !hashMatch {
                finalCode = "hygiene_failed"
            } else if ctx.aborted {
                finalCode = "aborted_user_active"
            } else if ctx.timedOut {
                finalCode = "run_timeout"
            } else if failedStep != nil {
                finalCode = "step_failed"
            } else {
                finalCode = "ok"
            }
            job.code = finalCode
            job.status = finalCode == "ok"
                ? "done" : "failed"
            job.finishedAt = Date()
            self.activeRunId = nil
            MomentLiveOps.shared.end(
                id: job.liveId,
                result: finalCode == "ok" ? .ok : .failed,
                step: finalCode == "ok"
                    ? Lang.t("liveops.done")
                    : Lang.t("liveops.failed"))
            DiagLog.shared.log(
                finalCode == "ok" ? .info : .warn,
                "UITEST run end "
                + "run=\(self.jobShort(job.runId)) "
                + "code=\(finalCode)")
        }
    }

    /// 复原链（方案 §5.3 固定序，状态驱动、可
    /// 重入）：① 标题会话按 Esc 口径还原草稿并
    /// 辞焦；② 关浮层；③ 驱动拾起态复位（U1
    /// 不进入拾起态，本步恒空转，U3 补）；④ 关
    /// 驱动打开的编辑器；⑤ 夹具清理（软删 +
    /// 立即真删 + 回读断言消失）。任一未复原项
    /// 记 error 行并回报清单——这是唯一允许带
    /// 着状态结束的情形，且必须向用户报告。
    private func restore(
        ctx: UITestRunContext,
        done: @escaping ([String]) -> Void) {
        var unrestored: [String] = []
        func mark(_ item: String) {
            unrestored.append(item)
            DiagLog.shared.log(.error,
                "UITEST restore failed "
                + "item=\(item)")
        }
        // ① 标题会话还原（仅当焦点在夹具标题
        // 上：escape 动作即 handleEscape 标题支
        // 的同一体）。
        if let cap = ctx.surface(
            "editor.titleCapsule"),
           cap.state["focused"]?() == "true" {
            cap.actions["escape"]?(nil)
        }
        // ② 关浮层（菜单）。
        if let menu = ctx.surface(
            "editor.menuPanel"),
           menu.state["open"]?() == "true" {
            menu.actions["close"]?(nil)
        }
        // ②′ 编辑器瞬态清零（U4a 补）：斜杠/链
        // 接表单/音乐输入三位是 EditorModel 的
        // 会话态，编辑器随夹具关闭即弃，但若关
        // 闭失败走孤儿兜底、三位会随编辑器副本
        // 残留——先清再关，关失败也不留半开面。
        if let ed = EditorSeatRegistry.shared
            .currentEditor,
           ed.item.id == ctx.fixtureId {
            ed.slashBlockId = nil
            ed.linkFormBlockId = nil
            ed.focusMusicId = nil
        }
        // ③ 驱动拾起态复位（U3 补实，矩阵 §6.2）：
        // 在席篇为夹具篇且仍有块被拾起时，经行面
        // cancel 同体复位（dragCancel → 模型
        // clearDragState 单点，与手势取消共用）；
        // 行面已随行卸载注销时以同一单点直清兜
        // 底，不另起复位口径。
        if let ed = EditorSeatRegistry.shared
            .currentEditor,
           ed.item.id == ctx.fixtureId,
           let did = ed.draggingId {
            if let row = UITestRegistry.shared.entry(
                id: "editor.blockRow", instance: did) {
                row.actions["cancel"]?(nil)
            }
            if ed.draggingId != nil {
                ed.clearDragState(for: did)
            }
        }
        // ④ 关编辑器（在席仍是夹具时）。
        let seat = EditorSeatRegistry.shared
        func cleanupFixture() {
            // ⑤ 夹具清理：先验登记集（结构守
            // 卫），再软删 + 立即真删。
            guard UITestFixture.isFixture(
                ctx.fixtureId) else {
                mark("fixture_guard")
                done(unrestored)
                return
            }
            let lib = ctx.library
            if let item = lib.memos.first(
                where: { $0.id == ctx.fixtureId }) {
                lib.removeSilently(item)
            }
            if lib.pendingDeletions[ctx.fixtureId]
                != nil {
                lib.commitPendingDeletion(
                    id: ctx.fixtureId)
            }
            let gone = !BridgeReadTools
                .allMemos(lib)
                .contains {
                    $0.id == ctx.fixtureId
                }
            if gone {
                UITestFixture.unregister(
                    ctx.fixtureId)
                DiagLog.shared.log(.info,
                    "UITEST fixture cleanup "
                    + "id=\(ctx.fixtureId)")
            } else {
                mark("fixture_delete")
            }
            done(unrestored)
        }
        if seat.currentMemoId == ctx.fixtureId {
            BridgeNavigationChannel.shared
                .requestClose { result in
                    if case .failure = result {
                        // 编辑器关不掉：在席编辑器
                        // 的下一次保存会复活夹具，
                        // 此刻删它反而留双份——记
                        // 未复原、跳过清理（残留由
                        // 孤儿扫描兜底报告）。
                        mark("editor_close")
                        done(unrestored)
                        return
                    }
                    ctx.expectSeat = false
                    cleanupFixture()
                }
        } else {
            if seat.currentMemoId != nil,
               ctx.expectSeat {
                // 在席已被用户换成他篇：驱动的编
                // 辑器已不在，夹具可径直清理（用
                // 户的编辑器不动）。
                ctx.expectSeat = false
            }
            cleanupFixture()
        }
    }
}


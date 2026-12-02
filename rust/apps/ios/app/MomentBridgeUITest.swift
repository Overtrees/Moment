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

// ── S1 场景：标题胶囊二次编辑回路 ──
// 方案 §4.1 的步表（步 6 的第二轮循环展开为
// 步 6–8，步 7 收尾为步 9；核心断言在步 5：
// 截断态第二次进入、via/begin 两行成对）。

enum UITestScenarioS1 {

    static func assertion(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestAssertion(name: name, pass: pass,
                        expected: expected,
                        actual: actual)
    }

    static func steps() -> [UITestStep] {
        [
            // 步 1：经 U0 导航通道打开夹具篇。
            UITestStep(
                kind: "invoke",
                label: "nav open fixture") { ctx, done in
                var out = UITestStepOutcome()
                BridgeNavigationChannel.shared
                    .requestOpen(
                        memoId: ctx.fixtureId) {
                        result in
                        switch result {
                        case .success(let snap):
                            ctx.expectSeat = true
                            out.assertions.append(
                                assertion(
                                    "seat_matches",
                                    snap.memoId
                                        == ctx.fixtureId,
                                    "memoId="
                                        + ctx.fixtureId,
                                    snap.memoId))
                            ctx.waitDiag(
                                pattern: "TRANSITION "
                                    + "id="
                                    + ctx.fixtureId,
                                timeoutMs: 5000) {
                                lines in
                                out.assertions
                                    .append(assertion(
                                        "transition_logged",
                                        !lines.isEmpty,
                                        "TRANSITION "
                                            + "line x1",
                                        lines.first?
                                            .text
                                            ?? "none"))
                                out.ok = out
                                    .assertions
                                    .allSatisfy {
                                        $0.pass
                                    }
                                done(out)
                            }
                        case .failure(let e):
                            out.ok = false
                            out.note = "nav rejected "
                                + "code=\(e.code)"
                            done(out)
                        }
                    }
            },
            // 步 2：短标题态点按 → 会话开始。
            UITestStep(
                kind: "invoke",
                label: "capsule tap (short title)") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT title session "
                        + "begin",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(assertion(
                        "session_begin_seen",
                        lines.count == 1,
                        "EDIT title session "
                            + "begin x1",
                        lines.first?.text
                            ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 3：置长标题草稿 → resign 提交 →
            // 回读一致。
            UITestStep(
                kind: "setText",
                label: "set long title + resign") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.setText?(ctx.longTitle)
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.view",
                    key: "title",
                    equals: ctx.longTitle,
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(assertion(
                        "title_committed", ok,
                        ctx.longTitle,
                        actual ?? "none"))
                    switch BridgeReadTools.notesGet(
                        ["id": ctx.fixtureId],
                        library: ctx.library) {
                    case .success(let p):
                        let t = p["title"]
                            as? String ?? ""
                        out.assertions.append(
                            assertion(
                                "notes_get_title",
                                t == ctx.longTitle,
                                ctx.longTitle, t))
                    case .failure(let e):
                        out.assertions.append(
                            assertion(
                                "notes_get_title",
                                false,
                                ctx.longTitle,
                                "error \(e.code)"))
                    }
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 4：呈现态断言——截断覆盖层在位
            // （原 bug 的发作态）+ 胶囊帧落定。
            UITestStep(
                kind: "assert",
                label: "truncated state settled") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.waitState(
                    surface: "editor.titleCapsule",
                    key: "truncated",
                    equals: "true",
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(assertion(
                        "truncated_true", ok,
                        "true", actual ?? "none"))
                    let cap = ctx.surface(
                        "editor.titleCapsule")
                    ctx.waitLayout(
                        probe: {
                            guard let f =
                                cap?.frameInWindow()
                            else { return nil }
                            return Double(f.width)
                        },
                        timeoutMs: 5000) {
                        lok, width in
                        out.assertions.append(
                            assertion(
                                "capsule_frame_settled",
                                lok,
                                "two reads within "
                                    + "0.5pt",
                                width.map {
                                    "\($0)pt"
                                } ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 步 5：截断态第二次进入（核心断
            // 言）：via/begin 两行成对、各 ×1、
            // 时序 via 在前。
            UITestStep(
                kind: "invoke",
                label: "capsule tap (truncated, "
                    + "core)") { ctx, done in
                coreTap(ctx: ctx, done: done)
            },
            // 步 6：再置短标题 → resign → 回读。
            UITestStep(
                kind: "setText",
                label: "set short title + resign") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.setText?(ctx.shortTitle2)
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.view",
                    key: "title",
                    equals: ctx.shortTitle2,
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(assertion(
                        "title_committed_short", ok,
                        ctx.shortTitle2,
                        actual ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 7：回到长标题截断态（聚焦 →
            // 置长草稿 → resign → 截断在位）。
            UITestStep(
                kind: "setText",
                label: "restore long truncated") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                cap.setText?(ctx.longTitle)
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.titleCapsule",
                    key: "truncated",
                    equals: "true",
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(assertion(
                        "truncated_again", ok,
                        "true", actual ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 8：长标题态第二次循环（防「修
            // 一次好一次」式假绿），断言同步 5。
            UITestStep(
                kind: "invoke",
                label: "capsule tap (truncated, "
                    + "loop 2)") { ctx, done in
                coreTap(ctx: ctx, done: done)
            },
            // 步 9：关编辑器 → 夹具清理 → 库哈
            // 希对账（卫生断言；清理本体在复原
            // 链，本步只断言收尾事实）。
            UITestStep(
                kind: "invoke",
                label: "close editor") { ctx, done in
                var out = UITestStepOutcome()
                BridgeNavigationChannel.shared
                    .requestClose { result in
                        switch result {
                        case .success:
                            ctx.expectSeat = false
                            out.assertions.append(
                                assertion(
                                    "seat_cleared",
                                    EditorSeatRegistry
                                        .shared
                                        .currentMemoId
                                        == nil,
                                    "no seat",
                                    EditorSeatRegistry
                                        .shared
                                        .currentMemoId
                                        ?? "none"))
                        case .failure(let e):
                            out.ok = false
                            out.note = "nav close "
                                + "rejected code="
                                + e.code
                        }
                        out.ok = out.ok
                            && out.assertions
                                .allSatisfy { $0.pass }
                        done(out)
                    }
            },
        ]
    }

    /// 步 5/8 共用：截断态点按 + 两行成对断言
    /// + 失败判读映射（方案 §4.1）：只有 via
    /// 无 begin = 置焦未落（原 bug 复发形态）；
    /// 两行皆无 = 注册动作未达（驱动侧问题）；
    /// begin 有但回读不对 = 提交链问题（步 3/
    /// 6 的回读断言管辖）。
    static func coreTap(
        ctx: UITestRunContext,
        done: @escaping (UITestStepOutcome) -> Void) {
        var out = UITestStepOutcome()
        guard let cap = ctx.surface(
            "editor.titleCapsule") else {
            out.ok = false
            out.note = "surface_missing: "
                + "editor.titleCapsule"
            done(out)
            return
        }
        cap.actions["tap"]?(nil)
        var via: [DiagEntry] = []
        var begin: [DiagEntry] = []
        ctx.poll(timeoutMs: 5000) {
            let w = ctx.windowEntries()
            via = w.filter {
                $0.text.contains(
                    "EDIT title focus via=capsule")
            }
            begin = w.filter {
                $0.text.contains(
                    "EDIT title session begin")
            }
            return !via.isEmpty && !begin.isEmpty
        } done: { _ in
            out.assertions.append(assertion(
                "via_seen_once", via.count == 1,
                "EDIT title focus via=capsule x1",
                via.first?.text ?? "none"))
            out.assertions.append(assertion(
                "begin_seen_once", begin.count == 1,
                "EDIT title session begin x1",
                begin.first?.text ?? "none"))
            if let v = via.first, let b = begin.first {
                out.assertions.append(assertion(
                    "pair_ordered", v.ts <= b.ts,
                    "via before begin",
                    "via=\(v.ts) begin=\(b.ts)"))
            }
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            if !out.ok {
                if !via.isEmpty && begin.isEmpty {
                    out.note = "diagnosis: via only "
                        + "- focus did not land "
                        + "(original bug shape)"
                } else if via.isEmpty
                    && begin.isEmpty {
                    out.note = "diagnosis: neither "
                        + "line - registered action "
                        + "did not reach the entry "
                        + "(driver side)"
                } else if via.isEmpty {
                    out.note = "diagnosis: begin "
                        + "without via - focus set "
                        + "outside the entry"
                }
            }
            done(out)
        }
    }
}

// ── U4a 共享步 ──
// 开/关步与 S1 步 1/9 同体（S1 步表保持原样不
// 动，新景共用此处）；seatedEditor 是驱动读在
// 席模型的前置核验（在席篇必须是夹具篇，否
// 则步失败而非误读他篇）。

enum UITestShared {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestScenarioS1.assertion(
            name, pass, expected, actual)
    }

    static func seatedEditor(
        _ ctx: UITestRunContext) -> EditorModel? {
        guard let ed = EditorSeatRegistry.shared
            .currentEditor,
              ed.item.id == ctx.fixtureId else {
            return nil
        }
        return ed
    }

    static func openStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "nav open fixture") { ctx, done in
            var out = UITestStepOutcome()
            BridgeNavigationChannel.shared
                .requestOpen(
                    memoId: ctx.fixtureId) {
                    result in
                    switch result {
                    case .success(let snap):
                        ctx.expectSeat = true
                        out.assertions.append(a(
                            "seat_matches",
                            snap.memoId
                                == ctx.fixtureId,
                            "memoId=" + ctx.fixtureId,
                            snap.memoId))
                        ctx.waitDiag(
                            pattern: "TRANSITION "
                                + "id="
                                + ctx.fixtureId,
                            timeoutMs: 5000) { lines in
                            out.assertions.append(a(
                                "transition_logged",
                                !lines.isEmpty,
                                "TRANSITION line x1",
                                lines.first?.text
                                    ?? "none"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    case .failure(let e):
                        out.ok = false
                        out.note = "nav rejected "
                            + "code=\(e.code)"
                        done(out)
                    }
                }
        }
    }

    static func closeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "close editor") { ctx, done in
            var out = UITestStepOutcome()
            BridgeNavigationChannel.shared
                .requestClose { result in
                    switch result {
                    case .success:
                        ctx.expectSeat = false
                        out.assertions.append(a(
                            "seat_cleared",
                            EditorSeatRegistry.shared
                                .currentMemoId == nil,
                            "no seat",
                            EditorSeatRegistry.shared
                                .currentMemoId
                                ?? "none"))
                    case .failure(let e):
                        out.ok = false
                        out.note = "nav close "
                            + "rejected code="
                            + e.code
                    }
                    out.ok = out.ok
                        && out.assertions
                            .allSatisfy { $0.pass }
                    done(out)
                }
        }
    }

    /// 置长标题草稿 → resign 提交 → 截断态在位
    /// （S1 步 3+4 的合并形，新景共用）。
    static func setLongTruncatedStep()
        -> UITestStep {
        UITestStep(
            kind: "setText",
            label: "set long title + truncated") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            cap.setText?(ctx.longTitle)
            cap.actions["resign"]?(nil)
            ctx.waitState(
                surface: "editor.view",
                key: "title",
                equals: ctx.longTitle,
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(a(
                    "title_committed", ok,
                    ctx.longTitle,
                    actual ?? "none"))
                ctx.waitState(
                    surface: "editor.titleCapsule",
                    key: "truncated",
                    equals: "true",
                    timeoutMs: 5000) { ok2, act2 in
                    out.assertions.append(a(
                        "truncated_true", ok2,
                        "true", act2 ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 块文本喂入（斜杠景）：与 BlockTextView
    /// didChange 的模型侧效果同构——纯文本 runs
    /// 重建 + 文本写入 + updateSlash 单路（选区
    /// 置文本末）。逐字输入/IME 不等价（grades
    /// 已钉），本步只喂状态机入口。
    static func feedBlockText(
        _ ed: EditorModel, _ block: BlockState,
        _ text: String) {
        block.text = text
        block.runs = BlockState.runsFrom(
            children: [["text": text]])
        ed.updateSlash(
            for: block,
            selUTF16: NSRange(
                location: (text as NSString).length,
                length: 0),
            caretX: nil)
    }
}

// ── EDT-06 紧凑坞变体：title_capsule_reedit_compact ──
// 滚动入紧凑态（scrollY>30 → 横排坞）后截断标
// 题二次进入；会话期坞态锁存（DockSession）须
// 零翻转——断言以 editor.view 的 dockCompact
// 两轮一致读为准。

enum UITestScenarioCompact {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            UITestShared.setLongTruncatedStep(),
            // 滚入紧凑态：驱动滚动面 to(200)，
            // 等坞态两轮一致为 true 且 scrollY
            // 实测越 30。
            UITestStep(
                kind: "invoke",
                label: "scroll to compact dock") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let sc = ctx.surface(
                    "editor.scroll") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.scroll"
                    done(out)
                    return
                }
                sc.actions["to"]?(200)
                ctx.waitState(
                    surface: "editor.view",
                    key: "dockCompact",
                    equals: "true",
                    timeoutMs: 8000) { ok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "dock_compact_on", ok,
                            "true",
                            ctx.state("editor.view",
                                      "dockCompact")
                                ?? "none"))
                    let sy = Double(ctx.state(
                        "editor.view", "scrollY")
                        ?? "") ?? -1
                    out.assertions.append(
                        UITestShared.a(
                            "scrollY_over_30",
                            sy > 30,
                            ">30", "\(sy)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 截断态点按（紧凑坞核心）：via/begin
            // 成对断言与 S1 步 5 同体。
            UITestStep(
                kind: "invoke",
                label: "capsule tap (compact, "
                    + "core)") { ctx, done in
                UITestScenarioS1.coreTap(
                    ctx: ctx, done: done)
            },
            // 会话期锁存：焦点在标题时坞态保持
            // compact（两轮一致读），resign 后标
            // 题回读一致。
            UITestStep(
                kind: "assert",
                label: "dock latched in session") {
                ctx, done in
                var out = UITestStepOutcome()
                out.assertions.append(UITestShared.a(
                    "session_focused",
                    ctx.state("editor.titleCapsule",
                              "focused") == "true",
                    "true",
                    ctx.state("editor.titleCapsule",
                              "focused") ?? "none"))
                ctx.waitState(
                    surface: "editor.view",
                    key: "dockCompact",
                    equals: "true",
                    timeoutMs: 3000) { ok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "dock_latched_compact",
                            ok, "true",
                            ctx.state("editor.view",
                                      "dockCompact")
                                ?? "none"))
                    ctx.surface("editor.titleCapsule")?
                        .actions["resign"]?(nil)
                    ctx.waitState(
                        surface: "editor.view",
                        key: "title",
                        equals: ctx.longTitle,
                        timeoutMs: 5000) { ok2, act in
                        out.assertions.append(
                            UITestShared.a(
                                "title_after_resign",
                                ok2, ctx.longTitle,
                                act ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 滚回顶：坞态回落竖排。
            UITestStep(
                kind: "invoke",
                label: "scroll back to top") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.surface("editor.scroll")?
                    .actions["to"]?(0)
                ctx.waitState(
                    surface: "editor.view",
                    key: "dockCompact",
                    equals: "false",
                    timeoutMs: 8000) { ok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "dock_back_vertical", ok,
                            "false",
                            ctx.state("editor.view",
                                      "dockCompact")
                                ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── EDT-07 落点断言：title_caret_assert ──
// 截断态以定点 atX 点按：预期标量在驱动侧以同
// 源量测（fieldFont + kern −0.2）+ 纯函数同式
// 算出，断言 Diag 施加行与字段回读 caretUTF16
// 双对账（算式/记号/施加三段各有断言）。

enum UITestScenarioCaret {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            UITestShared.setLongTruncatedStep(),
            UITestStep(
                kind: "invoke",
                label: "tap at boundary 5") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule"),
                      let f = cap.frameInWindow()
                else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                let full = ctx.longTitle
                let disp = scalarPrefix(full, 10)
                    + "…"
                let attrs: [NSAttributedString.Key:
                    Any] = [
                    .font: TitleTextField
                        .fieldFont(),
                    .kern: -0.2,
                ]
                var widths: [Double] = []
                var prefix = ""
                for s in disp.unicodeScalars {
                    prefix.unicodeScalars
                        .append(s)
                    widths.append(Double(
                        prefix.size(
                            withAttributes: attrs)
                            .width))
                }
                let rowW = Double(f.width) - 40
                let startX = (rowW
                    - (widths.last ?? 0)) / 2
                // 瞄准第 5 边界（前 5 标量右缘）。
                let tapX = startX + widths[4]
                let expected = TitleTapCaret
                    .caretScalarIndex(
                        fullScalarCount:
                            full.unicodeScalars
                                .count,
                        prefixWidths: widths,
                        tapX: tapX, rowW: rowW)
                ctx.store["expectedCaret"] =
                    expected
                out.assertions.append(UITestShared.a(
                    "aim_is_boundary_5",
                    expected == 5,
                    "5", "\(expected)"))
                cap.actions["tap"]?(tapX)
                ctx.waitDiag(
                    pattern: "EDIT title caret "
                        + "-> \(expected)",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(
                        UITestShared.a(
                            "caret_diag_applied",
                            !lines.isEmpty,
                            "EDIT title caret -> "
                                + "\(expected)",
                            lines.first?.text
                                ?? "none"))
                    let want16 = TitleTapCaret
                        .utf16Offset(
                            ofScalarIndex: expected,
                            in: Array(
                                full.unicodeScalars))
                    let got16 = ctx.state(
                        "editor.titleCapsule",
                        "caretUTF16") ?? "none"
                    out.assertions.append(
                        UITestShared.a(
                            "caret_readback_utf16",
                            got16 == "\(want16)",
                            "\(want16)", got16))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── EDT-08 提交/Esc：title_commit_escape ──
// Esc 还原草稿（会话起点快照）、resign 提交的
// trim 口径、空标题回退「无标题」三段。

enum UITestScenarioCommitEscape {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // Esc 段：改草稿 → escape → 标题未
            // 变、草稿回滚、焦点已辞。
            UITestStep(
                kind: "setText",
                label: "escape reverts draft") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                cap.setText?(ctx.shortTitle + "改")
                cap.actions["escape"]?(nil)
                out.assertions.append(UITestShared.a(
                    "title_unchanged",
                    ctx.state("editor.view",
                              "title")
                        == ctx.shortTitle,
                    ctx.shortTitle,
                    ctx.state("editor.view",
                              "title") ?? "none"))
                out.assertions.append(UITestShared.a(
                    "draft_reverted",
                    ctx.state("editor.titleCapsule",
                              "draftLen")
                        == "\(ctx.shortTitle.unicodeScalars.count)",
                    "\(ctx.shortTitle.unicodeScalars.count)",
                    ctx.state("editor.titleCapsule",
                              "draftLen") ?? "none"))
                out.assertions.append(UITestShared.a(
                    "focus_resigned",
                    ctx.state("editor.titleCapsule",
                              "focused") == "false",
                    "false",
                    ctx.state("editor.titleCapsule",
                              "focused") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // trim 段：两侧空白提交后落 trim 值。
            UITestStep(
                kind: "setText",
                label: "commit trims whitespace") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                cap.setText?("  " + ctx.shortTitle2
                    + "  ")
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.view",
                    key: "title",
                    equals: ctx.shortTitle2,
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(
                        UITestShared.a(
                            "title_trimmed", ok,
                            ctx.shortTitle2,
                            actual ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 空回退段：纯空白提交 → 「无标题」。
            UITestStep(
                kind: "setText",
                label: "empty falls back") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                cap.setText?("   ")
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.view",
                    key: "title",
                    equals: "无标题",
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(
                        UITestShared.a(
                            "title_fallback", ok,
                            "无标题",
                            actual ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── 标题居中设备量测：title_center_geometry ──
// （fix_title_center_short_text）四格：短标题
// 展示态 / 短标题编辑态 / 长标题截断对照 / 空
// 占位（编辑态清草稿、占位呈现者同体）。量测
// 经探针 title_geometry（字段帧 + 字形块两缘
// 的设备布局真读），断言只认落定（settled）
// 读数；短标题格带空转守卫（行宽 − 字形块宽
// ≥ 10，数值皆设备实读——格不具判别力时响
// 亮失败、不许空过）。占位格在编辑态量：占
// 位呈现者两态同体（applyFont 单点构造），
// 提交空草稿会落「无标题」回退串、呈现者随
// 之消失，故不清提交、以 escape 还原草稿收
// 口。占位墨迹无文本输入面可量，判读 = 字段
// 帧偏差 + 插入点偏差 + 段落样式锁（T24-11）
// 合成，grades 已钉。caret 环沿革：0.9.68
// （fix_title_caret_center）曾以占位格插入
// 点守中心（≤1.0）为期望并落字段覆盖强制
// 居中；用户 2026-11-28 18:28 裁定覆盖
// （fix_title_caret_start）：空占位时光标
// 插在占位字中间属怪异、正解为系统原行为
// 的占位块起始缘（开头位）——占位格量法
// 改以占位字形块为参照：插入点对块起始缘
// 偏差 ≤1.0。短编辑格另单独量真字选区插
// 入点——须骑在字形块内（块外偏差
// ≤1.0），与字形环分工（字形量块两缘、
// caret 量实际落点是否同环），此格不随
// 占位格改判。

enum UITestScenarioTitleCenter {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            setShortStep(),
            measureStep(cell: "shortDisplay",
                        glyph: true,
                        placeholderCaret: false),
            focusStep(),
            measureStep(cell: "shortEdit",
                        glyph: true,
                        placeholderCaret: false,
                        selCaret: true),
            resignStep(),
            UITestShared.setLongTruncatedStep(),
            measureStep(cell: "longTruncated",
                        glyph: false,
                        placeholderCaret: false),
            placeholderStep(),
            measureStep(cell: "placeholderEdit",
                        glyph: false,
                        placeholderCaret: true),
            escapeStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 短标题提交（3 标量「自检短」：带夹具标
    /// 记、宽 ≈41 < meta ≈68，格具判别力）。
    private static func setShortStep()
        -> UITestStep {
        UITestStep(
            kind: "setText",
            label: "set short title") { ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            cap.setText?("自检短")
            cap.actions["resign"]?(nil)
            ctx.waitState(
                surface: "editor.view",
                key: "title",
                equals: "自检短",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "short_committed", ok,
                        "自检短",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    private static func focusStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus title") { ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "focused",
                equals: "true",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "focused", ok, "true",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    private static func resignStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "resign title") { ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["resign"]?(nil)
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "focused",
                equals: "false",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "resigned", ok, "false",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 占位格预备：聚焦后清草稿（不提交），
    /// 草稿长 0 = 占位呈现者登场。
    private static func placeholderStep()
        -> UITestStep {
        UITestStep(
            kind: "setText",
            label: "clear draft for placeholder") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            cap.setText?("")
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "draftLen",
                equals: "0",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "draft_empty", ok, "0",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// escape 还原草稿（会话起点 = 已提交的长
    /// 标题）并辞焦，占位格无残留收口。
    private static func escapeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "escape restores draft") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["escape"]?(nil)
            let want = "\(ctx.longTitle.unicodeScalars.count)"
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "draftLen",
                equals: want,
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "draft_restored", ok, want,
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 量测一步：轮询探针至落定（settled），
    /// 偏差断言 + 判别力守卫；原始 payload 存
    /// ctx.store 供回读（键 titleCenter_<cell>）。
    private static func measureStep(
        cell: String, glyph: Bool,
        placeholderCaret: Bool,
        selCaret: Bool = false
    ) -> UITestStep {
        UITestStep(
            kind: "measure",
            label: "title geometry \(cell)") {
            ctx, done in
            var out = UITestStepOutcome()
            var payload: [String: Any]?
            ctx.poll(timeoutMs: 6000) {
                if case .success(let p) =
                    UITestProbes.run(
                        "title_geometry",
                        args: [:]),
                   (p["settled"] as? Bool) == true {
                    payload = p
                    return true
                }
                return false
            } done: { ok in
                guard ok, let p = payload else {
                    out.ok = false
                    out.note = "title_geometry "
                        + "unsettled/missing"
                    done(out)
                    return
                }
                ctx.store["titleCenter_" + cell] = p
                func num(_ k: String) -> Double? {
                    (p[k] as? NSNumber)?.doubleValue
                }
                func show(_ k: String) -> String {
                    num(k).map { "\($0)" }
                        ?? "missing"
                }
                out.assertions.append(
                    UITestShared.a(
                        "field_frame_centered",
                        (num("fieldCenterDev")
                            ?? 99) <= 0.5,
                        "≤0.5",
                        show("fieldCenterDev")))
                if glyph {
                    out.assertions.append(
                        UITestShared.a(
                            "glyph_centered",
                            (num("glyphCenterDev")
                                ?? 99) <= 1.0,
                            "≤1.0",
                            show("glyphCenterDev")))
                    out.assertions.append(
                        UITestShared.a(
                            "cell_discriminating",
                            (num("rowW") ?? 0)
                                - (num("glyphW")
                                    ?? 999) >= 10,
                            "rowW-glyphW ≥10",
                            "\((num("rowW") ?? 0) - (num("glyphW") ?? 999))"))
                }
                if placeholderCaret {
                    // 占位格量法（fix_title_
                    // caret_start 改判）：参照
                    // = 占位字形块起始缘，不再
                    // 以胶囊中心量光标——系统
                    // 原行为落块起始缘（开头
                    // 位）即期望态，偏差
                    // ≤1.0。块两缘由探针 p=
                    // 派生，caretX 为 caretRect
                    // 设备真读。派生基线修正
                    // （fix_bridge_verify_
                    // followups）：旧派生以占
                    // 位属性串 ph.size() 宽 +
                    // 文本矩形中心合成，与
                    // caret 的治理字体（字段
                    // 现行字体）不同基、类别
                    // 差一档恒偏 2.7（0.9.71
                    // 两跑同值）；现 p= 经
                    // TextKit 以字段现行字体
                    // 布局派生（TitleTextField
                    // 头注），判据不变；actual
                    // 附 pf/phf 两字体基读数
                    // 供复跑对照。
                    let cx = num("caretX") ?? -9999
                    let pl = num("placeholderL")
                        ?? 9999
                    out.assertions.append(
                        UITestShared.a(
                            "placeholder_caret_at_block_start",
                            abs(cx - pl) <= 1.0,
                            "|c-blockL| ≤1.0",
                            "c=\(cx) blockL="
                            + "\(pl) pf="
                            + show("fieldFontSize")
                            + " phf="
                            + show(
                                "placeholderFontSize")))
                }
                if selCaret {
                    // 真字 caret 单独量：选区起
                    // 点插入点须落在字形块区间
                    // 内（块外距离 ≤1.0）——字
                    // 形环证块居中、本断言证实
                    // 际落点骑同一块（防 caret
                    // 脱环贴字段缘/占位缘）。
                    let sx = num("selectionCaretX")
                        ?? -9999
                    let gl = num("glyphL") ?? 0
                    let gr = num("glyphR") ?? 0
                    let outside = max(gl - sx,
                                      sx - gr)
                    out.assertions.append(
                        UITestShared.a(
                            "edit_caret_on_glyph_block",
                            outside <= 1.0,
                            "outside ≤1.0",
                            "s=\(sx) block="
                            + "\(gl)..\(gr)"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── EDT-09 完成胶囊：done_capsule_cycle ──
// 触发/行序以现行机制为准（fix_donecapsule_
// retract 后）：kbVisible 唯一写点 = 键盘通知
// （Diag `EDIT kb visible=`），展开派生自该位。
// 两轮循环各断：升起序（kb=1 → expand）与点勾
// 三行序（donecapsule done → kb=0 → collapse），
// 第二轮防闩锁假绿。

enum UITestScenarioDoneCapsule {

    /// 一轮的升起步：点胶囊置焦 → 等 kb=1 与
    /// expand 两行 + expanded 态。
    static func raiseStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus raises capsule") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            ctx.waitDiag(
                pattern: "EDIT kb visible=1",
                timeoutMs: 8000) { kb in
                out.assertions.append(UITestShared.a(
                    "kb_visible_1", !kb.isEmpty,
                    "EDIT kb visible=1 x1",
                    kb.first?.text ?? "none"))
                ctx.waitDiag(
                    pattern: "EDIT donecapsule "
                        + "expand",
                    timeoutMs: 5000) { ex in
                    out.assertions.append(
                        UITestShared.a(
                            "capsule_expand_logged",
                            !ex.isEmpty,
                            "EDIT donecapsule "
                                + "expand x1",
                            ex.first?.text
                                ?? "none"))
                    ctx.waitState(
                        surface:
                            "editor.doneCapsule",
                        key: "expanded",
                        equals: "true",
                        timeoutMs: 5000) { ok, act in
                        out.assertions.append(
                            UITestShared.a(
                                "capsule_expanded",
                                ok, "true",
                                act ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 一轮的点勾步：done 动作 → 三行齐且序为
    /// done < kb=0 < collapse，expanded 回落。
    static func doneStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "done retracts capsule") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let dc = ctx.surface(
                "editor.doneCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.doneCapsule"
                done(out)
                return
            }
            dc.actions["done"]?(nil)
            var dLine: DiagEntry?
            var kLine: DiagEntry?
            var cLine: DiagEntry?
            ctx.poll(timeoutMs: 8000) {
                let w = ctx.windowEntries()
                dLine = w.first {
                    $0.text.contains(
                        "EDIT donecapsule done")
                }
                kLine = w.first {
                    $0.text.contains(
                        "EDIT kb visible=0")
                }
                cLine = w.first {
                    $0.text.contains(
                        "EDIT donecapsule "
                        + "collapse")
                }
                return dLine != nil && kLine != nil
                    && cLine != nil
            } done: { _ in
                out.assertions.append(UITestShared.a(
                    "done_logged", dLine != nil,
                    "EDIT donecapsule done x1",
                    dLine?.text ?? "none"))
                out.assertions.append(UITestShared.a(
                    "kb_visible_0", kLine != nil,
                    "EDIT kb visible=0 x1",
                    kLine?.text ?? "none"))
                out.assertions.append(UITestShared.a(
                    "collapse_logged",
                    cLine != nil,
                    "EDIT donecapsule collapse x1",
                    cLine?.text ?? "none"))
                if let d = dLine, let k = kLine,
                   let c = cLine {
                    out.assertions.append(
                        UITestShared.a(
                            "triple_ordered",
                            d.ts <= k.ts
                                && k.ts <= c.ts,
                            "done <= kb0 "
                                + "<= collapse",
                            "done=\(d.ts) "
                                + "kb0=\(k.ts) "
                                + "collapse="
                                + "\(c.ts)"))
                }
                ctx.waitState(
                    surface: "editor.doneCapsule",
                    key: "expanded",
                    equals: "false",
                    timeoutMs: 5000) { ok, act in
                    out.assertions.append(
                        UITestShared.a(
                            "capsule_retracted",
                            ok, "false",
                            act ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            raiseStep(),
            doneStep(),
            raiseStep(),
            doneStep(),
            UITestShared.closeStep(),
        ]
    }
}

// ── EDT-21 公式渲染链：math_render_roundtrip ──
// 0.9.87 装机实报「点完成按钮后完全没有任何
// 渲染效果」，而编辑→预览→公式出图全链零记
// 行、零场景（fix_math_render_chain 定界）。
// 对照步先在未编辑态读五段的行分支与公式态
// （判别一：非聚焦块内的行内公式是否渲染；
// 判别二：块级式 store 路对照），其后
// Done/回车/斜杠三路各驱一段走完编辑→预览
// 迁移，以迁移行序（donecapsule done → md
// leave → md branch preview）+ 公式终态
// （peek 面）+ 成像记行收官。驱动经具名入
// 口与手势/回车/面板同体（beginMdEdit /
// finishEditing / splitBlock / slashApply-
// Selected），触摸投递与键盘呈现不在证据
// 面（见目录 grades）。
// fix_math_display_link 改序与升格：0.9.88
// 真机实报斜杠路整行空白、且第 2 步一红整
// 场中止使三路从未被收官门跑到——斜杠路
// （用户实报路径）升第一优先，三路与对照步
// 各自独立门禁（continueOnFailure、各自按
// 文本定位夹具块、单路失败不掩后续路），判
// 读加呈现末环 display 键（图已入串上屏）
// 与 MD build 构建行，末尾加重进格（关编
// 辑器重开、冷挂载同判）。
// fix_math_capture_device 三修：① 斜杠选单
// 改按身份（selectSlashIdentity 走面板
// moveSel 步进直读 selAct）——查询 "inline"
// 命中七令、行序按标题拼音排定（代码 d <
// 高亮 g < … < 行内公式 x），mathInline 恒
// 非首行，旧步等 selAct 自落 mathInline 而
// 选择从不移动、0.9.90 真机三跑恒落 code
// （位置假设定罪，源码+语言包+真机 actual
// 三方一致）；② 对照步拆两步（行内组 / 其
// 余组），单步失败面收窄；③ 时间账随成像链
// 改判（见 mathSettleMs 注）。
// fix_roundtrip_adjudicate_0992 两修
// （0.9.92 装机判读步 2/4 红）：① 计数窗
// 口改锚动作时刻（ctx.markAction /
// actionEntries，runner 每步清锚）——
// doneOrder 与斜杠路末尾记行采样改读动作
// 窗（动作前同名旧行不入计数）；斜杠路在
// doneOrder 后补 branch 状态落定等待，
// settle 链逐级锚在上一级完成点；对照步
// 二的斜杠已转段三键改合并落定（单预算、
// 逐键记名、期望不变）。② 自动闭合格
// nt_code 的 caret 与 wants 差一位（格表
// 自相矛盾、产品按规格执行无误），caret
// 改 5 对齐意图，详见格旁注。

enum UITestScenarioMathRender {

    /// math/display 等待口径（成像链常数推
    /// 导，非拍脑袋；refactor_math_jsc_svg
    /// E17 改判）：单作业 = JSC convert（语
    /// 料 max 22.8ms，V8 口径）+ 原生栅格
    /// （子集路径、毫秒级）+ 首作业 init
    /// （资产解析，device unknown），串行队
    /// 列同场至多 3 作业在途 → 初值 3000ms
    /// 覆盖健康全域（门六装机实测后回填收
    /// 口）；链看门狗仍 6s（渲染队列阻塞时
    /// 到点强制失败终态——该模式下 ready 永
    /// 不至、等待越 6s 无据）。
    static let mathSettleMs = 3000
    /// branch 等待口径：纯状态迁移、无捕获
    /// 参与，落定以毫秒计，4s 为宽余量。
    static let branchSettleMs = 4000

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func rowEntry(_ blockId: String)
        -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: blockId)
    }

    static func rowState(_ blockId: String,
                         _ key: String) -> String? {
        rowEntry(blockId)?.state[key]?()
    }

    /// 行面状态等待（连续两轮同值才算落定，
    /// 与 UITestRunContext.waitState 同口径；
    /// ctx.waitState 只寻 instance "-"，块行
    /// 面按实例注册、故在此直读注册表）。
    static func waitRow(
        _ ctx: UITestRunContext, _ blockId: String,
        _ key: String, _ equals: String,
        timeoutMs: Int = 8000,
        done: @escaping (Bool, String?) -> Void) {
        var streak = 0
        var last: String?
        ctx.poll(timeoutMs: timeoutMs) {
            last = rowState(blockId, key)
            if last == equals {
                streak += 1
            } else {
                streak = 0
            }
            return streak >= 2
        } done: { ok in done(ok, last) }
    }

    /// 迁移三行序断言（Done/斜杠两路共用）：
    /// 动作窗内 donecapsule done / md leave /
    /// md branch preview 三行齐且时序递增。
    /// 计数窗锚在 done 按下时刻（两路按下前
    /// markAction，fix_roundtrip_adjudicate_
    /// 0992）——动作前的同名旧行不入计数。
    /// 三行由 done/回车动作同步发出、5s 纯余
    /// 量（时间账见 mathSettleMs 注）。
    static func doneOrder(
        _ ctx: UITestRunContext, _ blockId: String,
        _ prefix: String,
        done: @escaping ([UITestAssertion]) -> Void) {
        var dLine: DiagEntry?
        var lLine: DiagEntry?
        var bLine: DiagEntry?
        ctx.poll(timeoutMs: 5000) {
            let w = ctx.actionEntries()
            dLine = w.first {
                $0.text.contains(
                    "EDIT donecapsule done")
            }
            lLine = w.first {
                $0.text.contains(
                    "EDIT md leave \(blockId)")
            }
            bLine = w.first {
                $0.text.contains(
                    "EDIT md branch \(blockId) preview")
            }
            return dLine != nil && lLine != nil
                && bLine != nil
        } done: { _ in
            var asserts: [UITestAssertion] = []
            asserts.append(a(
                "\(prefix)_done_logged", dLine != nil,
                "EDIT donecapsule done x1",
                dLine?.text ?? "none"))
            asserts.append(a(
                "\(prefix)_leave_logged", lLine != nil,
                "EDIT md leave x1",
                lLine?.text ?? "none"))
            asserts.append(a(
                "\(prefix)_branch_logged", bLine != nil,
                "EDIT md branch preview x1",
                bLine?.text ?? "none"))
            if let d = dLine, let l = lLine,
               let b = bLine {
                asserts.append(a(
                    "\(prefix)_triple_ordered",
                    d.ts <= l.ts && l.ts <= b.ts,
                    "done <= leave <= branch",
                    "done=\(d.ts) leave=\(l.ts) "
                        + "branch=\(b.ts)"))
            }
            done(asserts)
        }
    }

    /// 独立门禁包装：本场景各实步失败不掩后
    /// 续路（runner 以首败步收 step_failed）。
    static func gated(_ step: UITestStep)
        -> UITestStep {
        var s = step
        s.continueOnFailure = true
        return s
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            gated(slashStep()),
            gated(controlStep()),
            gated(controlRestStep()),
            gated(doneStep()),
            gated(enterStep()),
            gated(autocloseStep()),
            gated(reentryStep()),
            UITestShared.closeStep(),
        ]
    }

    /// 对照检查串行跑（两对照步共用）：等待口
    /// 径按检查键分档——math/display 走成像链
    /// 推导的 mathSettleMs、branch 走
    /// branchSettleMs（时间账见 mathSettleMs
    /// 注）。
    static func runControlChecks(
        _ ctx: UITestRunContext,
        _ checks: [(String, String, String,
                     String)],
        _ out0: UITestStepOutcome,
        _ done: @escaping (UITestStepOutcome)
            -> Void) {
        var out = out0
        func run(_ i: Int) {
            if i >= checks.count {
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
                return
            }
            let c = checks[i]
            let t = (c.2 == "math"
                     || c.2 == "display")
                ? mathSettleMs : branchSettleMs
            waitRow(ctx, c.1, c.2, c.3,
                    timeoutMs: t) { ok, act in
                out.assertions.append(a(
                    c.0, ok, c.3, act ?? "none"))
                run(i + 1)
            }
        }
        run(0)
    }

    /// 对照步二的斜杠已转段三键合并落定
    /// （fix_roundtrip_adjudicate_0992）：三
    /// 键同属斜杠路一个动作的终态——旧形经
    /// runControlChecks 逐键串行各起一条新墙
    /// 钟保险丝（4000+3000+3000），前步动作
    /// 未落定会被误读成本步逐项独立失败，且
    /// 先烧完的键在其余键等待期内落定也无人
    /// 再读（0.9.92 真机步 4 即此形：branch/
    /// math 保险丝先后烧尽、ready 落定迟数百
    /// 毫秒无人收）。合并口径：三键在同一轮
    /// 询内各连续两轮成立才算落定（与
    /// waitRow 同落定判据），预算 = 一个动
    /// 作的链推导总量（branchSettleMs +
    /// mathSettleMs）；断言仍逐键记名、期望
    /// 逐字不变——终态缺失照红。
    static func runSlashPlainChecks(
        _ ctx: UITestRunContext, _ pid: String,
        _ out0: UITestStepOutcome,
        _ done: @escaping (UITestStepOutcome)
            -> Void) {
        var out = out0
        let keys = ["branch", "math", "display"]
        let wants = ["preview", "x=ready",
                     "attach:1"]
        let names = ["slash_plain_branch",
                     "slash_plain_math",
                     "slash_plain_display"]
        var streaks = [0, 0, 0]
        var lasts: [String?] = [nil, nil, nil]
        ctx.poll(timeoutMs: branchSettleMs
                    + mathSettleMs) {
            for i in 0..<3 {
                lasts[i] = rowState(pid, keys[i])
                if lasts[i] == wants[i] {
                    streaks[i] += 1
                } else {
                    streaks[i] = 0
                }
            }
            return streaks.allSatisfy { $0 >= 2 }
        } done: { _ in
            for i in 0..<3 {
                out.assertions.append(a(
                    names[i], streaks[i] >= 2,
                    wants[i], lasts[i] ?? "none"))
            }
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    /// 对照步一（判别一）：未编辑态行内两段的
    /// 分支与公式终态——单式/混排须 preview +
    /// ready + display attach:1。
    /// 对照步拆分（fix_math_capture_device）：
    /// 原对照步 13 项检查同一步、失败面与时
    /// 间账皆过宽——行内组（本步）与块级/其
    /// 余组（controlRestStep）各成一步、独立
    /// 门禁。
    static func controlStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "control: unfocused branch + "
                + "math states") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            func find(_ t: String) -> BlockState? {
                ed.blocks.first {
                    $0.type == "paragraph"
                        && $0.text == t
                }
            }
            guard let q = find("$q$"),
                  let mix = find(
                    "自检混排 前文 $E=mc^2$ 后文")
            else {
                out.ok = false
                out.note = "fixture blocks missing"
                done(out)
                return
            }
            ctx.store["mr.q"] = q.id
            ctx.store["mr.mix"] = mix.id
            // display 键 = 呈现末环（图已入串上
            // 屏），与 math 的 store 态成对判读。
            let checks: [(String, String, String,
                           String)] = [
                ("q_branch", q.id, "branch",
                 "preview"),
                ("q_math", q.id, "math", "q=ready"),
                ("q_display", q.id, "display",
                 "attach:1"),
                ("mix_branch", mix.id, "branch",
                 "preview"),
                ("mix_math", mix.id, "math",
                 "E=mc^2=ready"),
                ("mix_display", mix.id, "display",
                 "attach:1"),
            ]
            runControlChecks(ctx, checks, out, done)
        }
    }

    /// 对照步二（判别二）：块级式 preview +
    /// display、非公式 MD preview + 无公式、
    /// 纯文本 source（或斜杠路已转公式段时的
    /// 未编辑态呈现三键）。
    static func controlRestStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "control rest: display block "
                + "+ plain states") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            func find(_ t: String) -> BlockState? {
                ed.blocks.first {
                    $0.type == "paragraph"
                        && $0.text == t
                }
            }
            guard let disp = find(
                    "$$\n\\frac{a}{b}\n$$"),
                  let md = find(
                    "**自检粗体** 与 ==自检高亮==")
            else {
                out.ok = false
                out.note = "fixture blocks missing"
                done(out)
                return
            }
            // 块级 tex 键口径（fix_math_display_
            // link 裁定）：产品全链（core 解析 →
            // 行面 state）保留原始换行、cacheKey
            // 单源无分叉，期望按原文构造——此前
            // 期望手工去换行致本步假红、整场中止。
            // 块级终态期望改判（refactor_math_
            // jsc_svg E16）：块级入 store 后行面
            // math 键改读 peek 三态，期望 =ready
            // （旧 =display 恒记形态退役）。
            var checks: [(String, String, String,
                           String)] = [
                ("disp_branch", disp.id, "branch",
                 "preview"),
                ("disp_math", disp.id, "math",
                 "\n\\frac{a}{b}\n=ready"),
                ("md_branch", md.id, "branch",
                 "preview"),
                ("md_math", md.id, "math", "-"),
            ]
            var slashPid: String? = nil
            if let plain = find("自检普通段落") {
                ctx.store["mr.plain"] = plain.id
                checks.append(
                    ("plain_branch", plain.id,
                     "branch", "source"))
            } else if let pid = ctx.store["mr.plain"]
                        as? String {
                // 斜杠路已先行（新序第一）：纯文
                // 本段已被转为 $x$ 公式段，对照面
                // 改判其未编辑态呈现三键——三键
                // 同属斜杠路一个动作的终态，改走
                // 合并落定（runSlashPlainChecks），
                // 不逐键各起新墙钟保险丝。
                slashPid = pid
            }
            if let slashPid {
                runControlChecks(ctx, checks, out) {
                    out2 in
                    runSlashPlainChecks(
                        ctx, slashPid, out2, done)
                }
            } else {
                runControlChecks(ctx, checks, out, done)
            }
        }
    }

    /// Done 路（第一优先，用户实报跳）：$q$
    /// 段经 beginMdEdit 入编辑 → 完成胶囊
    /// done（finishEditing 本体）→ 迁移三行
    /// 序 + 回预览 + 公式 ready。
    static func doneStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "done path: $q$ re-renders") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let qblock = ed.blocks.first(
                    where: {
                        $0.type == "paragraph"
                            && $0.text == "$q$"
                    }) ?? (ctx.store["mr.q"] as? String)
                        .flatMap({ id in
                            ed.blocks.first {
                                $0.id == id
                            }
                        }),
                  let row = rowEntry(qblock.id) else {
                out.ok = false
                out.note = "q row missing"
                done(out)
                return
            }
            let qid = qblock.id
            row.actions["beginMdEdit"]?(nil)
            waitRow(ctx, qid, "branch", "editing",
                    timeoutMs: branchSettleMs) {
                ok, act in
                out.assertions.append(a(
                    "q_editing", ok, "editing",
                    act ?? "none"))
                guard let dc = ctx.surface(
                    "editor.doneCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.doneCapsule"
                    done(out)
                    return
                }
                ctx.markAction()
                dc.actions["done"]?(nil)
                doneOrder(ctx, qid, "done") {
                    asserts in
                    out.assertions.append(
                        contentsOf: asserts)
                    waitRow(ctx, qid, "branch",
                            "preview",
                            timeoutMs: branchSettleMs) {
                        ok2, act2 in
                        out.assertions.append(a(
                            "q_preview", ok2,
                            "preview", act2 ?? "none"))
                        waitRow(ctx, qid, "math",
                                "q=ready",
                                timeoutMs: mathSettleMs) {
                            ok3, act3 in
                            out.assertions.append(a(
                                "q_math_ready", ok3,
                                "q=ready",
                                act3 ?? "none"))
                            waitRow(ctx, qid,
                                    "display",
                                    "attach:1",
                                    timeoutMs:
                                        mathSettleMs) {
                                ok4, act4 in
                                out.assertions.append(a(
                                    "q_display_attach",
                                    ok4, "attach:1",
                                    act4 ?? "none"))
                                out.ok = out.assertions
                                    .allSatisfy { $0.pass }
                                done(out)
                            }
                        }
                    }
                }
            }
        }
    }

    /// 回车路：混排段入编辑 → splitBlock 漏斗
    /// （shouldChangeTextIn 回车同体、全文为
    /// before）→ 新块认领 ok=1 且首试即中
    /// （入窗驱动交付口径）→ 源段回预览 +
    /// 公式 ready。
    static func enterStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "enter path: split keeps "
                + "render") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let block = ed.blocks.first(
                    where: {
                        $0.type == "paragraph"
                            && $0.text
                                == "自检混排 前文 $E=mc^2$ 后文"
                    }) ?? (ctx.store["mr.mix"] as? String)
                        .flatMap({ id in
                            ed.blocks.first {
                                $0.id == id
                            }
                        }),
                  let row = rowEntry(block.id) else {
                out.ok = false
                out.note = "mix row/block missing"
                done(out)
                return
            }
            let mid = block.id
            row.actions["beginMdEdit"]?(nil)
            waitRow(ctx, mid, "branch", "editing",
                    timeoutMs: branchSettleMs) {
                ok, act in
                out.assertions.append(a(
                    "mix_editing", ok, "editing",
                    act ?? "none"))
                let base = Marks.baseFont(for: block)
                let before = Marks.withRhythm(
                    Marks.attributed(
                        runs: block.runs, base: base,
                        baseColor: BlockTextView
                            .baseColorUI(for: block)),
                    block: block)
                ed.splitBlock(
                    block, before: before,
                    after: NSAttributedString(
                        string: ""))
                guard let idx = ed.blocks
                        .firstIndex(
                            where: { $0.id == mid }),
                      idx + 1 < ed.blocks.count
                else {
                    out.ok = false
                    out.note = "split made no block"
                    done(out)
                    return
                }
                let newId = ed.blocks[idx + 1].id
                ctx.waitDiag(
                    pattern: "EDIT focus claim "
                        + "\(newId) ok=1",
                    timeoutMs: 6000) { lines in
                    out.assertions.append(a(
                        "claim_ok", !lines.isEmpty,
                        "EDIT focus claim ok=1 x1",
                        lines.first?.text ?? "none"))
                    if let l = lines.first {
                        out.assertions.append(a(
                            "claim_first_try",
                            l.text.contains("try=1"),
                            "try=1（入窗驱动交付）",
                            l.text))
                    }
                    waitRow(ctx, mid, "branch",
                            "preview",
                            timeoutMs: branchSettleMs) {
                        ok2, act2 in
                        out.assertions.append(a(
                            "mix_preview", ok2,
                            "preview", act2 ?? "none"))
                        waitRow(ctx, mid, "math",
                                "E=mc^2=ready",
                                timeoutMs: mathSettleMs) {
                            ok3, act3 in
                            out.assertions.append(a(
                                "mix_math_ready", ok3,
                                "E=mc^2=ready",
                                act3 ?? "none"))
                            waitRow(ctx, mid,
                                    "display",
                                    "attach:1",
                                    timeoutMs:
                                        mathSettleMs) {
                                ok4, act4 in
                                out.assertions.append(a(
                                    "mix_display_attach",
                                    ok4, "attach:1",
                                    act4 ?? "none"))
                                out.ok = out.assertions
                                    .allSatisfy { $0.pass }
                                done(out)
                            }
                        }
                    }
                }
            }
        }
    }

    /// 斜杠选单按身份选中（fix_math_capture_
    /// device）：查询 "inline" 命中七令
    /// （inline_ 家族），行序按标题 locale-
    /// Compare zh-Hans-CN 排定——代码（dài）
    /// < 高亮（gāo）< 加粗（jiā）< 链接
    /// （liàn）< 删除线（shān）< 斜体（xié）
    /// < 行内公式（xíng），mathInline 恒末
    /// 行、slashSel 恒起 0——旧步等 selAct 自
    /// 落 mathInline、选择从不移动，三跑真机
    /// 恒落 code（位置假设定罪：源码行序 +
    /// 语言包标题 + 真机 actual 三方一致）。
    /// 改走面板自有 moveSel 具名入口逐行步
    /// 进、每步直读 selAct 直至身份命中（步
    /// 数以面板 count 为界），与键盘导航同
    /// 体、零位置假设。
    static func selectSlashIdentity(
        _ ctx: UITestRunContext,
        done: @escaping (Bool, String?) -> Void) {
        guard let panel = ctx.surface(
            "editor.slashPanel") else {
            done(false, nil)
            return
        }
        let count = Int(panel.state["count"]?()
            ?? "") ?? 0
        var walked = 0
        func step() {
            let act = panel.state["selAct"]?()
            if act == "mathInline" {
                done(true, act)
                return
            }
            if walked >= max(count, 1) {
                done(false, act)
                return
            }
            walked += 1
            panel.actions["moveSel"]?(1)
            ctx.poll(timeoutMs: 1500) {
                panel.state["selAct"]?() != act
            } done: { _ in step() }
        }
        step()
    }

    /// 自动闭合格（feat_delim_autoclose）：
    /// 七格逐格入编辑 → 以指定光标位经
    /// splitBlock 漏斗回车（shouldChangeTextIn
    /// 同体）→ 判两块文本（补闭/重开逐字）+
    /// Diag 裁定行（kind / skip reason）+ 正
    /// 格首块回预览与公式终态。格表与分析器本
    /// 地用例表（25 格）同源场景子集。
    static func autocloseStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "autoclose: enter inside "
                + "delimiters") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            struct Cell {
                let name: String
                let text: String
                let caret: Int
                let wantBefore: String
                let wantAfter: String
                let diag: String
                let math: String?
                let display: Bool
            }
            let cells: [Cell] = [
                Cell(name: "ac_inline_pair",
                     text: "$x+y$", caret: 2,
                     wantBefore: "$x$",
                     wantAfter: "$+y$",
                     diag: "kind=pair",
                     math: "x=ready", display: true),
                Cell(name: "ac_display_pair",
                     text: "$$a+b$$", caret: 3,
                     wantBefore: "$$a$$",
                     wantAfter: "$$+b$$",
                     diag: "kind=pair",
                     math: "a=ready", display: false),
                Cell(name: "ac_inline_open",
                     text: "$x+y", caret: 2,
                     wantBefore: "$x$",
                     wantAfter: "$+y$",
                     diag: "kind=open",
                     math: "x=ready", display: true),
                Cell(name: "ac_display_open",
                     text: "$$a+b", caret: 3,
                     wantBefore: "$$a$$",
                     wantAfter: "$$+b$$",
                     diag: "kind=open",
                     math: "a=ready", display: false),
                Cell(name: "nt_outside",
                     text: "价 $a$ 后", caret: 7,
                     wantBefore: "价 $a$ 后",
                     wantAfter: "",
                     diag: "skip reason=outside",
                     math: nil, display: false),
                // nt_code 光标口径裁定
                // （fix_roundtrip_adjudicate_
                // 0992）：caret = 切分标量偏移、
                // 与 wants 同口径——旧值 4（内
                // 容 a 之前）与 wants（a 之后）
                // 差一位、格表自相矛盾；产品按
                // caret=4 基线切分逐字合规（真
                // 机 actual 码 `$ / a$` 尾即其
                // 证、分析器本地复现同值），改
                // 5 对齐本格意图（代码段内、内
                // 容 a 之后、skip reason=code）。
                Cell(name: "nt_code",
                     text: "码 `$a$` 尾", caret: 5,
                     wantBefore: "码 `$a",
                     wantAfter: "$` 尾",
                     diag: "skip reason=code",
                     math: nil, display: false),
                Cell(name: "nt_gate",
                     text: "$a b$", caret: 2,
                     wantBefore: "$a",
                     wantAfter: " b$",
                     diag: "skip reason=gate",
                     math: nil, display: false),
            ]
            func runCell(_ i: Int) {
                if i >= cells.count {
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                    return
                }
                let cell = cells[i]
                guard let block = ed.blocks.first(
                        where: {
                            $0.type == "paragraph"
                                && $0.text == cell.text
                        }),
                      let row = rowEntry(block.id)
                else {
                    out.ok = false
                    out.note = "autoclose block "
                        + "missing: \(cell.name)"
                    done(out)
                    return
                }
                let bid = block.id
                row.actions["beginMdEdit"]?(nil)
                waitRow(ctx, bid, "branch",
                        "editing") { ok, act in
                    out.assertions.append(a(
                        "\(cell.name)_editing", ok,
                        "editing", act ?? "none"))
                    let chars = Array(cell.text)
                    let before = NSAttributedString(
                        string: String(
                            chars[0..<cell.caret]))
                    let after = NSAttributedString(
                        string: String(
                            chars[cell.caret...]))
                    ed.splitBlock(
                        block, before: before,
                        after: after)
                    guard let idx = ed.blocks
                            .firstIndex(
                                where: { $0.id == bid }),
                          idx + 1 < ed.blocks.count
                    else {
                        out.ok = false
                        out.note = "autoclose split "
                            + "made no block: "
                            + cell.name
                        done(out)
                        return
                    }
                    let b1 = ed.blocks[idx]
                    let b2 = ed.blocks[idx + 1]
                    out.assertions.append(a(
                        "\(cell.name)_before_text",
                        b1.text == cell.wantBefore,
                        cell.wantBefore, b1.text))
                    out.assertions.append(a(
                        "\(cell.name)_after_text",
                        b2.text == cell.wantAfter,
                        cell.wantAfter, b2.text))
                    ctx.waitDiag(
                        pattern: "EDIT delim "
                            + "autoclose \(bid) "
                            + cell.diag,
                        timeoutMs: 5000) { lines in
                        out.assertions.append(a(
                            "\(cell.name)_diag",
                            !lines.isEmpty,
                            "EDIT delim autoclose "
                                + cell.diag + " x1",
                            lines.first?.text
                                ?? "none"))
                        guard let math = cell.math
                        else {
                            runCell(i + 1)
                            return
                        }
                        waitRow(ctx, bid, "branch",
                                "preview") {
                            ok2, act2 in
                            out.assertions.append(a(
                                "\(cell.name)_preview",
                                ok2, "preview",
                                act2 ?? "none"))
                            waitRow(ctx, bid, "math",
                                    math) {
                                ok3, act3 in
                                out.assertions.append(a(
                                    "\(cell.name)_math",
                                    ok3, math,
                                    act3 ?? "none"))
                                if cell.display {
                                    waitRow(ctx, bid,
                                            "display",
                                            "attach:1") {
                                        ok4, act4 in
                                        out.assertions
                                            .append(a(
                                            "\(cell.name)"
                                                + "_display",
                                            ok4,
                                            "attach:1",
                                            act4
                                                ?? "none"))
                                        runCell(i + 1)
                                    }
                                } else {
                                    runCell(i + 1)
                                }
                            }
                        }
                    }
                }
            }
            runCell(0)
        }
    }

    /// 斜杠路（第一优先，用户实报路径）：纯
    /// 文本段（自按文本定位）入编辑 → 喂
    /// "/inline" 按身份选中 mathInline（见
    /// selectSlashIdentity）→ apply-
    /// Selected 插入 $x$ 占位 → Done → 迁移
    /// 三行序 + 公式 ready + 呈现末环
    /// display attach:1 + 本路首渲记行（queued
    /// / ready / attach 换入 / MD build 构建
    /// 行）与 ready ≤ attach 时序；tex=x 与夹
    /// 具其余段错开、记行必为本路首发。
    static func slashStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "slash path: mathInline "
                + "renders after done") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let block = ed.blocks.first(
                    where: {
                        $0.type == "paragraph"
                            && $0.text == "自检普通段落"
                    }),
                  let row = rowEntry(block.id) else {
                out.ok = false
                out.note = "plain row/block missing"
                done(out)
                return
            }
            let pid = block.id
            ctx.store["mr.plain"] = pid
            // 冷态前提密封（fix_adjudicate_
            // 0993_cells 格一）：本步末尾的
            // x_queued/x_ready/x_attach 三断言
            // 锁的是成像链事件（入队→收口→换
            // 入），而 store 记行每键每进程恰
            // 一次——同进程此前任一渲染已令
            // 'x' 暖缓存时 done 后构建直中、
            // 三事件永不发生（终态行面断言仍
            // 绿、产品无罪，0.9.93 装机实证）。
            // 步首摘 'x' 全部落定条目，本步的
            // 链事件由本步动作必然重新产生，
            // 暖/冷两态下断言口径恒等。
            MathImageStore.shared
                .evictAllForTex("x")
            row.actions["beginMdEdit"]?(nil)
            waitRow(ctx, pid, "branch", "editing",
                    timeoutMs: branchSettleMs) {
                ok, act in
                out.assertions.append(a(
                    "plain_editing", ok, "editing",
                    act ?? "none"))
                UITestShared.feedBlockText(
                    ed, block, "/")
                ctx.waitDiag(
                    pattern: "SLASH open",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "slash_open", !lines.isEmpty,
                        "SLASH open x1",
                        lines.first?.text ?? "none"))
                    UITestShared.feedBlockText(
                        ed, block, "/inline")
                    selectSlashIdentity(ctx) {
                        ok2, act2 in
                        out.assertions.append(a(
                            "slash_sel_mathinline",
                            ok2, "mathInline",
                            act2 ?? "none"))
                        ed.slashApplySelected()
                        out.assertions.append(a(
                            "text_is_placeholder",
                            block.text == "$x$",
                            "$x$", block.text))
                        guard let dc = ctx.surface(
                            "editor.doneCapsule")
                        else {
                            out.ok = false
                            out.note =
                                "surface_missing: "
                                + "editor.doneCapsule"
                            done(out)
                            return
                        }
                        ctx.markAction()
                        dc.actions["done"]?(nil)
                        doneOrder(ctx, pid, "slash") {
                            asserts in
                            out.assertions.append(
                                contentsOf: asserts)
                            // settle 链逐级锚在上一级
                            // 完成点（fix_roundtrip_
                            // adjudicate_0992）：迁移
                            // 状态先落定，公式请求只
                            // 在预览分支成立后才可能
                            // 发起——旧形跳过状态级直
                            // 等 math，采样点与迁移落
                            // 定点脱钩。
                            waitRow(ctx, pid, "branch",
                                    "preview",
                                    timeoutMs:
                                        branchSettleMs) {
                                okB, actB in
                                out.assertions.append(a(
                                    "slash_branch_state",
                                    okB, "preview",
                                    actB ?? "none"))
                                waitRow(ctx, pid, "math",
                                        "x=ready",
                                        timeoutMs:
                                            mathSettleMs) {
                                    ok3, act3 in
                                    out.assertions.append(a(
                                        "x_math_ready", ok3,
                                        "x=ready",
                                        act3 ?? "none"))
                                    waitRow(ctx, pid,
                                            "display",
                                            "attach:1",
                                            timeoutMs:
                                                mathSettleMs) {
                                        ok4, act4 in
                                        out.assertions.append(a(
                                            "x_display_attach",
                                            ok4, "attach:1",
                                            act4 ?? "none"))
                                        let w = ctx
                                            .actionEntries()
                                        let queued = w.filter {
                                            $0.text.contains(
                                                "MATH inline "
                                                + "queued 'x'")
                                        }
                                        let ready = w.filter {
                                            $0.text.contains(
                                                "MATH inline "
                                                + "ready 'x'")
                                        }
                                        let attach = w.filter {
                                            $0.text.contains(
                                                "MD textgroup "
                                                + "attach 0->1")
                                        }
                                        out.assertions.append(a(
                                            "x_queued_logged",
                                            !queued.isEmpty,
                                            "MATH inline "
                                                + "queued 'x' x1",
                                            queued.first?.text
                                                ?? "none"))
                                        out.assertions.append(a(
                                            "x_ready_logged",
                                            !ready.isEmpty,
                                            "MATH inline "
                                                + "ready 'x' x1",
                                            ready.first?.text
                                                ?? "none"))
                                        out.assertions.append(a(
                                            "x_attach_logged",
                                            !attach.isEmpty,
                                            "MD textgroup "
                                                + "attach 0->1 x1",
                                            attach.first?.text
                                                ?? "none"))
                                        if let r = ready.first,
                                           let at = attach.first {
                                            out.assertions.append(a(
                                                "x_ready_before_attach",
                                                r.ts <= at.ts,
                                                "ready <= attach",
                                                "ready=\(r.ts) "
                                                    + "attach="
                                                    + "\(at.ts)"))
                                        }
                                        let build = w.filter {
                                            $0.text.contains(
                                                "MD build \(pid)")
                                        }
                                        out.assertions.append(a(
                                            "x_build_logged",
                                            !build.isEmpty,
                                            "MD build \(pid) x1",
                                            build.first?.text
                                                ?? "none"))
                                        out.ok = out
                                            .assertions
                                            .allSatisfy {
                                                $0.pass
                                            }
                                        done(out)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    /// 重进格（fix_math_display_link，用户实
    /// 报「即时回到首页再进来也是看不到」）：
    /// 斜杠路后关编辑器 → 重开同一夹具 →
    /// 斜杠块在全新挂载下仍 preview + ready
    /// + display attach:1——冷挂载路与编辑翻
    /// 转路同判，结构性呈现失效在此格现形。
    static func reentryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry: slash block "
                + "still renders") { ctx, done in
            var out = UITestStepOutcome()
            guard let pid = ctx.store["mr.plain"]
                    as? String else {
                out.ok = false
                out.note = "slash block id missing"
                done(out)
                return
            }
            BridgeNavigationChannel.shared
                .requestClose { result in
                switch result {
                case .failure(let e):
                    out.ok = false
                    out.note = "reentry close "
                        + "rejected code=\(e.code)"
                    done(out)
                case .success:
                    ctx.expectSeat = false
                    BridgeNavigationChannel.shared
                        .requestOpen(
                            memoId: ctx.fixtureId) {
                            result2 in
                            switch result2 {
                            case .failure(let e):
                                out.ok = false
                                out.note = "reentry "
                                    + "open rejected "
                                    + "code=\(e.code)"
                                done(out)
                            case .success:
                                ctx.expectSeat = true
                                waitRow(ctx, pid,
                                        "branch",
                                        "preview",
                                        timeoutMs:
                                            branchSettleMs) {
                                    ok, act in
                                    out.assertions
                                        .append(a(
                                            "reentry_branch",
                                            ok, "preview",
                                            act ?? "none"))
                                    waitRow(ctx, pid,
                                            "math",
                                            "x=ready",
                                            timeoutMs:
                                                mathSettleMs) {
                                        ok2, act2 in
                                        out.assertions
                                            .append(a(
                                                "reentry_math",
                                                ok2,
                                                "x=ready",
                                                act2
                                                    ?? "none"))
                                        waitRow(ctx, pid,
                                                "display",
                                                "attach:1",
                                                timeoutMs:
                                                    mathSettleMs) {
                                            ok3, act3 in
                                            out.assertions
                                                .append(a(
                                                    "reentry_display",
                                                    ok3,
                                                    "attach:1",
                                                    act3
                                                        ?? "none"))
                                            out.ok = out
                                                .assertions
                                                .allSatisfy {
                                                    $0.pass
                                                }
                                            done(out)
                                        }
                                    }
                                }
                            }
                        }
                }
            }
        }
    }
}

// ── EDT-21 成像链分判：math_capture_probe ──
// 沿革：fix_math_capture_device 专设的承载 ×
// 捕获面因子分判面随旧快照链整类退役
// （refactor_math_jsc_svg E18）；本景改指新
// 链（JSC 出 SVG + 原生栅格），判读三格：
// ① 生产格——唯一 tex 经 store 本体 ready +
// ink>0 + ready 行 via=jsc；② 无宿主格——
// 渲染全程窗口层级无新增视图、公式链名下无
// 网页视图（按类名计、不引其框架）；③ 度量
// 格——ready 行 WxH/d 与 store 终态 (图,
// descent) 自洽（SVG 度量真值直达记行）。
// tex 每 run 唯一（秒计数拼下标、标识符+下
// 标恒合法），进程内缓存不掩新成像。
enum UITestScenarioMathProbe {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            probeStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 窗口层级普查（无宿主格判据）：关键窗口
    /// 子树视图总数 + 网页视图数（类名匹配）。
    static func windowCensus() -> (total: Int,
                                   web: Int) {
        let scenes = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
        let win = scenes.flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })
            ?? scenes.flatMap { $0.windows }.first
        guard let win else { return (-1, -1) }
        var total = 0
        var web = 0
        var stack: [UIView] = [win]
        while let v = stack.popLast() {
            total += 1
            if String(describing: type(of: v))
                == "WKWebView" {
                web += 1
            }
            stack.append(contentsOf: v.subviews)
        }
        return (total, web)
    }

    static func probeStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "math probe: production "
                + "cell + no-host + metrics") {
            ctx, done in
            var out = UITestStepOutcome()
            let n = Int(Date()
                .timeIntervalSince1970) % 100_000
            let tex = "w_\(n)"
            let size: CGFloat = 17
            let store = MathImageStore.shared
            let before = windowCensus()
            _ = store.entry(tex: tex, fontSize: size)
            var waited = 0.0
            func finish(
                _ ready: (UIImage, CGFloat)?) {
                let after = windowCensus()
                out.assertions.append(
                    UITestShared.a(
                        "probe_prod_ready",
                        ready != nil,
                        "production entry ready",
                        ready != nil
                            ? "ready" : "not ready"))
                var ink = 0
                if let (img, _) = ready {
                    ink = MathImageStore
                        .inkPixels(img)
                }
                out.assertions.append(
                    UITestShared.a(
                        "probe_ink", ink > 0,
                        "ink>0", "ink=\(ink)"))
                let w = ctx.windowEntries()
                let readyLine = w.first {
                    $0.text.contains(
                        "MATH inline ready "
                        + "'\(tex)'")
                }
                out.assertions.append(
                    UITestShared.a(
                        "probe_via_jsc",
                        readyLine?.text.contains(
                            "via=jsc") == true,
                        "ready line via=jsc",
                        readyLine?.text ?? "none"))
                out.assertions.append(
                    UITestShared.a(
                        "probe_no_host",
                        before == after,
                        "window census unchanged "
                            + "(total, web)",
                        "before=\(before) "
                            + "after=\(after)"))
                var metricsOK = false
                var metricsAct = "none"
                if let (img, descent) = ready,
                   let line = readyLine {
                    let wh = "\(Int(img.size.width))"
                        + "x"
                        + "\(Int(img.size.height))"
                    let d = "d=" + String(
                        format: "%.1f", descent)
                    metricsOK = line.text.contains(wh)
                        && line.text.contains(d)
                    metricsAct = "want \(wh) \(d) "
                        + "in: \(line.text)"
                }
                out.assertions.append(
                    UITestShared.a(
                        "probe_metrics", metricsOK,
                        "ready line WxH/d == "
                            + "store metrics",
                        metricsAct))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
            func poll() {
                switch store.peek(tex: tex,
                                  fontSize: size) {
                case .ready(let img, let descent):
                    finish((img, descent))
                case .failed:
                    finish(nil)
                default:
                    waited += 0.25
                    if waited >= 8 {
                        finish(nil)
                    } else {
                        DispatchQueue.main
                            .asyncAfter(
                                deadline: .now()
                                    + 0.25) {
                            poll()
                        }
                    }
                }
            }
            poll()
        }
    }
}

// ── EDT-18/19 斜杠全链：slash_menu_flow ──
// 触发（SLASH open 行）→ 过滤（query/db 命中待
// 办）→ 键盘导航（moveSel 环绕的模型单路）→
// 执行（applySelected：成块型 + token 剥离 +
// 面板关闭 + EDIT slash 行）。执行抽样取块型
// 命令两例（todo/heading1）；行内命令抽样待
// U4b 块面 setText（选区态不在本批驱动面）。

enum UITestScenarioSlash {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // 触发段：首段喂 "/" → 面板开、首行
            // 选中 = 行序命令首项。
            UITestStep(
                kind: "invoke",
                label: "slash opens") { ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?.first,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                ctx.store["slashBlockId"] = pid
                UITestShared.feedBlockText(
                    ed, block, "/")
                ctx.waitDiag(
                    pattern: "SLASH open",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(
                        UITestShared.a(
                            "slash_open_logged",
                            !lines.isEmpty,
                            "SLASH open x1",
                            lines.first?.text
                                ?? "none"))
                    ctx.waitState(
                        surface:
                            "editor.slashPanel",
                        key: "open",
                        equals: "true",
                        timeoutMs: 5000) { ok, _ in
                        out.assertions.append(
                            UITestShared.a(
                                "panel_open", ok,
                                "true",
                                ctx.state(
                                    "editor.slashPanel",
                                    "open")
                                    ?? "none"))
                        let want = SlashCmds
                            .rowCommands("")
                            .first?.act ?? ""
                        let got = ctx.state(
                            "editor.slashPanel",
                            "selAct") ?? "none"
                        out.assertions.append(
                            UITestShared.a(
                                "first_selected",
                                got == want,
                                want, got))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 过滤段：喂 "/db" → query=db、选中
            // = 待办（拼音首字母命中）。
            UITestStep(
                kind: "invoke",
                label: "slash filters by pinyin") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "slashBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/db")
                ctx.waitState(
                    surface: "editor.slashPanel",
                    key: "query",
                    equals: "db",
                    timeoutMs: 5000) { ok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "query_db", ok, "db",
                            ctx.state(
                                "editor.slashPanel",
                                "query")
                                ?? "none"))
                    let got = ctx.state(
                        "editor.slashPanel",
                        "selAct") ?? "none"
                    out.assertions.append(
                        UITestShared.a(
                            "filter_hits_todo",
                            got == "todo",
                            "todo", got))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 导航段：回空 query，moveSel ±1 环
            // 绕——选中随行序命令表走、回退复位。
            UITestStep(
                kind: "invoke",
                label: "slash keyboard nav") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "slashBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/")
                let cmds = SlashCmds
                    .rowCommands("")
                guard cmds.count >= 2 else {
                    out.ok = false
                    out.note = "command table "
                        + "too small"
                    done(out)
                    return
                }
                panel.actions["moveSel"]?(1)
                let got1 = ctx.state(
                    "editor.slashPanel",
                    "selAct") ?? "none"
                out.assertions.append(UITestShared.a(
                    "nav_down_one",
                    got1 == cmds[1].act,
                    cmds[1].act, got1))
                panel.actions["moveSel"]?(-1)
                let got0 = ctx.state(
                    "editor.slashPanel",
                    "selAct") ?? "none"
                out.assertions.append(UITestShared.a(
                    "nav_back_to_first",
                    got0 == cmds[0].act,
                    cmds[0].act, got0))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 执行段一：/db → applySelected →
            // 段成待办、token 剥净、面板关、行
            // 在位。
            UITestStep(
                kind: "invoke",
                label: "slash applies todo") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "slashBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/db")
                panel.actions["applySelected"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT slash todo",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(
                        UITestShared.a(
                            "slash_todo_logged",
                            !lines.isEmpty,
                            "EDIT slash todo x1",
                            lines.first?.text
                                ?? "none"))
                    let after = ed.blocks.first(
                        where: { $0.id == pid })
                    out.assertions.append(
                        UITestShared.a(
                            "block_became_todo",
                            after?.type == "todo",
                            "todo",
                            after?.type ?? "none"))
                    out.assertions.append(
                        UITestShared.a(
                            "token_stripped",
                            after?.text
                                .contains("/db")
                                == false,
                            "no /db in text",
                            after?.text ?? "none"))
                    out.assertions.append(
                        UITestShared.a(
                            "panel_closed",
                            ctx.state(
                                "editor.slashPanel",
                                "open") == "false",
                            "false",
                            ctx.state(
                                "editor.slashPanel",
                                "open")
                                ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 执行段二（EDT-19 抽样）：段落乙
            // /bt1 → 一级标题（level=1 落 attrs）。
            UITestStep(
                kind: "invoke",
                label: "slash applies heading1") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pids = ctx.store[
                        "paragraphIds"]
                        as? [String],
                      pids.count >= 2,
                      let block = ed.blocks.first(
                        where: { $0.id == pids[1] }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/bt1")
                panel.actions["applySelected"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT slash "
                        + "heading1",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(
                        UITestShared.a(
                            "slash_h1_logged",
                            !lines.isEmpty,
                            "EDIT slash heading1 "
                                + "x1",
                            lines.first?.text
                                ?? "none"))
                    let after = ed.blocks.first(
                        where: { $0.id == pids[1] })
                    out.assertions.append(
                        UITestShared.a(
                            "block_became_h1",
                            after?.type
                                == "heading"
                                && after?.level
                                    == 1,
                            "heading level 1",
                            (after?.type ?? "none")
                                + "/"
                                + "\(after?.level ?? -1)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── EDT-16/17 块矩阵：block_type_matrix ──
// 全块型在位（类型序对模板）+ 帧落定（块顶序
// 单调）+ 待办勾选两轮落盘回读（toggleTodo-
// Checked 具名入口）+ 未知块再保存保真 + 转换
// 清字段（E3 落码后语义：转出待办清 checked、
// 转出标题清 level；E3 未落前本步预期红，依
// 赖见 impl_uitest_u4a.md）。

enum UITestScenarioBlockMatrix {

    static func notesBlocks(
        _ ctx: UITestRunContext
    ) -> [[String: Any]] {
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            return p["blocks"]
                as? [[String: Any]] ?? []
        case .failure:
            return []
        }
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // 在位 + 帧落定。
            UITestStep(
                kind: "assert",
                label: "all types in place") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                    out.ok = false
                    out.note = "no seated "
                        + "fixture editor"
                    done(out)
                    return
                }
                let want = ctx.store["blockTypes"]
                    as? [String] ?? []
                let got = ed.blocks.map { $0.type }
                out.assertions.append(UITestShared.a(
                    "types_match_template",
                    got == want,
                    want.joined(separator: ","),
                    got.joined(separator: ",")))
                // 帧落定：编辑器宽两测一致后，
                // 块顶 frameMinY 随序不递减且末
                // 块低于首块（布局已真实发生）。
                let view = ctx.surface(
                    "editor.view")
                ctx.waitLayout(
                    probe: {
                        view?.frameInWindow()
                            .map {
                                Double($0.width)
                            }
                    },
                    timeoutMs: 5000) { lok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "layout_settled", lok,
                            "two reads within "
                                + "0.5pt",
                            lok ? "settled"
                                : "unstable"))
                    let ys = ed.blocks.map {
                        $0.frameMinY
                    }
                    let mono = zip(ys, ys.dropFirst())
                        .allSatisfy { $0 <= $1 }
                    out.assertions.append(
                        UITestShared.a(
                            "frames_ordered",
                            mono
                                && (ys.last ?? 0)
                                    > (ys.first
                                        ?? 0),
                            "non-decreasing, "
                                + "last > first",
                            ys.map { "\(Int($0))" }
                                .joined(
                                    separator: ",")))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 待办勾选两轮（EDT-16）：入口切换
            // → saveNow → 回读 checked；再切回。
            UITestStep(
                kind: "invoke",
                label: "todo toggle persists") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let tid = (ctx.store[
                        "blockIdByType"]
                        as? [String: String])?[
                            "todo"],
                      let todo = ed.blocks.first(
                        where: { $0.id == tid })
                else {
                    out.ok = false
                    out.note = "todo fixture "
                        + "missing"
                    done(out)
                    return
                }
                ed.toggleTodoChecked(todo)
                out.assertions.append(UITestShared.a(
                    "checked_on_in_model",
                    todo.checked,
                    "true", "\(todo.checked)"))
                ed.saveNow()
                let on = notesBlocks(ctx).first {
                    ($0["id"] as? String) == tid
                }
                out.assertions.append(UITestShared.a(
                    "checked_on_readback",
                    (on?["checked"] as? Bool)
                        == true,
                    "true",
                    "\(String(describing: on?["checked"]))"))
                ed.toggleTodoChecked(todo)
                ed.saveNow()
                let off = notesBlocks(ctx).first {
                    ($0["id"] as? String) == tid
                }
                out.assertions.append(UITestShared.a(
                    "checked_off_readback",
                    (off?["checked"] as? Bool)
                        == false,
                    "false",
                    "\(String(describing: off?["checked"]))"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 未知块保真（EDT-17）：saveNow 后
            // 回读类型仍在、模型正文未吞。
            UITestStep(
                kind: "assert",
                label: "unknown block preserved") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let uid = (ctx.store[
                        "blockIdByType"]
                        as? [String: String])?[
                            "futureWidget"],
                      let unk = ed.blocks.first(
                        where: { $0.id == uid })
                else {
                    out.ok = false
                    out.note = "unknown fixture "
                        + "missing"
                    done(out)
                    return
                }
                ed.saveNow()
                let rb = notesBlocks(ctx).first {
                    ($0["id"] as? String) == uid
                }
                out.assertions.append(UITestShared.a(
                    "unknown_type_readback",
                    (rb?["type"] as? String)
                        == "futureWidget",
                    "futureWidget",
                    (rb?["type"] as? String)
                        ?? "none"))
                out.assertions.append(UITestShared.a(
                    "unknown_text_kept",
                    unk.text == "自检未知块正文",
                    "自检未知块正文", unk.text))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 转换清字段（E3 语义）：已勾待办转
            // 段落 → node 无 checked 残留；标题
            // 转段落 → 无 level 残留；段落转待
            // 办 → checked=false 在位。
            UITestStep(
                kind: "invoke",
                label: "conversion clears fields") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let byType = ctx.store[
                        "blockIdByType"]
                        as? [String: String],
                      let tid = byType["todo"],
                      let todo = ed.blocks.first(
                        where: { $0.id == tid }),
                      let hid = byType["heading"],
                      let head = ed.blocks.first(
                        where: { $0.id == hid })
                else {
                    out.ok = false
                    out.note = "matrix fixture "
                        + "missing"
                    done(out)
                    return
                }
                if !todo.checked {
                    ed.toggleTodoChecked(todo)
                }
                ed.setBlockType(todo,
                                type: "paragraph")
                let todoAttrs = todo.node["attrs"]
                    as? [String: Any] ?? [:]
                out.assertions.append(UITestShared.a(
                    "todo_out_clears_checked",
                    todoAttrs["checked"] == nil,
                    "checked absent",
                    "\(String(describing: todoAttrs["checked"]))"))
                ed.setBlockType(head,
                                type: "paragraph")
                let headAttrs = head.node["attrs"]
                    as? [String: Any] ?? [:]
                out.assertions.append(UITestShared.a(
                    "heading_out_clears_level",
                    headAttrs["level"] == nil,
                    "level absent",
                    "\(String(describing: headAttrs["level"]))"))
                ed.setBlockType(todo,
                                type: "todo")
                let backAttrs = todo.node["attrs"]
                    as? [String: Any] ?? [:]
                out.assertions.append(UITestShared.a(
                    "todo_in_checked_false",
                    (backAttrs["checked"]
                        as? Bool) == false
                        && todo.checked == false,
                    "checked=false",
                    "\(String(describing: backAttrs["checked"]))"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── EDT-14 撤销/重做回路（U4b）：undo_redo_roundtrip ──
// 被测面 = E2 撤销漏斗（EditorModel.undo()/redo()
// + UndoHistoryCore，impl_editor_undo_e2.md）：
// 爆发合并（600ms 窗内连续键入一撤整段）、幻影
// 免疫（焦点事件不记账——无变更会话零压栈、
// 重做尾存活，refactor_undo_history_core 改
// 判：会话锚 + 历史屏障整组退役，旧形态一轮
// 为压同 key 锚 + 去重消费、二轮为屏障整跳
// 记录；两轮都在记录侧留了生产污染面，本轮
// 改判为焦点面根本不进历史——会话返回点由
// 首键馈入的变更前快照给出）、选区恢复
// （Diag focus= 回读串 + 焦点真落回）、新编辑
// 清重做尾、100 上限钳制、漏斗单消费（一次调
// 用恰一步）、视图同步（委托链直调键入 →
// 漏斗撤销 → 持焦视图即时回退 + 光标恢复 +
// 续打回车不丢字，fix_undo_redo_apply 立、
// fix_undo_view_sync_step7 量法更正：insert-
// Text 绕过 shouldChange、非键盘路径等价
// 物）。喂入与真实链同构：键入经 noteText-
// WillChange 检查点（shouldChangeTextIn 普通
// 文本放行点的同一馈入口）+ didChange 的模型
// 侧同步（text/runs 重建 + updateSlash）；会
// 话开始经焦点请求面（focusBlockId/pending*
// 投递 → 真实 textViewDidBeginEditing——该面
// 现零历史副作用，幻影步以此为据改判）。
// Cmd+Z 的物理投递不在证据面；三指手势由
// 编辑器滚动视图级 UndoSwipeEngine 单主投
// 递（fix_undo_view_sync_step7：系统编辑手
// 势面真机从未达 undoManager 转发面、已关
// 闭退场；摇一摇/菜单撤销项仍经 Engine-
// UndoManager 转发），其物理识别为装机终判
// 面（接线由构建期 [125] 锁、判读 = Diag 路
// 线行 + 余栈变化对账）。

enum UITestScenarioUndoRedo {

    // ── 同构喂入面 ──

    /// 按 id 现取块（撤销/重做整表换实例，旧引用
    /// 读到的是换前对象——每步现取）。
    static func block(
        _ ed: EditorModel, _ id: String
    ) -> BlockState? {
        ed.blocks.first { $0.id == id }
    }

    /// 焦点请求（应用自身在拆/并/撤销恢复后用的
    /// 同一面）：置 pending 两值后以 focusBlockId
    /// 收口，等真实 didBeginEditing 置 editing-
    /// BlockId（两轮一致才算落定）。
    static func requestFocus(
        _ ctx: UITestRunContext, _ ed: EditorModel,
        blockId: String, caret: Int, selLen: Int,
        done: @escaping (Bool) -> Void) {
        ed.pendingCaretOffset = caret
        ed.pendingSelectionLength = selLen
        ed.focusBlockId = blockId
        var streak = 0
        ctx.poll(timeoutMs: 5000) {
            if ed.editingBlockId == blockId {
                streak += 1
            } else {
                streak = 0
            }
            return streak >= 2
        } done: { ok in done(ok) }
    }

    /// 辞焦（完成路径 finishEditing 的同一体：向
    /// 响应链发 resignFirstResponder），等
    /// editingBlockId 清空（两轮一致）。
    static func resignFocus(
        _ ctx: UITestRunContext, _ ed: EditorModel,
        done: @escaping (Bool) -> Void) {
        UIApplication.shared.sendAction(
            #selector(
                UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil)
        var streak = 0
        ctx.poll(timeoutMs: 5000) {
            if ed.editingBlockId == nil {
                streak += 1
            } else {
                streak = 0
            }
            return streak >= 2
        } done: { ok in done(ok) }
    }

    /// 键入一键（普通文本放行点同构）：变更前经
    /// 检查点馈入（range 为变更前文本内的替换范
    /// 围、UTF-16 口径，与 feedUndoCheckpoint 的
    /// 传参同式），再按 didChange 的模型侧效果
    /// 同步 text/runs 并跟随 updateSlash。
    static func typeReplace(
        _ ed: EditorModel, _ block: BlockState,
        range: NSRange, _ replacement: String) {
        ed.noteTextWillChange(
            blockId: block.id, text: block.text,
            range: range, replacement: replacement)
        let newText = (block.text as NSString)
            .replacingCharacters(
                in: range, with: replacement)
        block.text = newText
        block.runs = BlockState.runsFrom(
            children: [["text": newText]])
        ed.updateSlash(
            for: block,
            selUTF16: NSRange(
                location: range.location
                    + (replacement as NSString).length,
                length: 0),
            caretX: nil)
    }

    /// 末尾追加一键（range = 文末零长）。
    static func typeAppend(
        _ ed: EditorModel, _ block: BlockState,
        _ ch: String) {
        typeReplace(
            ed, block,
            range: NSRange(
                location: (block.text as NSString)
                    .length,
                length: 0),
            ch)
    }

    /// 真实委托链键入（fix_undo_view_sync_
    /// step7 量法更正）：UITextView.insertText
    /// 直写文本存储——didChange 照常触发、模型
    /// 照常入字，却绕过 shouldChangeTextIn（真
    /// 机计数器实证：0.9.76 场景步 7 庚入模而
    /// 检查点馈入零发生〔merged/dedup/深度全
    /// 不动〕、撤销弹的是更早的旧条目、视图回
    /// 退过一格）。真机键盘路径 = shouldChange
    /// （检查点馈入/结构分流）→ 放行才落字 →
    /// didChange 同步；本面按同序直调委托二法
    /// 复刻该链——被调的是应用本体代码，合成
    /// 的只有调用动作本身。shouldChange 返假
    /// （回车拆块等结构支自行落模）即止：不代
    /// 落字、不补 didChange（与 UIKit 同序）。
    static func typeViaDelegateChain(
        _ tv: UITextView, _ s: String) {
        guard let del = tv.delegate else { return }
        let range = tv.selectedRange
        guard del.textView?(
            tv, shouldChangeTextIn: range,
            replacementText: s) ?? true
        else { return }
        if let sel = tv.selectedTextRange {
            tv.replace(sel, withText: s)
        }
        del.textViewDidChange?(tv)
    }

    // ── Diag 判读 ──

    /// 窗口内最后一条撤销/重做步行（含「余栈」标
    /// 记，与 dedup/clamp 事件行分开）。
    static func lastStepLine(
        _ ctx: UITestRunContext,
        _ prefix: String) -> String? {
        ctx.windowEntries().last {
            $0.text.hasPrefix(prefix)
                && $0.text.contains("余栈")
        }?.text
    }

    /// 步行内 `key=<整数>` 字段解析。
    static func field(
        _ line: String?, _ key: String) -> Int? {
        guard let line,
              let r = line.range(of: key + "=")
        else { return nil }
        let digits = line[r.upperBound...]
            .prefix { $0.isNumber }
        return Int(digits)
    }

    /// 步行内 focus= 回读串（行尾字段）。
    static func focusField(
        _ line: String?) -> String? {
        guard let line,
              let r = line.range(of: "focus=")
        else { return nil }
        return String(line[r.upperBound...])
    }

    // ── 落盘回读 ──

    static func nodeText(
        _ node: [String: Any]) -> String {
        var s = node["text"] as? String ?? ""
        for c in node["children"]
            as? [[String: Any]] ?? [] {
            s += nodeText(c)
        }
        return s
    }

    /// 夹具某块的落盘文本（notesGet 回读）。
    static func notesText(
        _ ctx: UITestRunContext,
        _ blockId: String) -> String? {
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            let blocks = p["blocks"]
                as? [[String: Any]] ?? []
            guard let b = blocks.first(where: {
                ($0["id"] as? String) == blockId
            }) else { return nil }
            return nodeText(b)
        case .failure:
            return nil
        }
    }

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            baselineStep(),
            burstStep(),
            redoTailStep(),
            selectionStep(),
            phantomStep(),
            viewSyncStep(),
            clampStep(),
            revokeDeleteStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 聚焦 G3（fix_adjudicate_0993_cells 附
    /// 带格，FR191 装机判读补格）：待投递聚
    /// 焦请求的目标块被删 → 请求在删除同点
    /// 撤销（focus 判读为空 + 撤销记行
    /// via=delete）；删他块时请求不动（目标
    /// 限定负对照）。置下与两次删除同在一步
    /// 的同步段内完成——消费面（视图更新
    /// 轮）无从介入，删时请求必然仍待投递、
    /// 判读无时序偶合；判读全走模型直读 +
    /// Diag 步窗，不经注册面中介。目标取现
    /// 行块序末两段（动态选取、不与夹具文
    /// 本耦合，前步对块集的增删不影响本格
    /// 前提）。
    static func revokeDeleteStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus G3: delete revokes "
                + "pending request") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            let paras = ed.blocks.filter {
                $0.type == "paragraph"
            }
            guard paras.count >= 2 else {
                out.ok = false
                out.note = "g3 needs >= 2 paragraphs"
                done(out)
                return
            }
            let target = paras[paras.count - 2]
            let other = paras[paras.count - 1]
            // 置下待投递请求（与 requestFocus
            // 同面同序：pending 两值后置
            // focusBlockId 收口）。
            ed.pendingCaretOffset = 0
            ed.pendingSelectionLength = 0
            ed.focusBlockId = target.id
            // 负对照：删他块——目标限定撤销不
            // 得误伤指向 target 的请求。
            ed.deleteBlock(other)
            out.assertions.append(a(
                "g3_other_delete_keeps_request",
                ed.focusBlockId == target.id
                    && ed.pendingCaretOffset != nil,
                "request stays on target",
                "focus="
                    + "\(ed.focusBlockId ?? "nil")"))
            // 正格：删目标块——删除同点撤销、
            // focus 判读为空。
            ed.deleteBlock(target)
            let caretText = ed.pendingCaretOffset
                .map(String.init) ?? "nil"
            out.assertions.append(a(
                "g3_focus_cleared",
                ed.focusBlockId == nil
                    && ed.pendingCaretOffset == nil,
                "focus nil + caret nil",
                "focus="
                    + "\(ed.focusBlockId ?? "nil")"
                    + " caret=" + caretText))
            out.assertions.append(a(
                "g3_target_removed",
                !ed.blocks.contains {
                    $0.id == target.id
                },
                "target block gone", "present"))
            ctx.waitDiag(
                pattern: "EDIT focus revoke "
                    + "\(target.id) via=delete",
                timeoutMs: 3000) { lines in
                out.assertions.append(a(
                    "g3_revoke_logged",
                    !lines.isEmpty,
                    "EDIT focus revoke via=delete x1",
                    lines.first?.text ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 空栈基线：开编即 canUndo/canRedo 皆假
    /// （打开既有篇不落焦、不压栈——落焦意图只
    /// 在新建篇置位），空栈 undo()/redo() 为
    /// no-op——缺席窗内无步行（以时间谓词实现
    /// 的缺席断言，非事件等待）。
    static func baselineStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "empty history no-op") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            out.assertions.append(a(
                "canUndo_false_at_open", !ed.canUndo,
                "false", "\(ed.canUndo)"))
            out.assertions.append(a(
                "canRedo_false_at_open", !ed.canRedo,
                "false", "\(ed.canRedo)"))
            ed.undo()
            ed.redo()
            let t0 = Date()
            ctx.poll(timeoutMs: 900) {
                Date() >= t0.addingTimeInterval(0.6)
            } done: { _ in
                let lines = ctx.windowEntries()
                    .filter { $0.text.contains("余栈") }
                out.assertions.append(a(
                    "empty_undo_redo_silent",
                    lines.isEmpty, "no step lines",
                    lines.first?.text ?? "none"))
                out.assertions.append(a(
                    "flags_still_false",
                    !ed.canUndo && !ed.canRedo,
                    "false/false",
                    "\(ed.canUndo)/\(ed.canRedo)"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 爆发合并：焦点请求开会话（焦点零记账——
    /// 落焦后 canUndo 恒假，refactor_undo_
    /// history_core 改判；旧形态在此压会话锚
    /// 并断言落焦即可撤销）后连续 5 键入（首
    /// 键馈入压爆发前快照起链；余 4 键窗内合
    /// 并）——一次 undo 整段回退（merged=4）
    /// 且落盘回读同值，一次 redo 整段恢复。
    static func burstStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "burst merges into one undo"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = (ctx.store["paragraphIds"]
                    as? [String])?.first,
                  let block = block(ed, pid)
            else {
                out.ok = false
                out.note = "fixture block missing"
                done(out)
                return
            }
            ctx.store["undoBlockA"] = pid
            let baseText = block.text
            ctx.store["undoBaseText"] = baseText
            requestFocus(
                ctx, ed, blockId: pid,
                caret: baseText.count, selLen: 0
            ) { ok in
                out.assertions.append(a(
                    "focus_claimed", ok,
                    "editing=\(pid)",
                    ed.editingBlockId ?? "none"))
                out.assertions.append(a(
                    "no_record_on_focus",
                    !ed.canUndo, "false",
                    "\(ed.canUndo)"))
                for ch in ["甲", "乙", "丙", "丁", "戊"] {
                    typeAppend(ed, block, ch)
                }
                let burstText = baseText + "甲乙丙丁戊"
                ctx.store["undoBurstText"] = burstText
                out.assertions.append(a(
                    "burst_text_applied",
                    block.text == burstText,
                    burstText, block.text))
                ed.saveNow()
                let rb = notesText(ctx, pid)
                out.assertions.append(a(
                    "burst_text_readback",
                    rb == burstText,
                    burstText, rb ?? "none"))
                ed.undo()
                ctx.waitDiag(
                    pattern: "EDIT undo 余栈",
                    timeoutMs: 5000) { _ in
                    let line = lastStepLine(
                        ctx, "EDIT undo")
                    out.assertions.append(a(
                        "burst_merged_4",
                        field(line, "merged") == 4,
                        "merged=4", line ?? "none"))
                    let reverted = Self.block(ed, pid)
                    out.assertions.append(a(
                        "one_undo_reverts_burst",
                        reverted?.text == baseText,
                        baseText,
                        reverted?.text ?? "none"))
                    out.assertions.append(a(
                        "canRedo_after_undo",
                        ed.canRedo, "true",
                        "\(ed.canRedo)"))
                    ed.saveNow()
                    let rb2 = notesText(ctx, pid)
                    out.assertions.append(a(
                        "reverted_readback",
                        rb2 == baseText,
                        baseText, rb2 ?? "none"))
                    ed.redo()
                    ctx.waitDiag(
                        pattern: "EDIT redo 余栈",
                        timeoutMs: 5000) { _ in
                        let restored = Self.block(ed, pid)
                        out.assertions.append(a(
                            "redo_restores_burst",
                            restored?.text == burstText,
                            burstText,
                            restored?.text ?? "none"))
                        out.assertions.append(a(
                            "canRedo_consumed",
                            !ed.canRedo, "false",
                            "\(ed.canRedo)"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 清重做尾：再撤一次回到爆发前（undo 栈抽
    /// 干、redo 载爆发态），此时一次新键入必须
    /// 清空 redo 尾（canRedo 归假、新文本落位）。
    static func redoTailStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "new edit clears redo tail"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["undoBlockA"]
                    as? String,
                  let baseText = ctx.store[
                    "undoBaseText"] as? String
            else {
                out.ok = false
                out.note = "burst state missing"
                done(out)
                return
            }
            ed.undo()
            ctx.waitDiag(
                pattern: "EDIT undo 余栈",
                timeoutMs: 5000) { _ in
                let back = block(ed, pid)
                out.assertions.append(a(
                    "back_to_base",
                    back?.text == baseText,
                    baseText, back?.text ?? "none"))
                out.assertions.append(a(
                    "redo_armed", ed.canRedo,
                    "true", "\(ed.canRedo)"))
                out.assertions.append(a(
                    "undo_drained", !ed.canUndo,
                    "false", "\(ed.canUndo)"))
                guard let cur = back else {
                    out.ok = false
                    done(out)
                    return
                }
                typeAppend(ed, cur, "己")
                out.assertions.append(a(
                    "redo_tail_cleared", !ed.canRedo,
                    "false", "\(ed.canRedo)"))
                out.assertions.append(a(
                    "new_text_applied",
                    cur.text == baseText + "己",
                    baseText + "己", cur.text))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 选区恢复：辞焦后以非零选区替换键入（检查
    /// 点 sel = 被替换范围 (1,2)）再续一键入（窗
    /// 内合并）——撤销后文本回退、Diag 步行
    /// focus= 回读串恰为 A@1+2、焦点真落回 A；
    /// 撤销后 undo 深度记入 store 供幻影步判
    /// 据。注：恢复认领的 didBeginEditing 现零
    /// 历史副作用（refactor_undo_history_
    /// core：会话锚/屏障整组退役）——焦点回落
    /// 不压栈、不清重做尾；一轮形态在此压同
    /// key 锚（后续撤销先消费锚且重做尾被
    /// recordOpBoundary 清空，0.9.75 真机菜单
    /// 撤销实证）、二轮以屏障整跳，均已退役。
    static func selectionStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "selection restored on undo"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["undoBlockA"]
                    as? String,
                  let block = block(ed, pid)
            else {
                out.ok = false
                out.note = "burst state missing"
                done(out)
                return
            }
            let curText = block.text
            resignFocus(ctx, ed) { ok in
                out.assertions.append(a(
                    "resigned_before", ok,
                    "editing=nil",
                    ed.editingBlockId ?? "none"))
                typeReplace(
                    ed, block,
                    range: NSRange(
                        location: 1, length: 2),
                    "甲乙")
                typeAppend(ed, block, "丙")
                let expected = (curText as NSString)
                    .replacingCharacters(
                        in: NSRange(
                            location: 1, length: 2),
                        with: "甲乙") + "丙"
                ctx.store["undoReplacedText"] = expected
                out.assertions.append(a(
                    "replace_typed",
                    block.text == expected,
                    expected, block.text))
                ed.undo()
                ctx.waitDiag(
                    pattern: "EDIT undo 余栈",
                    timeoutMs: 5000) { _ in
                    let line = lastStepLine(
                        ctx, "EDIT undo")
                    let reverted = Self.block(ed, pid)
                    out.assertions.append(a(
                        "text_reverted",
                        reverted?.text == curText,
                        curText,
                        reverted?.text ?? "none"))
                    out.assertions.append(a(
                        "focus_restored_sel",
                        focusField(line)
                            == "\(pid)@1+2",
                        "\(pid)@1+2",
                        focusField(line) ?? "none"))
                    if let d = field(line, "undo") {
                        ctx.store["undoDepthBase"] = d
                    }
                    out.assertions.append(a(
                        "depth_recorded",
                        ctx.store["undoDepthBase"]
                            != nil,
                        "depth", line ?? "none"))
                    var streak = 0
                    ctx.poll(timeoutMs: 5000) {
                        if ed.editingBlockId == pid {
                            streak += 1
                        } else {
                            streak = 0
                        }
                        return streak >= 2
                    } done: { ok2 in
                        out.assertions.append(a(
                            "focus_landed_back", ok2,
                            "editing=\(pid)",
                            ed.editingBlockId ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 幻影步（refactor_undo_history_core 改
    /// 判）：三次「开会话→辞焦」全程零变更，且
    /// 当前态恰为选区步撤销刚应用之态——焦点
    /// 事件根本不记账：窗内退役机制行（barrier
    /// 行）恰 0、不压任何条目、重做尾（选区步
    /// 被撤的替换态）全程存活；其后 redo 必须
    /// 真达替换态，redo 步行深度恰 n0+1（会话
    /// 零压栈的深度证明），末次 undo 回稳态、
    /// （沿革：本步 redo 的 Diag focus= 旧形态
    /// 为 @0(fallback)——选区步撤销在辞焦态调用、
    /// 实时选区抓空；fix_undo_step7_adjudicate
    /// 后重做落点由条目 selAfter 记录传递、同
    /// 步行应呈映射落点 @<替换末位>，本步判据
    /// 不锁该行、仅登记预期变化），
    /// 深度恰回 n0。沿革：一轮形态为恢复认领
    /// 先压同 key 锚并清掉重做尾、后续撤销先
    /// 消费锚（真机呈「撤销无事发生 + 重做消
    /// 失」）；二轮改判屏障整跳（barrier 行恰
    /// 3）——屏障只罩「刚应用之态」，焦点在其
    /// 他态上的压锚/清尾污染仍在（0.9.78 真机
    /// dedup 暴涨 + 重做尾无步进消失），本轮
    /// 连根退役。
    static func phantomStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "no phantom steps") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["undoBlockA"]
                    as? String,
                  let n0 = ctx.store["undoDepthBase"]
                    as? Int,
                  let replaced = ctx.store[
                    "undoReplacedText"] as? String,
                  let block = block(ed, pid)
            else {
                out.ok = false
                out.note = "selection state missing"
                done(out)
                return
            }
            let stableText = block.text
            resignFocus(ctx, ed) { _ in
                requestFocus(
                    ctx, ed, blockId: pid,
                    caret: 0, selLen: 0) { ok1 in
                    out.assertions.append(a(
                        "session1_claimed", ok1,
                        "editing=\(pid)",
                        ed.editingBlockId ?? "none"))
                    resignFocus(ctx, ed) { _ in
                        requestFocus(
                            ctx, ed, blockId: pid,
                            caret: 0, selLen: 0) { ok2 in
                            out.assertions.append(a(
                                "session2_claimed", ok2,
                                "editing=\(pid)",
                                ed.editingBlockId
                                    ?? "none"))
                            resignFocus(ctx, ed) { _ in
                                requestFocus(
                                    ctx, ed,
                                    blockId: pid,
                                    caret: 0,
                                    selLen: 0) { ok3 in
                                    out.assertions.append(a(
                                        "session3_claimed",
                                        ok3,
                                        "editing=\(pid)",
                                        ed.editingBlockId
                                            ?? "none"))
                                    let skips = ctx
                                        .windowEntries()
                                        .filter {
                                            $0.text.contains(
                                                "EDIT undo barrier")
                                        }
                                    out.assertions.append(a(
                                        "no_phantom_records",
                                        skips.count == 0,
                                        "0",
                                        "\(skips.count)"))
                                    out.assertions.append(a(
                                        "redo_tail_survives_sessions",
                                        ed.canRedo,
                                        "true",
                                        "\(ed.canRedo)"))
                                    ed.redo()
                                    ctx.waitDiag(
                                        pattern: "EDIT redo 余栈",
                                        timeoutMs: 5000) { _ in
                                        let rline =
                                            lastStepLine(
                                                ctx,
                                                "EDIT redo")
                                        let after = Self
                                            .block(ed, pid)
                                        out.assertions
                                            .append(a(
                                                "redo_reaches_replaced",
                                                after?.text
                                                    == replaced,
                                                replaced,
                                                after?.text
                                                    ?? "none"))
                                        out.assertions
                                            .append(a(
                                                "redo_depth_n0_plus_1",
                                                field(rline,
                                                      "undo")
                                                    == n0 + 1,
                                                "undo=\(n0 + 1)",
                                                rline
                                                    ?? "none"))
                                        ed.undo()
                                        ctx.waitDiag(
                                            pattern: "EDIT undo 余栈",
                                            timeoutMs: 5000) { _ in
                                            let uline =
                                                lastStepLine(
                                                    ctx,
                                                    "EDIT undo")
                                            let back = Self
                                                .block(ed, pid)
                                            out.assertions
                                                .append(a(
                                                    "undo_back_to_stable",
                                                    back?.text
                                                        == stableText,
                                                    stableText,
                                                    back?.text
                                                        ?? "none"))
                                            out.assertions
                                                .append(a(
                                                    "depth_back_to_base",
                                                    field(uline,
                                                          "undo")
                                                        == n0,
                                                    "undo=\(n0)",
                                                    uline
                                                        ?? "none"))
                                            out.ok = out
                                                .assertions
                                                .allSatisfy {
                                                    $0.pass
                                                }
                                            done(out)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    /// 视图同步步（fix_undo_redo_apply 立、
    /// fix_undo_view_sync_step7 量法更正；
    /// fix_undo_step7_adjudicate 前提补正：
    /// 「文末键入」的落点前提不在 requestFocus
    /// 完成判据内，键入前显式落文末并回读断
    /// 言，见步内注）：
    /// 症 2/3 的真实路径面——焦点真落块 A 后
    /// 经委托链键入（typeViaDelegateChain：
    /// shouldChange 检查点 + didChange 同步；
    /// 旧量法 tv.insertText 绕过 shouldChange、
    /// 馈入零发生、撤销弹旧条目回退过一格，
    /// 0.9.76 真机实证——insertText 不是键盘
    /// 路径的等价物），再经漏斗 undo（菜单同
    /// 入口）：持焦中视图文本必须即时回退（不
    /// 辞焦）、光标落恢复点；其后原地续打 +
    /// 回车拆块，新字必须留存于模型（旧形态：
    /// 协调器指整表替换前的孤儿块——did-
    /// Change 写孤儿、拆块把 before 写进孤儿，
    /// 新字整段消失；且持焦重载门落空、视图须
    /// 失焦才刷新）。
    static func viewSyncStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "undo syncs focused view") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["undoBlockA"]
                    as? String,
                  let block = block(ed, pid)
            else {
                out.ok = false
                out.note = "view-sync state missing"
                done(out)
                return
            }
            let baseText = block.text
            requestFocus(
                ctx, ed, blockId: pid,
                caret: baseText.count, selLen: 0
            ) { ok in
                out.assertions.append(a(
                    "focus_claimed", ok,
                    "editing=\(pid)",
                    ed.editingBlockId ?? "none"))
                guard let tv = ed.tvForBlock(pid)
                else {
                    out.ok = false
                    out.note = "no text view for block"
                    done(out)
                    return
                }
                // 前提显式化（fix_undo_step7_
                // adjudicate 裁定，2026-11-30）：
                // 本步意图「文末键入」，但入步选
                // 区为步 6 终态 @0+0（幻影步会话
                // 三连以 caret 0 认领、其末次
                // undo 按条目所附 @0+0 恢复——
                // 皆设计内行为）；requestFocus
                // 的完成判据只覆盖 editingBlockId
                // （其契约 = 等 didBeginEditing
                // 落定），块已在编辑中时可零焦点
                // 事件「成功」返回、落点不在判据
                // 内。0.9.80 装机步 7 两红即此：
                // 庚落在现光标 0 处入文本首，撤
                // 销按馈入所记 0+0 恢复——应用两
                // 面均按其记录忠实执行，坏的是
                // 场景前提未立未验。故键入前显
                // 式落文末并回读断言（判据本体
                // real_path_type_in_model /
                // caret_restored 一字未动）。
                let wantCaret = (baseText as NSString)
                    .length
                tv.selectedRange = NSRange(
                    location: wantCaret, length: 0)
                out.assertions.append(a(
                    "caret_at_end_before_type",
                    tv.selectedRange.location
                        == wantCaret
                        && tv.selectedRange.length
                            == 0,
                    "sel=\(wantCaret)+0",
                    "sel=\(tv.selectedRange.location)"
                        + "+\(tv.selectedRange.length)"))
                typeViaDelegateChain(tv, "庚")
                let typedText = baseText + "庚"
                let liveAfterType = Self.block(ed, pid)
                out.assertions.append(a(
                    "real_path_type_in_model",
                    liveAfterType?.text == typedText,
                    typedText,
                    liveAfterType?.text ?? "none"))
                ed.undo()
                var streak = 0
                ctx.poll(timeoutMs: 5000) {
                    // 整表换实例后视图以现取为准
                    // （行身份恒 id、实例恒同体，
                    // 现取只防陈旧引用误判）。
                    if let now = ed.tvForBlock(pid),
                       now.text == baseText
                        && now.isFirstResponder {
                        streak += 1
                    } else {
                        streak = 0
                    }
                    return streak >= 2
                } done: { ok2 in
                    let now = ed.tvForBlock(pid)
                    out.assertions.append(a(
                        "view_reverts_while_focused",
                        ok2, "tv=\(baseText) focused",
                        "tv=\(now?.text ?? "nil") "
                            + "fr=\(now?.isFirstResponder ?? false)"))
                    out.assertions.append(a(
                        "caret_restored",
                        now?.selectedRange.location
                            == wantCaret
                            && now?.selectedRange.length
                                == 0,
                        "sel=\(wantCaret)+0",
                        "sel=\(now?.selectedRange.location ?? -1)"
                            + "+\(now?.selectedRange.length ?? -1)"))
                    if let now {
                        typeViaDelegateChain(now, "辛")
                        typeViaDelegateChain(now, "\n")
                    }
                    ctx.poll(timeoutMs: 5000) {
                        ed.blocks.contains {
                            $0.text.contains("辛")
                        }
                    } done: { ok3 in
                        let joined = ed.blocks
                            .map { $0.text }
                            .joined(separator: "|")
                        out.assertions.append(a(
                            "post_undo_type_survives_split",
                            ok3,
                            "辛 retained in model",
                            joined))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 钳制与单消费：todo 勾选连翻 105 次（每次
    /// 变更经漏斗压栈、键交替不触去重）——钳制
    /// 行出现且深度恒 100；其后一次 undo 恰退
    /// 一格（步行恰 1 条）、一次 redo 恰回一格
    /// （F-12 的场景面切片：一次漏斗调用 = 一
    /// 步；物理投递的单发性不在证据面）。
    static func clampStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "history clamps at 100"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let tid = (ctx.store["blockIdByType"]
                    as? [String: String])?["todo"],
                  let todo = block(ed, tid)
            else {
                out.ok = false
                out.note = "todo block missing"
                done(out)
                return
            }
            let startChecked = todo.checked
            for _ in 0..<105 {
                ed.toggleTodoChecked(todo)
            }
            out.assertions.append(a(
                "toggles_flipped_odd",
                todo.checked == !startChecked,
                "\(!startChecked)",
                "\(todo.checked)"))
            let clamps = ctx.windowEntries().filter {
                $0.text.contains("EDIT undo core clamp")
            }
            out.assertions.append(a(
                "clamp_logged", !clamps.isEmpty,
                ">=1 clamp line",
                clamps.last?.text ?? "none"))
            out.assertions.append(a(
                "clamp_depth_100",
                clamps.last?.text
                    .contains("depth=100") == true,
                "depth=100",
                clamps.last?.text ?? "none"))
            ed.undo()
            let t1 = block(ed, tid)
            out.assertions.append(a(
                "single_undo_one_step",
                t1?.checked == startChecked,
                "\(startChecked)",
                "\(t1?.checked ?? !startChecked)"))
            let undoLines = ctx.windowEntries()
                .filter {
                    $0.text.contains("EDIT undo 余栈")
                }
            out.assertions.append(a(
                "single_undo_one_line",
                undoLines.count == 1, "1",
                "\(undoLines.count)"))
            ed.redo()
            let t2 = block(ed, tid)
            out.assertions.append(a(
                "single_redo_one_step",
                t2?.checked == !startChecked,
                "\(!startChecked)",
                "\(t2?.checked ?? startChecked)"))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }
}

// ── EDT-60 图片块在席塞图（fix_image_card_load）：
// image_block_seated_load ──
// 斜杠建空图片块（闩锁旧形态在此把 failed 打
// 死）→ 程序化走 replaceImage 塞夹具图 → 全程
// 不重进备忘、断言键控重载当场出图（IMG reload
// 行 + 注册面 tone）；末步完整性抽样：同篇
// gallery 存量三图 tone 各归其项、不串件。图
// 面以 fid/块 id 为 instance 注册，ctx.state
// 只寻 instance "-"，故场景经注册表直读（既
// 有面限制，见 fix 报告）。

enum UITestScenarioImageSeated {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            slashBuildStep(),
            seatImageStep(),
            integrityStep(),
            UITestShared.closeStep(),
        ]
    }

    static func slashBuildStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "slash builds empty image block") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = (ctx.store[
                    "paragraphIds"]
                    as? [String])?.first,
                  let block = ed.blocks.first(
                    where: { $0.id == pid })
            else {
                out.ok = false
                out.note = "fixture block missing"
                done(out)
                return
            }
            ctx.store["imageBlockId"] = pid
            UITestShared.feedBlockText(
                ed, block, "/")
            ctx.waitDiag(
                pattern: "SLASH open",
                timeoutMs: 5000) { lines in
                out.assertions.append(a(
                    "slash_open_logged",
                    !lines.isEmpty,
                    "SLASH open x1",
                    lines.first?.text ?? "none"))
                UITestShared.feedBlockText(
                    ed, block, "/tp")
                ctx.waitState(
                    surface: "editor.slashPanel",
                    key: "selAct",
                    equals: "image",
                    timeoutMs: 5000) { ok, _ in
                    out.assertions.append(a(
                        "image_cmd_selected", ok,
                        "image",
                        ctx.state(
                            "editor.slashPanel",
                            "selAct") ?? "none"))
                    ctx.surface("editor.slashPanel")?
                        .actions["applySelected"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        guard let b = ed.blocks.first(
                            where: { $0.id == pid })
                        else { return false }
                        return b.type == "image"
                            && b.fileId == nil
                            && b.imageURL == nil
                    } done: { okConv in
                        let b = ed.blocks.first(
                            where: { $0.id == pid })
                        out.assertions.append(a(
                            "block_now_empty_image",
                            okConv, "image/nil",
                            "\(b?.type ?? "none")/"
                            + "\(b?.fileId ?? "nil")"))
                        ctx.poll(timeoutMs: 5000) {
                            faceState(
                                "image.block", pid,
                                "hasImage") == "false"
                        } done: { okFace in
                            out.assertions.append(a(
                                "block_face_no_image",
                                okFace, "false",
                                faceState(
                                    "image.block", pid,
                                    "hasImage")
                                    ?? "none"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                }
            }
        }
    }

    static func seatImageStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "replaceImage seats photo") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let bid = ctx.store[
                    "imageBlockId"] as? String
            else {
                out.ok = false
                out.note = "no seated editor/block"
                done(out)
                return
            }
            let fid = "att-" + UUID().uuidString
                .prefix(12).lowercased()
            let put = UITestFixtureTemplate
                .solidPNG(255, 0, 255).map {
                    ctx.library.putAttachment(
                        fid, $0, name: "uitest.png")
                } ?? false
            out.assertions.append(a(
                "fixture_png_put", put,
                "true", "\(put)"))
            guard put else {
                out.ok = false
                done(out)
                return
            }
            ed.replaceImageBlockId = bid
            ed.replaceImage(fileId: fid)
            ctx.waitDiag(
                pattern: "IMG reload fid=\(fid)",
                timeoutMs: 5000) { lines in
                out.assertions.append(a(
                    "reload_logged", !lines.isEmpty,
                    "IMG reload fid=\(fid)",
                    lines.first?.text ?? "none"))
                ctx.poll(timeoutMs: 5000) {
                    faceState("image.block", bid,
                              "hasImage") == "true"
                        && faceState("image.block",
                                     bid, "tone")
                            == "ff00ff"
                        && faceState("image.block",
                                     bid, "failed")
                            == "false"
                } done: { okImg in
                    out.assertions.append(a(
                        "image_shows_in_place", okImg,
                        "true/ff00ff/false",
                        "\(faceState("image.block", bid, "hasImage") ?? "none")/"
                        + "\(faceState("image.block", bid, "tone") ?? "none")/"
                        + "\(faceState("image.block", bid, "failed") ?? "none")"))
                    // 不重进：编辑器仍在席同篇（全
                    // 程未 close/open，结构即证）。
                    let still = UITestShared
                        .seatedEditor(ctx)
                    out.assertions.append(a(
                        "editor_still_seated",
                        still != nil,
                        "seated \(ctx.fixtureId)",
                        still != nil
                            ? "seated" : "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    static func integrityStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "stock attachments unmixed") {
            ctx, done in
            var out = UITestStepOutcome()
            let fids = UITestFixtureTemplate
                .mediaFids
            let tones = UITestFixtureTemplate
                .mediaTones
            ctx.poll(timeoutMs: 5000) {
                zip(fids, tones).allSatisfy {
                    fid, tone in
                    faceState("image.item", fid,
                              "hasImage") == "true"
                        && faceState("image.item",
                                     fid, "tone")
                            == tone
                }
            } done: { ok in
                let actual = fids.map {
                    faceState("image.item", $0,
                              "tone") ?? "none"
                }.joined(separator: "/")
                out.assertions.append(a(
                    "stock_tones_intact", ok,
                    tones.joined(separator: "/"),
                    actual))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── EDT-61 gallery 图随项（fix_image_card_load）：
// gallery_items_follow ──
// 基线三瓦 tone 各归其项 → 删首项后模型余
// [gb, gc] 且注册面无红图残留（图随位则 gb
// 面呈红、判红）→ 换首项为黄图后新图当场出、
// 末项 tone 不变（存量不串件）。

enum UITestScenarioGalleryFollow {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    static func galleryId(
        _ ctx: UITestRunContext) -> String? {
        (ctx.store["blockIdByType"]
            as? [String: String])?["gallery"]
    }

    static func itemsFids(
        _ ed: EditorModel, _ gid: String)
        -> [String] {
        guard let b = ed.blocks.first(
                where: { $0.id == gid }),
              let items = (b.node["attrs"]
                as? [String: Any])?["items"]
                as? [[String: Any]]
        else { return [] }
        return items.map {
            $0["fileId"] as? String ?? ""
        }
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            baselineStep(),
            removeStep(),
            followStep(),
            replaceStep(),
            UITestShared.closeStep(),
        ]
    }

    static func baselineStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "gallery baseline tones") {
            ctx, done in
            var out = UITestStepOutcome()
            let fids = UITestFixtureTemplate
                .mediaFids
            let tones = UITestFixtureTemplate
                .mediaTones
            ctx.poll(timeoutMs: 5000) {
                zip(fids, tones).allSatisfy {
                    fid, tone in
                    faceState("image.item", fid,
                              "hasImage") == "true"
                        && faceState("image.item",
                                     fid, "tone")
                            == tone
                }
            } done: { ok in
                let actual = fids.map {
                    faceState("image.item", $0,
                              "tone") ?? "none"
                }.joined(separator: "/")
                out.assertions.append(a(
                    "baseline_tones", ok,
                    tones.joined(separator: "/"),
                    actual))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func removeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "remove first gallery item") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let gid = galleryId(ctx)
            else {
                out.ok = false
                out.note = "no seated editor/gallery"
                done(out)
                return
            }
            ed.applyGalleryRemove(
                blockId: gid, index: 0)
            let left = itemsFids(ed, gid)
            let want = Array(UITestFixtureTemplate
                .mediaFids.dropFirst())
            out.assertions.append(a(
                "model_items_after_remove",
                left == want,
                want.joined(separator: "/"),
                left.joined(separator: "/")))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    static func followStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "tiles follow items") {
            ctx, done in
            var out = UITestStepOutcome()
            let gb = UITestFixtureTemplate
                .mediaFids[1]
            let gc = UITestFixtureTemplate
                .mediaFids[2]
            ctx.poll(timeoutMs: 5000) {
                let gbOk = faceState(
                    "image.item", gb, "tone")
                    == "00ff00"
                let gcOk = faceState(
                    "image.item", gc, "tone")
                    == "0000ff"
                // 红残留扫描只认画廊瓦实例
                // （裸 fid 键集）：image.item
                // 键空间已按地标域分键（fix_
                // bridge_verify_followups），
                // 封面/链接/附件面实例带域前
                // 缀、不入瓦面判读——封面派生
                // 随项变色是首页自身语义。
                let redLeft = UITestRegistry
                    .shared.all()
                    .filter {
                        $0.id == "image.item"
                            && UITestFixtureTemplate
                                .mediaFids.contains(
                                    $0.instance)
                    }
                    .contains {
                        $0.state["tone"]?()
                            == "ff0000"
                    }
                return gbOk && gcOk && !redLeft
            } done: { ok in
                out.assertions.append(a(
                    "tiles_follow_items", ok,
                    "gb=00ff00/gc=0000ff/no-red",
                    "gb=\(faceState("image.item", gb, "tone") ?? "none")"
                    + "/gc=\(faceState("image.item", gc, "tone") ?? "none")"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func replaceStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "replace tile loads new") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let gid = galleryId(ctx)
            else {
                out.ok = false
                out.note = "no seated editor/gallery"
                done(out)
                return
            }
            let gd = "att-uitest-gd"
            let gc = UITestFixtureTemplate
                .mediaFids[2]
            let put = UITestFixtureTemplate
                .solidPNG(255, 255, 0).map {
                    ctx.library.putAttachment(
                        gd, $0, name: gd + ".png")
                } ?? false
            out.assertions.append(a(
                "fixture_png_put", put,
                "true", "\(put)"))
            guard put else {
                out.ok = false
                done(out)
                return
            }
            ed.applyGalleryReplace(
                blockId: gid, index: 0, fileId: gd)
            ctx.poll(timeoutMs: 5000) {
                faceState("image.item", gd,
                          "hasImage") == "true"
                    && faceState("image.item", gd,
                                 "tone") == "ffff00"
                    && faceState("image.item", gc,
                                 "tone") == "0000ff"
            } done: { ok in
                out.assertions.append(a(
                    "replaced_tile_shows_new", ok,
                    "gd=ffff00/gc=0000ff",
                    "gd=\(faceState("image.item", gd, "tone") ?? "none")"
                    + "/gc=\(faceState("image.item", gc, "tone") ?? "none")"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── EDT-63 gallery 有图态追加（fix_native_
// gallery_batch，审计 audit_native_gallery_add
// §4）：gallery_add_append ──
// .media 夹具三项先摘至 1 项立基线 → 经选图
// sheet 消费同路（Library.putAttachment 正式
// 写面 + EditorModel.applyGalleryAdd 本体，与
// CardEditSheets 回调逐式同路、绕 PHPicker 系
// 统面）追加 2 项 → 模型序 [ga, gx, gy]（尾附
// 语义、非插入/替换）→ 新瓦当场出图且存量
// tone 不变 → 落盘回读（notesGet）同序 → 关
// 编重进仍在。夹具自洁走驱动快照复原（同
// EDT-60/61 口径，附件字节只摘引用不另清）。
// 块数不变式（fix_gallery_skeleton_spawn 扩）：
// 摘/加/落盘/重进四点全文档块清单（id:type
// 序）逐值对账——加图只许改目标块 items，
// 块清单恒等；任一新块（含空 gallery）混入
// 即红。此景旧版只断言目标块 items，块总数
// 不在断言面内，用户实报的「加图后下方多出
// 空画廊」形态在景内不可见，扩面于此。

enum UITestScenarioGalleryAddAppend {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    static func galleryId(
        _ ctx: UITestRunContext) -> String? {
        (ctx.store["blockIdByType"]
            as? [String: String])?["gallery"]
    }

    static func itemsFids(
        _ ed: EditorModel, _ gid: String)
        -> [String] {
        guard let b = ed.blocks.first(
                where: { $0.id == gid }),
              let items = (b.node["attrs"]
                as? [String: Any])?["items"]
                as? [[String: Any]]
        else { return [] }
        return items.map {
            $0["fileId"] as? String ?? ""
        }
    }

    /// 落盘回读（notesGet 正式读面）：夹具篇
    /// gallery 块的落盘项序（blockDict 原子块
    /// items 直出 fileId）。
    static func persistedFids(
        _ ctx: UITestRunContext, _ gid: String)
        -> [String] {
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            let blocks = p["blocks"]
                as? [[String: Any]] ?? []
            guard let b = blocks.first(where: {
                ($0["id"] as? String) == gid
            }), let items = b["items"]
                as? [[String: Any]]
            else { return [] }
            return items.map {
                $0["fileId"] as? String ?? ""
            }
        case .failure:
            return []
        }
    }

    /// 全文档块清单（模型面，id:type 序）：
    /// 块数不变式的对账基线与逐点读数同式。
    static func blockList(
        _ ed: EditorModel) -> [String] {
        ed.blocks.map { "\($0.id):\($0.type)" }
    }

    /// 全文档块清单（落盘面，notesGet 正式读
    /// 面）：id:type 序，与模型面同式对账。
    static func persistedBlockList(
        _ ctx: UITestRunContext) -> [String] {
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            let blocks = p["blocks"]
                as? [[String: Any]] ?? []
            return blocks.map {
                "\(($0["id"] as? String) ?? "?")"
                + ":\(($0["type"] as? String) ?? "?")"
            }
        case .failure:
            return []
        }
    }

    static let newFids = ["att-uitest-gx",
                          "att-uitest-gy"]
    static let newColors: [(Int, Int, Int)] = [
        (255, 0, 255), (0, 255, 255),
    ]
    static let newTones = ["ff00ff", "00ffff"]

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            trimStep(),
            appendStep(),
            tilesStep(),
            persistStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            reenterStep(),
            UITestShared.closeStep(),
        ]
    }

    static func trimStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "trim gallery to one item") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let gid = galleryId(ctx)
            else {
                out.ok = false
                out.note = "no seated editor/gallery"
                done(out)
                return
            }
            // 块清单基线在摘项前立（摘/加同为
            // items 面变更、不许动块清单）。
            let base = blockList(ed)
            ctx.store["gaBlockList"] = base
            ed.applyGalleryRemove(
                blockId: gid, index: 2)
            ed.applyGalleryRemove(
                blockId: gid, index: 1)
            let left = itemsFids(ed, gid)
            let want = [UITestFixtureTemplate
                .mediaFids[0]]
            out.assertions.append(a(
                "trimmed_to_one",
                left == want,
                want.joined(separator: "/"),
                left.joined(separator: "/")))
            let afterTrim = blockList(ed)
            out.assertions.append(a(
                "block_list_unchanged_after_trim",
                afterTrim == base,
                base.joined(separator: "/"),
                afterTrim.joined(separator: "/")))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    static func appendStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "append two via sheet path") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let gid = galleryId(ctx)
            else {
                out.ok = false
                out.note = "no seated editor/gallery"
                done(out)
                return
            }
            // sheet 消费同路：逐张 putAttachment
            // 正式写面 → applyGalleryAdd 本体
            // （CardEditSheets 回调同式）。
            var fids: [String] = []
            var putAll = true
            for (fid, rgb) in zip(newFids,
                                  newColors) {
                let ok = UITestFixtureTemplate
                    .solidPNG(rgb.0, rgb.1, rgb.2)
                    .map {
                        ctx.library.putAttachment(
                            fid, $0,
                            name: fid + ".png")
                    } ?? false
                if ok { fids.append(fid) }
                else { putAll = false }
            }
            out.assertions.append(a(
                "fixture_pngs_put", putAll,
                "true", "\(putAll)"))
            guard putAll else {
                out.ok = false
                done(out)
                return
            }
            ed.applyGalleryAdd(blockId: gid,
                               fileIds: fids)
            let now = itemsFids(ed, gid)
            let want = [UITestFixtureTemplate
                .mediaFids[0]] + newFids
            out.assertions.append(a(
                "items_1_to_3_appended",
                now == want,
                want.joined(separator: "/"),
                now.joined(separator: "/")))
            let base = ctx.store["gaBlockList"]
                as? [String] ?? []
            let afterAdd = blockList(ed)
            out.assertions.append(a(
                "block_list_unchanged_after_add",
                afterAdd == base,
                base.joined(separator: "/"),
                afterAdd.joined(separator: "/")))
            ctx.waitDiag(
                pattern: "EDIT gallery add "
                    + "\(gid) +2",
                timeoutMs: 5000) { lines in
                out.assertions.append(a(
                    "add_diag_logged",
                    !lines.isEmpty,
                    "EDIT gallery add +2 x1",
                    lines.first?.text ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func tilesStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "appended tiles render") {
            ctx, done in
            var out = UITestStepOutcome()
            let ga = UITestFixtureTemplate
                .mediaFids[0]
            ctx.poll(timeoutMs: 5000) {
                let stockOk = faceState(
                    "image.item", ga, "tone")
                    == "ff0000"
                let newOk = zip(newFids, newTones)
                    .allSatisfy { fid, tone in
                        faceState("image.item",
                                  fid, "hasImage")
                            == "true"
                            && faceState(
                                "image.item", fid,
                                "tone") == tone
                    }
                return stockOk && newOk
            } done: { ok in
                // actual 分层复合读数（fix_
                // bridge_verify_followups）：
                // 条目缺失/未出图/失败/tone
                // 逐瓦分开回报——旧形态只回
                // tone 一值，条目缺失与未载
                // 同印 none、断层不可定位。
                let actual = ([ga] + newFids).map {
                    fid -> String in
                    guard let e = UITestRegistry
                        .shared.entry(
                            id: "image.item",
                            instance: fid)
                    else { return "missing" }
                    let hi = e.state["hasImage"]?()
                        ?? "?"
                    let fl = e.state["failed"]?()
                        ?? "?"
                    let tn = e.state["tone"]?()
                        ?? "?"
                    return "img=\(hi)/fail=\(fl)"
                        + "/tone=\(tn)"
                }.joined(separator: " | ")
                out.assertions.append(a(
                    "appended_tiles_render", ok,
                    "ff0000/ff00ff/00ffff",
                    actual))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func persistStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "append persisted") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let gid = galleryId(ctx) else {
                out.ok = false
                out.note = "no gallery id"
                done(out)
                return
            }
            let want = [UITestFixtureTemplate
                .mediaFids[0]] + newFids
            ctx.poll(timeoutMs: 5000) {
                persistedFids(ctx, gid) == want
            } done: { ok in
                out.assertions.append(a(
                    "persisted_items", ok,
                    want.joined(separator: "/"),
                    persistedFids(ctx, gid)
                        .joined(separator: "/")))
                // 落盘块清单与基线逐值对账（与
                // items 同一次落盘写、items 已达
                // 即清单同批落定）。
                let base = ctx.store["gaBlockList"]
                    as? [String] ?? []
                let persisted = persistedBlockList(ctx)
                out.assertions.append(a(
                    "persisted_block_list_unchanged",
                    persisted == base,
                    base.joined(separator: "/"),
                    persisted.joined(separator: "/")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func reenterStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "reenter items intact") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let gid = galleryId(ctx)
            else {
                out.ok = false
                out.note = "no seated editor/gallery"
                done(out)
                return
            }
            let now = itemsFids(ed, gid)
            let want = [UITestFixtureTemplate
                .mediaFids[0]] + newFids
            out.assertions.append(a(
                "reenter_items",
                now == want,
                want.joined(separator: "/"),
                now.joined(separator: "/")))
            let base = ctx.store["gaBlockList"]
                as? [String] ?? []
            let afterReenter = blockList(ed)
            out.assertions.append(a(
                "block_list_unchanged_after_reenter",
                afterReenter == base,
                base.joined(separator: "/"),
                afterReenter.joined(separator: "/")))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }
}

// ── 几何探针（U2 五件 + U5 P4 + 标题几何，矩阵 §6.1/§6.4）──
// uitest_measure 的实装：探针只出数 + 落定标，
// 判读（期望式/阈值）在场景与调用方。量测一律
// 走 BlockState/注册面的既有量测通道，不新开
// 第二套读数路径。
//
// 几何前提账（逐项，落码与断言同读）：
// ① 坐标系：编辑器内帧恒 editorScroll 命名空间
//   （BlockState frameMinX/frameMinY/rowW/height
//   与 face 四值同系）；首页行帧恒 window 坐标
//   （home.row frameInWindow = 行 GeometryReader
//   的 .global 帧）。两系不混算，payload 逐探针
//   标 coords。
// ② 落定口径：探针内两读——首读后泵主 runloop
//   0.15s 复读，全部数值字段两读差 ≤0.5pt 才标
//   settled=true；动画中的帧不作落定数（标
//   settled=false 只出数）。动画过程断言不用探
//   针（帧数口径是 Web 侧手段，原生无等价面）。
// ③ 正文列基准（P1）：在席编辑器内最宽行派生
//   ——文本行恒满列宽、卡面恒内缩或等宽，故最宽
//   行的左右缘即正文列左右缘；无任何已量测行时
//   回 surface_missing，不以视口宽充数。
// ④ 面帧判读：faceRadius 哨兵 −2（未回报）/
//   faceW == 0 时探针回 surface_missing；−1 =
//   面在子视图（image/gallery），帧值仍为行内
//   分支实测（卡槽 = 行盒全宽，2026-11-28 卡
//   内几何改判后 image/gallery 36 内缩退役），
//   半径无行级单值。
// ⑤ lift 框（P2）：渲染本体 = 面经 LiftFrame 以
//   .padding(−Radius.liftInset) 外扩 + 按面尺寸
//   liftScale 缩放；探针回的 liftFrame 是未缩放
//   派生帧（标 derived），主判读 = 面相对行盒的
//   四边内缩量（实测）与每边间隙期望 4 的关系。

enum UITestProbes {

    static let ids = [
        "card_alignment", "lift_gaps",
        "menu_panel", "slash_panel",
        "radius_derivation", "home_geometry",
        "title_geometry", "statusbar_appearance",
        "statusbar_band",
    ]

    static func run(
        _ probe: String, args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        switch probe {
        case "card_alignment":
            return twoRead { cardAlignment(args) }
        case "lift_gaps":
            return twoRead { liftGaps(args) }
        case "menu_panel":
            return twoRead { menuPanel() }
        case "slash_panel":
            return twoRead { slashPanel() }
        case "radius_derivation":
            return twoRead { radiusDerivation() }
        case "home_geometry":
            return twoRead { homeGeometry() }
        case "title_geometry":
            return twoRead { titleGeometry() }
        case "statusbar_appearance":
            return statusbarAppearance()
        case "statusbar_band":
            return twoRead { statusbarBand() }
        default:
            return .failure(.invalidParams(
                "unknown probe: \(probe)"))
        }
    }

    // ── 落定两读 ──

    /// 首读 → 泵主 runloop 0.15s → 复读；复读值
    /// 为 payload，两读数值差 ≤0.5 标 settled。
    /// 失败结果不泵（错误即时回）。
    private static func twoRead(
        _ build: () -> Result<[String: Any],
                              BridgeToolError>
    ) -> Result<[String: Any], BridgeToolError> {
        let first = build()
        guard case .success(let a) = first else {
            return first
        }
        RunLoop.current.run(
            until: Date().addingTimeInterval(0.15))
        switch build() {
        case .failure(let e):
            return .failure(e)
        case .success(var b):
            b["settled"] = numericallyClose(a, b)
            return .success(b)
        }
    }

    /// 递归数值比对：字典内全部 NSNumber 字段两
    /// 读差 ≤0.5（字符串/布尔不参与落定判）。
    private static func numericallyClose(
        _ a: Any, _ b: Any) -> Bool {
        if let x = a as? NSNumber,
           let y = b as? NSNumber {
            return abs(x.doubleValue - y.doubleValue)
                <= 0.5
        }
        if let x = a as? [String: Any],
           let y = b as? [String: Any] {
            for (k, v) in x {
                guard let w = y[k],
                      numericallyClose(v, w) else {
                    return false
                }
            }
            return true
        }
        if let x = a as? [Any], let y = b as? [Any] {
            guard x.count == y.count else {
                return false
            }
            return zip(x, y).allSatisfy {
                numericallyClose($0, $1)
            }
        }
        return true
    }

    // ── 共用读数 ──

    private static func missing(
        _ what: String) -> BridgeToolError {
        BridgeToolError(
            code: "surface_missing",
            message: what)
    }

    private static func seatedEditor()
        -> EditorModel? {
        EditorSeatRegistry.shared.currentEditor
    }

    private static func block(
        _ ed: EditorModel, _ args: [String: Any]
    ) -> Result<BlockState, BridgeToolError> {
        guard let bid = args["blockId"] as? String,
              !bid.isEmpty else {
            return .failure(.invalidParams(
                "blockId required"))
        }
        guard let b = ed.blocks.first(
            where: { $0.id == bid }) else {
            return .failure(missing(
                "block not in seated editor: "
                + bid))
        }
        return .success(b)
    }

    private static func frameDict(
        minX: CGFloat, minY: CGFloat,
        w: CGFloat, h: CGFloat) -> [String: Any] {
        [
            "minX": Double(minX),
            "minY": Double(minY),
            "w": Double(w),
            "h": Double(h),
            "maxX": Double(minX + w),
            "maxY": Double(minY + h),
        ]
    }

    private static func rowFrame(
        _ b: BlockState) -> [String: Any] {
        frameDict(minX: b.frameMinX,
                  minY: b.frameMinY,
                  w: b.rowW, h: b.height)
    }

    /// 卡面帧：未回报（faceW == 0 或半径哨兵
    /// −2）回 nil，消费方据此转 surface_missing。
    private static func faceFrame(
        _ b: BlockState) -> [String: Any]? {
        guard b.faceW > 0, b.faceRadius != -2
        else { return nil }
        return frameDict(minX: b.faceMinX,
                         minY: b.faceMinY,
                         w: b.faceW, h: b.faceH)
    }

    // ── SB statusbar_appearance /
    // statusbar_band（fix_statusbar_appearance_
    // toggle）──
    // 状态栏两格：appearance 格编程翻转窗口外
    // 观覆盖（不滚动、不调任何引擎入口），量测
    // 引擎现答翻转的延迟与 Diag 外观翻转行——
    // 零滚动由构造保证（探针从不调 input-
    // Changed/滚动入口），旧形态下带内容面永
    // 不翻转（延迟 = ∞）即红；band 格对 key
    // window 图层直采带区条带，回采样实色/亮
    // 度/采样口径决议与引擎现答——文本类深色
    // 面（日志视窗）误判的仲裁仪器。

    /// key window（镜像根面读取法：已连接场
    /// 景的窗口集中取 isKeyWindow 优先）。
    private static func keyWindow() -> UIWindow? {
        let windows = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        return windows.first(where: { $0.isKeyWindow })
            ?? windows.first
    }

    private static func statusbarAppearance()
        -> Result<[String: Any], BridgeToolError> {
        let engine = StatusBarEngine.shared
        guard let win = keyWindow() else {
            return .failure(missing(
                "key window unavailable"))
        }
        let original = win.overrideUserInterfaceStyle
        let first = engine.currentStyle
        func statusbarLines() -> [String] {
            DiagLog.shared.today.filter {
                $0.text.contains("STATUSBAR")
            }.map { $0.text }
        }
        func pump(until deadline: TimeInterval,
                  cond: () -> Bool) {
            let end = Date().addingTimeInterval(deadline)
            while Date() < end {
                if cond() { return }
                RunLoop.current.run(
                    until: Date()
                        .addingTimeInterval(0.02))
            }
        }
        func styleLabel(
            _ s: UIUserInterfaceStyle) -> String {
            switch s {
            case .dark: return "dark"
            case .light: return "light"
            default: return "unspecified"
            }
        }
        // 两相：按有效 trait 翻到对侧 → 量测翻
        // 转；恢复原覆盖 → 再量测。翻转判据 =
        // 引擎现答变化（内容决定目标值，探针不
        // 预设目标风格）。
        let effective = win.traitCollection
            .userInterfaceStyle
        var phases: [[String: Any]] = []
        for target in [
            effective == .dark
                ? UIUserInterfaceStyle.light : .dark,
            original,
        ] {
            let before = engine.currentStyle
            let linesBefore = statusbarLines().count
            let t0 = Date()
            win.overrideUserInterfaceStyle = target
            pump(until: 1.0) {
                engine.currentStyle != before
            }
            let latencyMs = Int(Date()
                .timeIntervalSince(t0) * 1000)
            let flipLines = statusbarLines()
                .dropFirst(linesBefore).filter {
                    $0.contains("STATUSBAR flip")
                        && $0.contains(
                            "trigger=appearance")
                }
            phases.append([
                "target": styleLabel(target),
                "from": StatusBarEngine.name(before),
                "to": StatusBarEngine.name(
                    engine.currentStyle),
                "flipped": engine.currentStyle != before,
                "latencyMs": latencyMs,
                "withinBound": engine.currentStyle
                    != before && latencyMs <= 500,
                "appearanceFlipLines": flipLines.count,
            ])
        }
        win.overrideUserInterfaceStyle = original
        pump(until: 0.3) { false }
        let lines = statusbarLines()
        return .success([
            "firstStyle": StatusBarEngine.name(first),
            "restoredStyle": StatusBarEngine.name(
                engine.currentStyle),
            "boundMs": 500,
            "phases": phases,
            "lastLine": lines.last ?? "",
        ])
    }

    private static func statusbarBand()
        -> Result<[String: Any], BridgeToolError> {
        guard let win = keyWindow() else {
            return .failure(missing(
                "key window unavailable"))
        }
        let bandH = win.windowScene?
            .statusBarManager?.statusBarFrame.height
            ?? 0
        let outcome = StatusBarPixel.bandStrip(
            layer: win.layer, bandH: bandH)
        var out: [String: Any] = [
            "bandH": Double(bandH),
            "engineStyle": StatusBarEngine.name(
                StatusBarEngine.shared.currentStyle),
        ]
        switch outcome {
        case .measured(let color):
            var r: CGFloat = 0, g: CGFloat = 0
            var b: CGFloat = 0, a: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b,
                         alpha: &a)
            out["outcome"] = "measured"
            out["rgb"] = [
                "r": Double(r), "g": Double(g),
                "b": Double(b),
            ]
            // 覆盖语义已折进 outcome 本身（覆盖
            // < 半幅回 .notCovered，见 bandStrip
            // 口径），无独立 covered 读数。
            if let lum = StatusBarEngine
                .luminance(of: color) {
                out["lum"] = lum
                out["sampleStyle"] = lum
                    > StatusBarParams
                        .luminanceThreshold
                    ? "dark" : "light"
            }
        case .notReady:
            out["outcome"] = "notReady"
        case .notCovered:
            out["outcome"] = "notCovered"
        case .failed(let reason):
            out["outcome"] = "failed:\(reason.rawValue)"
        }
        let lines = DiagLog.shared.today.filter {
            $0.text.contains("STATUSBAR")
        }
        out["lastLine"] = lines.last?.text ?? ""
        return .success(out)
    }

    // ── P5 title_geometry（fix_title_center_
    // short_text）──
    // 标题胶囊几何：胶囊帧走注册面 frameIn-
    // Window（窗口坐标），字段帧/字形块两缘/
    // 插入点走 editor.titleCapsule 的 title-
    // Geometry 状态键（源 TitleFieldControl
    // 对设备布局的真读：convert + caretRect）。
    // 偏差以胶囊中心为原点逐项出数，判读在场
    // 景与调用方。截断态呈现者是覆盖层、字段
    // 字形读数不代表呈现——payload 以
    // truncated 标注，字形偏差仅 truncated=
    // false 时有判读义；空标题（占位呈现）字
    // 形块无文本输入面可量，回 caretDev 与字
    // 段帧偏差（占位墨迹的居中由帧 + 段落样
    // 式 T24-11 合成判读）。空标题时另透
    // placeholderL/R（读源 p=：占位字形块
    // 两缘派生，fix_title_caret_start）：
    // 占位格据此以块起始缘为参照判读插入
    // 点落点（系统原行为 = 开头位）；caretDev
    // 只作读数保留、场景不再以之判占位格
    // （以胶囊中心量光标的旧量法已随用户
    // 裁定退役）。非空时另透
    // selectionCaretX（当前选区起点插入点
    // 的窗口 x，fix_title_caret_center）：
    // 短编辑格据此单独判读真字 caret 是否
    // 骑在字形块上（块外即环外回潮）。

    private static func titleGeometry()
        -> Result<[String: Any], BridgeToolError> {
        guard let cap = UITestRegistry.shared
            .entry(id: "editor.titleCapsule",
                   instance: "-") else {
            return .failure(missing(
                "editor.titleCapsule not "
                + "registered"))
        }
        guard let frame = cap.frameInWindow()
        else {
            return .failure(missing(
                "editor.titleCapsule frame "
                + "unavailable"))
        }
        guard let raw = cap.state[
            "titleGeometry"]?(), !raw.isEmpty
        else {
            return .failure(missing(
                "title field geometry "
                + "unavailable"))
        }
        var fieldX: Double?
        var fieldW: Double?
        var glyphL: Double?
        var glyphR: Double?
        var caretX: Double?
        var selectionCaretX: Double?
        var placeholderL: Double?
        var placeholderR: Double?
        var fieldFontSize: Double?
        var placeholderFontSize: Double?
        var textRectX: Double?
        var textRectW: Double?
        for part in raw.split(separator: ";") {
            let kv = part.split(
                separator: "=", maxSplits: 1)
            guard kv.count == 2 else { continue }
            let vals = kv[1]
                .split(separator: ",")
                .map { Double(String($0)) }
            switch kv[0] {
            case "f":
                if vals.count == 2 {
                    fieldX = vals[0]
                    fieldW = vals[1]
                }
            case "g":
                if vals.count == 2 {
                    glyphL = vals[0]
                    glyphR = vals[1]
                }
            case "c":
                if vals.count == 1 {
                    caretX = vals[0]
                }
            case "s":
                if vals.count == 1 {
                    selectionCaretX = vals[0]
                }
            case "p":
                if vals.count == 2 {
                    placeholderL = vals[0]
                    placeholderR = vals[1]
                }
            case "pf":
                if vals.count == 1 {
                    fieldFontSize = vals[0]
                }
            case "ph":
                if vals.count == 1 {
                    placeholderFontSize = vals[0]
                }
            case "t":
                if vals.count == 2 {
                    textRectX = vals[0]
                    textRectW = vals[1]
                }
            default:
                break
            }
        }
        guard let fx = fieldX, let fw = fieldW
        else {
            return .failure(missing(
                "title field frame unparsable: "
                + raw))
        }
        let capCX = Double(
            frame.minX + frame.width / 2)
        var payload: [String: Any] = [
            "coords": "window",
            "capsule": frameDict(
                minX: frame.minX,
                minY: frame.minY,
                w: frame.width,
                h: frame.height),
            "capsuleCenterX": capCX,
            "rowX": Double(frame.minX) + 20,
            "rowW": Double(frame.width) - 40,
            "fieldX": fx,
            "fieldW": fw,
            "fieldCenterDev":
                abs(fx + fw / 2 - capCX),
            "truncated":
                (cap.state["truncated"]?()
                    ?? "") == "true",
            "focused":
                (cap.state["focused"]?()
                    ?? "") == "true",
        ]
        if let l = glyphL, let r = glyphR {
            payload["glyphL"] = l
            payload["glyphR"] = r
            payload["glyphW"] = r - l
            payload["glyphCenterDev"] =
                abs((l + r) / 2 - capCX)
        }
        if let cx = caretX {
            payload["caretX"] = cx
            payload["caretDev"] =
                abs(cx - capCX)
        }
        if let sx = selectionCaretX {
            payload["selectionCaretX"] = sx
        }
        if let pl = placeholderL,
           let pr = placeholderR {
            payload["placeholderL"] = pl
            payload["placeholderR"] = pr
            payload["placeholderW"] = pr - pl
        }
        if let v = fieldFontSize {
            payload["fieldFontSize"] = v
        }
        if let v = placeholderFontSize {
            payload["placeholderFontSize"] = v
        }
        if let tx = textRectX, let tw = textRectW {
            payload["textRectX"] = tx
            payload["textRectW"] = tw
            payload["textRectCenterDev"] =
                abs(tx + tw / 2 - capCX)
        }
        return .success(payload)
    }

    // ── P1 card_alignment ──
    // 回行盒帧 + 卡面帧 + 正文列基准 + 两缘差。
    // 判读基线（调用方按块型选期望式）：满宽卡
    // 两差 ≈0（±0.5）；image/gallery 同为 ≈0
    // （2026-11-28 卡内几何改判：36 对称内缩退
    // 役、面 = 行盒全宽，单双栏同口径；旧单栏
    // ≈36 期望式作废）。

    private static func cardAlignment(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let ed = seatedEditor() else {
            return .failure(missing(
                "no editor seated"))
        }
        let b: BlockState
        switch block(ed, args) {
        case .failure(let e): return .failure(e)
        case .success(let v): b = v
        }
        guard let face = faceFrame(b) else {
            return .failure(missing(
                "face channel unreported for "
                + "block \(b.id)"))
        }
        // 正文列基准：在席内最宽行（前提③）。
        guard let widest = ed.blocks
            .filter({ $0.rowW > 0 })
            .max(by: { $0.rowW < $1.rowW }) else {
            return .failure(missing(
                "no measured row in seated "
                + "editor"))
        }
        let colMinX = Double(widest.frameMinX)
        let colMaxX = Double(
            widest.frameMinX + widest.rowW)
        let faceMinX = face["minX"] as? Double
            ?? 0
        let faceMaxX = face["maxX"] as? Double
            ?? 0
        return .success([
            "probe": "card_alignment",
            "coords": "editorScroll",
            "blockId": b.id,
            "type": b.type,
            "row": rowFrame(b),
            "face": face,
            "column": [
                "minX": colMinX, "maxX": colMaxX,
                "w": colMaxX - colMinX,
                "basis": "widest_row",
            ],
            "leftDelta": faceMinX - colMinX,
            "rightDelta": colMaxX - faceMaxX,
            "faceRadius": Double(b.faceRadius),
        ])
    }

    // ── P2 lift_gaps ──
    // 前置：目标块正被拾起（draggingId ==
    // blockId，否则 invalid_params 明示）。回行
    // 盒/卡面实测帧 + 框派生帧（derived）+ 面相
    // 对行盒四边内缩量（实测主判读）+ 面到框四
    // 边间隙（派生恒 = liftInset，附缩放后视觉
    // 间隙期望式供调用方对读）。

    private static func liftGaps(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let ed = seatedEditor() else {
            return .failure(missing(
                "no editor seated"))
        }
        let b: BlockState
        switch block(ed, args) {
        case .failure(let e): return .failure(e)
        case .success(let v): b = v
        }
        guard ed.draggingId == b.id else {
            return .failure(.invalidParams(
                "block not lifted (draggingId="
                + (ed.draggingId ?? "nil") + ")"))
        }
        guard let face = faceFrame(b) else {
            return .failure(missing(
                "face channel unreported for "
                + "block \(b.id)"))
        }
        let inset = Radius.liftInset
        let lift = frameDict(
            minX: b.faceMinX - inset,
            minY: b.faceMinY - inset,
            w: b.faceW + inset * 2,
            h: b.faceH + inset * 2)
        // liftScale 与 BlockRow.liftScale 同式
        // （Web liftScaleFor）：max((dim−8)/dim,
        // 0.9)，量测缺失回退 0.97。
        func liftScale(_ dim: CGFloat) -> CGFloat {
            dim > 0
                ? max((dim - 8) / dim, 0.9) : 0.97
        }
        let sx = liftScale(b.faceW)
        let sy = liftScale(b.faceH)
        return .success([
            "probe": "lift_gaps",
            "coords": "editorScroll",
            "blockId": b.id,
            "type": b.type,
            "dragDy": Double(ed.dragDy),
            "row": rowFrame(b),
            "face": face,
            "liftFrame": lift,
            "liftFrameDerived": true,
            "faceInsets": [
                "left": Double(
                    b.faceMinX - b.frameMinX),
                "right": Double(
                    b.frameMinX + b.rowW
                    - (b.faceMinX + b.faceW)),
                "top": Double(
                    b.faceMinY - b.frameMinY),
                "bottom": Double(
                    b.frameMinY + b.height
                    - (b.faceMinY + b.faceH)),
            ],
            "gaps": [
                "left": Double(inset),
                "right": Double(inset),
                "top": Double(inset),
                "bottom": Double(inset),
            ],
            "liftScaleX": Double(sx),
            "liftScaleY": Double(sy),
            "visualGapX": Double(
                inset + b.faceW * (1 - sx) / 2),
            "visualGapY": Double(
                inset + b.faceH * (1 - sy) / 2),
            "faceRadius": Double(b.faceRadius),
        ])
    }

    // ── P3 menu_panel / slash_panel ──
    // 三值直读注册面：contentH（内容实测）/
    // renderedH（帧实高）/cap（限高公式值）。
    // 面板未开时回 open=false 的成功 payload
    // （前置由调用方经注册面动作或场景打开，
    // 探针不代开）。

    private static func menuPanel()
        -> Result<[String: Any], BridgeToolError> {
        guard let e = UITestRegistry.shared.entry(
            id: "editor.menuPanel", instance: "-")
        else {
            return .failure(missing(
                "editor.menuPanel not registered "
                + "(no editor seated)"))
        }
        let open = e.state["open"]?() == "true"
        guard open else {
            return .success([
                "probe": "menu_panel",
                "open": false,
            ])
        }
        let contentH = Double(
            e.state["contentH"]?() ?? "") ?? 0
        let renderedH = e.frameInWindow()
            .map { Double($0.height) } ?? 0
        var viewH = 0.0
        if let v = UITestRegistry.shared.entry(
            id: "editor.view", instance: "-"),
           let f = v.frameInWindow() {
            viewH = Double(f.height)
        }
        // cap 与注册面 capped 判式同源：
        // max(200, viewH − 67)。
        let cap = max(200, viewH - 67)
        return .success([
            "probe": "menu_panel",
            "open": true,
            "contentH": contentH,
            "renderedH": renderedH,
            "cap": cap,
            "capped": contentH > cap,
        ])
    }

    private static func slashPanel()
        -> Result<[String: Any], BridgeToolError> {
        guard let e = UITestRegistry.shared.entry(
            id: "editor.slashPanel", instance: "-")
        else {
            return .failure(missing(
                "editor.slashPanel not registered "
                + "(no editor seated)"))
        }
        let open = e.state["open"]?() == "true"
        guard open else {
            return .success([
                "probe": "slash_panel",
                "open": false,
            ])
        }
        // slashPanelH 是面板实高的实测回写（内
        // 容超 cap 时即钳后值）——contentH 与
        // renderedH 同值是该通道的既有口径，
        // cap 经 slashPanelMaxH 同点回写单源。
        let h = Double(
            e.state["panelH"]?() ?? "") ?? 0
        let cap = Double(
            e.state["panelMaxH"]?() ?? "") ?? 0
        return .success([
            "probe": "slash_panel",
            "open": true,
            "contentH": h,
            "renderedH": h,
            "cap": cap,
            "capped": cap > 0 && h >= cap - 0.5,
        ])
    }

    // ── P5 radius_derivation ──
    // Radius 令牌表单源直读 + 在席编辑器逐块
    // faceRadius 派生回读。image 的子视图半径
    // 无行级单值（哨兵 −1），附调用点常量两值
    // （有图 = cardS、占位 = cardL，与
    // ImageBlockView 的 LiftFrame 挂点同值，
    // verify [68] 锁两处同源）。

    private static func radiusDerivation()
        -> Result<[String: Any], BridgeToolError> {
        var payload: [String: Any] = [
            "probe": "radius_derivation",
            "tokens": [
                "cardS": Double(Radius.cardS),
                "cardL": Double(Radius.cardL),
                "grid": Double(Radius.grid),
                "quote": Double(Radius.quote),
                "mdImage": Double(Radius.mdImage),
                "block": Double(Radius.block),
                "pill": Double(Radius.pill),
                "titleCapsule": Double(
                    Radius.titleCapsule),
                "liftInset": Double(
                    Radius.liftInset),
                "panel": Double(Radius.panel),
                "panelHero": Double(
                    Radius.panelHero),
                "panelS": Double(Radius.panelS),
                "controlS": Double(
                    Radius.controlS),
            ],
            "imageSubview": [
                "hasImage": Double(Radius.cardS),
                "placeholder": Double(
                    Radius.cardL),
            ],
        ]
        if let ed = seatedEditor() {
            payload["blocks"] = ed.blocks.map {
                b -> [String: Any] in
                [
                    "id": b.id,
                    "type": b.type,
                    "faceRadius": Double(
                        b.faceRadius),
                    "reported": b.faceRadius != -2,
                ]
            }
        }
        return .success(payload)
    }

    // ── P4 home_geometry ──
    // home.row 帧（window 坐标）关系式出数：
    // 左右边距 = 首行卡缘到窗缘；卡间距 = 同列
    // 相邻行帧差（缘到缘）；首卡距顶 = 最上行
    // minY（窗坐标原点起，含页眉区——原始值出
    // 数，期望式在调用方按当时页眉态选）；列数
    // = 首带内不同 minX 的行数。不写死常数。

    private static func homeGeometry()
        -> Result<[String: Any], BridgeToolError> {
        let rows = UITestRegistry.shared.all()
            .filter { $0.id == "home.row" }
            .compactMap { e -> (String, String,
                                CGRect)? in
                guard let f = e.frameInWindow()
                else { return nil }
                return (e.instance,
                        e.state["form"]?() ?? "",
                        f)
            }
            .sorted {
                $0.2.minY != $1.2.minY
                    ? $0.2.minY < $1.2.minY
                    : $0.2.minX < $1.2.minX
            }
        guard let first = rows.first else {
            return .failure(missing(
                "no home rows registered "
                + "(not on home surface)"))
        }
        let screen = UIScreen.main.bounds
        let leftMargin = rows.map {
            Double($0.2.minX)
        }.min() ?? 0
        let rightMargin = Double(screen.width)
            - (rows.map { Double($0.2.maxX) }
                .max() ?? 0)
        // 同列相邻间距：按 minX 分列（±1 归
        // 同），列内按 minY 序取相邻缘差。
        var gaps: [Double] = []
        let colKeys = Set(rows.map {
            Int($0.2.minX.rounded())
        })
        for key in colKeys {
            let col = rows.filter {
                Int($0.2.minX.rounded()) == key
            }
            for i in 1..<col.count {
                gaps.append(Double(
                    col[i].2.minY
                    - col[i - 1].2.maxY))
            }
        }
        // 首带列数：与首行同带（minY 差 < 首行
        // 高）的不同 minX 数。
        let band = rows.filter {
            $0.2.minY - first.2.minY
                < first.2.height
        }
        let columns = Set(band.map {
            Int($0.2.minX.rounded())
        }).count
        return .success([
            "probe": "home_geometry",
            "coords": "window",
            "windowW": Double(screen.width),
            "windowH": Double(screen.height),
            "rowCount": rows.count,
            "rows": rows.map { r -> [String: Any] in
                [
                    "id": r.0,
                    "form": r.1,
                    "frame": frameDict(
                        minX: r.2.minX,
                        minY: r.2.minY,
                        w: r.2.width,
                        h: r.2.height),
                ]
            },
            "leftMargin": leftMargin,
            "rightMargin": rightMargin,
            "cardGaps": gaps,
            "firstRowTop": Double(first.2.minY),
            "columns": columns,
        ])
    }
}

// ── U3 场景：drag_pickup_statemachine ──
// 经 editor.blockRow 面调 DragPress 四入口本
// 体（与识别器回调同一组方法，S3 定案）；断言
// 面 = 模型状态 + 注册面回读 + Diag 行 + 落盘
// 块序。让位量期望以 dragShift 同源公式在景内
// 由实测高推导（期望侧），注册面 rowDragOffset
// 为渲染实值（实测侧），两边对读即机制锁。

enum UITestScenarioDragPickup {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func row(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: id)
    }

    static func rowState(
        _ id: String, _ key: String) -> String? {
        row(id)?.state[key]?()
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            quotePickupFaceStep(),
            dragFlowStep(),
            dropOrderStep(),
            cancelResetStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 拾起引用块（行级面）：拾起态 face 与行盒
    /// 同值断言（P2 景内自给段，EDT-27）+ 菜单
    /// 骑拾起（EDT-30）+ cancel 复位（EDT-25）。
    static func quotePickupFaceStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pickup quote: face + menu + "
                + "cancel") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let qid = (ctx.store[
                    "blockIdByType"] as? [String:
                        String])?["quote"],
                  let block = ed.blocks.first(
                    where: { $0.id == qid }),
                  let r = row(qid) else {
                out.ok = false
                out.note = "quote row missing"
                done(out)
                return
            }
            ctx.store["quoteId"] = qid
            r.actions["pickup"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == qid
            } done: { ok in
                out.assertions.append(a(
                    "pickup_state", ok,
                    "draggingId=\(qid)",
                    ed.draggingId ?? "nil"))
                out.assertions.append(a(
                    "menu_rides_pickup",
                    rowState(qid, "menuShown")
                        == "true",
                    "true",
                    rowState(qid, "menuShown")
                        ?? "none"))
                // face 落定后对读（量测两轮一
                // 致由 poll 的连续成立近似：直
                // 读模型通道当前值，容差 0.5）。
                let faceOK =
                    abs(block.faceMinX
                        - block.frameMinX) <= 0.5
                    && abs(block.faceW
                        - block.rowW) <= 0.5
                    && abs(block.faceMinY
                        - block.frameMinY) <= 0.5
                    && abs(block.faceH
                        - block.height) <= 0.5
                out.assertions.append(a(
                    "face_equals_row",
                    faceOK,
                    "face==row ±0.5",
                    "face=(\(block.faceMinX),"
                    + "\(block.faceMinY),"
                    + "\(block.faceW),"
                    + "\(block.faceH)) row=("
                    + "\(block.frameMinX),"
                    + "\(block.frameMinY),"
                    + "\(block.rowW),"
                    + "\(block.height))"))
                out.assertions.append(a(
                    "face_radius_quote",
                    block.faceRadius
                        == Radius.quote,
                    "\(Radius.quote)",
                    "\(block.faceRadius)"))
                r.actions["cancel"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ed.draggingId == nil
                        && ed.dragDy == 0
                } done: { ok2 in
                    out.assertions.append(a(
                        "cancel_resets", ok2,
                        "draggingId=nil dragDy=0",
                        "draggingId="
                        + (ed.draggingId ?? "nil")
                        + " dragDy=\(ed.dragDy)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 拾起段落 → 拖动：跟手量、菜单自动收起
    /// （>10）、下邻行让位量对读（EDT-26）。
    static func dragFlowStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pickup paragraph + drag: "
                + "follow/menu/yield") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = (ctx.store[
                    "paragraphIds"]
                    as? [String])?.first,
                  let idx = ed.blocks.firstIndex(
                    where: { $0.id == pid }),
                  idx + 1 < ed.blocks.count,
                  let r = row(pid) else {
                out.ok = false
                out.note = "paragraph row missing"
                done(out)
                return
            }
            let next = ed.blocks[idx + 1]
            let orderBefore = ed.blocks.map {
                $0.id
            }
            ctx.store["dragId"] = pid
            ctx.store["orderBefore"] = orderBefore
            // 让位期望（dragShift 同源式）：dy
            // 过下邻行半高 → 下邻行让出被拖块
            // 全高（height + 6 间隙）。
            let dragH = (ed.blocks[idx].height
                > 0 ? ed.blocks[idx].height : 40)
                + 6
            let nextH = (next.height > 0
                ? next.height : 40) + 6
            let dy: CGFloat = 160
            let expectYield: CGFloat =
                dy > nextH / 2 ? -dragH : 0
            ctx.store["expectYield"] =
                Double(expectYield)
            r.actions["pickup"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == pid
                    && rowState(pid, "menuShown")
                        == "true"
            } done: { ok in
                out.assertions.append(a(
                    "pickup_menu_shown", ok,
                    "dragging + menuShown=true",
                    "dragging="
                    + (ed.draggingId ?? "nil")
                    + " menu="
                    + (rowState(pid, "menuShown")
                        ?? "none")))
                r.actions["drag"]?(Double(dy))
                ctx.poll(timeoutMs: 5000) {
                    let off = Double(
                        rowState(pid, "dragOffset")
                            ?? "")
                    let yOff = Double(
                        rowState(next.id,
                                 "dragOffset")
                            ?? "")
                    return off != nil
                        && abs(off! - Double(dy))
                            <= 0.5
                        && yOff != nil
                        && abs(yOff!
                            - Double(expectYield))
                            <= 0.5
                        && rowState(pid,
                            "menuShown") == "false"
                } done: { ok2 in
                    out.assertions.append(a(
                        "drag_follow_yield_menu", ok2,
                        "offset=\(dy) yield="
                        + "\(expectYield) "
                        + "menu=false",
                        "offset="
                        + (rowState(pid,
                            "dragOffset") ?? "none")
                        + " yield="
                        + (rowState(next.id,
                            "dragOffset") ?? "none")
                        + " menu="
                        + (rowState(pid,
                            "menuShown") ?? "none")))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 落位：drop 后块序（被拖块下移、余块相对
    /// 序不变）+ 落盘回读一致 + settle 偏移归
    /// 零（EDT-24）。
    static func dropOrderStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "drop: order + persistence + "
                + "settle") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["dragId"]
                    as? String,
                  let before = ctx.store[
                    "orderBefore"] as? [String],
                  let r = row(pid) else {
                out.ok = false
                out.note = "drag state missing"
                done(out)
                return
            }
            r.actions["drop"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == nil
            } done: { ok in
                let after = ed.blocks.map { $0.id }
                let oldIdx = before.firstIndex(
                    of: pid) ?? -1
                let newIdx = after.firstIndex(
                    of: pid) ?? -1
                out.assertions.append(a(
                    "drop_state_cleared", ok,
                    "draggingId=nil",
                    ed.draggingId ?? "nil"))
                out.assertions.append(a(
                    "order_moved_down",
                    newIdx > oldIdx,
                    "index > \(oldIdx)",
                    "\(oldIdx)->\(newIdx)"))
                out.assertions.append(a(
                    "others_relative_order",
                    after.filter { $0 != pid }
                        == before.filter {
                            $0 != pid
                        },
                    "others unchanged",
                    "see order"))
                ctx.store["orderAfter"] = after
                // 落盘回读：库内夹具篇块序与模
                // 型序一致（persist 防抖窗内轮
                // 询落定）。
                ctx.poll(timeoutMs: 8000) {
                    guard let item = ctx.library
                        .memos.first(where: {
                            $0.id == ctx.fixtureId
                        }) else { return false }
                    return item.blocks.map {
                        $0.id
                    } == after
                } done: { ok2 in
                    out.assertions.append(a(
                        "persisted_order", ok2,
                        "library order == model",
                        "poll timeout"))
                    ctx.poll(timeoutMs: 5000) {
                        Double(rowState(
                            pid, "dragOffset")
                            ?? "") == 0
                    } done: { ok3 in
                        out.assertions.append(a(
                            "settle_zero", ok3,
                            "dragOffset=0",
                            rowState(pid,
                                "dragOffset")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 取消复位：拾起另一块 → 拖动 → cancel →
    /// 状态清零且块序不变（EDT-25）。
    static func cancelResetStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pickup + drag + cancel: "
                + "order intact") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let after = ctx.store[
                    "orderAfter"] as? [String],
                  let target = ed.blocks.dropFirst()
                    .first,
                  let r = row(target.id) else {
                out.ok = false
                out.note = "cancel target missing"
                done(out)
                return
            }
            r.actions["pickup"]?(nil)
            r.actions["drag"]?(40)
            r.actions["cancel"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == nil
                    && ed.dragDy == 0
            } done: { ok in
                out.assertions.append(a(
                    "cancel_state_cleared", ok,
                    "draggingId=nil dragDy=0",
                    "draggingId="
                    + (ed.draggingId ?? "nil")
                    + " dragDy=\(ed.dragDy)"))
                out.assertions.append(a(
                    "cancel_order_intact",
                    ed.blocks.map { $0.id } == after,
                    "order unchanged",
                    "order changed"))
                out.assertions.append(a(
                    "cancel_menu_cleared",
                    ed.cardMenuBlockId == nil
                        && ed.blockMenuBlockId
                            == nil,
                    "menus nil",
                    "card=\(ed.cardMenuBlockId ?? "-")"
                    + " block="
                    + (ed.blockMenuBlockId ?? "-")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── U5 场景群：首页/设置/图片页回路 ──
// 注册面与手指同体口径逐面注于各注册点
// （MomentApp / MomentBridgeSettings）；场景
// 只组合注册面动作与状态读 + 模型直读，不新
// 造业务路径。行面（home.row）以 instance =
// memo.id 注册，ctx.state 只寻 "-"，故行面读
// 写经注册表直达（image.item 先例同）。

enum UITestHomeSurfaces {

    static func rowEntry(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "home.row", instance: id)
    }

    static func rowState(
        _ id: String, _ key: String) -> String? {
        rowEntry(id)?.state[key]?()
    }

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }
}

// ── home_search_cycle（HOM-03/04 + HOM-18）──

enum UITestScenarioHomeSearch {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            focusAndSearchStep(),
            submitExitStep(),
            // HOM-18 段：改题回首页查新鲜度
            // （共享三步 + 本景断言步）。
            UITestShared.openStep(),
            UITestShared.setLongTruncatedStep(),
            UITestShared.closeStep(),
            freshnessAssertStep(),
            blurExitStep(),
        ]
    }

    /// 展开 → 输入 → 命中集回读（HOM-03 前段）。
    static func focusAndSearchStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus + query + hits") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            ctx.store["totalBefore"] =
                ctx.state("home.view",
                          "totalCount")
            home.actions["focusSearch"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "searchFocused") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "capsule_expanded", ok,
                    "searchFocused=true",
                    ctx.state("home.view",
                        "searchFocused") ?? "none"))
                home.setText?(ctx.shortTitle)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view",
                              "hitsActive") == "true"
                        && ctx.state("home.view",
                            "hitsCount") == "1"
                } done: { ok2 in
                    out.assertions.append(a(
                        "hits_exact_fixture", ok2,
                        "hits=1 (fixture only)",
                        "hits="
                        + (ctx.state("home.view",
                            "hitsCount") ?? "none")))
                    // 等发布（fix_home_row_
                    // registry）：命中集是模型级
                    // 同步量、行注册经呈现行集对
                    // 账随后一趟到达——旧式同步
                    // 直读把发布时间差记成行缺
                    // 失（0.9.64 二遍止步于此），
                    // 改与其余步同式 poll 等行面
                    // 标题落定再断言。
                    ctx.poll(timeoutMs: 5000) {
                        UITestHomeSurfaces
                            .rowState(ctx.fixtureId,
                                      "title")
                            == ctx.shortTitle
                    } done: { ok3 in
                        out.assertions.append(a(
                            "fixture_row_present",
                            ok3,
                            ctx.shortTitle,
                            UITestHomeSurfaces
                                .rowState(
                                    ctx.fixtureId,
                                    "title")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 回车收键盘 → 胶囊回缩、命中保留
    /// （HOM-03 后段：用户实报障的正形）。
    static func submitExitStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "submit: capsule retracts, "
                + "hits stay") { ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["submitSearch"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "searchFocused") == "false"
            } done: { ok in
                out.assertions.append(a(
                    "capsule_retracted", ok,
                    "searchFocused=false",
                    ctx.state("home.view",
                        "searchFocused") ?? "none"))
                out.assertions.append(a(
                    "hits_retained",
                    ctx.state("home.view",
                              "hitsActive") == "true"
                        && ctx.state("home.view",
                            "hitsCount") == "1",
                    "hits=1",
                    "hits="
                    + (ctx.state("home.view",
                        "hitsCount") ?? "none")))
                let closed = ctx.windowEntries()
                    .contains {
                        $0.text.contains(
                            "APP search capsule "
                            + "close src=submit")
                    }
                out.assertions.append(a(
                    "close_src_submit", closed,
                    "close src=submit x1",
                    closed ? "found" : "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// HOM-18 扩展断言（前置 = steps() 中的共
    /// 享三步：开篇 → 置长标题截断态 → 关篇）：
    /// 返回首页（查询仍在）→ 命中集应即时重
    /// 算、夹具不再命中。若红即该缺陷的运行级
    /// 证据（searchHits 不随编辑返回重算）。
    static func freshnessAssertStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "hits recomputed after "
                + "edit return") { ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "hitsCount") == "0"
                    && UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        == nil
            } done: { ok in
                out.assertions.append(a(
                    "hits_fresh_after_edit", ok,
                    "hits=0, fixture row gone",
                    "hits="
                    + (ctx.state("home.view",
                        "hitsCount") ?? "none")
                    + " row="
                    + (UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        != nil
                        ? "present" : "gone")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 辞焦退出（HOM-04 一路）：聚焦 → 设无命
    /// 中查询 → 辞焦 → 状态一致；收尾清查询。
    static func blurExitStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "blur exit + clear query") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["focusSearch"]?(nil)
            home.setText?("自检无命中zz")
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "hitsCount") == "0"
                    && ctx.state("home.view",
                        "emptyShown") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "no_hit_empty_shown", ok,
                    "hits=0 emptyShown=true",
                    "hits="
                    + (ctx.state("home.view",
                        "hitsCount") ?? "none")))
                home.actions["blurSearch"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view",
                        "searchFocused") == "false"
                } done: { ok2 in
                    out.assertions.append(a(
                        "blur_retracts", ok2,
                        "searchFocused=false",
                        ctx.state("home.view",
                            "searchFocused")
                            ?? "none"))
                    home.setText?("")
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("home.view",
                            "hitsActive") == "false"
                    } done: { ok3 in
                        out.assertions.append(a(
                            "query_cleared", ok3,
                            "hitsActive=false",
                            ctx.state("home.view",
                                "hitsActive")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }
}

// ── home_surface_roundtrip（HOM-01/02/13/14）──

enum UITestScenarioHomeSurface {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            surfaceStateStep(),
            openRowStep(),
            UITestShared.closeStep(),
            avatarRouteStep(),
        ]
    }

    /// 头像在位 + 紧凑派生一致性（状态读两轮
    /// 一致由 poll 连续成立近似）。
    static func surfaceStateStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "avatar + compact derivation") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("home.view") != nil
            } done: { _ in
                // 景自密封（fix_home_row_
                // registry）：导航态不跨 run
                // 继承——前序运行/用户手点可
                // 能把 dest 留在 settings，旧
                // 式只断言 dest 空、二遍开局
                // 即红（0.9.64 实跑）。断言
                // 前先经 home.view closeDest
                // 同体动作收 dest 并 poll 落
                // 定，本景只对密封后的状态
                // 负责；dest_home 断言保留为
                // 密封结果的验收读。
                if ctx.state("home.view", "dest")
                    != "" {
                    ctx.surface("home.view")?
                        .actions["closeDest"]?(nil)
                }
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view", "dest")
                        == ""
                } done: { _ in
                out.assertions.append(a(
                    "avatar_shown",
                    ctx.state("home.view",
                              "avatarShown")
                        == "true",
                    "true",
                    ctx.state("home.view",
                        "avatarShown") ?? "none"))
                let off = Double(ctx.state(
                    "home.view", "scrollOffset")
                    ?? "") ?? -1
                let p = Double(ctx.state(
                    "home.view", "compactP")
                    ?? "") ?? -2
                let expect = Double(
                    HomeHeaderMath.compactP(
                        forOffset: CGFloat(off)))
                out.assertions.append(a(
                    "compact_derivation",
                    off >= 0
                        && abs(p - expect) <= 0.001,
                    "compactP == math(offset)",
                    "offset=\(off) p=\(p) "
                    + "expect=\(expect)"))
                out.assertions.append(a(
                    "dest_home",
                    ctx.state("home.view", "dest")
                        == "",
                    "dest empty",
                    ctx.state("home.view", "dest")
                        ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
                }
            }
        }
    }

    /// 行点开 → 编辑器在席（HOM-13，经行面
    /// open 同体）；关篇步由共享 closeStep 承。
    static func openRowStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "row open -> seated") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                UITestHomeSurfaces.rowEntry(
                    ctx.fixtureId) != nil
            } done: { ok in
                guard ok, let row =
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) else {
                    out.ok = false
                    out.note = "fixture row "
                        + "missing"
                    done(out)
                    return
                }
                row.actions["open"]?(nil)
                ctx.poll(timeoutMs: 8000) {
                    EditorSeatRegistry.shared
                        .currentMemoId
                        == ctx.fixtureId
                } done: { ok2 in
                    ctx.expectSeat = ok2
                    out.assertions.append(a(
                        "seated_via_row", ok2,
                        "seat=\(ctx.fixtureId)",
                        EditorSeatRegistry.shared
                            .currentMemoId
                            ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 头像点按入口（HOM-01 动作腿）：同体进
    /// 设置 → 设置根面在位 → 返回。
    static func avatarRouteStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "avatar -> settings -> back") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["tapAvatar"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view", "dest")
                    == "settings"
                    && ctx.surface(
                        "settings.view") != nil
            } done: { ok in
                out.assertions.append(a(
                    "settings_reached", ok,
                    "dest=settings + surface",
                    "dest="
                    + (ctx.state("home.view",
                        "dest") ?? "none")))
                home.actions["closeDest"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view", "dest")
                        == ""
                } done: { ok2 in
                    out.assertions.append(a(
                        "back_home", ok2,
                        "dest empty",
                        ctx.state("home.view",
                            "dest") ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }
}

// ── home_list_actions（HOM-07/09/10 + HOM-17）──

enum UITestScenarioHomeActions {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            coverStep(),
            pinStep(),
            deleteUndoStep(),
        ]
    }

    /// 封面派生呈现（HOM-07）：图文行在位 +
    /// 封面 = 文档序首图（gallery 首项 fid）+
    /// 行卡圆角令牌回读（HOM-17，列表形态）。
    static func coverStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "cover derivation + radius") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                UITestHomeSurfaces.rowEntry(
                    ctx.fixtureId) != nil
            } done: { _ in
                let fid = UITestHomeSurfaces
                    .rowState(ctx.fixtureId,
                              "coverFileId")
                out.assertions.append(a(
                    "cover_is_first_image",
                    UITestHomeSurfaces.rowState(
                        ctx.fixtureId, "isImage")
                        == "true"
                        && fid
                            == UITestFixtureTemplate
                                .mediaFids.first,
                    "isImage + cover="
                    + (UITestFixtureTemplate
                        .mediaFids.first ?? ""),
                    "isImage="
                    + (UITestHomeSurfaces
                        .rowState(ctx.fixtureId,
                            "isImage") ?? "none")
                    + " cover=" + (fid ?? "none")))
                let form = UITestHomeSurfaces
                    .rowState(ctx.fixtureId, "form")
                if form == "list" {
                    out.assertions.append(a(
                        "row_radius_token",
                        UITestHomeSurfaces
                            .rowState(ctx.fixtureId,
                                "radius")
                            == "\(Radius.cardL)",
                        "\(Radius.cardL)",
                        UITestHomeSurfaces
                            .rowState(ctx.fixtureId,
                                "radius") ?? "none"))
                } else {
                    out.assertions.append(a(
                        "row_radius_token", true,
                        "grid form: skipped",
                        "form=\(form ?? "none")"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 置顶同体（HOM-09）：行面 pin 与左滑菜
    /// 单同一 togglePin；两回切换、模型回读。
    static func pinStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pin toggle roundtrip") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let row = UITestHomeSurfaces
                .rowEntry(ctx.fixtureId) else {
                out.ok = false
                out.note = "fixture row missing"
                done(out)
                return
            }
            func pinnedModel() -> Bool {
                ctx.library.memos.first {
                    $0.id == ctx.fixtureId
                }?.pinned ?? false
            }
            let before = pinnedModel()
            row.actions["pin"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                pinnedModel() == !before
            } done: { ok in
                out.assertions.append(a(
                    "pin_flips", ok,
                    "pinned=\(!before)",
                    "pinned=\(pinnedModel())"))
                row.actions["pin"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    pinnedModel() == before
                } done: { ok2 in
                    out.assertions.append(a(
                        "pin_restores", ok2,
                        "pinned=\(before)",
                        "pinned=\(pinnedModel())"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 删除撤销链（HOM-10 UI 腿）：行面 delete
    /// （softRemove 同体）→ 撤销条在位（待删
    /// id）→ home.view undoDelete（Library
    /// .undoDeletion 同体）→ 行与模型恢复。
    static func deleteUndoStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "delete -> undo toast -> "
                + "restore") { ctx, done in
            var out = UITestStepOutcome()
            guard let row = UITestHomeSurfaces
                    .rowEntry(ctx.fixtureId),
                  let home = ctx.surface(
                    "home.view") else {
                out.ok = false
                out.note = "row/home missing"
                done(out)
                return
            }
            row.actions["delete"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "pendingDeletionId")
                    == ctx.fixtureId
                    && UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        == nil
            } done: { ok in
                out.assertions.append(a(
                    "pending_toast_state", ok,
                    "pendingDeletionId=fixture, "
                    + "row gone",
                    "pending="
                    + (ctx.state("home.view",
                        "pendingDeletionId")
                        ?? "none")))
                home.actions["undoDelete"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view",
                              "pendingDeletionId")
                        == ""
                        && UITestHomeSurfaces
                            .rowEntry(ctx.fixtureId)
                            != nil
                        && ctx.library.memos
                            .contains {
                                $0.id
                                    == ctx.fixtureId
                            }
                } done: { ok2 in
                    out.assertions.append(a(
                        "undo_restores", ok2,
                        "row + memo back",
                        "pending="
                        + (ctx.state("home.view",
                            "pendingDeletionId")
                            ?? "none")))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }
}

// ── home_row_delete_sync（fix_single_delete_
// crash 单删呈现同步回归）──
// 2026-11-30 真机单删闪退的事故形态复刻与判
// 据：文本行（与事故同为文本子列行）经
// home.row delete 动作删除——该动作与左滑删
// 除钮共用 softRemove 漏斗（makeRowEntry 注
// 册面与左滑菜单同体，差异仅传入快照新旧、
// 身份键控后无语义差，量法论证见报告 §五）。
// 核心判据不是「模型删了」（delete_burst 已
// 锁），而是呈现同步完成：行注册摘除 + 注册
// 行集相对基线恰 −1（全集对账——事故中缺失
// 的正是这一趟 rows sync）；撤销恢复 +1 回
// 基线；再删直提后计数回基线。进程存活由场
// 景跑完本身证明。

enum UITestScenarioHomeRowDelete {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    /// 注册行集全集计数（home.row 条目数）。
    static func registryRowCount() -> Int {
        UITestRegistry.shared.all()
            .filter { $0.id == "home.row" }.count
    }

    static func steps() -> [UITestStep] {
        [
            baselineStep(),
            deleteSyncStep(),
            undoStep(),
            deleteCommitStep(),
        ]
    }

    /// 基线：夹具行在位 + 注册行集计数留底
    /// （后续步以相对基线对账——折叠子列下注
    /// 册数 ≠ 可见数，恒等式只认增量）。
    static func baselineStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "baseline: fixture row + "
                + "registry count") { ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                UITestHomeSurfaces.rowEntry(
                    ctx.fixtureId) != nil
            } done: { ok in
                ctx.store["hrdRows0"] =
                    registryRowCount()
                ctx.store["hrdMemos0"] =
                    ctx.library.memos.count
                // 待删集基线全集（fix_delete_
                // crash_0981 场景量法修法）：开跑
                // 前可已有用户真实待删条目（软删
                // 后未处理即跑景的常态），撤销步
                // 的对账口径是「集回基线全集」而
                // 非「集为空」——旧判据 pending-
                // DeletionId=="" 隐含集空假设，
                // 2026-11-30 装机实跑被用户真实
                // 待删篇判红（行已回基线、pending
                // 读到用户篇），属量法缺陷、本步
                // 起相对化（判据意图不变：撤销后
                // 集与行集恰回开跑前状态）。
                ctx.store["hrdPending0"] =
                    Set(ctx.library.pendingDeletions
                        .keys)
                out.assertions.append(a(
                    "fixture_row_present", ok,
                    "home.row entry present",
                    ok ? "present" : "missing"))
                out.ok = ok
                done(out)
            }
        }
    }

    /// 删除 + 呈现同步判据（本景核心步）。
    static func deleteSyncStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "row delete -> presentation "
                + "sync completes") { ctx, done in
            var out = UITestStepOutcome()
            guard let row = UITestHomeSurfaces
                    .rowEntry(ctx.fixtureId) else {
                out.ok = false
                out.note = "fixture row missing"
                done(out)
                return
            }
            let rows0 = ctx.store["hrdRows0"]
                as? Int ?? -1
            row.actions["delete"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.library
                    .pendingDeletions[ctx.fixtureId]
                    != nil
                    && UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        == nil
                    && registryRowCount()
                        == rows0 - 1
            } done: { ok in
                // pending 判据改集成员口径（fix_
                // delete_crash_0981 量法修法）：
                // home.view 的 pendingDeletionId
                // 是待删集 latest 派生——集内有
                // 更晚登记的用户篇时读不到夹具，
                // 与「夹具已登记」的意图脱钩；直
                // 查集成员才是本步的真判据。
                out.assertions.append(a(
                    "pending_set",
                    ctx.library
                        .pendingDeletions[ctx.fixtureId]
                        != nil,
                    "fixture in pending set",
                    "pending="
                    + (ctx.state("home.view",
                        "pendingDeletionId")
                        ?? "none")))
                out.assertions.append(a(
                    "row_unregistered",
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) == nil,
                    "row entry gone",
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) == nil
                        ? "gone" : "present"))
                out.assertions.append(a(
                    "registry_reconciled",
                    ok && registryRowCount()
                        == rows0 - 1,
                    "registry rows = baseline-1 "
                    + "(\(rows0 - 1))",
                    "rows=\(registryRowCount())"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 撤销恢复：行回位 + 注册行集回基线 +
    /// 待删集回基线全集。
    /// 驱动与判据的量法修法（fix_delete_crash_
    /// 0981）：旧形态经 home 面 undoDelete 动作
    /// 驱动——其本体 undoDeletion() 取待删集
    /// latest 派生，开跑前集内若有用户真实待删
    /// 篇且登记晚于夹具，撤销会落到用户篇头上
    /// （本景意图是恢复夹具，latest 只是旧窗单
    /// 槽时代的等价物、两态模型下不再等价）；
    /// 改直调恢复核心 restorePendingDeletion
    /// (id: fixtureId) 定向恢复——与回收页/桥
    /// 恢复同体。判据同步相对化：集回基线全集
    /// （hrdPending0）而非集空。
    static func undoStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "undo -> row + registry "
                + "restored") { ctx, done in
            var out = UITestStepOutcome()
            let rows0 = ctx.store["hrdRows0"]
                as? Int ?? -1
            let pending0 = ctx.store["hrdPending0"]
                as? Set<String> ?? []
            ctx.library.restorePendingDeletion(
                id: ctx.fixtureId)
            ctx.poll(timeoutMs: 5000) {
                Set(ctx.library.pendingDeletions
                    .keys) == pending0
                    && UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        != nil
                    && registryRowCount() == rows0
            } done: { ok in
                out.assertions.append(a(
                    "undo_restores", ok,
                    "row back + registry = "
                    + "baseline (\(rows0)) "
                    + "+ pending = baseline set",
                    "rows=\(registryRowCount()) "
                    + "pending="
                    + Set(ctx.library
                        .pendingDeletions.keys)
                        .sorted()
                        .joined(separator: ",")))
                out.ok = ok
                done(out)
            }
        }
    }

    /// 再删 + 直提真删：全集消失 + 计数回基
    /// 线（列表 = 基线 −1、注册行集同）。
    static func deleteCommitStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "re-delete + direct commit "
                + "-> counts reconcile") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let row = UITestHomeSurfaces
                    .rowEntry(ctx.fixtureId) else {
                out.ok = false
                out.note = "fixture row missing "
                    + "for re-delete"
                done(out)
                return
            }
            let rows0 = ctx.store["hrdRows0"]
                as? Int ?? -1
            let memos0 = ctx.store["hrdMemos0"]
                as? Int ?? -1
            row.actions["delete"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.library
                    .pendingDeletions[ctx.fixtureId]
                    != nil
            } done: { armed in
                guard armed else {
                    out.ok = false
                    out.note = "re-delete did not "
                        + "register pending"
                    done(out)
                    return
                }
                ctx.library.commitPendingDeletion(
                    id: ctx.fixtureId)
                ctx.poll(timeoutMs: 5000) {
                    !BridgeReadTools
                        .allMemos(ctx.library)
                        .contains {
                            $0.id == ctx.fixtureId
                        }
                        && registryRowCount()
                            == rows0 - 1
                } done: { ok in
                    out.assertions.append(a(
                        "committed_gone", ok,
                        "absent everywhere",
                        ok ? "absent" : "present"))
                    out.assertions.append(a(
                        "counts_reconciled",
                        ctx.library.memos.count
                            == memos0 - 1
                            && registryRowCount()
                                == rows0 - 1,
                        "memos=\(memos0 - 1) "
                        + "rows=\(rows0 - 1)",
                        "memos="
                        + "\(ctx.library.memos.count)"
                        + " rows="
                        + "\(registryRowCount())"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }
}

// ── image_page_open（IMG-01/02/03/06）──

enum UITestScenarioImagePage {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            openFromGalleryStep(),
            titleGeometryStep(),
            closeBackStep(),
            UITestShared.closeStep(),
        ]
    }

    /// gallery 首项入口：经路由单点 present-
    /// ImagePage 开页——与瓦面点按逐字同路
    /// （瓦面无注册动作、点按体即此调用，见
    /// grades 注；fix_image_tap_regression 起
    /// 全入口收口单点，旧直赋 imageTarget 退役）。
    static func openFromGalleryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "gallery item -> image page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let g = ed.blocks.first(where: {
                      $0.type == "gallery"
                  }),
                  let attrs = g.node["attrs"]
                    as? [String: Any],
                  let items = attrs["items"]
                    as? [[String: Any]],
                  let first = items.first else {
                out.ok = false
                out.note = "gallery fixture "
                    + "missing"
                done(out)
                return
            }
            let fid = first["fileId"] as? String
            ctx.store["imgFid"] = fid ?? ""
            ed.presentImagePage(
                fileId: fid,
                urlString: (first["url"]
                    as? String)
                    ?? (first["src"] as? String),
                name: first["name"] as? String)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") != nil
            } done: { ok in
                out.assertions.append(a(
                    "image_page_present", ok,
                    "image.view registered",
                    ok ? "present" : "missing"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 标题（IMG-02：清单名优先 + 超 12 字呈
    /// 现截断）与适配几何（IMG-03：contain 关
    /// 系式——fit ⊆ 可用区、小图不放大）。
    static func titleGeometryStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "title + contain fit") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 8000) {
                ctx.state("image.view",
                          "hasImage") == "true"
            } done: { ok in
                let name = ctx.state(
                    "image.view", "name") ?? ""
                let fid = ctx.store["imgFid"]
                    as? String ?? ""
                out.assertions.append(a(
                    "image_loaded", ok,
                    "hasImage=true",
                    ctx.state("image.view",
                        "hasImage") ?? "none"))
                out.assertions.append(a(
                    "title_is_manifest_name",
                    name == fid + ".png",
                    fid + ".png", name))
                let expectTitle =
                    name.count > 12
                    ? String(name.prefix(12)) + "…"
                    : name
                out.assertions.append(a(
                    "title_present_trunc12",
                    ctx.state("image.view",
                              "title")
                        == expectTitle,
                    expectTitle,
                    ctx.state("image.view",
                        "title") ?? "none"))
                let natW = Double(ctx.state(
                    "image.view", "natW") ?? "")
                    ?? 0
                let natH = Double(ctx.state(
                    "image.view", "natH") ?? "")
                    ?? 0
                let fitW = Double(ctx.state(
                    "image.view", "fitW") ?? "")
                    ?? -1
                let fitH = Double(ctx.state(
                    "image.view", "fitH") ?? "")
                    ?? -1
                let availW = Double(ctx.state(
                    "image.view", "availW") ?? "")
                    ?? 0
                let availH = Double(ctx.state(
                    "image.view", "availH") ?? "")
                    ?? 0
                out.assertions.append(a(
                    "contain_fit",
                    fitW >= 0
                        && fitW <= availW + 0.5
                        && fitH <= availH + 0.5
                        && fitW <= natW + 0.5
                        && fitH <= natH + 0.5,
                    "fit ⊆ avail, fit ≤ nat",
                    "fit=\(fitW)x\(fitH) "
                    + "avail=\(availW)x\(availH) "
                    + "nat=\(natW)x\(natH)"))
                // 夹具图 8x8 小图：不放大 → fit
                // == nat（scale 钳 1 的正形）。
                out.assertions.append(a(
                    "small_image_not_upscaled",
                    abs(fitW - natW) <= 0.5
                        && abs(fitH - natH) <= 0.5,
                    "fit == nat (8x8)",
                    "fit=\(fitW)x\(fitH) "
                    + "nat=\(natW)x\(natH)"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 返回（IMG-06 状态腿）：关页后编辑器仍
    /// 在席、状态未清（恢复深度归人工）。
    static func closeBackStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "close -> editor intact") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let page = ctx.surface(
                "image.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "image.view"
                done(out)
                return
            }
            page.actions["close"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") == nil
            } done: { ok in
                out.assertions.append(a(
                    "page_closed", ok,
                    "image.view gone",
                    ok ? "gone" : "present"))
                out.assertions.append(a(
                    "editor_state_intact",
                    EditorSeatRegistry.shared
                        .currentMemoId
                        == ctx.fixtureId
                        && ctx.state(
                            "editor.view", "memoId")
                            == ctx.fixtureId,
                    "seat + memoId = fixture",
                    "seat="
                    + (EditorSeatRegistry.shared
                        .currentMemoId ?? "none")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── image_page_open_cards（IMG-01 余入口）──
// 图块（fid 形/URL 形）+ 图文卡图区三腿：与各
// 面点按逐字同式经路由单点 presentImagePage
// 开页（点按体即此调用）；命中投递不在证据面
// （grades 注），命中形由 verify [70] 锁。

enum UITestScenarioImageCards {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            openFromImageBlockStep(),
            UITestScenarioImagePage.closeBackStep(),
            openFromImageUrlStep(),
            UITestScenarioImagePage.closeBackStep(),
            openFromImgTextStep(),
            UITestScenarioImagePage.closeBackStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 开页同体段：以给定块的 (fileId, imageURL,
    /// 节点名）经路由单点开页、poll 呈页；fid
    /// 形追加等图与标题（清单名）断言。
    private static func openLeg(
        label: String, block: BlockState,
        expectFid: String?
    ) -> UITestStep {
        UITestStep(kind: "invoke", label: label) {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "editor not seated"
                done(out)
                return
            }
            ed.presentImagePage(
                fileId: block.fileId,
                urlString: block.imageURL,
                name: block.node["name"] as? String)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") != nil
            } done: { ok in
                out.assertions.append(a(
                    "image_page_present", ok,
                    "image.view registered",
                    ok ? "present" : "missing"))
                guard let expectFid else {
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                    return
                }
                ctx.poll(timeoutMs: 8000) {
                    ctx.state("image.view",
                              "hasImage") == "true"
                } done: { okImg in
                    out.assertions.append(a(
                        "image_loaded", okImg,
                        "hasImage=true",
                        ctx.state("image.view",
                            "hasImage") ?? "none"))
                    let name = ctx.state(
                        "image.view", "name") ?? ""
                    out.assertions.append(a(
                        "title_is_manifest_name",
                        name == expectFid + ".png",
                        expectFid + ".png", name))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    static func openFromImageBlockStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "image block (fid) -> image page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let b = ed.blocks.first(where: {
                      $0.type == "image"
                          && $0.fileId != nil
                  }) else {
                out.ok = false
                out.note = "image fixture missing"
                done(out)
                return
            }
            openLeg(label: "image block (fid)",
                    block: b, expectFid: b.fileId)
                .body(ctx, done)
        }
    }

    static func openFromImageUrlStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "image block (url) -> image page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let b = ed.blocks.first(where: {
                      $0.type == "image"
                          && $0.fileId == nil
                          && $0.imageURL != nil
                  }) else {
                out.ok = false
                out.note = "url image fixture missing"
                done(out)
                return
            }
            openLeg(label: "image block (url)",
                    block: b, expectFid: nil)
                .body(ctx, done)
        }
    }

    static func openFromImgTextStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "imgTextCard area -> image page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let b = ed.blocks.first(where: {
                      $0.type == "imgTextCard"
                  }) else {
                out.ok = false
                out.note = "imgText fixture missing"
                done(out)
                return
            }
            openLeg(label: "imgTextCard area",
                    block: b, expectFid: b.fileId)
                .body(ctx, done)
        }
    }
}

// ── image_reentry_cache_direct（EDT-62）──
// 首进（冷）预热至两面出图 → 关篇 → 重进：断
// 言两面（image.block 图块 / image.imgtext 图
// 文卡）出图皆经解码缓存同步直达（viaCache 机
// 制键）且 tone 为夹具本色。旧路（loader 恒异
// 步取字节、缓存只在取后被咨询）下 viaCache 恒
// false、此景必红；像素级骨架可见帧不在本景证
// 据面（grades 注），由装机格真机终判。
// 扩相（fix_editor_image_face_refactor）：重
// 进判读后整表逐出内存解码缓存（构造真机跨开
// 篇的「内存冷、磁盘热」条件——内存逐出在真
// 机由成本上限/内存压力触发、场景不可调度，
// 故以 evictAllDecoded 钩子复现条件本身），
// 再关篇重进：断言两面仍出图、tone 不串、且
// 窗口内逐 fid 有 IMG disk hit 行（派生层真
// 供图、非原始重解）。无派生层时 disk hit 行
// 无从产生、此相必红。

enum UITestScenarioImageReentry {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    /// 夹具两块 id（图块 fid 形 / 图文卡）。
    static func blockIds(
        _ ctx: UITestRunContext
    ) -> (img: String, itc: String)? {
        guard let ed = UITestShared
                .seatedEditor(ctx),
              let img = ed.blocks.first(where: {
                  $0.type == "image"
                      && $0.fileId != nil
              }),
              let itc = ed.blocks.first(where: {
                  $0.type == "imgTextCard"
              })
        else { return nil }
        return (img.id, itc.id)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            warmStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            reentryStep(),
            evictStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            diskReentryStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 冷进预热：两面出图（异步路）即缓存就绪。
    static func warmStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "cold entry warms decode cache") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ids = blockIds(ctx) else {
                out.ok = false
                out.note = "fixture blocks missing"
                done(out)
                return
            }
            ctx.store["reentryImgId"] = ids.img
            ctx.store["reentryItcId"] = ids.itc
            ctx.poll(timeoutMs: 8000) {
                faceState("image.block", ids.img,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 ids.itc,
                                 "hasImage") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "cold_images_ready", ok,
                    "both hasImage=true",
                    "block="
                    + (faceState("image.block",
                                 ids.img, "hasImage")
                       ?? "none")
                    + " itc="
                    + (faceState("image.imgtext",
                                 ids.itc, "hasImage")
                       ?? "none")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 重进判读：两面出图 + viaCache 机制键 +
    /// tone 身份（图块 = 夹具红、图文卡 = 夹具
    /// 绿，mediaOpen 夹具序）。
    static func reentryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry via cache direct") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "reentryImgId"] as? String,
                  let itcId = ctx.store[
                    "reentryItcId"] as? String
            else {
                out.ok = false
                out.note = "warm ids missing"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 5000) {
                faceState("image.block", imgId,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 itcId,
                                 "hasImage") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "reentry_images_ready", ok,
                    "both hasImage=true",
                    "block="
                    + (faceState("image.block",
                                 imgId, "hasImage")
                       ?? "none")
                    + " itc="
                    + (faceState("image.imgtext",
                                 itcId, "hasImage")
                       ?? "none")))
                let bVia = faceState(
                    "image.block", imgId, "viaCache")
                let iVia = faceState(
                    "image.imgtext", itcId, "viaCache")
                out.assertions.append(a(
                    "reentry_block_via_cache",
                    bVia == "true",
                    "viaCache=true",
                    bVia ?? "none"))
                out.assertions.append(a(
                    "reentry_itc_via_cache",
                    iVia == "true",
                    "viaCache=true",
                    iVia ?? "none"))
                let bTone = faceState(
                    "image.block", imgId, "tone")
                let iTone = faceState(
                    "image.imgtext", itcId, "tone")
                out.assertions.append(a(
                    "reentry_block_tone",
                    bTone
                        == UITestFixtureTemplate
                            .mediaTones[0],
                    UITestFixtureTemplate
                        .mediaTones[0],
                    bTone ?? "none"))
                out.assertions.append(a(
                    "reentry_itc_tone",
                    iTone
                        == UITestFixtureTemplate
                            .mediaTones[1],
                    UITestFixtureTemplate
                        .mediaTones[1],
                    iTone ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 逐出相：记两面 fid 与窗口起点 → 等派
    /// 生图落盘在位 → 整表逐出内存解码缓存
    /// → 断言内存探针归零（条件构造完成）。
    static func evictStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "evict memory cache, thumbs stay") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "reentryImgId"] as? String,
                  let itcId = ctx.store[
                    "reentryItcId"] as? String,
                  let fidImg = faceState(
                    "image.block", imgId, "fid"),
                  let fidItc = faceState(
                    "image.imgtext", itcId, "fid"),
                  !fidImg.isEmpty, !fidItc.isEmpty
            else {
                out.ok = false
                out.note = "face fids missing"
                done(out)
                return
            }
            ctx.store["diskFidImg"] = fidImg
            ctx.store["diskFidItc"] = fidItc
            ctx.store["diskMark"] =
                Date().timeIntervalSince1970
            let bucket = Int(MediaDecode
                .blockMaxPixel)
            ctx.poll(timeoutMs: 5000) {
                MediaThumbStore.exists(
                    fid: fidImg, bucket: bucket)
                    && MediaThumbStore.exists(
                        fid: fidItc, bucket: bucket)
            } done: { thumbsOk in
                out.assertions.append(a(
                    "thumbs_on_disk", thumbsOk,
                    "both thumbs exist",
                    "img=" + String(MediaThumbStore
                        .exists(fid: fidImg,
                                bucket: bucket))
                    + " itc=" + String(
                        MediaThumbStore.exists(
                            fid: fidItc,
                            bucket: bucket))))
                MediaDecode.evictAllDecoded()
                let coldImg = MediaDecode
                    .cachedImage(
                        for: ImageSourceKey(
                            fileId: fidImg,
                            urlString: nil),
                        maxPixel: MediaDecode
                            .blockMaxPixel) == nil
                let coldItc = MediaDecode
                    .cachedImage(
                        for: ImageSourceKey(
                            fileId: fidItc,
                            urlString: nil),
                        maxPixel: MediaDecode
                            .blockMaxPixel) == nil
                out.assertions.append(a(
                    "memory_evicted",
                    coldImg && coldItc,
                    "both probes nil",
                    "img=\(coldImg) itc=\(coldItc)"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 磁盘重进判读：两面出图 + tone 身份 +
    /// 窗口内（自逐出相起）逐 fid 的 IMG
    /// disk hit 行——派生层供图证据。
    static func diskReentryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry via disk thumbs") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "reentryImgId"] as? String,
                  let itcId = ctx.store[
                    "reentryItcId"] as? String,
                  let fidImg = ctx.store[
                    "diskFidImg"] as? String,
                  let fidItc = ctx.store[
                    "diskFidItc"] as? String,
                  let mark = ctx.store[
                    "diskMark"] as? TimeInterval
            else {
                out.ok = false
                out.note = "disk phase state missing"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 5000) {
                faceState("image.block", imgId,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 itcId,
                                 "hasImage") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "disk_reentry_images_ready", ok,
                    "both hasImage=true",
                    "block="
                    + (faceState("image.block",
                                 imgId, "hasImage")
                       ?? "none")
                    + " itc="
                    + (faceState("image.imgtext",
                                 itcId, "hasImage")
                       ?? "none")))
                let window = DiagLog.shared.today
                    .filter {
                        $0.ts >= mark
                    }
                for (name, fid) in [
                    ("block", fidImg),
                    ("itc", fidItc),
                ] {
                    let hit = window.contains {
                        $0.text.contains(
                            "IMG disk hit fid="
                            + fid)
                    }
                    out.assertions.append(a(
                        "disk_hit_" + name, hit,
                        "IMG disk hit fid=" + fid,
                        hit ? "present" : "absent"))
                }
                let bTone = faceState(
                    "image.block", imgId, "tone")
                let iTone = faceState(
                    "image.imgtext", itcId, "tone")
                out.assertions.append(a(
                    "disk_reentry_tones",
                    bTone
                        == UITestFixtureTemplate
                            .mediaTones[0]
                        && iTone
                            == UITestFixtureTemplate
                                .mediaTones[1],
                    "red/green",
                    "block=\(bTone ?? "none") "
                    + "itc=\(iTone ?? "none")"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── image_bigset_pin_direct（EDT-67，fix_img_
// skeleton_audit）──
// 大图集篇（12 图、整集解码约 151MB 溢出共享
// 解码缓存 96MB 上限——旧机制下整集驻留物理
// 不可能、探针必缺数 fid，此景旧码必红）。三
// 相：① 温相——首进解析落定后呈现层同点探针
// （MediaDecode.cachedImage，探针先驻留层后
// 共享缓存，与 loader 首帧咨询同点）全集 12/
// 12 在位 = 会话驻留整集保证的直接判读；② 重
// 进相——关篇重进后图块/图文卡两面出图经驻
// 留/缓存两层之一供图（注册面 via ∈ pin/
// cache）+ tone 判身份（面在转场前预构建落
// 定、挂等共用预热解析，via 不落 disk/raw
// 即首帧直达机制成立）；③ 逐出相——整表逐
// 出（内存全冷、兴趣登记为会话事实不随逐出
// 清）后重进：磁盘层逐 fid 服务（窗口内 IMG
// disk hit 全集）+ 落定后探针回填全集（驻留
// 层自愈）。画廊瓦惰性物化不在注册面判读内
// （未滚动不注册），其 fid 的驻留由探针全集
// 判读覆盖——探针与呈现同点、非旁路。
enum UITestScenarioBigsetPin {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    /// 呈现层同点探针的全集在位数。
    static func probeCount() -> Int {
        UITestFixtureTemplate.bigFids.filter {
            MediaDecode.cachedImage(
                for: ImageSourceKey(
                    fileId: $0, urlString: nil),
                maxPixel: MediaDecode
                    .blockMaxPixel) != nil
        }.count
    }

    static func blockIds(
        _ ctx: UITestRunContext
    ) -> (img: String, itc: String)? {
        guard let ed = UITestShared
                .seatedEditor(ctx),
              let img = ed.blocks.first(where: {
                  $0.type == "image"
                      && $0.fileId != nil
              }),
              let itc = ed.blocks.first(where: {
                  $0.type == "imgTextCard"
              })
        else { return nil }
        return (img.id, itc.id)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            warmStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            reentryStep(),
            evictStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            diskStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 温相：首进解析落定（图块面出图 + 探针
    /// 全集）——驻留整集保证判读点。
    static func warmStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "bigset warm pin residency") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ids = blockIds(ctx) else {
                out.ok = false
                out.note = "fixture blocks missing"
                done(out)
                return
            }
            ctx.store["bigsetImgId"] = ids.img
            ctx.store["bigsetItcId"] = ids.itc
            ctx.poll(timeoutMs: 15000) {
                probeCount() == 12
                    && faceState("image.block",
                                 ids.img, "hasImage")
                        == "true"
            } done: { ok in
                out.assertions.append(a(
                    "warm_all_resident", ok,
                    "probe 12/12 + block hasImage",
                    "probe=\(probeCount())/12"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 重进相：两面出图 + via 机制键（驻留/
    /// 缓存两层之一）+ tone 身份 + 探针全集
    /// 仍在位。
    static func reentryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry via pin direct") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "bigsetImgId"] as? String,
                  let itcId = ctx.store[
                    "bigsetItcId"] as? String
            else {
                out.ok = false
                out.note = "warm ids missing"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 8000) {
                faceState("image.block", imgId,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 itcId, "hasImage")
                        == "true"
                    && probeCount() == 12
            } done: { ok in
                out.assertions.append(a(
                    "reentry_images_ready", ok,
                    "both hasImage + probe 12/12",
                    "probe=\(probeCount())/12"))
                for (name, fid2, inst, toneIdx)
                    in [("block", "image.block",
                         imgId, 0),
                        ("itc", "image.imgtext",
                         itcId, 2)] {
                    let via = faceState(
                        fid2, inst, "via")
                    out.assertions.append(a(
                        "reentry_\(name)_via",
                        via == "pin"
                            || via == "cache",
                        "via in {pin, cache}",
                        via ?? "none"))
                    let tone = faceState(
                        fid2, inst, "tone")
                    out.assertions.append(a(
                        "reentry_\(name)_tone",
                        UITestFixtureTemplate
                            .toneMatches(
                                tone,
                                UITestFixtureTemplate
                                    .bigTones[toneIdx]),
                        UITestFixtureTemplate
                            .bigTones[toneIdx]
                            + " ±8/ch",
                        tone ?? "none"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 逐出相构造：记窗口起点 + 整表逐出 +
    /// 探针全集归零（内存全冷条件成立）。
    static func evictStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "evict all decoded") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.store["bigsetMark"] =
                Date().timeIntervalSince1970
            MediaDecode.evictAllDecoded()
            let n = probeCount()
            out.assertions.append(a(
                "memory_cleared", n == 0,
                "probe 0/12", "probe=\(n)/12"))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    /// 磁盘相：重进后逐 fid 磁盘层服务（窗口
    /// 内 IMG disk hit 全集）+ 两面出图 +
    /// 落定后探针回填全集（驻留自愈）。
    static func diskStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry via disk + repin") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "bigsetImgId"] as? String,
                  let itcId = ctx.store[
                    "bigsetItcId"] as? String,
                  let mark = ctx.store[
                    "bigsetMark"] as? TimeInterval
            else {
                out.ok = false
                out.note = "disk phase state missing"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 10000) {
                faceState("image.block", imgId,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 itcId, "hasImage")
                        == "true"
                    && probeCount() == 12
            } done: { ok in
                out.assertions.append(a(
                    "disk_repinned_all", ok,
                    "both hasImage + probe 12/12",
                    "probe=\(probeCount())/12"))
                let window = DiagLog.shared.today
                    .filter { $0.ts >= mark }
                for fid in UITestFixtureTemplate
                    .bigFids {
                    let hit = window.contains {
                        $0.text.contains(
                            "IMG disk hit fid="
                            + fid)
                    }
                    out.assertions.append(a(
                        "disk_hit_" + fid, hit,
                        "IMG disk hit fid=" + fid,
                        hit ? "present" : "absent"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── cover_bucket_direct（EDT-68，fix_cover_
// bucket）──
// 首页封面 P2 判读：夹具大图集篇的封面 = 数
// 据序首图 bigFids[0]（纯红）。三相：① 落定
// 相——首页封面面出图 + 封面桶探针命中层 =
// cover（解码确落封面专用池：探针按池身份判
// 读、非按桶贴标签）；② 洪流相——开篇（编辑
// 器预热 + 驻留整集 12 图约 151MB 块桶解码
// 灌满共享池 96MB 上限）落定后封面探针仍
// cover 命中（编辑浏览逐出面与封面池隔离的
// 直接判读）+ 块探针 12/12 证洪流真实发生；
// ③ 回首页相——关篇后封面面 hasImage + tone
// 判身份（±8/通道，本景局部助手）+ 探针仍
// cover；面若在编辑器在席期间注销过（注册条
// 目消失 = 回首页必经新一轮 load），新 load
// 的 via 必须 = cover（同步直达、零闪机制
// 键）；面未注销（视图恒在席）时图本就未离
// 面、via 沿首载值不作断言（分支如实记入
// actual）。旧机制（封面入共享 2048 桶池）下
// 封面探针恒不命中 cover 层、本景必红；摘
// laneCache 路由（封面写落共享池）时探针按
// 池身份回落 cache 层、①③ 随之红（负对照）。
// 首跑红裁定（fix_carryover_adjudicate，
// 0.9.92）：①③ 的判读面是视图级实现面，而
// 旧形无任何步建立「夹具卡在视口内」这一前
// 提（驱动不导航、卡位随用户库形态浮动）——
// 首跑实证行集含夹具而面零注册/零加载、探
// 针 miss。①③ 改经前提密封（编辑器/dest
// 先收）+ 行集在位分开判读（cover_row_
// present）+ 揭示扫掠（revealCoverFace）
// 后再判读，判读强度不变。
// 0.9.94 判读裁定（fix_adjudicate_0994_
// cells 格二）：② 的 cover_survives_churn
// 读数变 "pin"——AJ 线收编改读 standard
// 池后会话 pin 首次真 engage，探针（probe-
// Image）pin 先行把池内实驻遮蔽成 pin。
// 裁定 = pin ∧ cover 并存、探针词表/优先
// 级的量法问题：封面探针改池直读（probe-
// PoolImage），pin 并存态另报（断言实际值
// 后缀 +pin），池驻留判读强度不变；③ 的
// via=cover 判读不受影响（关篇后 pin 已
// 摘、面重载经 probeImage 读池命中）。
// 0.9.96 判读裁定（fix_adjudicate_0995_
// cells 格一，组 [196] AJ196）：0.9.95 run
// b9ddc88c 步 5 cover_return_via 红
// （act=disk）——Diag 时间线证伪 ③ 旧前
// 提「注册条目消失 = 回首页必经新一轮
// load」：面于编辑器在席期注销（…478643）
// 后重注册（…478668），其后至 run 终该面
// 零 load 行（IMG present 全集对读），步
// 5 读到的 hasImage/tone/via 恰为步 1 首
// 载三值——加载器（@StateObject）跨视图
// 注销/重实现存活、图从未离面，via=disk
// 是首载陈值而非回程 load。产品无罪：
// 池驻留同 run 步 1/3/5 三读皆 cover、
// run 后新鲜面实例首载即 via=cover
// sync=1（…479286），同步直达机制在位。
// 改判：via 分支键由「条目曾消失」改为
// 「关篇后确有新一轮 load」——以 Diag
// IMG present 账为准（锚 = 末个 IMG pin
// end、会话收口边界）：锚后有该 fid 的
// present 行则其 via 必须 cover；无则图
// 未离面、via 不作断言（与首载分支同口
// 径，actual 如实记分支）。旧 gone 记账
// 随之退役（零消费）。
enum UITestScenarioCoverBucket {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    static var coverFid: String {
        UITestFixtureTemplate.bigFids[0]
    }

    static var coverInstance: String {
        "cover:" + coverFid
    }

    /// 封面桶探针（呈现层同点、池身份判读；
    /// lane 显式 .cover——格二改判后池归属由
    /// lane 声明、桶值不再分池，缺省
    /// .standard 会读错池）。读面改判
    /// （fix_adjudicate_0994_cells 格二）：
    /// 经 probePoolImage 池直读、不经会话
    /// 驻留层——旧形经 probeImage 的 pin 先
    /// 行读：编辑会话在位时封面 fid 被收编
    /// 入 pin（键同串），池内实驻被读成
    /// pin、池隔离判读失真（0.9.94 步 3 实
    /// 证）。本探针只答池驻留；pin 并存态
    /// 经 coverPinEngaged 另报（附加保证、
    /// 不替代池驻留）。
    static func coverProbe()
        -> MediaDecode.ProbeLane? {
        MediaDecode.probePoolImage(
            for: ImageSourceKey(
                fileId: coverFid, urlString: nil),
            maxPixel: MediaDecode.coverMaxPixel,
            lane: .cover)?
            .lane
    }

    /// 封面键的会话驻留并存态：probeImage
    /// 的 pin 先行读数恰为 .pin 即 pin 已
    /// engage（会话期附加保证）。与池驻留
    /// （coverProbe）并存互不替代：pin 随
    /// 会话结束即摘，池驻留才是跨会话的隔
    /// 离判读面。
    static func coverPinEngaged() -> Bool {
        MediaDecode.probeImage(
            for: ImageSourceKey(
                fileId: coverFid, urlString: nil),
            maxPixel: MediaDecode.coverMaxPixel,
            lane: .cover)?.lane == .pin
    }

    static func laneName(
        _ lane: MediaDecode.ProbeLane?
    ) -> String {
        switch lane {
        case .pin: return "pin"
        case .cache: return "cache"
        case .cover: return "cover"
        case nil: return "miss"
        }
    }

    /// 首页承载滚动视图（与桥景 perfHomeScroll-
    /// View / HomeScrollProbe 同选取口径：键窗
    /// 根子树内面积最大且内容可滚者）。
    static func homeScrollView() -> UIScrollView? {
        let windows = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        guard let root = windows
            .first(where: { $0.isKeyWindow })?
            .rootViewController?.view
            ?? windows.first?
                .rootViewController?.view
        else { return nil }
        var best: UIScrollView?
        var bestArea: CGFloat = 0
        func walk(_ v: UIView) {
            if let sv = v as? UIScrollView,
               sv.contentSize.height
                > sv.bounds.height * 1.2 {
                let area = sv.bounds.width
                    * sv.bounds.height
                if area > bestArea {
                    bestArea = area
                    best = sv
                }
            }
            for sub in v.subviews { walk(sub) }
        }
        walk(root)
        return best
    }

    /// 封面面落定谓词（呈现 + 池身份同点）。
    static func faceReady() -> Bool {
        faceState("image.item", coverInstance,
                  "hasImage") == "true"
            && coverProbe() == .cover
    }

    /// 揭示扫掠（fix_carryover_adjudicate）：
    /// 封面面是视图级实现面——夹具行在呈现行
    /// 集内（模型级）不等于面已实现（List 只
    /// 实现视口附近行）；本景旧形无任何步把夹
    /// 具卡送入视口，prime 在用户库形态（置顶
    /// 组在前/组内折叠/卡在视口外）下必假红
    /// （0.9.92 首跑实证：行集含夹具、面零注
    /// 册、b0 零加载行、探针 miss）。自顶起逐
    /// 屏下扫至内容底，每位停一轮询等面落定，
    /// 落定即停；扫尽未落定回 false——判读本
    /// 身不放水（池/呈现真断裂照红）。
    static func revealCoverFace(
        _ ctx: UITestRunContext,
        done: @escaping (Bool) -> Void
    ) {
        if faceReady() { done(true); return }
        guard let sv = homeScrollView() else {
            done(false)
            return
        }
        let topY = -sv.adjustedContentInset.top
        let maxY = max(topY,
            sv.contentSize.height - sv.bounds.height
                + sv.adjustedContentInset.bottom)
        let step = max(200, sv.bounds.height * 0.9)
        var positions: [CGFloat] = []
        var y = topY
        while y < maxY {
            positions.append(y)
            y += step
        }
        positions.append(maxY)
        func attempt(_ idx: Int) {
            if faceReady() { done(true); return }
            guard idx < positions.count else {
                done(faceReady())
                return
            }
            sv.setContentOffset(
                CGPoint(x: sv.contentOffset.x,
                        y: positions[idx]),
                animated: false)
            ctx.poll(timeoutMs: 800) {
                faceReady()
            } done: { ok in
                if ok { done(true); return }
                attempt(idx + 1)
            }
        }
        attempt(0)
    }

    /// 块桶探针全集在位数（洪流真实性判读，
    /// 与 bigset 景同点同口径）。
    static func blockProbeCount() -> Int {
        UITestFixtureTemplate.bigFids.filter {
            MediaDecode.cachedImage(
                for: ImageSourceKey(
                    fileId: $0, urlString: nil),
                maxPixel: MediaDecode
                    .blockMaxPixel) != nil
        }.count
    }

    /// tone 逐通道容差（±8）：夹具色板最小间
    /// 距 127、身份仍锁（量法口径与 fix_
    /// scenario_adjudicate 的 toneMatches 同
    /// 值；本景基线先行、局部助手不碰共享面）。
    static func toneNear(
        _ tone: String?, _ want: String
    ) -> Bool {
        guard let tone, tone.count == 6,
              want.count == 6 else { return false }
        func chan(_ s: String, _ i: Int) -> Int? {
            let lo = s.index(s.startIndex,
                             offsetBy: i * 2)
            let hi = s.index(lo, offsetBy: 2)
            return Int(s[lo..<hi], radix: 16)
        }
        for i in 0..<3 {
            guard let x = chan(tone, i),
                  let y = chan(want, i),
                  abs(x - y) <= 8
            else { return false }
        }
        return true
    }

    static func steps() -> [UITestStep] {
        [
            primeStep(),
            UITestShared.openStep(),
            churnStep(),
            UITestShared.closeStep(),
            returnStep(),
        ]
    }

    /// 落定相：封面面出图 + 封面探针 cover 层
    /// 命中（解码落封面池的直接判读）。前提密
    /// 封（fix_carryover_adjudicate）：驱动不
    /// 导航、判读面在首页——编辑器在席先收、
    /// dest 非空先关（与 home_surface_round-
    /// trip 自密封同式）；夹具行在呈现行集内
    /// （模型级）先单独判读（cover_row_
    /// present），再经揭示扫掠把卡送入视口等
    /// 面实现——行未立与面未实现从此分开定
    /// 级，不再混成一格假红。
    static func primeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "cover prime in cover pool") {
            ctx, done in
            var out = UITestStepOutcome()
            func proceed() {
                if let dest = ctx.state(
                    "home.view", "dest"),
                   !dest.isEmpty {
                    ctx.surface("home.view")?
                        .actions["closeDest"]?(nil)
                }
                ctx.poll(timeoutMs: 5000) {
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) != nil
                } done: { rowOk in
                    out.assertions.append(a(
                        "cover_row_present", rowOk,
                        "fixture row in home rows",
                        rowOk ? "present" : "absent"))
                    guard rowOk else {
                        out.assertions.append(a(
                            "cover_face_present",
                            false,
                            "cover hasImage + probe "
                                + "cover",
                            "row absent"))
                        out.ok = false
                        done(out)
                        return
                    }
                    revealCoverFace(ctx) { ok in
                        out.assertions.append(a(
                            "cover_face_present",
                            ok && coverProbe() == .cover,
                            "cover hasImage + probe "
                                + "cover",
                            "probe="
                                + laneName(
                                    coverProbe())))
                        let tone = faceState(
                            "image.item",
                            coverInstance, "tone")
                        out.assertions.append(a(
                            "cover_tone",
                            toneNear(tone,
                                UITestFixtureTemplate
                                    .bigTones[0]),
                            UITestFixtureTemplate
                                .bigTones[0],
                            tone ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
            if EditorSeatRegistry.shared
                .currentMemoId != nil {
                BridgeNavigationChannel.shared
                    .requestClose { _ in
                        ctx.poll(timeoutMs: 5000) {
                            EditorSeatRegistry.shared
                                .currentMemoId == nil
                        } done: { _ in proceed() }
                    }
            } else {
                proceed()
            }
        }
    }

    /// 洪流相：块探针全集落定（洪流真实发生）
    /// 后封面探针仍 cover。（回首页 via 断言
    /// 的分支事实自 AJ196 起改由 returnStep
    /// 按 Diag load 账自判，本步不再记账——
    /// 注册条目存亡与 load 发生与否已证伪
    /// 等价，见文件头 0.9.96 裁定注。）
    static func churnStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "editor churn cover intact") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 15000) {
                blockProbeCount() == 12
            } done: { ok in
                out.assertions.append(a(
                    "churn_materialized", ok,
                    "block probe 12/12",
                    "probe=\(blockProbeCount())"
                        + "/12"))
                let lane = coverProbe()
                let pin = coverPinEngaged()
                out.assertions.append(a(
                    "cover_survives_churn",
                    lane == .cover,
                    "cover pool resident",
                    laneName(lane)
                        + (pin ? " +pin" : "")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 回首页相：封面面复在席出图 + tone 身
    /// 份 + 探针仍 cover；关篇后确经新一轮
    /// load 时其 via 必须 cover（同步直达零
    /// 闪）；图未离面（无回程 load）时 via
    /// 沿首载值不作断言（AJ196 改判，分支
    /// 键 = Diag load 账，见文件头裁定注）。
    static func returnStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "return home cover direct") {
            ctx, done in
            var out = UITestStepOutcome()
            // 会话收口锚（AJ196）：末个 IMG
            // pin end 与末个 pin begin 配平
            // 后的 ts = 关篇边界；锚后首个
            // coverFid IMG present 行才是回
            // 程 load 的权威账（load 的发生
            // 与路径只认呈现记行，不认注册
            // 条目存亡——加载器可跨视图注销
            // 存活，run b9ddc88c 实证）。
            func sessionEndAnchor() -> Double? {
                let entries = DiagLog.shared.today
                let lastBegin = entries.last {
                    $0.text.hasPrefix("IMG pin begin")
                }?.ts
                let lastEnd = entries.last {
                    $0.text.hasPrefix("IMG pin end")
                }?.ts
                guard let lastEnd,
                      lastEnd >= (lastBegin ?? 0)
                else { return nil }
                return lastEnd
            }
            func returnLoadVia(
                after anchor: Double
            ) -> String? {
                guard let e = DiagLog.shared.today
                    .first(where: {
                        $0.ts > anchor && $0.text
                            .hasPrefix(
                                "IMG present fid="
                                + coverFid + " ")
                    }),
                      let r = e.text.range(
                        of: "via=")
                else { return nil }
                return String(
                    e.text[r.upperBound...].prefix {
                        $0 != " "
                    })
            }
            // 回首页相先揭示（与 prime 同口径，
            // fix_carryover_adjudicate）：编
            // 辑器在席期间首页滚动位置/实现集
            // 不由本景掌控，面未实现不作呈现
            // 判读。揭示前先等会话收口锚落定
            // （关篇 deinit 的 pin end 记行可
            // 能迟于 closeStep 返回）。
            func proceed() {
                revealCoverFace(ctx) { ok in
                    out.assertions.append(a(
                        "cover_return_present",
                        ok && coverProbe() == .cover,
                        "cover hasImage + probe cover",
                        "probe="
                            + laneName(coverProbe())))
                    let tone = faceState(
                        "image.item", coverInstance,
                        "tone")
                    out.assertions.append(a(
                        "cover_return_tone",
                        toneNear(tone,
                                 UITestFixtureTemplate
                                    .bigTones[0]),
                        UITestFixtureTemplate
                            .bigTones[0],
                        tone ?? "none"))
                    let via = faceState(
                        "image.item", coverInstance,
                        "via")
                    let loadVia = sessionEndAnchor()
                        .flatMap {
                            returnLoadVia(after: $0)
                        }
                    if let loadVia {
                        out.assertions.append(a(
                            "cover_return_via",
                            loadVia == "cover",
                            "via=cover (return load)",
                            "via=\(loadVia)"
                                + " (return load)"))
                    } else {
                        out.assertions.append(a(
                            "cover_return_via",
                            true,
                            "no return load (image "
                                + "never left the face)",
                            "via=\(via ?? "none") "
                                + "first-load value"))
                    }
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
            ctx.poll(timeoutMs: 5000) {
                sessionEndAnchor() != nil
            } done: { _ in
                proceed()
            }
        }
    }
}

// ── image_area_tap_matrix（EDT-65，fix_image_
// area_tap_matrix；门禁统一改判 fix_image_
// edit_gate_uniform）──
// 六图面 × 状态（空/成图/失败）× 语境（常态/
// 卡编辑态）的可达格逐格一腿：经 editor.
// blockRow 注册面动作（tapFace/tapTile/
// tapEmptyTile/tapAddBar——与各图面手势同调
// MomentImageFace 分流入口，单一来源规则）触
// 发后轮询可观测锚：图片页在席（image.view）/
// 选图旗（replace/galleryAdd/galleryReplace
// 三组模型旗）/惰性（全旗落 + 无呈面）。失败
// 格先等图面落 failed 再触发（面未渲染时前
// 提记 not_rendered、不断言——惰性渲染下该格
// 的呈现面前提不在本景证据面，分流断言恒
// 立）。命中投递不在证据面（文件头纪律）：
// 本景证分流同体与锚，命中形归 verify [85]
// TM85 源码锁、真实 tap 归 §7 装机格终判。
enum UITestScenarioTapMatrix {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    enum Expect: Equatable {
        case page
        case replacePicker
        case galleryAdd
        case galleryReplace(Int)
        case none
    }

    static let missing = "att-uitest-missing"

    static func hasSrc(_ b: BlockState) -> Bool {
        b.fileId != nil || b.imageURL != nil
    }

    static func galleryItems(_ b: BlockState)
        -> [[String: Any]] {
        (b.node["attrs"] as? [String: Any])?["items"]
            as? [[String: Any]] ?? []
    }

    static func steps() -> [UITestStep] {
        let fids = UITestFixtureTemplate.mediaFids
        var out: [UITestStep] = [
            UITestShared.openStep(),
        ]
        // ── 单图块 ──
        out.append(leg(
            "image_ready_normal",
            find: { $0.type == "image"
                && $0.fileId == fids[0] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "image_ready_edit",
            find: { $0.type == "image"
                && $0.fileId == fids[0] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "image_empty_normal",
            find: { $0.type == "image"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "image_empty_edit",
            find: { $0.type == "image"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "image_failed_normal",
            find: { $0.type == "image"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page, failedFace: "image.block"))
        out.append(leg(
            "image_failed_edit",
            find: { $0.type == "image"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.block"))
        // ── 画廊（瓦/空瓦/操作条）──
        out.append(leg(
            "gallery_tile0_normal",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: false, action: "tapTile",
            param: 0, expect: .page))
        out.append(leg(
            "gallery_tile1_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: true, action: "tapTile",
            param: 1, expect: .galleryReplace(1)))
        out.append(leg(
            "gallery_empty_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).isEmpty },
            edit: true, action: "tapEmptyTile",
            expect: .galleryAdd))
        out.append(leg(
            "gallery_empty_normal",
            find: { $0.type == "gallery"
                && galleryItems($0).isEmpty },
            edit: false, action: "tapEmptyTile",
            expect: .none))
        out.append(leg(
            "gallery_addbar_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: true, action: "tapAddBar",
            expect: .galleryAdd))
        // ── 图文卡 ──
        out.append(leg(
            "card_ready_normal",
            find: { $0.type == "imgTextCard"
                && $0.fileId == fids[1] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "card_ready_edit",
            find: { $0.type == "imgTextCard"
                && $0.fileId == fids[1] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "card_empty_edit",
            find: { $0.type == "imgTextCard"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "card_empty_normal",
            find: { $0.type == "imgTextCard"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "card_failed_edit",
            find: { $0.type == "imgTextCard"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.imgtext"))
        out.append(leg(
            "card_failed_normal",
            find: { $0.type == "imgTextCard"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page,
            failedFace: "image.imgtext"))
        // ── 图文行（empty_edit = 用户实报格）──
        out.append(leg(
            "row_ready_normal",
            find: { $0.type == "imageTextRow"
                && $0.fileId == fids[2] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "row_ready_edit",
            find: { $0.type == "imageTextRow"
                && $0.fileId == fids[2] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "row_empty_edit",
            find: { $0.type == "imageTextRow"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "row_empty_normal",
            find: { $0.type == "imageTextRow"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "row_failed_edit",
            find: { $0.type == "imageTextRow"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.imgtext"))
        out.append(leg(
            "row_failed_normal",
            find: { $0.type == "imageTextRow"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page,
            failedFace: "image.imgtext"))
        // ── 附件单图面（无卡编辑语境）──
        out.append(leg(
            "attachment_single_normal",
            find: { $0.type == "attachment" },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(UITestShared.closeStep())
        return out
    }

    /// 一腿：置语境（卡编辑态按腿设/清）+ 清选
    /// 图旗 → （失败格先等面前提）→ 经注册面动
    /// 作触发分流入口 → 轮询期望锚。
    static func leg(
        _ label: String,
        find: @escaping (BlockState) -> Bool,
        edit: Bool,
        action: String,
        param: Double? = nil,
        expect: Expect,
        failedFace: String? = nil
    ) -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: label) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let block = ed.blocks.first(
                    where: find)
            else {
                out.ok = false
                out.note = "leg target missing: "
                    + label
                done(out)
                return
            }
            ed.cardEditBlockId = edit
                ? block.id : nil
            ed.showReplacePicker = false
            ed.replaceImageBlockId = nil
            ed.showGalleryAddPicker = false
            ed.showGalleryReplacePicker = false
            ed.galleryPickBlockId = nil
            let invoke = {
                guard let row = UITestRegistry
                        .shared.entry(
                            id: "editor.blockRow",
                            instance: block.id),
                      let act = row.actions[action]
                else {
                    out.ok = false
                    out.note = "surface/action "
                        + "missing: " + action
                    done(out)
                    return
                }
                act(param)
                pollExpect(ctx, ed: ed, block: block,
                           expect: expect) {
                    ok, actual in
                    out.assertions.append(a(
                        label, ok,
                        expectText(expect),
                        actual))
                    if expect == .page {
                        closePage(ctx) { ok2 in
                            out.assertions.append(a(
                                label + "_close",
                                ok2,
                                "image.view gone",
                                ok2 ? "gone"
                                    : "present"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    } else {
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
            if let failedFace {
                // 失败前提：面已注册且落 failed；
                // 面未渲染（惰性布局未及）记
                // not_rendered 不断言、仍触发分
                // 流（分流不依赖呈现面）；面在册
                // 却恒不落 failed 为真红。
                let entry = UITestRegistry.shared
                    .entry(id: failedFace,
                           instance: block.id)
                guard let entry else {
                    out.assertions.append(a(
                        label + "_premise", true,
                        "failed or not_rendered",
                        "not_rendered"))
                    invoke()
                    return
                }
                ctx.poll(timeoutMs: 6000) {
                    entry.state["failed"]?()
                        == "true"
                } done: { okF in
                    out.assertions.append(a(
                        label + "_premise", okF,
                        "face failed=true",
                        okF ? "failed"
                            : "not_failed"))
                    if okF {
                        invoke()
                    } else {
                        out.ok = false
                        done(out)
                    }
                }
            } else {
                invoke()
            }
        }
    }

    static func expectText(_ e: Expect) -> String {
        switch e {
        case .page: return "image.view present"
        case .replacePicker:
            return "replace picker for block"
        case .galleryAdd:
            return "gallery add picker for block"
        case .galleryReplace(let ix):
            return "gallery replace picker ix=\(ix)"
        case .none:
            return "no picker, no page"
        }
    }

    static func pollExpect(
        _ ctx: UITestRunContext,
        ed: EditorModel,
        block: BlockState,
        expect: Expect,
        done: @escaping (Bool, String) -> Void
    ) {
        switch expect {
        case .page:
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") != nil
            } done: { ok in
                done(ok, ok ? "present" : "absent")
            }
        case .replacePicker:
            ctx.poll(timeoutMs: 5000) {
                ed.showReplacePicker
                    && ed.replaceImageBlockId
                        == block.id
            } done: { ok in
                done(ok,
                     "show=\(ed.showReplacePicker) "
                     + "target="
                     + (ed.replaceImageBlockId
                        ?? "nil"))
            }
        case .galleryAdd:
            ctx.poll(timeoutMs: 5000) {
                ed.showGalleryAddPicker
                    && ed.galleryPickBlockId
                        == block.id
            } done: { ok in
                done(ok,
                     "show=\(ed.showGalleryAddPicker) "
                     + "target="
                     + (ed.galleryPickBlockId
                        ?? "nil"))
            }
        case .galleryReplace(let ix):
            ctx.poll(timeoutMs: 5000) {
                ed.showGalleryReplacePicker
                    && ed.galleryPickBlockId
                        == block.id
                    && ed.galleryReplaceIndex == ix
            } done: { ok in
                done(ok,
                     "show="
                     + "\(ed.showGalleryReplacePicker) "
                     + "ix="
                     + (ed.galleryReplaceIndex
                        .map(String.init) ?? "nil"))
            }
        case .none:
            // 惰性腿：给分流一个充分窗口后读全旗
            // 与呈面——任一动作为红。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.8) {
                let clean = !ed.showReplacePicker
                    && !ed.showGalleryAddPicker
                    && !ed.showGalleryReplacePicker
                    && ed.imageTarget == nil
                    && ctx.surface("image.view")
                        == nil
                done(clean,
                     clean ? "inert"
                        : "acted: imgTarget="
                          + "\(ed.imageTarget != nil)")
            }
        }
    }

    /// 图片页腿收尾：经 image.view 注册面 close
    /// 同体关页（与 ImagePage 景同路），等在席
    /// 注销。
    static func closePage(
        _ ctx: UITestRunContext,
        done: @escaping (Bool) -> Void
    ) {
        guard let page = ctx.surface("image.view")
        else {
            done(false)
            return
        }
        page.actions["close"]?(nil)
        ctx.poll(timeoutMs: 5000) {
            ctx.surface("image.view") == nil
        } done: { ok in done(ok) }
    }
}

// ── settings_surface_roundtrip（SET 群 + GLB-04）──

enum UITestScenarioSettings {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            enterStructureStep(),
            weatherStep(),
            diagStep(),
            bridgeStep(),
            languageStep(),
            languageLiveRefreshStep(),
            backupGesturesDtStep(),
            exitStep(),
        ]
    }

    /// 进设置（头像同体）+ 分组结构（SET-01）。
    static func enterStructureStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "enter settings + sections") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["tapAvatar"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.view")
                    != nil
                    && ctx.state("settings.view",
                                 "route") == ""
            } done: { ok in
                out.assertions.append(a(
                    "settings_root", ok,
                    "settings.view at root",
                    "route="
                    + (ctx.state("settings.view",
                        "route") ?? "none")))
                out.assertions.append(a(
                    "sections_present",
                    ctx.state("settings.view",
                              "sections")
                        == "appearance,data,"
                        + "gestures,about",
                    "4 sections",
                    ctx.state("settings.view",
                        "sections") ?? "none"))
                out.assertions.append(a(
                    "version_readable",
                    !(ctx.state("settings.view",
                        "version") ?? "").isEmpty,
                    "non-empty",
                    ctx.state("settings.view",
                        "version") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 天气 UI 路径（SET-03/04）：两槽来源读；
    /// 自填腿只在 qweather 无用户自填 key 时
    /// 跑（有则跳过写入段——不毁用户 key）：
    /// setText 假 key → custom → clear → 回
    /// 初始来源。
    static func weatherStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "weather fields roundtrip") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let settings = ctx.surface(
                "settings.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "settings.view"
                done(out)
                return
            }
            settings.actions["openWeather"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("settings.view",
                          "route") == "weather"
                    && UITestRegistry.shared
                        .entry(
                            id: "settings.weather",
                            instance: "qweather")
                        != nil
            } done: { ok in
                out.assertions.append(a(
                    "weather_page", ok,
                    "route=weather + fields",
                    "route="
                    + (ctx.state("settings.view",
                        "route") ?? "none")))
                func wstate(
                    _ inst: String, _ key: String
                ) -> String? {
                    UITestRegistry.shared.entry(
                        id: "settings.weather",
                        instance: inst)?
                        .state[key]?()
                }
                let qw0 = wstate(
                    "qweather", "source") ?? ""
                let cy0 = wstate(
                    "caiyun", "source") ?? ""
                out.assertions.append(a(
                    "sources_readable",
                    !qw0.isEmpty && !cy0.isEmpty,
                    "both sources non-empty",
                    "qw=\(qw0) cy=\(cy0)"))
                func closeRoute(
                    _ finish: @escaping () -> Void
                ) {
                    settings.actions[
                        "closeRoute"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.view",
                                  "route") == ""
                    } done: { _ in finish() }
                }
                guard qw0 != "custom",
                      let field = UITestRegistry
                        .shared.entry(
                            id: "settings.weather",
                            instance: "qweather")
                else {
                    out.assertions.append(a(
                        "custom_key_leg",
                        true,
                        "skipped: user custom "
                        + "key present",
                        "source=\(qw0)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    closeRoute { done(out) }
                    return
                }
                field.setText?(
                    "uitestdummykey0000000000000000")
                ctx.poll(timeoutMs: 5000) {
                    wstate("qweather",
                           "hasCustom") == "true"
                } done: { ok2 in
                    out.assertions.append(a(
                        "set_custom_via_ui", ok2,
                        "hasCustom=true",
                        wstate("qweather",
                            "hasCustom") ?? "none"))
                    field.actions["clear"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        wstate("qweather",
                               "source") == qw0
                    } done: { ok3 in
                        out.assertions.append(a(
                            "clear_restores_source",
                            ok3,
                            "source=\(qw0)",
                            wstate("qweather",
                                "source")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        closeRoute { done(out) }
                    }
                }
            }
        }
    }

    /// 诊断页（SET-05 UI 腿 + SET-11 状态腿）
    /// 与日志页抽样（SET-12）。
    static func diagStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "diag autodel + log page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let settings = ctx.surface(
                "settings.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "settings.view"
                done(out)
                return
            }
            settings.actions["openDiag"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.diag")
                    != nil
            } done: { ok in
                guard ok, let diag = ctx.surface(
                    "settings.diag") else {
                    out.ok = false
                    out.note = "diag page missing"
                    done(out)
                    return
                }
                let before = ctx.state(
                    "settings.diag", "autodel")
                    ?? ""
                out.assertions.append(a(
                    "diag_list_present",
                    (Int(ctx.state(
                        "settings.diag",
                        "todayCount") ?? "") ?? 0)
                        > 0,
                    "todayCount>0",
                    ctx.state("settings.diag",
                        "todayCount") ?? "none"))
                diag.actions["toggleAutodel"]?(
                    before == "true" ? 0 : 1)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("settings.diag",
                              "autodel")
                        == (before == "true"
                            ? "false" : "true")
                } done: { ok2 in
                    out.assertions.append(a(
                        "autodel_flips_via_ui", ok2,
                        "autodel != \(before)",
                        ctx.state("settings.diag",
                            "autodel") ?? "none"))
                    diag.actions["toggleAutodel"]?(
                        before == "true" ? 1 : 0)
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.diag",
                                  "autodel")
                            == before
                    } done: { ok3 in
                        out.assertions.append(a(
                            "autodel_restored", ok3,
                            "autodel=\(before)",
                            ctx.state(
                                "settings.diag",
                                "autodel") ?? "none"))
                        diag.actions[
                            "openToday"]?(nil)
                        ctx.poll(
                            timeoutMs: 5000) {
                            ctx.state(
                                "settings.diag",
                                "route") == "today"
                                && ctx.surface(
                                    "settings.diaglog")
                                    != nil
                        } done: { ok4 in
                            out.assertions.append(a(
                                "log_page_present",
                                ok4,
                                "route=today + "
                                + "diaglog surface",
                                "route="
                                + (ctx.state(
                                    "settings.diag",
                                    "route")
                                    ?? "none")
                                + " lines="
                                + (ctx.state(
                                    "settings.diaglog",
                                    "lines")
                                    ?? "none")))
                            diag.actions[
                                "closeRoute"]?(nil)
                            settings.actions[
                                "closeRoute"]?(nil)
                            ctx.poll(
                                timeoutMs: 5000) {
                                ctx.state(
                                    "settings.view",
                                    "route") == ""
                            } done: { _ in
                                out.ok = out
                                    .assertions
                                    .allSatisfy {
                                        $0.pass
                                    }
                                done(out)
                            }
                        }
                    }
                }
            }
        }
    }

    /// 路由三态读（fix_settings_bridge_
    /// root_witness）：面在席读 route 值；
    /// 面缺席回 surface_absent——与 route
    /// 值域（""/backup/gestures/language/
    /// diag/bridge/weather/permissions）不
    /// 相交的显式令牌。缺席不是路由状态：
    /// 根面条目的 route 闭包恒非空（注册点
    /// 单点），读 nil 只可能是条目缺席；
    /// 旧口径以 ?? "none" 渲染进 route 型
    /// 断言，把仪器缺席伪装成路由读数
    /// （0.9.71 步 5 误报、0.9.74 步 4
    /// route=none 皆此形态）。
    static func routeRead(
        _ ctx: UITestRunContext) -> String {
        guard ctx.surface("settings.view")
            != nil else {
            return "surface_absent"
        }
        return ctx.state("settings.view",
                         "route")
            ?? "surface_absent"
    }

    /// 回根见证（同上）：回根是导航事实，
    /// 须经寿命独立的通道判定，不再单押根
    /// 面条目一条通道——该条目在桥目标呈
    /// 现/退出时段持续缺席已两轮装机实见
    /// （0.9.71 步 5 guard 取不到面、
    /// 0.9.74 步 4 轮询 5s 全灭 + 末读
    /// nil），同跑天气腿覆盖下条目在席读
    /// 数正确，缺席专与桥腿绑定且先于一
    /// 卡式重构存在；导航模型层回根写入
    /// 权威、无回写者（定因全文见报告
    /// fix_settings_bridge_root_witness
    /// .md）。两支各自充分：支一 面在席
    /// 且 route=""（直读、原口径）；支二
    /// 面缺席时旁证合取——桥面已注销（不
    /// 在桥页）且 home dest 仍为 settings
    /// （未被整栈弹回首页）。面在席且
    /// route 非 "" 恒不成立（不放宽）。
    static func rootReached(
        _ ctx: UITestRunContext) -> Bool {
        let r = routeRead(ctx)
        if r == "" { return true }
        guard r == "surface_absent" else {
            return false
        }
        return ctx.surface("settings.bridge")
            == nil
            && ctx.state("home.view", "dest")
                == "settings"
    }

    /// 见证三元组（断言 actual 与失败留痕
    /// 共用）：红时自分类——bridgeSurface
    /// =present 即 app 停在桥页；dest=""
    /// 即设置整栈已被弹回首页；route=
    /// surface_absent 且余两元不指向前
    /// 两者 = 仪器缺席态，待复跑定界。
    static func witnessText(
        _ ctx: UITestRunContext) -> String {
        "route=" + routeRead(ctx)
            + " bridgeSurface="
            + (ctx.surface("settings.bridge")
                != nil ? "present" : "absent")
            + " dest="
            + (ctx.state("home.view", "dest")
                ?? "surface_absent")
    }

    /// 桥区结构读（SET-06 抽样）。
    static func bridgeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "bridge section read") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let settings = ctx.surface(
                "settings.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "settings.view"
                done(out)
                return
            }
            settings.actions["openBridge"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.bridge")
                    != nil
            } done: { ok in
                out.assertions.append(a(
                    "bridge_page_present", ok,
                    "settings.bridge registered",
                    ok ? "present" : "missing"))
                out.assertions.append(a(
                    "bridge_state_readable",
                    ctx.state("settings.bridge",
                              "linkState") != nil
                        && ctx.state(
                            "settings.bridge",
                            "scopes") != nil,
                    "linkState + scopes keys",
                    "link="
                    + (ctx.state(
                        "settings.bridge",
                        "linkState") ?? "none")
                    + " scopes="
                    + (ctx.state(
                        "settings.bridge",
                        "scopes") ?? "none")))
                // 回根驱动改判（fix_bridge_
                // return_step4_adjudicate）：
                // 产品返回路径 = 目标页返回钮
                // 的 dismiss()（控制器先行、绑
                // 定随之为 nil）；根面 close-
                // Route 的 route=nil 直写不是
                // 产品路径（全仓产品码零直写
                // nil、唯一处即自检锚自身），
                // 前批「同驱动面」等价声明只
                // 对开页成立、关页自始虚构。
                // 0.9.79 装机实证：场景段三次
                // closeRoute 模型写全落（步
                // 2/3 以 106/207ms 快过、其模
                // 型读 poll 仅写落才成立）而
                // 呈现零回根——SET route 全
                // 段无 (root) 行、页间以直写
                // 覆盖切换、桥页全窗在席；真
                // 人同版逐页 dismiss 返回全
                // 通（每页 (root) 行成对）。
                // 前批 §五决策树首支（无
                // (root) 行 → 回驱动层续查）
                // 就此触发、前批 proven 驱动
                // 等价项撤销，定因全文见报告。
                // 驱动改经桥面条目 dismiss
                // 动作（与返回钮同闭包、单一
                // 来源规则）；判据不放宽：仍
                // 须 rootReached 真回根，另加
                // 同窗 Diag (root) 行见证断言
                // （呈现层事实、与真人成对行
                // 同式）——回根成败仍归本步
                // （fix_bridge_verify_
                // followups 口径沿用：在此红、
                // 不推下一步误报）。
                guard let bridge = ctx.surface(
                    "settings.bridge") else {
                    out.ok = false
                    out.note = "bridge surface "
                        + "lost before return "
                        + "drive"
                    done(out)
                    return
                }
                bridge.actions["dismiss"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    rootReached(ctx)
                } done: { back in
                    out.assertions.append(a(
                        "bridge_returned_to_root",
                        back,
                        "returned to settings "
                        + "root after leg",
                        witnessText(ctx)))
                    let diagRoot = ctx
                        .windowEntries()
                        .contains {
                            $0.text
                                == "SET route ->(root)"
                        }
                    out.assertions.append(a(
                        "return_diag_witness",
                        diagRoot,
                        "SET route ->(root) "
                        + "in step window",
                        diagRoot ? "seen"
                            : "missing"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 回根前置（fix_bridge_verify_
    /// followups）：根面不在席或 route 非空
    /// 时先经根面 closeRoute 驱动回根、轮询
    /// 落定（根面在席且 route="")才回 true；
    /// 供语言腿在前步停子页时自愈、失败归
    /// 本步而非误报 surface_missing。
    /// 判定不放宽（fix_settings_bridge_
    /// root_witness 续）：语言腿须经根面条
    /// 目本体驱动，故仍以面在席且 route=""
    /// 为准；但失败时把见证三元组与
    /// rootReached 判定一并留痕——已回根
    /// 而面缺席（仪器态）与未回根（app
    /// 态）在步记录里可分，不再同文混报。
    static func ensureSettingsRoot(
        _ ctx: UITestRunContext,
        done: @escaping (Bool) -> Void) {
        if ctx.surface("settings.view") != nil,
           ctx.state("settings.view", "route")
            == "" {
            done(true)
            return
        }
        ctx.surface("settings.view")?
            .actions["closeRoute"]?(nil)
        ctx.poll(timeoutMs: 5000) {
            ctx.surface("settings.view") != nil
                && ctx.state("settings.view",
                             "route") == ""
        } done: { ok in
            if !ok {
                DiagLog.shared.log(.warn,
                    "UITEST settings root "
                    + "unreached witness "
                    + witnessText(ctx)
                    + " rootReached="
                    + (rootReached(ctx)
                        ? "1" : "0"))
            }
            done(ok)
        }
    }

    /// 语言呈现腿（SET-09 UI 腿）：行本体即
    /// LangStore.apply —— 景内直调同体，切后
    /// 设置根面 lang 状态与文案查表同变，随
    /// 即按原态（跟随系统/固定）恢复。
    static func languageStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "language presentation leg") {
            ctx, done in
            var out = UITestStepOutcome()
            // 回根前置（fix_bridge_verify_
            // followups）：前步停在子页时先
            // 回根面再进语言腿——旧形态直取
            // 根面、缺失即以 surface_missing
            // 误报在本步（实为前步导航时序）。
            ensureSettingsRoot(ctx) { rooted in
            guard rooted, let settings = ctx
                .surface("settings.view") else {
                out.ok = false
                // note 带见证（fix_settings_
                // bridge_root_witness）：与
                // ensureSettingsRoot 的 Diag
                // 留痕同读——rootReached=1 而
                // 面缺席为仪器态、余为 app 未
                // 回根，两类不混报。
                out.note = "settings root not "
                    + "reached before language "
                    + "leg; witness: "
                    + witnessText(ctx)
                done(out)
                return
            }
            settings.actions["openLanguage"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("settings.view",
                          "route") == "language"
            } done: { ok in
                out.assertions.append(a(
                    "language_page", ok,
                    "route=language",
                    ctx.state("settings.view",
                        "route") ?? "none"))
                let store = LangStore.shared
                let origCode = store.code
                let origFollow = store.followSystem
                let origTitle = Lang.t(
                    "settings.title")
                let target = origCode == "en-US"
                    ? "zh-CN" : "en-US"
                store.apply(target)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("settings.view",
                              "lang") == target
                        && Lang.t("settings.title")
                            != origTitle
                } done: { ok2 in
                    out.assertions.append(a(
                        "lang_switch_renders", ok2,
                        "lang=\(target), title "
                        + "changed",
                        "lang="
                        + (ctx.state(
                            "settings.view",
                            "lang") ?? "none")
                        + " title="
                        + Lang.t(
                            "settings.title")))
                    if origFollow {
                        store.applyFollowSystem()
                    } else {
                        store.apply(origCode)
                    }
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.view",
                                  "lang")
                            == origCode
                    } done: { ok3 in
                        out.assertions.append(a(
                            "lang_restored", ok3,
                            "lang=\(origCode)",
                            ctx.state(
                                "settings.view",
                                "lang") ?? "none"))
                        settings.actions[
                            "closeRoute"]?(nil)
                        ctx.poll(
                            timeoutMs: 5000) {
                            ctx.state(
                                "settings.view",
                                "route") == ""
                        } done: { _ in
                            out.ok = out.assertions
                                .allSatisfy {
                                    $0.pass
                                }
                            done(out)
                        }
                    }
                }
            }
            }
        }
    }

    /// 语言即时刷新腿（fix_i18n_live_refresh）：
    /// 展开文字大小块状态下经 LangStore.apply
    /// 直调两跳（现语言 → 异语言 → 回原），逐跳
    /// 以渲染探针回读断言（非查表对账）：展开块
    /// 七槽渲染串 = 当前语言值；手势页在页内直
    /// 切即时跟随；首页首组头渲染串经键映射对
    /// 账；FontHub 派生三读（legibility / 有效
    /// 类别 / App 档归属）两跳前后不漂移。收尾
    /// 恢复原语言态与原展开态。
    static func languageLiveRefreshStep()
        -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "language live refresh leg") {
            ctx, done in
            var out = UITestStepOutcome()
            ensureSettingsRoot(ctx) { rooted in
            guard rooted,
                  let settings = ctx.surface(
                    "settings.view"),
                  ctx.surface("settings.textsize")
                    != nil
            else {
                out.ok = false
                out.note = "settings root or "
                    + "textsize surface missing; "
                    + "witness: "
                    + witnessText(ctx)
                done(out)
                return
            }
            let store = LangStore.shared
            let origCode = store.code
            let origFollow = store.followSystem
            let hop = origCode == "ko-KR"
                ? "zh-CN" : "ko-KR"
            // 字体派生基线（FontHub 单点三读，
            // 挂 settings.textsize 面——[95] 引用
            // 面纪律，场景侧不直引 FontHub 档位）。
            let fontKeys = ["fontLegibility",
                            "fontCategory",
                            "fontOverride"]
            let fontBase = fontKeys.map {
                ctx.state("settings.textsize", $0)
                    ?? "none"
            }
            // 展开块七槽的期望键（value 槽随 App
            // 档归属派生，与 TextSizeRow.valueText
            // 同口径经 TextSizeLadder 映射）。
            let slots: [(slot: String, key: String)] = [
                ("title", "settings.font_size"),
                ("systemNote",
                 "settings.font_system_note"),
                ("appNote", "settings.font_app_note"),
                ("follow", "settings.follow_system"),
                ("more", "settings.font_more"),
                ("min", "settings.font_min_label"),
                ("max", "settings.font_max_label"),
            ]
            func expected(_ key: String) -> String {
                Lang.t(key)
            }
            func valueExpected() -> String {
                // App 档归属经面状态回读（rawValue
                // → 类别 → 档位名键，与行本体
                // valueText 同映射）。
                let ovrRaw = ctx.state(
                    "settings.textsize",
                    "fontOverride") ?? "system"
                // 显式 Optional 承接（与 FontHub
                // 复原同式：rawValue 初始化的可
                // 失败性随 SDK 口径）。
                let parsed: UIContentSizeCategory?
                    = UIContentSizeCategory(
                        rawValue: ovrRaw)
                if ovrRaw != "system",
                   let cat = parsed {
                    return Lang.t(TextSizeLadder
                        .nameKey(for: cat))
                }
                return Lang.t("settings.follow_system")
            }
            func slotsMatch() -> Bool {
                for s in slots {
                    if ctx.state("settings.textsize",
                                 s.slot)
                        != expected(s.key) {
                        return false
                    }
                }
                return ctx.state("settings.textsize",
                                 "value")
                    == valueExpected()
            }
            func slotAsserts(_ prefix: String) {
                for s in slots {
                    let rendered = ctx.state(
                        "settings.textsize", s.slot)
                        ?? "none"
                    out.assertions.append(a(
                        "\(prefix)_\(s.slot)",
                        rendered == expected(s.key),
                        expected(s.key), rendered))
                }
                let rv = ctx.state(
                    "settings.textsize", "value")
                    ?? "none"
                out.assertions.append(a(
                    "\(prefix)_value",
                    rv == valueExpected(),
                    valueExpected(), rv))
            }
            func fontAsserts(_ name: String) {
                let now = fontKeys.map {
                    ctx.state("settings.textsize", $0)
                        ?? "none"
                }
                out.assertions.append(a(
                    name, now == fontBase,
                    fontBase.joined(separator: "/"),
                    now.joined(separator: "/")))
            }
            // 首页首组头键映射（现语言下建表：
            // 渲染串 → 键/参数，跳后按同键在新
            // 语言求期望）。
            struct GroupCand {
                let key: String
                let arg: (String, String)?
            }
            var groupByRendered: [String: GroupCand]
                = [:]
            for k in ["group.pinned", "group.today",
                      "group.yesterday", "group.week",
                      "group.month"] {
                groupByRendered[Lang.t(k)]
                    = GroupCand(key: k, arg: nil)
            }
            for m in 1...12 {
                groupByRendered[Lang.tf(
                    "group.month_of_year",
                    ["m": "\(m)"])] = GroupCand(
                        key: "group.month_of_year",
                        arg: ("m", "\(m)"))
            }
            for y in 2019...2031 {
                groupByRendered[Lang.tf(
                    "group.year",
                    ["y": "\(y)"])] = GroupCand(
                        key: "group.year",
                        arg: ("y", "\(y)"))
            }
            let homeBase = ctx.state(
                "home.view",
                "firstGroupTitleRendered") ?? ""
            let wasExpanded = ctx.state(
                "settings.textsize", "expanded")
                == "true"
            if !wasExpanded {
                ctx.surface("settings.textsize")?
                    .actions["toggleExpand"]?(nil)
            }
            ctx.poll(timeoutMs: 5000) {
                ctx.state("settings.textsize",
                          "expanded") == "true"
                    && slotsMatch()
            } done: { ok0 in
                out.assertions.append(a(
                    "ts_expand_settled", ok0,
                    "expanded + slots at \(origCode)",
                    "expanded="
                    + (ctx.state("settings.textsize",
                                 "expanded") ?? "none")))
                slotAsserts("ts_base")
                store.apply(hop)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("settings.view",
                              "lang") == hop
                        && slotsMatch()
                } done: { ok1 in
                    out.assertions.append(a(
                        "ts_hop_settled", ok1,
                        "slots follow \(hop)",
                        "lang="
                        + (ctx.state("settings.view",
                                     "lang") ?? "none")))
                    slotAsserts("ts_hop")
                    fontAsserts("font_stable_hop")
                    // 首页首组头（跳后）：按基线
                    // 键映射在新语言求期望对账。
                    let homeHop = ctx.state(
                        "home.view",
                        "firstGroupTitleRendered")
                        ?? ""
                    if homeBase.isEmpty {
                        out.assertions.append(a(
                            "home_group_hop", true,
                            "no groups (absent)",
                            "absent"))
                    } else if let cand
                        = groupByRendered[homeBase] {
                        let exp = cand.arg.map {
                            Lang.tf(cand.key,
                                    [$0.0: $0.1])
                        } ?? Lang.t(cand.key)
                        out.assertions.append(a(
                            "home_group_hop",
                            homeHop == exp,
                            exp, homeHop))
                    } else {
                        out.assertions.append(a(
                            "home_group_hop", false,
                            "known group title form",
                            homeBase))
                    }
                    settings.actions[
                        "openGestures"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.view",
                                  "route")
                            == "gestures"
                            && ctx.state(
                                "settings.gestures",
                                "firstRowRendered")
                                == Lang.t(
                                    "gestures.swipe_name")
                    } done: { ok2 in
                        out.assertions.append(a(
                            "gestures_rendered_hop",
                            ok2,
                            Lang.t(
                                "gestures.swipe_name"),
                            ctx.state(
                                "settings.gestures",
                                "firstRowRendered")
                                ?? "none"))
                        if origFollow {
                            store.applyFollowSystem()
                        } else {
                            store.apply(origCode)
                        }
                        ctx.poll(timeoutMs: 5000) {
                            ctx.state("settings.view",
                                      "lang")
                                == origCode
                                && ctx.state(
                                    "settings.gestures",
                                    "firstRowRendered")
                                    == Lang.t(
                                        "gestures.swipe_name")
                        } done: { ok3 in
                            out.assertions.append(a(
                                "gestures_live_restore",
                                ok3,
                                Lang.t(
                                    "gestures.swipe_name"),
                                ctx.state(
                                    "settings.gestures",
                                    "firstRowRendered")
                                    ?? "none"))
                            settings.actions[
                                "closeRoute"]?(nil)
                            ctx.poll(
                                timeoutMs: 5000) {
                                ctx.state(
                                    "settings.view",
                                    "route") == ""
                                    && slotsMatch()
                            } done: { ok4 in
                                out.assertions.append(a(
                                    "ts_restore_settled",
                                    ok4,
                                    "slots back at "
                                    + origCode,
                                    "lang="
                                    + (ctx.state(
                                        "settings.view",
                                        "lang")
                                        ?? "none")))
                                slotAsserts(
                                    "ts_restored")
                                fontAsserts(
                                    "font_stable_restored")
                                let homeBack = ctx
                                    .state(
                                        "home.view",
                                        "firstGroupTitleRendered")
                                    ?? ""
                                out.assertions.append(a(
                                    "home_group_restored",
                                    homeBack == homeBase,
                                    homeBase, homeBack))
                                if !wasExpanded {
                                    ctx.surface(
                                        "settings.textsize")?
                                        .actions[
                                            "toggleExpand"]?(
                                                nil)
                                }
                                out.ok = out.assertions
                                    .allSatisfy {
                                        $0.pass
                                    }
                                done(out)
                            }
                        }
                    }
                }
            }
            }
        }
    }

    /// 备份状态腿（SET-07）+ 手势页抽样
    /// （SET-10）+ DT 现档抽样（GLB-04）。
    static func backupGesturesDtStep()
        -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "backup leg + gestures + DT "
                + "sampling") { ctx, done in
            var out = UITestStepOutcome()
            guard let settings = ctx.surface(
                "settings.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "settings.view"
                done(out)
                return
            }
            settings.actions["openBackup"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.backup")
                    != nil
            } done: { ok in
                out.assertions.append(a(
                    "backup_page_leg", ok,
                    "settings.backup registered",
                    "memoCount="
                    + (ctx.state(
                        "settings.backup",
                        "memoCount") ?? "none")
                    + " lastExportTs="
                    + (ctx.state(
                        "settings.backup",
                        "lastExportTs")
                        ?? "none")))
                settings.actions[
                    "closeRoute"]?(nil)
                settings.actions[
                    "openGestures"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    (Int(ctx.state(
                        "settings.gestures",
                        "rows") ?? "") ?? 0) > 0
                } done: { ok2 in
                    out.assertions.append(a(
                        "gestures_rows", ok2,
                        "rows>0",
                        ctx.state(
                            "settings.gestures",
                            "rows") ?? "none"))
                    settings.actions[
                        "closeRoute"]?(nil)
                    // GLB-04 现档抽样：类目可
                    // 读 + 设置面在该档下仍可
                    // 达（帧关系深断言归真机
                    // 大档抽样，见 grades）。
                    let cat = UITraitCollection
                        .current
                        .preferredContentSizeCategory
                    out.assertions.append(a(
                        "dt_category_sampling",
                        !cat.rawValue.isEmpty
                            && ctx.surface(
                                "settings.view")
                                != nil,
                        "category readable",
                        cat.rawValue))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 退出设置回首页。
    static func exitStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "exit settings") { ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["closeDest"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view", "dest")
                    == ""
            } done: { ok in
                out.assertions.append(a(
                    "back_home", ok,
                    "dest empty",
                    ctx.state("home.view",
                        "dest") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── 桥工具面（uitest 四件）──

enum BridgeUITestTools {

    static func listSurfaces(
        library: Library?) -> [String: Any] {
        if let library {
            UITestFixtureSweep.noteOrphans(
                in: library)
        }
        let seat = EditorSeatRegistry.shared
        var editorInfo: [String: Any] = [
            "seated": seat.currentMemoId != nil,
        ]
        if let id = seat.currentMemoId {
            editorInfo["memoId"] = id
            if let library,
               let ed = seat.currentEditor {
                editorInfo["dirty"] =
                    BridgeEditorSeat.isDiverged(
                        editor: ed, library: library)
            }
        }
        let surfaces = UITestRegistry.shared.all()
            .sorted { $0.id < $1.id }
            .map { e -> [String: Any] in
                [
                    "id": e.id,
                    "kind": e.kind,
                    "instance": e.instance,
                    "hasFrame":
                        e.frameInWindow() != nil,
                    "actions": e.actions.keys
                        .sorted(),
                    "stateKeys": e.state.keys
                        .sorted(),
                ]
            }
        return [
            "surfaces": surfaces,
            "editor": editorInfo,
        ]
    }

    /// uitest_run 受理：数据面前置门与
    /// dataWriteTools 同序同码（库在位、非只
    /// 读、OPS 未禁桥）——分发器的数据写门只辖
    /// dataWriteTools 集合，本工具的门在此补齐
    /// 且先于驱动并发门（B25-9 检查序）。
    static func run(
        _ args: [String: Any], library: Library?
    ) -> Result<[String: Any], BridgeToolError> {
        guard let library else {
            return .failure(.libraryUnavailable)
        }
        if library.isReadOnly {
            return .failure(BridgeToolError(
                code: "read_only_mode",
                message: "library is open "
                    + "read-only; uitest_run is "
                    + "unavailable"))
        }
        if OpsDirectives.cached()
            .isDisabled(OpsStep.bridge) {
            return .failure(BridgeToolError(
                code: "ops_disabled",
                message: "bridge disabled by ops "
                    + "directive in current cache"))
        }
        guard let scenario = args["scenario"]
                as? String, !scenario.isEmpty else {
            return .failure(.invalidParams(
                "scenario required"))
        }
        switch UITestDriver.shared.begin(
            scenario: scenario, library: library) {
        case .success(let runId):
            return .success([
                "runId": runId,
                "scenario": scenario,
                "acceptedAtMs": Library.epochMs(),
            ])
        case .failure(let e):
            return .failure(e)
        }
    }

    static func getResult(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let runId = args["runId"] as? String,
              !runId.isEmpty else {
            return .failure(.invalidParams(
                "runId required"))
        }
        guard let job = UITestDriver.shared
            .job(runId) else {
            return .failure(.invalidParams(
                "unknown runId: \(runId)"))
        }
        return .success(job.payload())
    }

    /// 量测探针（U2 落地，矩阵 §6.1/§6.4）：
    /// id 校验后委托 UITestProbes（六件，几何
    /// 前提账在其头注）；未知 id 仍回
    /// invalid_params 并列出已装 id。
    static func measure(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let probe = args["probe"] as? String,
              !probe.isEmpty else {
            return .failure(.invalidParams(
                "probe required"))
        }
        guard UITestProbes.ids.contains(probe)
        else {
            return .failure(.invalidParams(
                "unknown probe: \(probe); "
                + "registered: "
                + UITestProbes.ids.joined(
                    separator: ",")))
        }
        let sub = args["args"] as? [String: Any]
            ?? [:]
        return UITestProbes.run(probe, args: sub)
    }
}

// ── card_edit_chrome_lifecycle / card_edit_
// chrome_gallery（EDT-66，0.9.71 组版改号）──
// fix_card_edit_chrome_lifecycle：卡编辑态三轴
// 的状态机证据面。逐编辑卡（夹具内 editCard-
// Types 非 musicCard 者）走真链进入——进入前
// 滚目标行入视口（ensureVisible，fix_bridge_
// verify_followups：第 2/3 卡视口外不可达的
// 场景修）→ 行拾起 → 卡菜单面 edit（与菜单
// 「编辑」项同体
// cardMenuEditAction）→ 断言蓝框在席（状态机
// 谓词回读 editStroke）+ 实际半径回读
// （editRadius，EditStroke 同心派生同源；夹具
// 卡面皆 22、期望 25.0）+ 他行全 off（出现排
// 他）；再经行面 tap（与行 simultaneous-
// Gesture 同体 noteRowTap）点段落行退出、断
// 言框灭。末段切换格（≥2 卡时）：A 在席 → 进
// B → 只 B 在席；点 B 自身行不退；点段落行
// 退。手指点按的物理投递（simultaneous-
// Gesture 越子面手势/文本视图的命中）不在本
// 景证据面，归真机终判（grades 注）。

enum UITestScenarioCardEditChrome {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func rowEntry(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: id)
    }

    static func rowState(
        _ id: String, _ key: String) -> String? {
        rowEntry(id)?.state[key]?()
    }

    static func viewState(_ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: "editor.view", instance: "-")?
            .state[key]?()
    }

    static func menuEntry(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.cardMenu", instance: id)
    }

    /// 夹具内可进持续编辑态的卡（musicCard 为
    /// 即时动作、无持续态，不入）。
    static func editCards(
        _ ctx: UITestRunContext) -> [BlockState] {
        guard let ed = UITestShared
                .seatedEditor(ctx) else { return [] }
        return ed.blocks.filter {
            EditorModel.editCardTypes.contains($0.type)
                && $0.type != "musicCard"
        }
    }

    static func paragraphId(
        _ ctx: UITestRunContext) -> String? {
        UITestShared.seatedEditor(ctx)?.blocks
            .first { $0.type == "paragraph" }?.id
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            cycleStep(),
            switchStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 进入前把目标行滚入视口（fix_bridge_
    /// verify_followups 场景修）：0.9.71 装
    /// 机复跑第 2/3 卡（image 尾卡/imgText-
    /// Card）进入超时——拾起与卡菜单呈现以
    /// 目标行在编辑器视口内为前提，夹具内
    /// 居后的卡在前卡进入/退出与内容位移后
    /// 落在视口外、驱动不可达（机制本身已
    /// 在首卡与 gallery 单卡景 proven、断点
    /// 只在驱动可达性）。行帧经注册面
    /// frameInWindow 真读，滚动经 editor.
    /// scroll 驱动面（setContentOffset 同
    /// 体），落点以复读帧入带为准；滚动面
    /// 或行帧缺失（如双栏形态）时直通拾
    /// 起、保持原行为不误杀。
    static func ensureVisible(
        _ ctx: UITestRunContext, _ id: String,
        done: @escaping () -> Void) {
        guard let sc = ctx.surface(
                "editor.scroll"),
              let f = rowEntry(id)?
                .frameInWindow()
        else { done(); return }
        if f.minY >= 170 && f.minY <= 520 {
            done()
            return
        }
        let off = Double(sc.state["offsetY"]?()
            ?? "") ?? 0
        let target = max(
            0, off + Double(f.minY) - 200)
        sc.actions["to"]?(target)
        ctx.poll(timeoutMs: 3000) {
            guard let f2 = rowEntry(id)?
                .frameInWindow()
            else { return false }
            return f2.minY >= 150
                && f2.minY <= 560
        } done: { _ in done() }
    }

    /// 经真链进入指定卡的编辑态（滚入视口 →
    /// 拾起 → 菜单面在席 → edit 动作），完成
    /// 回调回是否在席。
    static func enter(
        _ ctx: UITestRunContext, _ id: String,
        done: @escaping (Bool) -> Void) {
        ensureVisible(ctx, id) {
        guard let r = rowEntry(id) else {
            done(false)
            return
        }
        r.actions["pickup"]?(nil)
        ctx.poll(timeoutMs: 5000) {
            menuEntry(id)?.state["blockId"]?() == id
        } done: { ok in
            guard ok else { done(false); return }
            menuEntry(id)?.actions["edit"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                viewState("cardEditBlockId") == id
            } done: { done($0) }
        }
        }
    }

    /// 逐卡循环：进入 → 框在席/半径/排他 →
    /// 点段落行退出 → 框灭。
    static func cycleStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "per-card enter/exit cycle") {
            ctx, done in
            var out = UITestStepOutcome()
            let cards = editCards(ctx)
            guard !cards.isEmpty,
                  let para = paragraphId(ctx),
                  let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "fixture cards missing"
                done(out)
                return
            }
            func next(_ ix: Int) {
                if ix >= cards.count {
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                    return
                }
                let card = cards[ix]
                enter(ctx, card.id) { entered in
                    out.assertions.append(a(
                        "enter_\(card.type)",
                        entered,
                        "cardEditBlockId=\(card.id)",
                        "cardEditBlockId="
                        + (viewState("cardEditBlockId")
                           ?? "none")))
                    out.assertions.append(a(
                        "stroke_on_\(card.type)",
                        rowState(card.id, "editStroke")
                            == "on",
                        "on",
                        rowState(card.id, "editStroke")
                            ?? "none"))
                    out.assertions.append(a(
                        "radius_\(card.type)",
                        rowState(card.id, "editRadius")
                            == "25.0",
                        "25.0 (face 22 + concentric 3)",
                        rowState(card.id, "editRadius")
                            ?? "none"))
                    // actual 随实测生成（fix_
                    // bridge_verify_followups
                    // 顺修）：旧形态硬编码
                    // some-row-on 字面，pass 时文
                    // 案与实测相反、回报误导；
                    // 现列实际在席行型、无则直
                    // 述全 off。
                    let onOthers = ed.blocks
                        .filter {
                            $0.id != card.id
                                && rowState(
                                    $0.id, "editStroke")
                                    == "on"
                        }
                        .map { $0.type }
                    out.assertions.append(a(
                        "exclusive_\(card.type)",
                        onOthers.isEmpty,
                        "all other rows off",
                        onOthers.isEmpty
                            ? "all other rows off"
                            : "on: " + onOthers
                                .joined(
                                    separator: ",")))
                    rowEntry(para)?.actions["tap"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        viewState("cardEditBlockId")
                            == ""
                    } done: { exited in
                        out.assertions.append(a(
                            "exit_tap_other_\(card.type)",
                            exited
                                && rowState(
                                    card.id, "editStroke")
                                    == "off",
                            "exited + stroke off",
                            "cardEditBlockId="
                            + (viewState(
                                "cardEditBlockId")
                               ?? "none")))
                        next(ix + 1)
                    }
                }
            }
            next(0)
        }
    }

    /// 切换格：A 在席 → 进 B → 只 B 在席；点 B
    /// 自身行不退；点段落行退。夹具卡数 < 2 时
    /// 本格不适用（步内注明、不断言切换语义）。
    static func switchStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "switch card + self tap") {
            ctx, done in
            var out = UITestStepOutcome()
            let cards = editCards(ctx)
            guard cards.count >= 2,
                  let para = paragraphId(ctx) else {
                out.assertions.append(a(
                    "switch_not_applicable", true,
                    "single-card fixture",
                    "\(cards.count) edit cards"))
                out.ok = true
                done(out)
                return
            }
            let aCard = cards[0], bCard = cards[1]
            enter(ctx, aCard.id) { _ in
                enter(ctx, bCard.id) { enteredB in
                    out.assertions.append(a(
                        "switch_to_second",
                        enteredB
                            && rowState(aCard.id,
                                        "editStroke")
                                == "off"
                            && rowState(bCard.id,
                                        "editStroke")
                                == "on",
                        "only second on",
                        "view="
                        + (viewState("cardEditBlockId")
                           ?? "none")))
                    rowEntry(bCard.id)?
                        .actions["tap"]?(nil)
                    ctx.poll(timeoutMs: 2000) {
                        viewState("cardEditBlockId")
                            == bCard.id
                    } done: { stillOn in
                        out.assertions.append(a(
                            "self_tap_keeps_edit",
                            stillOn,
                            "still editing second",
                            "cardEditBlockId="
                            + (viewState(
                                "cardEditBlockId")
                               ?? "none")))
                        rowEntry(para)?
                            .actions["tap"]?(nil)
                        ctx.poll(timeoutMs: 5000) {
                            viewState("cardEditBlockId")
                                == ""
                        } done: { exited in
                            out.assertions.append(a(
                                "exit_after_switch",
                                exited,
                                "exited",
                                "cardEditBlockId="
                                + (viewState(
                                    "cardEditBlockId")
                                   ?? "none")))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                }
            }
        }
    }
}

// ── avatar_longpress_gate ──
// fix_avatar_longpress_dead：头像加图门禁全链
// 的状态机证据面。常态点按 gated（与钮本体
// 同体 avatarTapAction）→ 长按进入（与 UIKit
// 识别器 .began 同体 avatarLongPressFired）→
// 蓝环/哨兵回读 → 收尾窗过后点按达选图器呈
// 现旗（夹具无自定义头像 → picker 面）→
// dismiss 收面 → 点段落行退出汇聚 → 再点按
// 复归 gated。手指物理投递（真实触摸下识别
// 器 began）不在本景证据面，归识别器 Diag
// 打点 + 真机终判（grades 注）。

enum UITestScenarioAvatarGate {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func avatar(
        _ ctx: UITestRunContext)
        -> UITestSurfaceEntry? {
        ctx.surface("editor.avatar")
    }

    static func aState(
        _ ctx: UITestRunContext,
        _ key: String) -> String? {
        avatar(ctx)?.state[key]?()
    }

    static func viewState(
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: "editor.view", instance: "-")?
            .state[key]?()
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            gatedTapStep(),
            longPressEnterStep(),
            pickerTapStep(),
            exitAndRegateStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 常态点按：只记 gated 行、不开任何换图
    /// 面、不进编辑态。
    static func gatedTapStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "avatar tap gated in normal state") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let av = avatar(ctx) else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.avatar"
                done(out)
                return
            }
            av.actions["tap"]?(nil)
            ctx.waitDiag(
                pattern: "EDIT avatar tap gated",
                timeoutMs: 5000) { lines in
                out.assertions.append(a(
                    "gated_diag", !lines.isEmpty,
                    "EDIT avatar tap gated x1",
                    lines.first?.text ?? "none"))
                out.assertions.append(a(
                    "no_picker_when_gated",
                    aState(ctx, "picker") == "off"
                        && aState(ctx, "choice")
                            == "off",
                    "picker/choice off",
                    "picker="
                        + (aState(ctx, "picker")
                           ?? "none")
                        + " choice="
                        + (aState(ctx, "choice")
                           ?? "none")))
                out.assertions.append(a(
                    "not_editing",
                    aState(ctx, "editing") == "off",
                    "editing off",
                    aState(ctx, "editing") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 长按进入：哨兵入状态机、蓝环在席、enter
    /// Diag 行在窗内。
    static func longPressEnterStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "avatar long press enters edit "
                + "state") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let av = avatar(ctx) else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.avatar"
                done(out)
                return
            }
            av.actions["longPress"]?(nil)
            ctx.waitState(
                surface: "editor.avatar",
                key: "editing", equals: "on",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(a(
                    "editing_on", ok, "on",
                    actual ?? "none"))
                out.assertions.append(a(
                    "stroke_on",
                    aState(ctx, "stroke") == "on",
                    "on",
                    aState(ctx, "stroke") ?? "none"))
                out.assertions.append(a(
                    "sentinel_in_view_state",
                    viewState("cardEditBlockId")
                        == EditorModel.avatarEditId,
                    EditorModel.avatarEditId,
                    viewState("cardEditBlockId")
                        ?? "none"))
                ctx.waitDiag(
                    pattern: "EDIT card edit enter "
                        + "__avatar__",
                    timeoutMs: 2000) { lines in
                    out.assertions.append(a(
                        "enter_diag", !lines.isEmpty,
                        "enter line x1",
                        lines.first?.text ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 编辑态点按达选图器：先等收尾抬手窗
    /// （0.3s）落定（窗内点按按设计被吞、本
    /// 步不与之相争），再点按断言 picker 呈
    /// 现旗、choice 不起（夹具无自定义头像）。
    static func pickerTapStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "tap in edit state opens picker") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let av = avatar(ctx) else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.avatar"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 5000) {
                aState(ctx, "tail") == "off"
            } done: { tailOff in
                out.assertions.append(a(
                    "tail_window_passed", tailOff,
                    "tail off",
                    aState(ctx, "tail") ?? "none"))
                guard tailOff else {
                    out.ok = false
                    done(out)
                    return
                }
                av.actions["tap"]?(nil)
                ctx.waitState(
                    surface: "editor.avatar",
                    key: "picker", equals: "on",
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(a(
                        "picker_presented", ok, "on",
                        actual ?? "none"))
                    out.assertions.append(a(
                        "choice_not_presented",
                        aState(ctx, "choice") == "off",
                        "off",
                        aState(ctx, "choice")
                            ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 退出与复归：dismiss 收选图面 → 点段落
    /// 行（与行 simultaneousGesture 同体
    /// noteRowTap）退出编辑态 → 再点按头像复
    /// 归 gated、换图面不起。
    static func exitAndRegateStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "exit via row tap + tap gated "
                + "again") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let av = avatar(ctx),
                  let ed = UITestShared
                    .seatedEditor(ctx),
                  let para = ed.blocks.first(
                    where: { $0.type == "paragraph" })?
                    .id,
                  let row = UITestRegistry.shared
                    .entry(id: "editor.blockRow",
                           instance: para)
            else {
                out.ok = false
                out.note = "fixture paragraph/avatar "
                    + "missing"
                done(out)
                return
            }
            av.actions["dismiss"]?(nil)
            out.assertions.append(a(
                "picker_dismissed",
                aState(ctx, "picker") == "off",
                "off",
                aState(ctx, "picker") ?? "none"))
            row.actions["tap"]?(nil)
            ctx.waitState(
                surface: "editor.avatar",
                key: "editing", equals: "off",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(a(
                    "exited_via_row_tap", ok, "off",
                    actual ?? "none"))
                av.actions["tap"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT avatar tap gated",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "gated_again", !lines.isEmpty,
                        "EDIT avatar tap gated x1",
                        lines.first?.text ?? "none"))
                    out.assertions.append(a(
                        "picker_stays_off",
                        aState(ctx, "picker") == "off"
                            && aState(ctx, "choice")
                                == "off",
                        "picker/choice off",
                        "picker="
                            + (aState(ctx, "picker")
                               ?? "none")))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }
}

// ── bg_transition_flash（fix_bg_transition_
// flash）──
// 自定义背景图笔记开/关过渡的帧级判读：夹具
// 篇先后置 extend/fill 两形态深色背景图，各跑
// 多轮开/关，CADisplayLink 采样器在每轮转场
// 全程逐 tick 读编辑背景层（渲染层三点亮度轮
// 采 + 层状态每 tick 直读），苍白 tick 计数入
// BGFLASH 行。判读面 = 层内内容在位（进程内
// 渲染读）与层状态；渲染服务器合成帧本身不
// 在证据面（与 EDT-67/68 既有口径同：可见帧
// 由真机装机格终判）。节拍前提 = 采样
// 120Hz（单帧 8.3ms）：采样器显式申请帧率
// 范围 + 应用声明高刷支持（Info.plist
// CADisableMinimumFrameDurationOnPhone）
// 后由校准步当场自证——呈现面即便 60Hz，
// 采样 2 倍于呈现、一帧级苍白横跨 ~2 tick
// 不漏（fix_adjudicate_0994_cells 格一：
// 旧形未申请未声明、实测钳 60Hz，检出面
// 与前提揉成一格同红，已分判）。

/// 帧采样器：显示链节拍逐 tick 采样（亮度面 +
/// 状态面注入），记有效/苍白 tick 与节拍统
/// 计。苍白判据：亮度 ≥ 0.65（深色夹具落定复
/// 合亮度 ≈ 0.52、缺口露底色 ≈ 0.77，阈值居
/// 中）或状态面自报内容未在位（extend 条带未
/// 就绪 / 图面 alpha 未满）。
/// 轮采序数盒（引用语义，供逃逸采样闭包递增）。
final class BgFlashTickBox {
    var n = 0
}

final class BgFlashSampler: NSObject {
    struct Sample {
        var luminance: Double
        var statePale: Bool
    }

    private let sampleFn: () -> Sample
    private var link: CADisplayLink?
    private var stamps: [CFTimeInterval] = []
    private(set) var validTicks = 0
    private(set) var paleTicks = 0
    /// tick 序钩子（校准步在采样前改合成层）。
    var beforeSample: ((Int) -> Void)?

    init(sample: @escaping () -> Sample) {
        sampleFn = sample
        super.init()
    }

    func start() {
        stop()
        stamps = []
        validTicks = 0
        paleTicks = 0
        let l = CADisplayLink(
            target: self,
            selector: #selector(onTick(_:)))
        // 帧率显式申请（fix_adjudicate_0994_
        // cells 格一）：旧形不设帧率范围、应用
        // Info.plist 亦无 CADisableMinimum-
        // FrameDurationOnPhone——iPhone 上
        // DisplayLink 被系统钳在 60Hz（用户确
        // 认低电量未开、真机实测中位 16.7ms，
        // 环境压帧排除、归因在配置面）。申请
        // 120Hz 后采样节拍为 60Hz 呈现面的 2
        // 倍：一帧级苍白（16.7ms）横跨 ~2
        // tick、同节拍相位漏检消除。申请只是
        // 请求，实际节拍以校准步实测中位为准
        // （premise 分判在校准步，不在此预设）。
        l.preferredFrameRateRange =
            CAFrameRateRange(minimum: 80,
                             maximum: 120,
                             preferred: 120)
        l.add(to: .main, forMode: .common)
        link = l
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    var tickCount: Int { stamps.count }

    /// tick 间隔中位（ms）；不足三 tick 回 -1。
    var medianIntervalMs: Double {
        guard stamps.count > 2 else { return -1 }
        var ds: [Double] = []
        for i in 1 ..< stamps.count {
            ds.append(
                (stamps[i] - stamps[i - 1]) * 1000)
        }
        ds.sort()
        return ds[ds.count / 2]
    }

    @objc private func onTick(_ link: CADisplayLink) {
        beforeSample?(stamps.count)
        let s = sampleFn()
        stamps.append(link.timestamp)
        guard s.luminance >= 0 else { return }
        validTicks += 1
        if s.luminance >= 0.65 || s.statePale {
            paleTicks += 1
        }
    }

    /// 生产采样面：编辑背景层三点亮度轮采
    /// （上带/本体内/下带，每 tick 一点轮换，
    /// 渲染读成本摊薄）+ 层状态每 tick 直读
    /// （条带就绪/图面 alpha，无渲染成本）。
    /// 层不在窗口/无活动承载时回无读数。轮
    /// 采序数经引用盒传递（采样闭包逃逸、
    /// 不能持 inout）。
    static func productionSample(
        _ box: BgFlashTickBox) -> Sample {
        guard let v = EditorHostingController
                .active?.bgLayer,
              v.window != nil, v.bounds.height > 40
        else {
            return Sample(luminance: -1,
                          statePale: false)
        }
        let h = v.bounds.height
        let ys: [CGFloat] = [12, h / 2, h - 12]
        let lum = v.probeLuminance(
            y: ys[box.n % ys.count])
        box.n += 1
        let statePale =
            (v.probeFillMode == "extend"
                && !v.probeExtendReady)
            || v.probeImageAlpha < 0.99
        return Sample(luminance: lum,
                      statePale: statePale)
    }

    /// 校准结论（两面分判，fix_adjudicate_
    /// 0994_cells 格一）：detected = 检出面
    /// （合成一 tick 缺口被抓——缺口宽度 =
    /// 一个采样间隔、与绝对节拍无关的构造
    /// 性自证）；rateOk = 节拍前提（申请
    /// 120Hz 后的实测中位 ≤10.5ms）。旧形把
    /// 两面揉成一格布尔：60Hz 环境下检出面
    /// 本已成立（实测 pale=1）却与前提同红、
    /// 长得像产品失败——现分开回传、由校准
    /// 步分立断言（前提未满足记 premise_
    /// unmet、与 pale 检出严格分开）。
    struct Calibration {
        var detected: Bool
        var rateOk: Bool
        var info: String
    }

    /// 校准自证（量法负对照）：合成层（底 =
    /// 根背景苍白面、盖 = 深色面）以同一采样
    /// 器本体采样，第 6 tick 采样前摘盖恰一
    /// tick——采样器须记到 ≥1 苍白 tick、有效
    /// tick ≥10（检出面）；节拍中位 ≤10.5ms
    /// （120Hz 帧 8.3ms + 抖动裕量）为单独的
    /// 前提面。抓不到单 tick 缺口的量法在此
    /// 判红、不许带病判读。合成层不入窗口
    /// （layerPoint 为进程内渲染读、与窗口
    /// 无关，口径与生产采样同点）。
    static func selfTest(
        done: @escaping (Calibration) -> Void) {
        let root = CALayer()
        root.frame = CGRect(x: 0, y: 0,
                            width: 120, height: 120)
        root.backgroundColor = UIColor(
            red: 0.855, green: 0.890, blue: 0.941,
            alpha: 1).cgColor
        let cover = CALayer()
        cover.frame = root.bounds
        cover.backgroundColor = UIColor(
            red: 0.04, green: 0.06, blue: 0.16,
            alpha: 1).cgColor
        root.addSublayer(cover)
        let sampler = BgFlashSampler {
            guard let c = StatusBarPixel.layerPoint(
                layer: root,
                point: CGPoint(x: 60, y: 60))
            else {
                return Sample(luminance: -1,
                              statePale: false)
            }
            var r: CGFloat = 0, g: CGFloat = 0
            var b: CGFloat = 0, a: CGFloat = 0
            guard c.getRed(&r, green: &g, blue: &b,
                           alpha: &a)
            else {
                return Sample(luminance: -1,
                              statePale: false)
            }
            return Sample(
                luminance: 0.2126 * Double(r)
                    + 0.7152 * Double(g)
                    + 0.0722 * Double(b),
                statePale: false)
        }
        sampler.beforeSample = { i in
            if i == 6 {
                cover.removeFromSuperlayer()
            }
            if i == 7 {
                root.addSublayer(cover)
            }
        }
        sampler.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.35) {
            sampler.stop()
            let med = sampler.medianIntervalMs
            let maxFps = UIScreen.main
                .maximumFramesPerSecond
            let info = "ticks=\(sampler.tickCount) "
                + "valid=\(sampler.validTicks) "
                + "pale=\(sampler.paleTicks) "
                + "medianMs="
                + String(format: "%.1f", med)
                + " screenMaxFps=\(maxFps)"
                + " requested=80-120/120"
            done(Calibration(
                detected: sampler.paleTicks >= 1
                    && sampler.validTicks >= 10,
                rateOk: med > 0 && med <= 10.5,
                info: info))
        }
    }
}

enum UITestScenarioBgFlash {

    static let extFid = "att-uitest-bgf-ext"
    static let fillFid = "att-uitest-bgf-fill"

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    /// 等背景落定：appliedFid/形态对上 +（extend
    /// 时）条带就绪，连续两轮成立才算落定。
    static func waitBgSettled(
        _ ctx: UITestRunContext, fid: String,
        mode: String, timeoutMs: Int,
        done: @escaping (Bool) -> Void) {
        var streak = 0
        ctx.poll(timeoutMs: timeoutMs) {
            let f = ctx.state(
                "editor.background", "appliedFid")
            let m = ctx.state(
                "editor.background", "fillMode")
            let r = ctx.state(
                "editor.background", "extendReady")
            let ok = f == fid && m == mode
                && (mode != "extend" || r == "true")
            streak = ok ? streak + 1 : 0
            return streak >= 2
        } done: { ok in done(ok) }
    }

    static func openAndSetBg(
        _ ctx: UITestRunContext, fid: String,
        mode: String,
        done: @escaping (Bool, String) -> Void) {
        BridgeNavigationChannel.shared.requestOpen(
            memoId: ctx.fixtureId) { result in
            switch result {
            case .failure(let e):
                done(false, "open rejected \(e.code)")
            case .success:
                ctx.expectSeat = true
                guard let editor = EditorSeatRegistry
                        .shared.currentEditor else {
                    done(false, "seat editor missing")
                    return
                }
                editor.bgImageFileId = fid
                editor.saveNow()
                waitBgSettled(ctx, fid: fid, mode: mode,
                              timeoutMs: 15000) { ok in
                    done(ok, ok ? "settled"
                         : "bg settle timeout")
                }
            }
        }
    }

    static func closeEditor(
        _ ctx: UITestRunContext,
        done: @escaping (Bool) -> Void) {
        BridgeNavigationChannel.shared.requestClose {
            result in
            switch result {
            case .failure:
                done(false)
            case .success:
                ctx.expectSeat = false
                done(true)
            }
        }
    }

    struct RoundAcc {
        var push = 0
        var pop = 0
        var windows = 0
        var minTicks = Int.max
    }

    /// 开/关轮次采样：每轮 push/pop 两窗各启一
    /// 采样器（导航请求前启动、落定 + 150ms 尾
    /// 采样后停止），逐窗记 BGFLASH 行，苍白
    /// tick 累计。push 窗以本轮 TRANSITION 行
    /// 落点为界（计数越过开轮前基线才算本轮落
    /// 定，防旧行冒充）。
    static func runRounds(
        _ ctx: UITestRunContext, mode: String,
        rounds: Int, acc: RoundAcc,
        done: @escaping (RoundAcc, String?) -> Void) {
        guard rounds > 0 else { done(acc, nil); return }
        let round = acc.windows / 2 + 1
        let box = BgFlashTickBox()
        let sampler = BgFlashSampler {
            BgFlashSampler.productionSample(box)
        }
        let baseCount = ctx.windowEntries().filter {
            $0.text.contains(
                "TRANSITION id=\(ctx.fixtureId)")
        }.count
        sampler.start()
        BridgeNavigationChannel.shared.requestOpen(
            memoId: ctx.fixtureId) { result in
            switch result {
            case .failure(let e):
                sampler.stop()
                done(acc, "open rejected \(e.code)")
            case .success:
                ctx.expectSeat = true
                ctx.poll(timeoutMs: 6000) {
                    ctx.windowEntries().filter {
                        $0.text.contains(
                            "TRANSITION id="
                            + "\(ctx.fixtureId)")
                    }.count > baseCount
                } done: { _ in
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.15) {
                        sampler.stop()
                        DiagLog.shared.log(.info,
                            "BGFLASH dir=push "
                            + "mode=\(mode) "
                            + "round=\(round) "
                            + "ticks="
                            + "\(sampler.validTicks) "
                            + "pale="
                            + "\(sampler.paleTicks)")
                        var next = acc
                        next.push += sampler.paleTicks
                        next.windows += 1
                        next.minTicks = min(
                            next.minTicks,
                            sampler.validTicks)
                        let box2 = BgFlashTickBox()
                        let sampler2 = BgFlashSampler {
                            BgFlashSampler
                                .productionSample(box2)
                        }
                        sampler2.start()
                        BridgeNavigationChannel.shared
                            .requestClose { r2 in
                            switch r2 {
                            case .failure(let e):
                                sampler2.stop()
                                done(next,
                                     "close rejected "
                                     + e.code)
                            case .success:
                                ctx.expectSeat = false
                                DispatchQueue.main
                                    .asyncAfter(
                                    deadline: .now()
                                        + 0.15) {
                                    sampler2.stop()
                                    DiagLog.shared.log(
                                        .info,
                                        "BGFLASH dir=pop "
                                        + "mode=\(mode) "
                                        + "round=\(round) "
                                        + "ticks="
                                        + "\(sampler2.validTicks) "
                                        + "pale="
                                        + "\(sampler2.paleTicks)")
                                    next.pop +=
                                        sampler2.paleTicks
                                    next.windows += 1
                                    next.minTicks = min(
                                        next.minTicks,
                                        sampler2.validTicks)
                                    runRounds(
                                        ctx, mode: mode,
                                        rounds: rounds - 1,
                                        acc: next,
                                        done: done)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    static func roundsStep(
        mode: String, rounds: Int) -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "transition rounds (\(mode))") {
            ctx, done in
            var out = UITestStepOutcome()
            runRounds(ctx, mode: mode, rounds: rounds,
                      acc: RoundAcc()) { acc, err in
                if let err {
                    out.ok = false
                    out.note = err
                    done(out)
                    return
                }
                out.assertions.append(a(
                    "bgflash_\(mode)_windows",
                    acc.windows == rounds * 2,
                    "\(rounds * 2) windows",
                    "\(acc.windows)"))
                out.assertions.append(a(
                    "bgflash_\(mode)_push_pale_zero",
                    acc.push == 0, "0",
                    "\(acc.push)"))
                out.assertions.append(a(
                    "bgflash_\(mode)_pop_pale_zero",
                    acc.pop == 0, "0",
                    "\(acc.pop)"))
                out.assertions.append(a(
                    "bgflash_\(mode)_window_ticks",
                    acc.minTicks >= 12,
                    ">=12 ticks/window",
                    "\(acc.minTicks)"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func steps() -> [UITestStep] {
        [
            // 步 1：两张深色纯色图附件落库（extend
            // 形 1680×720 → fy≈5.1；fill 形
            // 900×2100 → 等比渲染高 917 ≥ 帧高）。
            UITestStep(
                kind: "invoke",
                label: "setup bg attachments") {
                ctx, done in
                var out = UITestStepOutcome()
                let ext = UITestFixtureTemplate
                    .solidPNG(10, 16, 40,
                              width: 1680, height: 720)
                let fill = UITestFixtureTemplate
                    .solidPNG(8, 26, 22,
                              width: 900, height: 2100)
                var okExt = false, okFill = false
                if let ext {
                    okExt = ctx.library.putAttachment(
                        extFid, ext,
                        name: extFid + ".png")
                }
                if let fill {
                    okFill = ctx.library.putAttachment(
                        fillFid, fill,
                        name: fillFid + ".png")
                }
                out.assertions.append(a(
                    "bg_ext_put", okExt, "1",
                    okExt ? "1" : "0"))
                out.assertions.append(a(
                    "bg_fill_put", okFill, "1",
                    okFill ? "1" : "0"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 步 2：开篇置 extend 背景并等落定
            // （含条带就绪），随后关篇——轮次的前
            // 置落定态在此立（重复打开走缓存路 =
            // 报案形态）。
            UITestStep(
                kind: "invoke",
                label: "set bg extend + settle + close") {
                ctx, done in
                var out = UITestStepOutcome()
                openAndSetBg(ctx, fid: extFid,
                             mode: "extend") { ok, why in
                    out.assertions.append(a(
                        "bg_extend_settled", ok,
                        "settled extend", why))
                    guard ok else {
                        out.ok = false
                        done(out)
                        return
                    }
                    closeEditor(ctx) { closed in
                        out.assertions.append(a(
                            "closed_after_extend",
                            closed, "closed",
                            closed ? "closed" : "open"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 步 3：采样器校准（量法自证，两面
            // 分判——fix_adjudicate_0994_cells
            // 格一）：检出面（合成一 tick 缺口
            // 必被抓、与节拍无关）与节拍前提
            // （120Hz 申请后实测中位 ≤10.5ms）
            // 分立断言。前提未满足时实际值带
            // premise_unmet 标注：本步红只说明
            // 本轮无权判 pale=0（环境/配置面），
            // 不是背景呈现失败、与 pale 检出
            // （产品面）严格分开。
            UITestStep(
                kind: "invoke",
                label: "sampler calibration") {
                ctx, done in
                var out = UITestStepOutcome()
                BgFlashSampler.selfTest { cal in
                    out.assertions.append(a(
                        "sampler_detects_gap",
                        cal.detected,
                        "one-tick gap caught "
                        + "(pale>=1, valid>=10)",
                        cal.info))
                    out.assertions.append(a(
                        "sampler_rate_premise",
                        cal.rateOk,
                        "120Hz premise: median "
                        + "<=10.5ms",
                        (cal.rateOk
                            ? "premise_met "
                            : "premise_unmet ")
                        + cal.info))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 4：extend 形态开/关四轮帧判读。
            roundsStep(mode: "extend", rounds: 4),
            // 步 5：换 fill 背景并等落定后关篇。
            UITestStep(
                kind: "invoke",
                label: "set bg fill + settle + close") {
                ctx, done in
                var out = UITestStepOutcome()
                openAndSetBg(ctx, fid: fillFid,
                             mode: "fill") { ok, why in
                    out.assertions.append(a(
                        "bg_fill_settled", ok,
                        "settled fill", why))
                    guard ok else {
                        out.ok = false
                        done(out)
                        return
                    }
                    closeEditor(ctx) { closed in
                        out.assertions.append(a(
                            "closed_after_fill",
                            closed, "closed",
                            closed ? "closed" : "open"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 步 6：fill 形态开/关三轮帧判读。
            roundsStep(mode: "fill", rounds: 3),
        ]
    }
}

// ── bg_first_entry_flash（fix_bg_first_entry_
// flash）──
// 图背景篇冷首入的帧级判读：bg_transition_
// flash 只测热重入（先置景落定暖缓存再跑轮
// 次），冷首入是其盲区——本景以 MediaDecode.
// invalidate 全层摘除（解码双池/驻留/背景派
// 生/延展带/派生盘）造跨会话冷启的等价冷
// 态，大幅深色夹具图（fill 形态）冷轮 + 热
// 轮开/关采样。判读三面：苍白 tick 恒零（背
// 景就绪门把冷派生前移到转场之前、首帧即完
// 整背景）；BGTIME 分段账量化冷派生窗口
// （total>0 = 窗口真实存在且已被门吸收，旧
// 形态下该窗口即转场首帧的默认色空态时
// 长）；BGPREP async/cache 两路各在位（门
// 真被走到、非采样落空）。

enum UITestScenarioBgFirstEntry {

    static let coldFid = "att-uitest-bfe-cold"

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    /// BGTIME 分段行解析：窗口内最后一条本 fid
    /// 的 loader 分段行（plain=/derive=/total=
    /// 形态）的 total ms；无行回 -1。
    static func lastBgTimeTotal(
        _ ctx: UITestRunContext) -> Int {
        var total = -1
        for e in ctx.windowEntries() {
            guard e.text.contains(
                "BGTIME fid=\(coldFid) plain=")
            else { continue }
            if let r = e.text.range(of: "total=") {
                let num = e.text[r.upperBound...]
                    .prefix { $0.isNumber }
                if let v = Int(num) { total = v }
            }
        }
        return total
    }

    /// BGPREP 路径计数（就绪门决策账）。
    static func bgPrepCount(
        _ ctx: UITestRunContext,
        _ via: String) -> Int {
        ctx.windowEntries().filter {
            $0.text.contains(
                "BGPREP fid=\(coldFid)")
                && $0.text.contains("via=" + via)
        }.count
    }

    static func steps() -> [UITestStep] {
        [
            // 步 1：大幅深色图附件落库（1600×
            // 3600 → 等比渲染高 ≈ 884 ≥ 帧高 =
            // fill 形态；大幅面保冷派生（解码 +
            // 模糊）量级远超一 tick）。
            UITestStep(
                kind: "invoke",
                label: "setup cold bg attachment") {
                ctx, done in
                var out = UITestStepOutcome()
                let png = UITestFixtureTemplate
                    .solidPNG(10, 16, 40,
                              width: 1600,
                              height: 3600)
                var ok = false
                if let png {
                    ok = ctx.library.putAttachment(
                        coldFid, png,
                        name: coldFid + ".png")
                }
                out.assertions.append(a(
                    "bfe_put", ok, "1",
                    ok ? "1" : "0"))
                out.ok = ok
                done(out)
            },
            // 步 2：开篇置背景、等落定后关篇
            // （夹具篇背景字段就位；本轮的暖派
            // 生与判读无关，冷态由后续步的
            // invalidate 造）。
            UITestStep(
                kind: "invoke",
                label: "set bg + settle + close") {
                ctx, done in
                var out = UITestStepOutcome()
                UITestScenarioBgFlash.openAndSetBg(
                    ctx, fid: coldFid,
                    mode: "fill") { ok, why in
                    out.assertions.append(a(
                        "bfe_bg_settled", ok,
                        "settled fill", why))
                    guard ok else {
                        out.ok = false
                        done(out)
                        return
                    }
                    UITestScenarioBgFlash.closeEditor(
                        ctx) { closed in
                        out.assertions.append(a(
                            "bfe_closed", closed,
                            "closed",
                            closed ? "closed" : "open"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 步 3：采样器校准（与 bg_transition_
            // flash 步 3 同体：检出面与节拍前提
            // 分立断言）。
            UITestStep(
                kind: "invoke",
                label: "sampler calibration") {
                ctx, done in
                var out = UITestStepOutcome()
                BgFlashSampler.selfTest { cal in
                    out.assertions.append(a(
                        "sampler_detects_gap",
                        cal.detected,
                        "one-tick gap caught "
                        + "(pale>=1, valid>=10)",
                        cal.info))
                    out.assertions.append(a(
                        "sampler_rate_premise",
                        cal.rateOk,
                        "120Hz premise: median "
                        + "<=10.5ms",
                        (cal.rateOk
                            ? "premise_met "
                            : "premise_unmet ")
                        + cal.info))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 4：冷派生分段计时（窗口量级证
            // 据）：invalidate 后以呈现门同一收
            // 口 API（BgVisualLoader.loadAnd-
            // Settle）裸跑一轮派生——派生须成功
            // 且 BGTIME total>0（窗口实测在位、
            // 非估算）；跑完再 invalidate 回冷
            // 态供步 5。
            UITestStep(
                kind: "invoke",
                label: "cold derivation timing") {
                ctx, done in
                var out = UITestStepOutcome()
                MediaDecode.invalidate(fid: coldFid)
                let loader = BgVisualLoader()
                var keep: BgVisualLoader? = loader
                loader.loadAndSettle(
                    fileId: coldFid,
                    library: ctx.library) { v in
                    keep = nil
                    out.assertions.append(a(
                        "bfe_cold_derived",
                        v != nil, "visual derived",
                        v != nil ? "derived"
                                 : "failed"))
                    let total = lastBgTimeTotal(ctx)
                    out.assertions.append(a(
                        "bfe_bgtime_window",
                        total > 0,
                        "BGTIME total>0 (async "
                        + "window quantified)",
                        "total=\(total)"))
                    MediaDecode.invalidate(
                        fid: coldFid)
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 5：冷/热两轮开/关帧判读（步 4
            // 末已回冷态：轮 1 push 经就绪门
            // async 路、轮 2 push 经 cache
            // 路）——苍白恒零 + BGPREP 两路各
            // ≥1（门真被走到）。
            UITestStep(
                kind: "invoke",
                label: "cold+warm rounds") {
                ctx, done in
                var out = UITestStepOutcome()
                UITestScenarioBgFlash.runRounds(
                    ctx, mode: "cold", rounds: 2,
                    acc: UITestScenarioBgFlash
                        .RoundAcc()) { acc, err in
                    if let err {
                        out.ok = false
                        out.note = err
                        done(out)
                        return
                    }
                    out.assertions.append(a(
                        "bfe_windows",
                        acc.windows == 4,
                        "4 windows",
                        "\(acc.windows)"))
                    out.assertions.append(a(
                        "bfe_push_pale_zero",
                        acc.push == 0, "0",
                        "\(acc.push)"))
                    out.assertions.append(a(
                        "bfe_pop_pale_zero",
                        acc.pop == 0, "0",
                        "\(acc.pop)"))
                    out.assertions.append(a(
                        "bfe_window_ticks",
                        acc.minTicks >= 12,
                        ">=12 ticks/window",
                        "\(acc.minTicks)"))
                    let nAsync = bgPrepCount(
                        ctx, "async")
                    out.assertions.append(a(
                        "bfe_gate_async",
                        nAsync >= 1,
                        ">=1 BGPREP via=async",
                        "\(nAsync)"))
                    let nCache = bgPrepCount(
                        ctx, "cache")
                    out.assertions.append(a(
                        "bfe_gate_cache",
                        nCache >= 1,
                        ">=1 BGPREP via=cache",
                        "\(nCache)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
        ]
    }
}

// ── 种子占位文可执行覆盖：seed_placeholder_roundtrip ──
// feat_seed_placeholder_coverage（用户 2026-12-01
// 「加入覆盖全」）：种子走键两批（[199]/[200]）只锁
// 静态面——写入点经键解析在位、字面量零残留、五包
// 键值齐备；「新建时实际写入值 == 当前语言包解析
// 值」此前无可执行面，0.9.97 装机判读只能人工抽验。
// 本景补齐：夹具空段（.seedBank）经与手指相同的入
// 口——斜杠面板具名动作 moveSel/applySelected（与
// 键盘导航/回车执行同体）+ 链接表单提交同体
// applyLink——逐语言（五语 zh-CN/zh-TW/en-US/
// ja-JP/ko-KR，序 = LangStore.codes）新建图文
// 卡/图文行/行内高亮/行内加粗/链接，落盘镜像回
// 读逐串断言 == Lang.t(键)。callout/list 两串原生
// 无写点（斜杠转换保 runs、逐行拆项/空项），走负
// 覆盖：空段转换后落盘正文为空、不含种子串、块形
// 如旧。断言只回传键名与包内常量串（种子串即语言
// 包常量），夹具正文不出桥。

enum UITestScenarioSeedPlaceholder {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            roundStep("zh-CN"),
            roundStep("zh-TW"),
            roundStep("en-US"),
            roundStep("ja-JP"),
            roundStep("ko-KR"),
            restoreLangStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 斜杠新建单点：喂 "/" 开会话 → 按当前行序
    /// 命令表动态定位 act（最近使用重排不影响）→
    /// moveSel 移选 → 断言选中 == act →
    /// applySelected 执行（与回车同体）。返回是
    /// 否全程成立（link 步据此决定是否续提交）。
    static func slashCreate(
        _ ctx: UITestRunContext, _ ed: EditorModel,
        _ blockId: String, _ act: String,
        _ out: inout UITestStepOutcome) -> Bool {
        guard let block = ed.blocks.first(
                where: { $0.id == blockId }),
              let panel = ctx.surface(
                "editor.slashPanel") else {
            out.assertions.append(a(
                "\(act)_entry", false,
                "block + panel present",
                "missing"))
            return false
        }
        UITestShared.feedBlockText(ed, block, "/")
        let session = ed.slashBlockId == blockId
        out.assertions.append(a(
            "\(act)_session", session,
            "slash session on block",
            ed.slashBlockId ?? "none"))
        guard session else { return false }
        let cmds = SlashCmds.rowCommands(
            ed.slashQuery)
        guard let idx = cmds.firstIndex(
            where: { $0.act == act }) else {
            out.assertions.append(a(
                "\(act)_selected", false, act,
                "not in rows"))
            return false
        }
        panel.actions["moveSel"]?(
            Double(idx - ed.slashSel))
        let selAct = ctx.state(
            "editor.slashPanel", "selAct") ?? "none"
        out.assertions.append(a(
            "\(act)_selected", selAct == act,
            act, selAct))
        guard selAct == act else { return false }
        panel.actions["applySelected"]?(nil)
        let logged = ctx.windowEntries().contains {
            $0.text.contains("EDIT slash \(act) ")
        }
        out.assertions.append(a(
            "\(act)_applied", logged,
            "EDIT slash \(act) logged",
            logged ? "logged" : "none"))
        return logged
    }

    /// 镜像回读（落盘面）：persist 写库成功才同
    /// 步内存镜像，回读镜像即回读落盘态（与
    /// notesGet 同源，另以 editorDirty 缺席证
    /// 编辑器与镜像已收敛）。
    static func mirrorBlock(
        _ ctx: UITestRunContext, _ id: String
    ) -> BlockState? {
        ctx.library.memos.first {
            $0.id == ctx.fixtureId
        }?.blocks.first { $0.id == id }
    }

    /// 本轮期望形态（语言已应用后的包解析值）。
    static func expectations(
        _ ids: [String]
    ) -> [(id: String, type: String, text: String)] {
        [
            (ids[0], "imgTextCard",
             Lang.t("media.imgtext_seed")),
            (ids[1], "imageTextRow",
             Lang.t("media.imgtext_row_seed")),
            (ids[2], "paragraph",
             "==\(Lang.t("editor.inline_seed"))=="),
            (ids[3], "paragraph",
             Lang.t("editor.inline_seed")),
            (ids[4], "paragraph",
             "[\(Lang.t("editor.link_seed"))]"
                + "(https://example.com)"),
            (ids[5], "callout", ""),
            (ids[6], "bulleted-list", ""),
        ]
    }

    static func roundConverged(
        _ ctx: UITestRunContext, _ ids: [String]
    ) -> Bool {
        for e in expectations(ids) {
            guard let b = mirrorBlock(ctx, e.id),
                  b.type == e.type else {
                return false
            }
            if e.type == "bulleted-list" {
                guard b.itemStates.count == 1,
                      b.itemStates[0].text == ""
                else { return false }
            } else if b.text != e.text {
                return false
            }
        }
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            return p["editorDirty"] == nil
        case .failure:
            return false
        }
    }

    static func roundStep(
        _ code: String) -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "seed round \(code)") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pids = ctx.store[
                    "paragraphIds"] as? [String]
            else {
                out.ok = false
                out.note = "seat/fixture missing"
                done(out)
                return
            }
            // 原语言态只在首轮捕获（收尾步恢复）。
            if ctx.store["seedOrigCode"] == nil {
                ctx.store["seedOrigCode"] =
                    LangStore.shared.code
                ctx.store["seedOrigFollow"] =
                    LangStore.shared.followSystem
            }
            LangStore.shared.apply(code)
            ctx.poll(timeoutMs: 5000) {
                LangStore.shared.code == code
            } done: { langOk in
                out.assertions.append(a(
                    "lang_applied", langOk, code,
                    LangStore.shared.code))
                guard langOk else {
                    out.ok = false
                    done(out)
                    return
                }
                let cursor = ctx.store["seedCursor"]
                    as? Int ?? 0
                guard cursor + 7 <= pids.count else {
                    out.ok = false
                    out.note = "seedBank exhausted"
                    done(out)
                    return
                }
                let ids = Array(
                    pids[cursor..<cursor + 7])
                ctx.store["seedCursor"] = cursor + 7
                _ = slashCreate(ctx, ed, ids[0],
                                "imgTextCard", &out)
                _ = slashCreate(ctx, ed, ids[1],
                                "imageTextRow", &out)
                _ = slashCreate(ctx, ed, ids[2],
                                "highlight", &out)
                _ = slashCreate(ctx, ed, ids[3],
                                "bold", &out)
                if slashCreate(ctx, ed, ids[4],
                               "link", &out) {
                    out.assertions.append(a(
                        "link_form_open",
                        ed.linkFormBlockId == ids[4],
                        "form on block",
                        ed.linkFormBlockId ?? "none"))
                    let submitted = ed.applyLink(
                        url: "https://example.com")
                    out.assertions.append(a(
                        "link_submitted", submitted,
                        "true", "\(submitted)"))
                }
                _ = slashCreate(ctx, ed, ids[5],
                                "callout", &out)
                _ = slashCreate(ctx, ed, ids[6],
                                "bulletList", &out)
                ctx.poll(timeoutMs: 10000) {
                    roundConverged(ctx, ids)
                } done: { conv in
                    appendReadback(ctx, ids,
                                   converged: conv,
                                   into: &out)
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 落盘逐串断言：断言名 = 语言包键（负覆盖两
    /// 串断言「不写种子串 + 形态如旧」）。
    static func appendReadback(
        _ ctx: UITestRunContext, _ ids: [String],
        converged: Bool,
        into out: inout UITestStepOutcome) {
        out.assertions.append(a(
            "persist_converged", converged,
            "mirror == expectations, no editorDirty",
            converged ? "converged" : "diverged"))
        let keys = [
            "media.imgtext_seed",
            "media.imgtext_row_seed",
            "editor.inline_seed",
            "editor.inline_seed",
            "editor.link_seed",
            "editor.callout_seed",
            "editor.list_seed",
        ]
        for (i, e) in expectations(ids)
            .enumerated() {
            let b = mirrorBlock(ctx, e.id)
            let actualType = b?.type ?? "missing"
            if e.type == "bulleted-list" {
                let items = b?.itemStates ?? []
                let itemText = items.first?.text
                    ?? "missing"
                let seed = Lang.t("editor.list_seed")
                out.assertions.append(a(
                    keys[i],
                    actualType == "bulleted-list"
                        && items.count == 1
                        && itemText == ""
                        && itemText != seed,
                    "bulleted-list x1 empty item, "
                        + "no seed written",
                    "\(actualType) x\(items.count) "
                        + "item=\(itemText)"))
                continue
            }
            let actualText = b?.text ?? "missing"
            if e.type == "callout" {
                let seed = Lang.t(
                    "editor.callout_seed")
                out.assertions.append(a(
                    keys[i],
                    actualType == "callout"
                        && actualText == ""
                        && !actualText.contains(seed),
                    "callout empty, no seed written",
                    "\(actualType) text=\(actualText)"))
                continue
            }
            var pass = actualType == e.type
                && actualText == e.text
            var actualDesc = "\(actualType) "
                + "text=\(actualText)"
            if i == 3, let b {
                // 加粗腿：种子串须带 bold 标记落
                // 盘（裸文本同值不算命中写点）。
                let marked = b.runs.contains {
                    ($0["text"] as? String)
                        == Lang.t("editor.inline_seed")
                        && ($0["bold"] as? Bool)
                            == true
                }
                pass = pass && marked
                actualDesc += marked
                    ? " bold=1" : " bold=0"
            }
            out.assertions.append(a(
                keys[i], pass,
                "\(e.type) text=\(e.text)",
                actualDesc))
        }
    }

    /// 收尾：语言恢复原态（跟随系统/固定码），
    /// 与语言呈现腿同恢复口径。
    static func restoreLangStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "restore language") { ctx, done in
            var out = UITestStepOutcome()
            let origCode = ctx.store["seedOrigCode"]
                as? String
            let origFollow = ctx.store[
                "seedOrigFollow"] as? Bool ?? false
            guard let origCode else {
                out.ok = false
                out.note = "orig language not captured"
                done(out)
                return
            }
            if origFollow {
                LangStore.shared.applyFollowSystem()
            } else {
                LangStore.shared.apply(origCode)
            }
            ctx.poll(timeoutMs: 5000) {
                LangStore.shared.code == origCode
            } done: { ok in
                out.assertions.append(a(
                    "lang_restored", ok, origCode,
                    LangStore.shared.code))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── 场景：媒体内容收敛（feat_media_
// scheduling_4dim）──
/// 头号验收例实跑锚（用户 2026-12-01
/// 17:37 定）：同一笔记内图片更新（同 fid
/// 换字节 + 换 fid 两形）或删除后，同会话
/// 内全部呈现面即时收敛到新真值、不靠重
/// 进页面。失效经 MediaDecode 单一通道
/// （IMG invalidate 行 + 广播同键重载）、
/// 删块后封面派生跟随、定删回收后内存解
/// 码层与派生盘零回呈——逐腿以注册面
/// tone 与解码探针判读。夹具 .mediaOpen：
/// 图块 ga=红 ff0000、图文卡 gb=绿
/// 00ff00（封面派生序 = 图块先行）。
enum UITestScenarioMediaConvergence {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    static var ga: String {
        UITestFixtureTemplate.mediaFids[0]
    }

    static var gb: String {
        UITestFixtureTemplate.mediaFids[1]
    }

    /// 换 fid 形的目标 fid（本景写入、随夹
    /// 具篇定删回收）。
    static let gd = "att-uitest-gd"

    /// collect-all 形态（fix_cover_register_
    /// forensics）：单步失败只记不断——各步
    /// 自带前置守卫、失败各自落账，第 7–11
    /// 步自此每轮可判（旧形态第 6 步一红即
    /// 中止、三版未判）；终码仍 step_failed
    /// （runner 既有 continueOnFailure 语
    /// 义）。首步开夹具为 setup——失败即整
    /// 场无效、保持旧中断语义。
    private static func ca(
        _ step: UITestStep) -> UITestStep {
        var s = step
        s.continueOnFailure = true
        return s
    }

    static func steps() -> [UITestStep] {
        let raw: [UITestStep] = [
            UITestShared.openStep(),
            warmStep(),
            updateSameFidStep(),
            updateNewFidStep(),
            UITestShared.closeStep(),
            coverStep(
                label: "cover follows new-fid "
                    + "update",
                fid: gd, tone: "ffff00",
                name: "cover_newfid_yellow"),
            UITestShared.openStep(),
            deleteBlockStep(),
            UITestShared.closeStep(),
            coverAfterDeleteStep(),
            purgeStep(),
        ]
        return raw.enumerated().map { i, s in
            i == 0 ? s : ca(s)
        }
    }

    /// 预热：图块面呈夹具红（基线真值）。
    static func warmStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "warm: block face fixture red"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let img = ed.blocks.first(
                    where: { $0.type == "image"
                        && $0.fileId == ga })
            else {
                out.ok = false
                out.note = "fixture image block "
                    + "missing"
                done(out)
                return
            }
            ctx.store["mcImgId"] = img.id
            ctx.poll(timeoutMs: 8000) {
                UITestFixtureTemplate.toneMatches(
                    faceState("image.block", img.id,
                              "tone"),
                    UITestFixtureTemplate
                        .mediaTones[0])
            } done: { ok in
                out.assertions.append(a(
                    "warm_block_red", ok,
                    "tone="
                    + UITestFixtureTemplate
                        .mediaTones[0],
                    faceState("image.block", img.id,
                              "tone") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 更新例·同 fid 换字节：编辑器不关不
    /// 重开，块面 tone 须由红收敛为新字节
    /// 的蓝；同窗 IMG invalidate 行证失效
    /// 经单点广播（旧形态：键不变、闸门恒
    /// skip、面永呈旧图至重进）。
    static func updateSameFidStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "same-fid byte swap converges "
                + "in place"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store["mcImgId"]
                    as? String,
                  let blue = UITestFixtureTemplate
                    .solidPNG(0, 0, 255)
            else {
                out.ok = false
                out.note = "warm state missing"
                done(out)
                return
            }
            let wrote = ctx.library
                .putAttachment(ga, blue)
            guard wrote else {
                out.ok = false
                out.note = "putAttachment failed"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 8000) {
                UITestFixtureTemplate.toneMatches(
                    faceState("image.block", imgId,
                              "tone"),
                    "0000ff")
            } done: { ok in
                let inv = ctx.windowEntries()
                    .filter {
                        $0.text.contains(
                            "IMG invalidate fid="
                            + ga)
                    }
                out.assertions.append(a(
                    "samefid_tone_blue", ok,
                    "tone=0000ff",
                    faceState("image.block", imgId,
                              "tone") ?? "none"))
                out.assertions.append(a(
                    "samefid_invalidate_logged",
                    !inv.isEmpty,
                    "IMG invalidate fid=" + ga,
                    inv.first?.text ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 更新例·换 fid 形（回归锚）：选图回
    /// 程的既有收敛路径（新 fid 键变重载）
    /// 不因本线失效层回归——块面呈新 fid
    /// 的黄。
    static func updateNewFidStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "new-fid replace converges"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store["mcImgId"]
                    as? String,
                  let yellow = UITestFixtureTemplate
                    .solidPNG(255, 255, 0),
                  let ed = UITestShared
                    .seatedEditor(ctx)
            else {
                out.ok = false
                out.note = "warm state missing"
                done(out)
                return
            }
            let wrote = ctx.library
                .putAttachment(gd, yellow)
            guard wrote else {
                out.ok = false
                out.note = "putAttachment gd "
                    + "failed"
                done(out)
                return
            }
            ed.replaceImageBlockId = imgId
            ed.replaceImage(fileId: gd)
            ctx.poll(timeoutMs: 8000) {
                UITestFixtureTemplate.toneMatches(
                    faceState("image.block", imgId,
                              "tone"),
                    "ffff00")
            } done: { ok in
                out.assertions.append(a(
                    "newfid_tone_yellow", ok,
                    "tone=ffff00",
                    faceState("image.block", imgId,
                              "tone") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 首页封面判读（两用）：回首页后把列
    /// 表滚回顶（夹具篇恒最新、在首组），
    /// 封面面 tone 须等于期望 fid 的色——
    /// 封面派生跟随内容变更的证据面。
    static func coverStep(
        label: String, fid: String,
        tone: String, name: String
    ) -> UITestStep {
        UITestStep(kind: "invoke", label: label) {
            ctx, done in
            var out = UITestStepOutcome()
            if let sv = UITestScenarioCoverBucket
                .homeScrollView() {
                sv.setContentOffset(
                    CGPoint(
                        x: sv.contentOffset.x,
                        y: -sv.adjustedContentInset
                            .top),
                    animated: false)
            }
            let instance = "cover:" + fid
            ctx.poll(timeoutMs: 8000) {
                UITestFixtureTemplate.toneMatches(
                    faceState("image.item", instance,
                              "tone"),
                    tone)
            } done: { ok in
                out.assertions.append(a(
                    name, ok,
                    "cover tone=" + tone,
                    faceState("image.item", instance,
                              "tone") ?? "none"))
                // 运行时形态断言（fix_cover_
                // register_forensics）：登记产
                // 物（注册表条目在位）独立于
                // tone 判读——「从未登记」与
                // 「登记了但 tone 不对」分开落
                // 账；第 6 步判据自此在场景内
                // 自证，不再只靠静态 verify 锁
                // （[210] 静态全绿、真机零变化
                // 的分叉教训）。
                let registered = UITestRegistry
                    .shared.entry(
                        id: "image.item",
                        instance: instance) != nil
                out.assertions.append(a(
                    name + "_register_present",
                    registered,
                    "face registered",
                    registered ? "registered"
                        : "missing"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 删除例·封面顺位（定案改判，fix_cover_
    /// register_forensics 报告 §五）：删首图
    /// 块后，封面按定案派生顺位——文档序 DFS、
    /// image 的 URL 过 safeCoverURL 白名单
    /// （与 Web cover_in_node 单一口径，
    /// AUD-A-01），URL 图块在文档序先于
    /// imgTextCard，故封面顺位至 URL 而非
    /// gb。旧期望「gb 绿」与定案派生矛盾、
    /// 属场景期望错（0.9.101 取证轮实证：
    /// rowcover/rowsync 均顺位 URL），只修
    /// 场景不动产品。判据改机制面：派生记行
    /// rowcover gd->URL（本篇 id 限定、当日
    /// 日志内检索——该行在关编辑器步落盘时
    /// 已发，不在本步窗内）+ URL 封面面登记
    /// 在位；远端图加载在沙盒内不确定，tone
    /// 不作判据。
    static func coverAfterDeleteStep()
        -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "cover follows block "
                + "deletion"
        ) { ctx, done in
            var out = UITestStepOutcome()
            if let sv = UITestScenarioCoverBucket
                .homeScrollView() {
                sv.setContentOffset(
                    CGPoint(
                        x: sv.contentOffset.x,
                        y: -sv.adjustedContentInset
                            .top),
                    animated: false)
            }
            let url = "https://example.com/uitest.png"
            let instance = "cover:" + url
            func rowcoverLine() -> String? {
                DiagLog.shared.today.filter {
                    $0.text.contains(
                        "APP home rowcover memo="
                        + ctx.fixtureId)
                    && $0.text.contains(
                        gd + "->" + url)
                }.last?.text
            }
            ctx.poll(timeoutMs: 8000) {
                UITestRegistry.shared.entry(
                    id: "image.item",
                    instance: instance) != nil
                    && rowcoverLine() != nil
            } done: { ok in
                let registered = UITestRegistry
                    .shared.entry(
                        id: "image.item",
                        instance: instance) != nil
                out.assertions.append(a(
                    "cover_after_delete_url_"
                    + "register_present",
                    registered,
                    "face registered",
                    registered ? "registered"
                        : "missing"))
                out.assertions.append(a(
                    "cover_after_delete_"
                    + "rowcover_followed",
                    rowcoverLine() != nil,
                    "rowcover " + gd + "->"
                    + url,
                    rowcoverLine() ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 删除例·编辑内删块：块面注销（注册
    /// 条目消失）——呈现面不再显示该图。
    static func deleteBlockStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "delete image block unmounts "
                + "face"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store["mcImgId"]
                    as? String,
                  let ed = UITestShared
                    .seatedEditor(ctx),
                  let blk = ed.blocks.first(
                    where: { $0.id == imgId })
            else {
                out.ok = false
                out.note = "image block missing "
                    + "for delete"
                done(out)
                return
            }
            ed.deleteBlock(blk)
            ctx.poll(timeoutMs: 5000) {
                UITestRegistry.shared.entry(
                    id: "image.block",
                    instance: imgId) == nil
            } done: { ok in
                out.assertions.append(a(
                    "block_face_unmounted", ok,
                    "registry entry gone",
                    ok ? "gone" : "present"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 删除例·定删回收后零回呈：夹具篇软
    /// 删 + 定删（引擎清理同漏斗先行）后，
    /// 三 fid 的解码探针（驻留 + 池）全
    /// miss、派生盘文件全无——pin/池/派生
    /// 盘任何一层不得留旧图回呈。gb 为定
    /// 删时仍被引用的 fid（回收集必含）；
    /// ga/gd 为换形后已无引用的孤儿 fid
    /// （mark-sweep 集应含——若红即回收扫
    /// 描面证据、归 [206] 对账）。
    static func purgeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "permanent delete purges all "
                + "media layers"
        ) { ctx, done in
            var out = UITestStepOutcome()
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
            func probeMiss(_ fid: String) -> Bool {
                MediaDecode.probeImage(
                    for: ImageSourceKey(
                        fileId: fid, urlString: nil),
                    maxPixel: MediaDecode
                        .blockMaxPixel) == nil
            }
            let bucket = Int(MediaDecode
                .blockMaxPixel)
            ctx.poll(timeoutMs: 8000) {
                probeMiss(ga) && probeMiss(gb)
                    && probeMiss(gd)
                    && !MediaThumbStore.exists(
                        fid: ga, bucket: bucket)
                    && !MediaThumbStore.exists(
                        fid: gb, bucket: bucket)
                    && !MediaThumbStore.exists(
                        fid: gd, bucket: bucket)
            } done: { ok in
                let reclaim = ctx.windowEntries()
                    .filter {
                        $0.text.contains(
                            "ATTACH reclaim")
                    }.last?.text ?? "none"
                out.assertions.append(a(
                    "purge_probes_miss", ok,
                    "all probes miss + thumbs "
                    + "gone",
                    "ga=\(probeMiss(ga)) "
                    + "gb=\(probeMiss(gb)) "
                    + "gd=\(probeMiss(gd)) "
                    + "reclaim: " + reclaim))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}
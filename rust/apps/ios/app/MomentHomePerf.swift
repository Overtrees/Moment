import Foundation
import QuartzCore
import UIKit

// ── 首页滚动性能线（fix_home_scroll_perf）──
// 本文件三件，互不耦合：
//  1. ScrollFrameMeter + ScrollPerfBuckets——帧量测与
//     帧内工作分桶归因（量测先行交付，低开销长留）：
//     根因主张只认顿帧当窗的桶构成（长帧期间主线程到底
//     在执行什么、由谁调度），滚动与采样「同时在跑」只
//     算线索、不作结论（用户 2026-11-30 19:50 纠偏）。
//  2. HomeCardDerivations——卡面派生（封面探针/摘要/
//     标签/时间戳）的有界缓存：把「每行 × 每次渲染 ×
//     全文扫描」乘积项消解为按内容键命中的 O(1) 读；
//     计算本体逐字复用 MemoItem 既有函数，缓存只换出
//     口、不换算法，输出逐值等价。
//  3. HomePerfMemory——内存驻留量测（phys_footprint），
//     供规模档场景读数。
//
// 分桶口径：帧桶只计主线程同步工作（各工作项在自身
// 执行点入桶）；后台 preparing 桶（imgPrepare/
// imgDiskPrepare）走独立 bgMs 会话账、不入帧桶。
// geoTransform-<src> 桶（波0 §11 补桶）：onGeometry-
// Change 的 transform 闭包求值（值未变不派发 action
// 时 geoCb/geoDispatch 恒零、求值频率与耗时原为盲
// 区），滚动内容面乘法观察者全入（行尺寸/位置、面
// 尺寸/位置、MD 子块帧/盒高、公式面帧、表格 cell
// 帧、热区探针、settle 高）；面板/菜单/导出/设置等
// 单例面不入（非滚动乘法项、入账只污染会话）。顶层
// 桶入 longWork（原在残差内，补桶即残差分账）；只
// 记账不写状态、返回值逐值不变，零派发变化。
// 帧构成求和只计顶层桶（嵌套父表见 nestedParents，
// 嵌套桶只作差值判读），帧行/会话行统一 >0.05ms
// 过滤；间隔减顶层桶和 = 未归因残差（SwiftUI 差分/
// CA 提交/渲染服务器/系统 + 被过滤小桶 + 嵌套父体
// 外工作），如实标 unattributed、不许拿桶外推定罪。

/// 工作分桶单点：measure 包一段工作、add 记一段已量
/// 好的耗时、count 只记次数（缓存命中等零耗时事件）。
/// 无会话在臂时 measure 直通 body、零时间读（287
/// W9：原子面 draw/measure 与 单宿主编译 都是
/// 逐帧热路，未起臂不许为量测付计时税；桶本就只在
/// 会话内入账，门控前后账面恒等）。
enum ScrollPerfBuckets {
    static var isArmed: Bool {
        ScrollFrameMeter.shared.isArmed
    }

    static func add(_ name: String, seconds: Double) {
        ScrollFrameMeter.shared.addBucket(
            name, seconds: seconds)
    }

    static func count(_ name: String) {
        ScrollFrameMeter.shared.addCount(name)
    }

    /// 常开累计计数（A 案判别闭环）：物化/
    /// 几何回调发生在起臂前（开篇全物化）时
    /// armed 桶恒零、判别面与顿挫面错位
    /// （290 真机 mdPreviewMat 恒 0 定因）。
    /// 常开计数只做整数自增，会话行导出
    /// 起臂至收口增量，开篇已物化行亦入账。
    static func countAlways(_ name: String) {
        ScrollFrameMeter.shared.addCumulative(name)
    }

    /// 常开计数快照（量帧中介变量
    /// appearBlk/appearMd 会话增量认
    /// 起止快照差）。
    static func cumulative(_ name: String) -> Int {
        ScrollFrameMeter.shared
            .cumulativeValue(name)
    }

    static func measure<T>(_ name: String,
                           _ body: () -> T) -> T {
        guard isArmed else { return body() }
        let t0 = CFAbsoluteTimeGetCurrent()
        let result = body()
        add(name, seconds: CFAbsoluteTimeGetCurrent() - t0)
        return result
    }

    /// transform 侧求值入桶（波0 §11）：与
    /// measure 同门控（未起臂直通 body、零时
    /// 间读），差异只在计数保真——求值体极
    /// 小、耗时可落时钟分辨率下，零耗时亦计
    /// 次（countZero），N 即观察者回调次数真
    /// 值不被零耗时吞。bucket 认调用点字面量
    /// geoTransform-<src>（逐求值零串拼接）；
    /// body 只读几何回值，记账不写任何状态。
    static func geoTransform<T>(
        _ bucket: String, _ body: () -> T) -> T {
        guard isArmed else { return body() }
        let t0 = CFAbsoluteTimeGetCurrent()
        let result = body()
        ScrollFrameMeter.shared.addBucket(
            bucket,
            seconds: CFAbsoluteTimeGetCurrent() - t0,
            countZero: true)
        return result
    }

    /// 分段计时戳（单函数内 measure/draw 两段分桶
    /// 用）：未起臂回 nil、addStamp 空转，全程零
    /// 时间读；起臂才读表入桶。
    static func stamp() -> CFTimeInterval? {
        isArmed ? CFAbsoluteTimeGetCurrent() : nil
    }

    static func addStamp(_ name: String,
                         since t0: CFTimeInterval?) {
        guard let t0 else { return }
        add(name, seconds: CFAbsoluteTimeGetCurrent() - t0)
    }
}

/// 帧量测器：CADisplayLink 逐帧关账（帧时分布、长帧
/// 计数与构成、最长帧、主线程单次占用峰值）。会话由
/// 滚动活动自动起臂（真手指与程序化驱动同路），静默
/// 1.2s 自动收口并记一行会话汇总；长帧（>25ms）逐帧
/// 记构成行（每会话上限 20 行，防灌 Diag 环）。
/// 继承 NSObject：CADisplayLink 以 target/selector
/// 回调，非 ObjC 对象不可作 target。
final class ScrollFrameMeter: NSObject {
    static let shared = ScrollFrameMeter()

    struct BucketStat {
        var totalMs: Double = 0
        var count: Int = 0
        var maxMs: Double = 0
    }

    /// 分源帧账（2026-12-31 用户质问 p95
    /// 混打字上推）：finger=真手势滚动、
    /// reveal=跟随动画窗、compose=组字拍窗、
    /// other=程序化/键盘/布局、idle=静默尾。
    /// 纯滚动达标只认 finger，余源单判；
    /// idle 不入任何源（尾帧稀释旧账）。
    struct OriginStat {
        var frames: Int = 0
        var gt33: Int = 0
        var maxMs: Double = 0
        var p95Ms: Double = 0
    }

    struct Snapshot {
        var origins: [String: OriginStat] = [:]
        var frames: Int = 0
        var gt16: Int = 0
        var gt33: Int = 0
        var maxMs: Double = 0
        var p95Ms: Double = 0
        var peakWorkMs: Double = 0
        var buckets: [String: BucketStat] = [:]
    }

    private var link: CADisplayLink?
    private var lastTick: CFTimeInterval = 0
    private var lastActivity: CFTimeInterval = 0
    private var active = false
    private var source = "finger"
    private var frameDts: [(ms: Double,
                            origin: String)] = []
    private var origin = "finger"
    private var originUntil: CFTimeInterval = 0
    private var sessionBuckets: [String: BucketStat] = [:]
    private var frameBuckets: [String: Double] = [:]
    /// 后台桶独立会话账（bgMs）：不入
    /// frameBuckets/顶层求和，后台线程入账
    /// 经 lock 串行化（旧形态后台直写字典
    /// 与主线程 tick/finish 竞态）。
    private var bgBuckets: [String: BucketStat] = [:]
    private let lock = NSLock()
    /// 嵌套父表：子桶耗时已含于父桶（或父
    /// body 未入桶），顶层求和排除子桶防
    /// 双计；判读认父子差值/显式字段。
    static let nestedParents: [String: String] = [
        "mdPreviewMat": "blockRowMat",
        "runReload": "rowMaterialize",
        "ensureLayout": "rowMaterialize",
        "rowSnap": "(parent body)",
        "rowContentCtor": "(parent body)",
    ]
    static let bgBucketNames: Set<String> = [
        "imgPrepare", "imgDiskPrepare",
    ]
    /// 本帧物化计数基线（matN）：tick 间
    /// blockRowAppear+mdPreviewAppear 增量。
    private var lastAppearTotal = 0
    private var longLines = 0
    /// 长帧归因累计（>25ms 帧）：帧时总和与
    /// 桶内主线程工作总和，差 = 未归因残差
    /// （SwiftUI 差分/CA 提交/系统合成）。会话
    /// 行导出三数，判读：残差占优 = 系统侧，
    /// 工作占优看 buckets 哪桶。旧形态残差只
    /// 在 trace 逐帧行、导出不可见，组字期
    /// p95 45-59ms 无从归因（2026-12-26）。
    private var longMsTotal = 0.0
    private var longWorkTotal = 0.0
    private var longCount = 0
    /// 分带账（308，账体 ScrollBandLedger）。
    private var bands = ScrollBandLedger()
    private var maxFps = 0
    /// 会话上下文快照（编辑页滚动判别
    /// fix_editor_scrollperf）：起臂时求值一次存
    /// 串（字符/块/原子计数与形态标记），逐帧零
    /// 计算。287 W9 改起臂快照：旧形态存闭包收
    /// 口求值，用户滚完即退出编辑页则弱捕获已释
    /// 放、会话行丢形态账（286 阳台篇会话无从
    /// 辨认即此）；滚动期不编辑，起臂值即会话形
    /// 态真值。
    private var contextSnapshot = ""
    private var armSnapshot = "" // 309
    /// 会话键（A 案判别闭环）：来源+篇 id。
    /// 旧形态全局单会话不切分，跨篇/跨面
    /// 1.2s 内续滚并入上一会话（seed 会话
    /// 被 seed=0 行吞、或并入首页 trace 行
    /// 整行不可见，2026-12-29 真机 seed=1
    /// 零行机制定因）。键变即先收口落行
    /// 再起新会话，两行分账。
    private var sessionKey = ""
    private var sessionSeq = 0
    /// 常开累计计数与起臂基线（增量导出）。
    private var cumulative: [String: Int] = [:]
    private var counterBaseline: [String: Int] = [:]

    var isArmed: Bool {
        lock.lock()
        defer { lock.unlock() }
        return active
    }

    private override init() {
        super.init()
        // 切后台主动收口落行：旧形态只认
        // tick 静默，滚完即切后台 CADisplayLink
        // 停 tick、会话无行无持久化（吞行路）。
        NotificationCenter.default.addObserver(
            forName: UIApplication
                .didEnterBackgroundNotification,
            object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.finish()
        }
    }

    func addCumulative(_ name: String) {
        lock.lock()
        cumulative[name, default: 0] += 1
        lock.unlock()
    }

    func cumulativeValue(_ name: String) -> Int {
        lock.lock()
        defer { lock.unlock() }
        return cumulative[name] ?? 0
    }

    private func counterDelta(_ name: String) -> Int {
        lock.lock()
        defer { lock.unlock() }
        return (cumulative[name] ?? 0)
            - (counterBaseline[name] ?? 0)
    }

    private func appearTotal() -> Int {
        lock.lock()
        defer { lock.unlock() }
        return (cumulative["blockRowAppear"] ?? 0)
            + (cumulative["mdPreviewAppear"] ?? 0)
    }

    /// 顶层桶求和（>0.05 过滤与帧行同口径）：
    /// 嵌套子桶与后台桶不入和。
    static func topLevelMs(
        _ buckets: [String: Double]) -> Double {
        buckets.reduce(0) { acc, kv in
            kv.value > 0.05
                && nestedParents[kv.key] == nil
                && !bgBucketNames.contains(kv.key)
                ? acc + kv.value : acc
        }
    }

    // MARK: - 分桶入账（任意线程可调，内部串行化到主线程语义面）

    func addBucket(_ name: String, seconds: Double,
                   countZero: Bool = false) {
        guard seconds > 0 || countZero else { return }
        let ms = seconds * 1000
        lock.lock()
        defer { lock.unlock() }
        guard active else { return }
        if Self.bgBucketNames.contains(name) {
            var b = bgBuckets[name] ?? BucketStat()
            b.totalMs += ms
            b.count += 1
            b.maxMs = max(b.maxMs, ms)
            bgBuckets[name] = b
            return
        }
        var s = sessionBuckets[name] ?? BucketStat()
        s.totalMs += ms
        s.count += 1
        s.maxMs = max(s.maxMs, ms)
        sessionBuckets[name] = s
        frameBuckets[name, default: 0] += ms
    }

    /// 纯计数入账（atomHit 缓存命中）：只涨
    /// count、不进帧桶毫秒账，长帧构成不被零耗
    /// 时事件污染；会话汇总 buckets 行可读 n。
    func addCount(_ name: String) {
        lock.lock()
        defer { lock.unlock() }
        guard active else { return }
        var s = sessionBuckets[name] ?? BucketStat()
        s.count += 1
        sessionBuckets[name] = s
    }

    // MARK: - 会话生命周期

    /// 滚动活动心跳（首页 noteHomeScrolled / 编辑页
    /// updateScrollY 两单点喂）：无会话则起臂，有会话
    /// 则续命。开销 = 一次时间读 + 比较。context 仅
    /// 起臂求值一次存快照，不逐帧求值。
    func noteActivity(source: String,
                      key: String = "",
                      origin: String = "finger",
                      originUntil: CFTimeInterval = 0,
                      context: (() -> String)? = nil) {
        let now = CFAbsoluteTimeGetCurrent()
        lastActivity = now
        // 来源窗裁决：finger 手动接管恒胜；
        // compose 窗内 reveal/other 不夺源
        // （上推由组字触发，账归组字）。
        if origin == "finger"
            || self.origin != "compose"
            || now > self.originUntil {
            self.origin = origin
        }
        self.originUntil = max(
            self.originUntil,
            originUntil > 0 ? originUntil
                : now + 0.35)
        if active,
           source != self.source || key != sessionKey {
            finish()
        }
        if !active {
            contextSnapshot = context?() ?? ""
            begin(source: source, key: key)
            // 起臂判别行（A 案）：有 arm 无
            // session 即吞行断点可读，不靠
            // 「0 条」猜；seq 与收口行同号对账。
            if source == "editor-scroll" {
                DiagLog.shared.log(.info,
                    "SCROLLPERF arm seq=\(sessionSeq) "
                    + "src=\(source) "
                    + contextSnapshot)
                if contextSnapshot.isEmpty {
                    DiagLog.shared.log(.warn,
                        "SCROLLPERF arm ctx-empty "
                        + "seq=\(sessionSeq) "
                        + "src=editor-scroll")
                }
            }
        }
    }

    /// 组字拍打标（setMarked 双入口单点
    /// noteMarkedEnd 喂）：不 arm 不续命，
    /// 只把随后 0.35s 帧账归 compose；
    /// finger 窗内不夺源（手动滚动中组字
    /// 残留拍不污染纯滚动账的反面亦防）。
    func noteComposeBeat() {
        guard active else { return }
        let now = CFAbsoluteTimeGetCurrent()
        if origin != "finger"
            || now > originUntil {
            origin = "compose"
        }
        originUntil = max(originUntil, now + 0.35)
    }

    private func begin(source: String,
                       key: String = "") {
        self.source = source
        sessionKey = key
        sessionSeq += 1
        lock.lock()
        active = true
        counterBaseline = cumulative
        lastAppearTotal =
            (cumulative["blockRowAppear"] ?? 0)
            + (cumulative["mdPreviewAppear"] ?? 0)
        sessionBuckets.removeAll()
        frameBuckets.removeAll()
        bgBuckets.removeAll()
        lock.unlock()
        frameDts.removeAll()
        originUntil = 0
        longLines = 0; longMsTotal = 0
        longWorkTotal = 0; longCount = 0
        bands = ScrollBandLedger()
        armSnapshot = ScrollDiagArms.snapshotFields(); maxFps = UIScreen.main.maximumFramesPerSecond
        lastTick = 0
        let l = CADisplayLink(target: self,
                              selector: #selector(tick(_:)))
        if ScrollDiagArms.hz120 { l.preferredFrameRateRange =
            CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120) }
        l.add(to: .main, forMode: .common)
        link = l
    }

    private func finish() {
        guard active else { return }
        lock.lock()
        active = false
        lock.unlock()
        link?.invalidate()
        link = nil
        let s = makeSnapshot()
        lock.lock()
        let bg = bgBuckets
        lock.unlock()
        // 编辑页滚动判别（fix_editor_scrollperf，
        // L1 编辑面）：汇总行升 info 导出可见，
        // 锁的决策 = 状态栏评估/采样是否占滚动
        // 长帧。判读三分支：sbSampleN=0 且
        // sbEvalPerFrame<0.5 销项；sbSample 约
        // 25 次/秒为 hard 恒触发采样；
        // sbEvalPerFrame>1 且 sbSampleN=0 查
        // canvas 源图。首页会话维持 trace 流水。
        if source == "editor-scroll" {
            let sbEval = s.buckets["sbEval"]
            let sbSample = s.buckets["sbSample"]
            let perFrame = s.frames > 0
                ? (sbEval?.totalMs ?? 0)
                    / Double(s.frames) : 0
            let ctx = contextSnapshot
            // 原子面分桶显式字段（287 W9，锁决策
            // = 原子密集篇长帧残差中原子绘制/测量/
            // 块面 body 重演各占多少）：桶缺席也记
            // 0，零值可读不靠 buckets 行缺席推断。
            // atomMeasure/atomDraw = 行内原子面文
            // 本测量/栅格绘制（缓存未命中才有），
            // atomHitN = 缓存命中数，mdBody = 块级
            // MD 面（表/公式/代码/引用/callout 等）
            // SwiftUI body 构造合计（逐 kind 明细
            // 在 buckets 行 mdBody-<kind>）。
            let atomMeasure = s.buckets["atomMeasure"]
            let atomDraw = s.buckets["atomDraw"]
            let atomHit = s.buckets["atomHit"]
            let mdBody = s.buckets.filter {
                $0.key.hasPrefix("mdBody-")
            }.values.reduce(
                (ms: 0.0, n: 0)) {
                ($0.ms + $1.totalMs, $0.n + $1.count)
            }
            // residual 判别桶显式字段（289，锁
            // 决策 = 288 真机长帧残差中行物化/
            // 重载/布局/键盘链清理/几何派发/图
            // 盘准备各占多少）：桶缺席记 0，零
            // 值可读。嵌套桶（rowMaterialize ⊃
            // runReload ⊃ ensureLayout）为包含
            // 关系，判读认差值不认求和。
            let rowMat = s.buckets["rowMaterialize"]
            let runReload = s.buckets["runReload"]
            let ensureLayout = s.buckets["ensureLayout"]
            let kbClear = s.buckets["kbClear"]
            let geoDispatch = s.buckets["geoDispatch"]
            let imgDisk = bg["imgDiskPrepare"]
            // MD 预览/BlockRow 物化桶（289 续，
            // 锁决策 = 种子单行 md 块行物化占
            // 残差多少）：blockRowMat ⊃
            // mdPreviewMat 嵌套包含认差值，会话
            // 行 seed 字段认篇分桶。
            let mdPreviewMat =
                s.buckets["mdPreviewMat"]
            let blockRowMat =
                s.buckets["blockRowMat"]
            // 扩桶显式字段（缺席记 0）：rowSnap/
            // runRowMat 判行壳差分与游程行物化
            // 占残差多少；bgMs 为后台 preparing
            // 独立账（不入帧桶/顶层求和）。
            let rowSnap = s.buckets["rowSnap"]
            let runRowMat = s.buckets["runRowMat"]
            let bgMs = bg.values.reduce(0) {
                $0 + $1.totalMs
            }
            // 常开计数增量（A 案）：物化入窗与
            // 几何回调入口计数不认起臂时序，
            // 种子开篇全物化亦可读；geoCb 为
            // 回调入口次数、geoDispatch 为门后
            // 写者耗时，两账分开不互冒。
            let geoCb = counterDelta("geoCbMdSub")
                + counterDelta("geoCbMdBox")
                + counterDelta("geoCbBlockFrame")
                + counterDelta("geoCbRunFrame")
                + counterDelta("geoCbFace")
            // transform 侧汇总（波0 §11，锁决策 =
            // 几何观察者求值占长帧多少、几何收敛
            // 删账收益量级）：geoTransform-<src>
            // 子桶求和（逐 src 明细在 buckets 行），
            // 缺席记 0；PerFrame = 每帧求值次数、
            // MsPerFrame = 每帧求值耗时、MaxMs =
            // 单次求值峰值。判读认长帧行 geoTrans-
            // form 字段占该帧 ms 比例（会话总量含
            // 非长帧，不拿 geoTransformMs/longMs
            // 直除）；记账税（锁+字典）在桶外残
            // 差，桶值是求值耗时下界。
            let geoTransform = s.buckets.filter {
                $0.key.hasPrefix("geoTransform-")
            }.values.reduce(
                (ms: 0.0, n: 0, maxMs: 0.0)) {
                ($0.ms + $1.totalMs,
                 $0.n + $1.count,
                 max($0.maxMs, $1.maxMs))
            }
            let geoTransformPerFrame = s.frames > 0
                ? Double(geoTransform.n)
                    / Double(s.frames) : 0
            let geoTransformMsPerFrame = s.frames > 0
                ? geoTransform.ms / Double(s.frames)
                : 0
            DiagLog.shared.log(.info,
                "SCROLLPERF session seq=\(sessionSeq) "
                + "src=\(source) "
                + "frames=\(s.frames) gt16=\(s.gt16) "
                + "gt33=\(s.gt33) "
                + "max=\(fmtMs(s.maxMs)) "
                + "p95=\(fmtMs(s.p95Ms)) "
                + originFields(s) + " "
                + bands.fields(maxFps: maxFps, frames: s.frames, buckets: s.buckets)
                + " peakWork=\(fmtMs(s.peakWorkMs)) "
                + "sbEvalMs="
                + "\(fmtMs(sbEval?.totalMs ?? 0)) "
                + "sbEvalN=\(sbEval?.count ?? 0) "
                + "sbEvalPerFrame=\(fmtMs(perFrame)) "
                + "sbSampleN=\(sbSample?.count ?? 0) "
                + "sbSampleMs="
                + "\(fmtMs(sbSample?.totalMs ?? 0)) "
                + "longN=\(longCount) "
                + "longMs=\(fmtMs(longMsTotal)) "
                + "longWorkMs="
                + "\(fmtMs(longWorkTotal)) "
                + "longResidMs="
                + "\(fmtMs(max(0, longMsTotal - longWorkTotal))) "
                + "longResidNote=topOnly-gt0.05"
                + "-nestedExcluded-bgExcluded "
                + "atomMeasureMs="
                + "\(fmtMs(atomMeasure?.totalMs ?? 0)) "
                + "atomMeasureN=\(atomMeasure?.count ?? 0) "
                + "atomDrawMs="
                + "\(fmtMs(atomDraw?.totalMs ?? 0)) "
                + "atomDrawN=\(atomDraw?.count ?? 0) "
                + "atomHitN=\(atomHit?.count ?? 0) "
                + "mdBodyMs=\(fmtMs(mdBody.ms)) "
                + "mdBodyN=\(mdBody.n) "
                + "rowMatMs="
                + "\(fmtMs(rowMat?.totalMs ?? 0)) "
                + "rowMatN=\(rowMat?.count ?? 0) "
                + "runReloadMs="
                + "\(fmtMs(runReload?.totalMs ?? 0)) "
                + "runReloadN=\(runReload?.count ?? 0) "
                + "ensureLayoutMs="
                + "\(fmtMs(ensureLayout?.totalMs ?? 0)) "
                + "ensureLayoutN="
                + "\(ensureLayout?.count ?? 0) "
                + "kbClearMs="
                + "\(fmtMs(kbClear?.totalMs ?? 0)) "
                + "kbClearN=\(kbClear?.count ?? 0) "
                + "geoDispatchMs="
                + "\(fmtMs(geoDispatch?.totalMs ?? 0)) "
                + "geoDispatchN="
                + "\(geoDispatch?.count ?? 0) "
                + "imgDiskMs="
                + "\(fmtMs(imgDisk?.totalMs ?? 0)) "
                + "imgDiskN=\(imgDisk?.count ?? 0) "
                + "mdPreviewMatMs="
                + "\(fmtMs(mdPreviewMat?.totalMs ?? 0)) "
                + "mdPreviewMatN="
                + "\(mdPreviewMat?.count ?? 0) "
                + "blockRowMatMs="
                + "\(fmtMs(blockRowMat?.totalMs ?? 0)) "
                + "blockRowMatN="
                + "\(blockRowMat?.count ?? 0) "
                + "rowSnapMs="
                + "\(fmtMs(rowSnap?.totalMs ?? 0)) "
                + "rowSnapN=\(rowSnap?.count ?? 0) "
                + "runRowMatMs="
                + "\(fmtMs(runRowMat?.totalMs ?? 0)) "
                + "runRowMatN="
                + "\(runRowMat?.count ?? 0) "
                + "bgMs=\(fmtMs(bgMs)) "
                + "mdPreviewAppearN="
                + "\(counterDelta("mdPreviewAppear")) "
                + "blockRowAppearN="
                + "\(counterDelta("blockRowAppear")) "
                + "geoCbN=\(geoCb) "
                + "geoCbMdSubN="
                + "\(counterDelta("geoCbMdSub")) "
                + "geoCbMdBoxN="
                + "\(counterDelta("geoCbMdBox")) "
                + "geoCbBlockFrameN="
                + "\(counterDelta("geoCbBlockFrame")) "
                + "geoCbRunFrameN="
                + "\(counterDelta("geoCbRunFrame")) "
                + "geoCbFaceN="
                + "\(counterDelta("geoCbFace")) "
                + "geoTransformMs="
                + "\(fmtMsFine(geoTransform.ms)) "
                + "geoTransformN=\(geoTransform.n) "
                + "geoTransformPerFrame="
                + "\(fmtMs(geoTransformPerFrame)) "
                + "geoTransformMsPerFrame="
                + "\(fmtMsFine(geoTransformMsPerFrame)) "
                + "geoTransformMaxMs="
                + "\(fmtMsFine(geoTransform.maxMs)) "
                + (ctx.isEmpty ? "" : ctx + " ")
                + armSnapshot + " " + CompositeCensus.fields() + " "
                + "buckets \(bucketSummary(s.buckets))")
        } else {
            DiagLog.shared.log(.trace,
                "SCROLLPERF session src=\(source) "
                + "frames=\(s.frames) gt16=\(s.gt16) "
                + "gt33=\(s.gt33) "
                + "max=\(fmtMs(s.maxMs)) "
                + "p95=\(fmtMs(s.p95Ms)) "
                + originFields(s) + " "
                + bands.fields(maxFps: maxFps, frames: s.frames, buckets: s.buckets)
                + " peakWork=\(fmtMs(s.peakWorkMs)) "
                + armSnapshot + " " + CompositeCensus.fields() + " "
                + "buckets \(bucketSummary(s.buckets))")
        }
        contextSnapshot = ""
    }

    @objc private func tick(_ l: CADisplayLink) {
        let now = l.timestamp
        defer { lastTick = now }
        guard lastTick > 0 else { return }
        let dtMs = (now - lastTick) * 1000
        let frameOrigin =
            CFAbsoluteTimeGetCurrent() <= originUntil
            ? origin : "idle"
        frameDts.append((dtMs, frameOrigin))
        if frameDts.count > 6000 {
            frameDts.removeFirst(1000)
        }
        lock.lock()
        let frame = frameBuckets
        frameBuckets.removeAll()
        lock.unlock()
        let appearNow = appearTotal()
        let matN = appearNow - lastAppearTotal
        lastAppearTotal = appearNow
        // 求和只计顶层桶（嵌套父表排除子桶、
        // 后台桶不入帧桶），>0.05 过滤与帧
        // 行同口径；残差含被过滤小桶与父体
        // 外工作（longResidNote 明示）。
        let topMs = Self.topLevelMs(frame)
        bands.record(dtMs: dtMs,
                     topWorkMs: topMs,
                     origin: frameOrigin,
                     matN: matN)
        if dtMs > 25 {
            longCount += 1
            longMsTotal += dtMs
            longWorkTotal += topMs
        }
        // 长帧构成行：各桶（嵌套子桶同列作
        // 差值判读）+ 顶层和 + 残差 + matN
        // （本帧行物化入窗数）。
        if dtMs > 25, longLines < 20 {
            longLines += 1
            var parts: [String] = []
            for (k, v) in frame.sorted(
                by: { $0.value > $1.value })
            where v > 0.05 {
                parts.append("\(k)=\(fmtMs(v))")
            }
            // 本帧 transform 求值总量（波0 §11）：
            // 子桶逐 src 各 <0.05 时被上行过滤，
            // 总量恒列（细粒度），长帧占比 =
            // geoTransform/ms 直读。
            let geoTransformMs = frame.filter {
                $0.key.hasPrefix("geoTransform-")
            }.values.reduce(0, +)
            parts.append(
                "geoTransform=\(fmtMsFine(geoTransformMs))")
            parts.append("topWork=\(fmtMs(topMs))")
            parts.append("matN=\(matN)")
            let resid = max(0, dtMs - topMs)
            parts.append(
                "unattributed=\(fmtMs(resid))")
            // 长帧构成行分面（287 W9）：带 src，
            // 编辑面升 info 导出可见；每会话上
            // 限 20 行不变，首页维持 trace。
            DiagLog.shared.log(
                source == "editor-scroll" ? .info : .trace,
                "SCROLLPERF frame ms=\(fmtMs(dtMs)) "
                + "src=\(source) "
                + "origin=\(frameOrigin) "
                + parts.joined(separator: " "))
        }
        // 静默收口。
        if CFAbsoluteTimeGetCurrent()
            - lastActivity > 1.2 {
            finish()
        }
    }

    private func makeSnapshot() -> Snapshot {
        var s = Snapshot()
        s.frames = frameDts.count
        s.gt16 = frameDts.filter { $0.ms > 16.7 }.count
        s.gt33 = frameDts.filter { $0.ms > 33 }.count
        s.maxMs = frameDts.map(\.ms).max() ?? 0
        for name in ["finger", "reveal",
                     "compose", "other", "idle"] {
            let dts = frameDts.filter {
                $0.origin == name
            }.map(\.ms).sorted()
            var o = OriginStat()
            o.frames = dts.count
            o.gt33 = dts.filter { $0 > 33 }.count
            o.maxMs = dts.max() ?? 0
            if !dts.isEmpty {
                o.p95Ms = dts[min(
                    dts.count - 1,
                    Int(Double(dts.count) * 0.95))]
            }
            s.origins[name] = o
        }
        if !frameDts.isEmpty {
            let sorted = frameDts.map(\.ms).sorted()
            let idx = min(sorted.count - 1,
                          Int(Double(sorted.count) * 0.95))
            s.p95Ms = sorted[idx]
        }
        lock.lock()
        s.buckets = sessionBuckets
        lock.unlock()
        s.peakWorkMs = s.buckets.values
            .map(\.maxMs).max() ?? 0
        return s
    }

    private func originFields(
        _ s: Snapshot) -> String {
        ["finger", "reveal", "compose",
         "other", "idle"].map { name in
            let o = s.origins[name] ?? OriginStat()
            return "\(name)Frames=\(o.frames) "
                + "\(name)P95=\(fmtMs(o.p95Ms)) "
                + "\(name)Gt33=\(o.gt33)"
        }.joined(separator: " ")
    }

    private func bucketSummary(
        _ buckets: [String: BucketStat]) -> String {
        buckets.sorted(by: { $0.key < $1.key }).map {
            "\($0.key)[\(fmtMs($0.value.totalMs))ms "
            + "n=\($0.value.count) "
            + "max=\(fmtMs($0.value.maxMs))]"
        }.joined(separator: " ")
    }

    private func fmtMs(_ v: Double) -> String {
        String(format: "%.1f", v)
    }

    /// 细粒度毫秒（geoTransform 字段专用）：
    /// 单次求值/每帧量在 µs–0.1ms 级，%.1f
    /// 会把量级判读所需的 0.01 与 0.4 同记
    /// 0.0/0.4 丢分辨；既有字段格式不变。
    private func fmtMsFine(_ v: Double) -> String {
        String(format: "%.3f", v)
    }
}

/// 卡面派生有界缓存（键 = 篇 id + updatedAt + 清单版
/// 本 + 语言 + 本地日 + 时区偏移）：封面探针（块树递归）、摘要
/// （core 摘要剥除全链）、标签（core 扫描）、时间戳
/// （DateFormatter 新建）原本在卡 body 每次求值重算，
/// 滚动中随 cell 物化反复触发；缓存命中后为字典读。
/// 失效面与归组缓存（GroupsKey）同构成：内容变 →
/// updatedAt 变；清单变 → manifestVersion 变；语言/
/// 日界变 → 键变。容量 600 条 FIFO 淘汰（远超一屏行
/// 数、又不随库规模无界增长）。
final class HomeCardDerivations {
    static let shared = HomeCardDerivations()

    private struct Entry {
        var coverFid: String?
        var coverURL: String?
        var summaryImage: String
        var summaryText: String
        var tags: [String]
        var ago: String
    }

    private var entries: [String: Entry] = [:]
    /// tagscan 跃迁账：同篇同结论（hash=1
    /// tags=0）只记首入一行。编辑期每次保存
    /// updatedAt 变键、派生重算，旧形态逐版本
    /// 刷 warn（2026-12-26 真机同篇 22 行）；
    /// 结论跃迁（标签出现/井号消失）清账，
    /// 再入异常态重新记行，判别力不变。
    private var tagscanLogged: Set<String> = []
    private var order: [String] = []
    private let cap = 600

    /// 本地日键：与 ListView.localDayKey 同格式同源
    /// （Calendar.current 本地日界），两处同值。
    private static func dayKey() -> String {
        let c = Calendar.current.dateComponents(
            [.year, .month, .day], from: Date())
        return "\(c.year ?? 0)-\(c.month ?? 0)"
            + "-\(c.day ?? 0)"
    }

    private func entry(for memo: MemoItem,
                       library: Library) -> Entry {
        let key = "\(memo.id)|\(memo.updatedAt)"
            + "|\(library.manifestVersion)"
            + "|\(LangStore.shared.code)"
            + "|\(Self.dayKey())"
            + "|\(Fmt.tzOffsetKey)"
        if let hit = entries[key] { return hit }
        let made = ScrollPerfBuckets.measure("card") {
            // 取材口径（fix_persist_premutation_
            // leak）：未命中重算只读落盘态视图——
            // 旧形态直读活块，编辑防抖窗/写失败
            // 窗内未命中会以未落盘内容按旧
            // updatedAt 键入缓存（S1 分歧驻留）；
            // 落盘后 updatedAt 变键、按新账重算，
            // 成功路径逐值不变。
            let view = library.persistedView(memo)
            let pair = view.coverPair(
                names: library.attachmentNames,
                types: library.attachmentTypes)
            let entry = Entry(
                coverFid: pair.0,
                coverURL: pair.1,
                summaryImage: view.summary(isImage: true),
                summaryText: view.summary(isImage: false),
                tags: view.tags,
                ago: view.ago)
            // 标签派生非事件记行（fix_hashtag_
            // list_surface_20261204 立、fix_
            // hashtag_fullchain_20261204 换基
            // 面，红线第 9 条决策记行）：段落行
            // 内纯文本含 # 却派生零标签 = 扫描
            // 口径外的形态（# 在非段落块 / # 后
            // 无标签字等）——卡面无胶囊的断点
            // 须能靠 Diag 直接读出，不许只剩
            // 「没显示」。记行点 = 派生入缓存的
            // 唯一计算点（每篇每版本一次，常态
            // 零行）；判读：diag_search
            // "HOME tagscan"。基面与派生取材
            // 同面（paraPlainTexts）：旧基面
            // （首子）下分段形态会令记行误触/
            // 漏触，取材修复后两面恒同值。
            if entry.tags.isEmpty,
               view.paraPlainTexts.contains(
                   where: { $0.contains("#") }) {
                if !self.tagscanLogged.contains(memo.id) {
                    self.tagscanLogged.insert(memo.id)
                    DiagLog.shared.log(.warn,
                        "HOME tagscan memo=\(memo.id) "
                        + "hash=1 tags=0 src=home")
                }
            } else {
                self.tagscanLogged.remove(memo.id)
            }
            return entry
        }
        entries[key] = made
        order.append(key)
        if order.count > cap {
            let drop = order.removeFirst()
            entries[drop] = nil
        }
        return made
    }

    // 锁定遮蔽单点（feat/note-lock-ios）：遮蔽
    // 判在访问口而非缓存入账——会话解锁/重锁
    // 不改 updatedAt、缓存键不变，访问口现判
    // 才随会话态即时翻转；缓存内正文派生永不
    // 经本口外泄（封面双 nil、摘要换锁定文案、
    // 标签空集）。首页/搜索/回收站卡同经本口，
    // 零泄漏由构造保证、非逐卡盖字。
    func cover(for memo: MemoItem, library: Library)
        -> (String?, String?) {
        if NoteLockSession.shared.isMasked(memo) {
            return (nil, nil)
        }
        let e = entry(for: memo, library: library)
        return (e.coverFid, e.coverURL)
    }

    func summary(for memo: MemoItem, isImage: Bool,
                 library: Library) -> String {
        if NoteLockSession.shared.isMasked(memo) {
            return Lang.t("lock.masked")
        }
        let e = entry(for: memo, library: library)
        return isImage ? e.summaryImage : e.summaryText
    }

    func tags(for memo: MemoItem, library: Library)
        -> [String] {
        if NoteLockSession.shared.isMasked(memo) {
            return []
        }
        return entry(for: memo, library: library).tags
    }

    /// 标签集逗号连接形（桥面回读口径：home.row
    /// tags 状态键单点消费，无标签为空串）。
    func tagsJoined(for memo: MemoItem,
                    library: Library) -> String {
        tags(for: memo, library: library)
            .joined(separator: ",")
    }

    func ago(for memo: MemoItem, library: Library)
        -> String {
        entry(for: memo, library: library).ago
    }
}

/// 内存驻留量测（phys_footprint，MB）：规模档场景在
/// 各段（种子后/首帧后/滚动后）读数，成规模预算表行。
enum HomePerfMemory {
    static func footprintMB() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.size
                / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) { ptr in
            ptr.withMemoryRebound(
                to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_,
                          task_flavor_t(TASK_VM_INFO),
                          $0, &count)
            }
        }
        guard kr == KERN_SUCCESS else { return -1 }
        return Double(info.phys_footprint) / 1_048_576
    }
}

// ── 标题行布局 Diag 记行闸（fix_card_align_
// native_runtime_20261204，[226]）：布局决定
// （HomeTitleRowMath 输出）是呈现决策点，按
// 诊断全覆盖口径须有 Diag 记行可读——同
// （篇 + 行宽取整 + 标签集）一会话只记一
// 行，防 List 行重演刷满 Diag 容量（2000
// 行）；装机桥验经 diag_search "HOME
// titlerow" 逐卡读数（w / titleW / tagW /
// 每枚胶囊宽+呈现字数）与截图对账。宿主取
// 本文件（首页量测/诊断族），消费点在
// MomentHomeGrid.titleRow。
@MainActor
enum TitleRowDiagGate {
    private static var seen: Set<String> = []

    static func record(memoId: String,
                       rowWidth w: CGFloat,
                       layout: HomeTitleRowMath.Layout,
                       tags: [String]) {
        guard layout.tagAreaWidth > 0 else { return }
        let key = memoId + "|"
            + String(Int(w.rounded())) + "|"
            + tags.joined(separator: "\u{1}")
        if seen.contains(key) { return }
        if seen.count > 512 { seen.removeAll() }
        seen.insert(key)
        let chips = layout.chips.map {
            String(format: "%.1f/%d",
                   $0.width, $0.text.count)
        }.joined(separator: ",")
        DiagLog.shared.log(.trace,
            "HOME titlerow memo=\(memoId)"
            + " w=" + String(format: "%.1f", w)
            + " titleW="
            + String(format: "%.1f", layout.titleWidth)
            + " tagW="
            + String(format: "%.1f", layout.tagAreaWidth)
            + " chips=" + chips)
    }
}

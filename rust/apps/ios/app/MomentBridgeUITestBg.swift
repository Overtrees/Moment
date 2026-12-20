// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 背景转场/首入闪烁场景族 ──
// 自 MomentBridgeUITestChrome.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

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

    /// 苍白判据阈出夹具双色中点派生（线 BU
    /// 锁行为改判）：深盖色与苍白根色亮度
    /// 中点为最近质心分界，夹具色改值时
    /// 阈随之走，不复制 0.65 字面。亮度口径
    /// 与采样面同为 sRGB 加权近似（probe
    /// Luminance 同口径），非引擎相对明度
    /// （线性化）单点，两口径不互冒。
    static func rawLuminance(
        _ r: Double, _ g: Double,
        _ b: Double) -> Double {
        0.2126 * r + 0.7152 * g + 0.0722 * b
    }
    static let paleThreshold: Double = {
        let dark = rawLuminance(0.04, 0.06, 0.16)
        let pale = rawLuminance(0.855, 0.890, 0.941)
        return (dark + pale) / 2
    }()

    @objc private func onTick(_ link: CADisplayLink) {
        beforeSample?(stamps.count)
        let s = sampleFn()
        stamps.append(link.timestamp)
        guard s.luminance >= 0 else { return }
        validTicks += 1
        if s.luminance >= Self.paleThreshold
            || s.statePale {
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
    /// tick ≥10（检出面）；节拍中位 ≤帧间隔×1.26
    /// （帧间隔 + 26% 抖动裕量）为单独的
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
                luminance: BgFlashSampler
                    .rawLuminance(
                        Double(r), Double(g),
                        Double(b)),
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
            // 节拍前提阈出帧间隔派生（线 BU）：
            // 申请上限 120Hz 与设备上限取小，
            // 阈 = 帧间隔 × 1.26 抖动裕量。
            let frameMs = 1000.0
                / Double(min(maxFps, 120))
            let rateThreshold = frameMs * 1.26
            done(Calibration(
                detected: sampler.paleTicks >= 1
                    && sampler.validTicks >= 10,
                rateOk: med > 0
                    && med <= rateThreshold,
                info: info + " rateThresholdMs="
                    + String(
                        format: "%.1f",
                        rateThreshold)))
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
                        "rate premise: median "
                        + "<= frameMs*1.26 (see info)",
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
                        "rate premise: median "
                        + "<= frameMs*1.26 (see info)",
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
#endif

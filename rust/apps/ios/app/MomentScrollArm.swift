// MomentScrollArm.swift：滚动三臂判别原型
// （2026-12-29 用户敲定并行开线；292 真机
// studio p95=131ms、残差 99%，A 案删派发
// 证非大头）。三臂同构建开关、默认关
// （arm=0 现行行为逐字不变，锁 [420] 负
// 对照）：
//  臂0 现行逐块 SwiftUI 子树；
//  臂1 B3 活层栅格：预览盒宿主层
//      shouldRasterize 压平合成，量压平
//      收益上界（判别原型；选区/无障碍/
//      横滚在栅格层下退化，明标不作产品
//      路；B 整行位图栅格已判死——行内
//      UITextView 入 ImageRenderer 变占
//      位图）；
//  臂2 C1-lite：文本型 MD 块（Heading/
//      Para）块内编译属性串入单个只读
//      UITextView，行模型/双栏不动，非文
//      本型（表/公式/代码/列表/引用/
//      callout/脚注/分隔/图/display 公式）
//      分型回退现行。字符点按映射在臂2
//      暂缺（合并串偏移与分组 segs 不对
//      齐），整盒点按回编辑仍在。
// 量帧协议：程序化等速往返滚 ≥600 帧/
// 会话、ABBA 序（0,1,2,2,1,0 为一轮）
// 冷热分开（每臂首会话 cold=1）、mix+
// studio 分开跑，判据 p95≤16.7 且
// gt33≈0，gt8.3 占比同报。触发认
// UserDefaults moment.scrollArmMeasure=1
// （桥/设置开关待 294 裁定），会话行
// SCROLLARM 带 src=scroll-arm。模拟器
// 量帧不冒充真机达标。
import Foundation
import SwiftUI
import UIKit

enum ScrollArm: Int {
    case current = 0
    case snapshot = 1
    case c1lite = 2
}

enum ScrollArmGate {
    static let key = "moment.scrollArm"
    static let measureKey = "moment.scrollArmMeasure"
    static let cyclesKey = "moment.scrollArmCycles"
    /// 默认 0 = 现行；非法值回落现行，
    /// 原型开关永不改变默认生产行为。
    static var current: ScrollArm {
        ScrollArm(rawValue: UserDefaults.standard
            .integer(forKey: key)) ?? .current
    }
    static func set(_ arm: ScrollArm) {
        UserDefaults.standard.set(arm.rawValue,
                                  forKey: key)
    }
    /// ABBA 一轮序（臂序与会话数单源，
    /// 锁 [420] 行为模型镜像本表）。
    static let abba: [ScrollArm] = [
        .current, .snapshot, .c1lite,
        .c1lite, .snapshot, .current,
    ]
    /// 阶段一 2×2 判别模式键（294）：开
    /// 则臂0 固定、条件回文序逐会话退篇
    /// 重进（驱动会话末置下一条件键，
    /// 用户退篇重进配合）；关认三臂 ABBA。
    static let mode2x2Key =
        "moment.scrollMeasure2x2"
    static let condIndexKey =
        "moment.scrollMeasureCondIdx"
    /// 条件表：A 现行/B 恢复整关/C 窗口
    /// 化整关/D 双关（报告字母定义）。
    static let condSeq: [(String, Bool, Bool)] = [
        ("A", false, false), ("B", true, false),
        ("D", true, true), ("C", false, true),
        ("C", false, true), ("D", true, true),
        ("B", true, false), ("A", false, false),
    ]
    static let condSessions = 24
}

/// 窗口化整关判别臂（294）：默认关=
/// LazyVStack 现行；开回 VStack 全常
/// 驻判 287 churn 增量（改善≠根源、
/// 不改善=churn 证伪为主因且 Lazy 净
/// 保护）。桥 toggle 白名单入册置键。
enum ScrollLazyGate {
    static let offKey = "moment.scrollLazyOff"
    static var off: Bool {
        UserDefaults.standard.bool(forKey: offKey)
    }
    static func set(_ v: Bool) {
        UserDefaults.standard.set(v, forKey: offKey)
    }
}

/// C1-lite 编译面：资格判据与属性串构建
/// 单点。资格 = 非空且顶层子块全为
/// Heading/Para 且段内无 Image/display
/// 公式（行内公式附件可入串，不退格）。
enum MdC1Lite {
    static func kind(of raw: Any) -> String? {
        guard let d = raw as? [String: Any]
        else { return nil }
        return d.keys.first
    }
    static func eligible(raws: [Any]) -> Bool {
        guard !raws.isEmpty else { return false }
        for raw in raws {
            guard let k = kind(of: raw),
                  k == "Heading" || k == "Para",
                  let d = raw as? [String: Any],
                  let lv = d[k] as? [String: Any]
            else { return false }
            for s in lv["segs"] as? [Any] ?? [] {
                guard let sd = s as? [String: Any],
                      let sk = sd.keys.first
                else { continue }
                if sk == "Image" { return false }
                if sk == "Math",
                   ((sd["Math"] as? [String: Any])?[
                       "display"] as? Bool) == true {
                    return false
                }
            }
        }
        return true
    }
    /// 全段 segs 拼接（行内公式序号与
    /// inlineMathRanges 同序的输入面）。
    static func allSegs(raws: [Any]) -> [Any] {
        raws.flatMap { raw -> [Any] in
            guard let k = kind(of: raw),
                  let d = raw as? [String: Any],
                  let lv = d[k] as? [String: Any]
            else { return [] }
            return lv["segs"] as? [Any] ?? []
        }
    }
    /// 块内单串：逐子块 MdRender.attributed
    /// （标题字阶/段落基字与现行同源），
    /// 子块间以换行+段前距复刻现行 VStack
    /// spacing 6 与标题额外顶距（11/8/6/5/3
    /// 与编译面标题额外顶距同值）。
    static func attr(raws: [Any], block: BlockState,
                     dark: Bool,
                     textWidth: CGFloat = 0)
        -> NSAttributedString {
        let out = NSMutableAttributedString()
        for (idx, raw) in raws.enumerated() {
            guard let k = kind(of: raw),
                  let d = raw as? [String: Any],
                  let lv = d[k] as? [String: Any]
            else { continue }
            let segs = lv["segs"] as? [Any] ?? []
            let base: UIFont
            var extraTop: CGFloat = 0
            if k == "Heading" {
                let level = lv["level"] as? Int ?? 2
                let style: UIFont.TextStyle =
                    level <= 1 ? .title1
                    : level == 2 ? .title2
                    : level == 3 ? .title3
                    : level == 4 ? .headline
                    : level == 5 ? .subheadline
                    : .footnote
                base = Marks.dynFont(
                    size: T.mdFaceHeadingSize(
                        level: level),
                    weight: .bold, style: style)
                if idx > 0 {
                    extraTop = level <= 1 ? 11
                        : level == 2 ? 8
                        : level == 3 ? 6
                        : level == 4 ? 5 : 3
                }
            } else {
                base = Marks.dynFont(size: 16)
            }
            if idx > 0 {
                let ps = NSMutableParagraphStyle()
                ps.paragraphSpacingBefore =
                    6 + extraTop
                out.append(NSAttributedString(
                    string: "\n",
                    attributes: [
                        .font: base,
                        .paragraphStyle: ps,
                    ]))
            }
            out.append(MdRender.attributed(
                segs, base: base, block: block,
                dark: dark, textWidth: textWidth))
        }
        return out
    }
}

/// 臂1 B3 活层栅格探针：挂预览盒背景，
/// 把宿主层 shouldRasterize 打开压平合成
/// （活视图仍在、只压合成面，量上界）。
/// 拆除即关，开关切回臂0 不留残留。
/// 宿主层范围以日志行 bounds 对账（层若
/// 误盖整页，bounds 远大于行高即判读
/// 作废、不冒充行级压平）。
struct MdRasterizeProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.isUserInteractionEnabled = false
        v.backgroundColor = .clear
        return v
    }
    func updateUIView(_ uiView: UIView,
                      context: Context) {
        DispatchQueue.main.async {
            guard let host = uiView.superview
            else { return }
            host.layer.shouldRasterize = true
            host.layer.rasterizationScale =
                UIScreen.main.scale
            DiagLog.shared.logOnce(
                "scrollarm-raster-host", .info,
                "SCROLLARM raster host="
                + "\(type(of: host)) bounds="
                + "\(Int(host.bounds.width))x"
                + "\(Int(host.bounds.height)) "
                + "src=scroll-arm")
        }
    }
    static func dismantleUIView(
        _ uiView: UIView, coordinator: ()) {
        uiView.superview?.layer
            .shouldRasterize = false
    }
}

/// 量帧驱动：等速往返滚 + 帧时收集。
/// 单实例守卫，跑完清触发键、臂回 0。
final class ScrollArmMeasure: NSObject {
    static let shared = ScrollArmMeasure()
    private var link: CADisplayLink?
    private weak var host: UIView?
    /// 会话期捕获的滚动面（294 量帧驱动
    /// 缺陷根治）：旧形逐帧认弱引用行宿主
    /// 沿 superview 链找滚动面，落定窗内
    /// 恢复落位滚动回收触发行后宿主即死，
    /// tick 恒空转、running 不清、begin 后
    /// 无下文（21:45 真机实证）。滚动面
    /// 本体随编辑页存活，会话起捕获后认
    /// 它滚，行回收不再断链；面消失（退
    /// 篇）走 abort 有界收口不卡死。
    private weak var scrollView: UIScrollView?
    private var svWaitFrames = 0
    private var scrollStarted = false
    private var skipBgFrames = 0
    private var seedKind = "other"
    private var queue: [ScrollArm] = []
    private var seenArms: Set<Int> = []
    private var dts: [Double] = []
    private var lastTs: CFTimeInterval = 0
    private var dir: CGFloat = 1
    private var running = false
    /// 等速 600pt/s、每会话 ≥600 帧
    /// （协议单源，锁 [420] 镜像）。
    static let speed: CGFloat = 600
    static let minFrames = 600

    private var matRowsFn: () -> Int = { 0 }
    private var blocksN = 0
    private var mode2x2 = false
    private var condIdx = 0
    private var condName = "-"
    private var matRows0 = 0
    private var appearBlk0 = 0
    private var appearMd0 = 0
    private var startY = 0
    private var flips = 0
    private var entryBlockMs = 0
    private var settleStart = 0.0

    func maybeStart(host: UIView, seedKind: String,
                    matRows: @escaping () -> Int,
                    blocks: Int) {
        guard !running,
              UserDefaults.standard.bool(
                  forKey: ScrollArmGate.measureKey)
        else { return }
        running = true
        self.host = host
        // 宿主在位当拍捕获滚动面（行未回收
        // 前），落定后只认捕获面。
        scrollView = HostScroll.view(from: host)
        self.seedKind = seedKind
        matRowsFn = matRows
        blocksN = blocks
        mode2x2 = UserDefaults.standard.bool(
            forKey: ScrollArmGate.mode2x2Key)
        if mode2x2 {
            // 阶段一：臂0 固定，条件键已由
            // 篇外/上会话末置好（首会话 A
            // 双关默认），本会话只跑一轮，
            // 末置下一条件待退篇重进。
            ScrollArmGate.set(.current)
            condIdx = UserDefaults.standard.integer(
                forKey: ScrollArmGate.condIndexKey)
            guard condIdx
                < ScrollArmGate.condSessions
            else { finishAll(); return }
            condName = ScrollArmGate
                .condSeq[condIdx % 8].0
            queue = [.current]
            DiagLog.shared.log(.info,
                "SCROLLARM begin2x2 seedKind="
                + "\(seedKind) cond=\(condName) "
                + "idx=\(condIdx) "
                + "restoreOff="
                + "\(ScrollRestoreGate.off ? 1 : 0) "
                + "lazyOff="
                + "\(ScrollLazyGate.off ? 1 : 0) "
                + "src=scroll-arm")
        } else {
            // cycles 缺省 3（294：ABBA×3=18
            // 会话/每臂 6 会话，冷热分账样本
            // 量）；显式置键仍认置值、下限 1。
            let cyclesRaw = UserDefaults.standard
                .object(forKey: ScrollArmGate.cyclesKey)
                as? Int
            let cycles = max(1, cyclesRaw ?? 3)
            queue = Array(
                repeating: ScrollArmGate.abba,
                count: cycles).flatMap { $0 }
            DiagLog.shared.log(.info,
                "SCROLLARM begin seedKind="
                + "\(seedKind) "
                + "sessions=\(queue.count) "
                + "src=scroll-arm")
        }
        seenArms = []
        nextSession()
    }

    private func finishAll() {
        ScrollArmGate.set(.current)
        UserDefaults.standard.set(
            false, forKey: ScrollArmGate.measureKey)
        UserDefaults.standard.set(
            false, forKey: ScrollArmGate.mode2x2Key)
        UserDefaults.standard.set(
            0, forKey: ScrollArmGate.condIndexKey)
        UserDefaults.standard.set(
            false, forKey: ScrollRestoreGate.offKey)
        ScrollLazyGate.set(false)
        scrollView = nil
        running = false
        DiagLog.shared.log(.info,
            "SCROLLARM done seedKind=\(seedKind) "
            + "src=scroll-arm")
    }

    private func nextSession() {
        guard !queue.isEmpty else {
            finishAll()
            return
        }
        let arm = queue.removeFirst()
        ScrollArmGate.set(arm)
        dts = []
        dir = 1
        flips = 0
        lastTs = 0
        // 落定：2×2 认 1.8s（恢复重试窗
        // 1.5s 外+余量），三臂认 0.6s；
        // 实际延迟超落定量=进入阻塞成本
        // （resident 臂同报防成本搬移）。
        let settle = mode2x2 ? 1.8 : 0.6
        settleStart = CFAbsoluteTimeGetCurrent()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + settle) { [weak self] in
            guard let self else { return }
            entryBlockMs = max(0, Int(
                (CFAbsoluteTimeGetCurrent()
                    - settleStart - settle) * 1000))
            matRows0 = matRowsFn()
            appearBlk0 = ScrollPerfBuckets
                .cumulative("blockRowAppear")
            appearMd0 = ScrollPerfBuckets
                .cumulative("mdPreviewAppear")
            if scrollView == nil {
                scrollView =
                    HostScroll.view(from: host)
            }
            if let sv = scrollView {
                startY = Int(sv.contentOffset.y)
            }
            svWaitFrames = 0
            scrollStarted = false
            skipBgFrames = 0
            DiagLog.shared.log(.info,
                "SCROLLARM settle cond="
                + "\(mode2x2 ? condName : "-") "
                + "idx=\(condIdx) "
                + "svFound=\(scrollView != nil ? 1 : 0) "
                + "hostAlive=\(host != nil ? 1 : 0) "
                + "entryBlockMs=\(entryBlockMs) "
                + "src=scroll-arm")
            let l = CADisplayLink(
                target: self,
                selector: #selector(self.tick(_:)))
            l.add(to: .main, forMode: .common)
            self.link = l
            self.currentArm = arm
        }
    }
    private var currentArm: ScrollArm = .current

    /// 有界 abort：清 link 与 running、
    /// 保留触发键与 condIdx，退篇重进可
    /// 重试本会话；原因记行分责（无滚动
    /// 面/面消失/无可滚范围），不静默卡死。
    private func abort(reason: String) {
        link?.invalidate()
        link = nil
        running = false
        DiagLog.shared.log(.info,
            "SCROLLARM abort cond="
            + "\(mode2x2 ? condName : "-") "
            + "idx=\(condIdx) frames=\(dts.count) "
            + "reason=\(reason) src=scroll-arm")
    }

    @objc private func tick(_ l: CADisplayLink) {
        defer { lastTs = l.timestamp }
        guard lastTs > 0 else { return }
        if scrollView == nil {
            scrollView = HostScroll.view(from: host)
        }
        guard let sv = scrollView,
              sv.window != nil else {
            // 滚动面未捕获/已消失：有界等待
            // 约 3s（180 帧）后 abort，不空转。
            svWaitFrames += 1
            if svWaitFrames > 180 {
                abort(reason: scrollStarted
                    ? "sv-gone" : "no-scroll-view")
            }
            return
        }
        let dt = l.timestamp - lastTs
        // 后台返回的长间隔不入帧账不跳滚
        // （display link 后台暂停、回前台
        // 首拍 dt 为后台时长，入账污染 p95）。
        if dt > 0.1 {
            skipBgFrames += 1
            return
        }
        let lo = -sv.adjustedContentInset.top
        let hi = max(lo, sv.contentSize.height
            - sv.bounds.height
            + sv.adjustedContentInset.bottom)
        if !scrollStarted {
            scrollStarted = true
            DiagLog.shared.log(.info,
                "SCROLLARM scroll-start cond="
                + "\(mode2x2 ? condName : "-") "
                + "idx=\(condIdx) "
                + "startY=\(Int(sv.contentOffset.y)) "
                + "range=\(Int(hi - lo)) "
                + "viewH=\(Int(sv.bounds.height)) "
                + "src=scroll-arm")
            if hi - lo < 10 {
                abort(reason: "no-range")
                return
            }
        }
        dts.append(dt * 1000)
        var y = sv.contentOffset.y
            + dir * Self.speed * CGFloat(dt)
        if y >= hi { y = hi; dir = -1; flips += 1 }
        if y <= lo { y = lo; dir = 1; flips += 1 }
        sv.setContentOffset(
            CGPoint(x: sv.contentOffset.x, y: y),
            animated: false)
        if dts.count >= Self.minFrames {
            link?.invalidate()
            link = nil
            report(range: hi - lo,
                   viewH: sv.bounds.height)
            DiagLog.shared.log(.info,
                "SCROLLARM session-done cond="
                + "\(mode2x2 ? condName : "-") "
                + "idx=\(condIdx) frames=\(dts.count) "
                + "skipBg=\(skipBgFrames) "
                + "src=scroll-arm")
            if mode2x2 {
                advanceCond(sv: sv, hi: hi)
            } else {
                nextSession()
            }
        }
    }

    /// 2×2 会话末：回位到底标准化锚位
    /// （退篇 capture 认底锚、深锚同篇
    /// 同位），置下一条件双键+索引，
    /// 待用户退篇重进跑下一会话；24
    /// 会话满清键收口。
    private func advanceCond(sv: UIScrollView,
                             hi: CGFloat) {
        sv.setContentOffset(
            CGPoint(x: sv.contentOffset.x, y: hi),
            animated: false)
        let next = condIdx + 1
        if next >= ScrollArmGate.condSessions {
            finishAll()
            return
        }
        let c = ScrollArmGate.condSeq[next % 8]
        UserDefaults.standard.set(
            c.1, forKey: ScrollRestoreGate.offKey)
        ScrollLazyGate.set(c.2)
        UserDefaults.standard.set(
            next, forKey: ScrollArmGate.condIndexKey)
        scrollView = nil
        running = false
        DiagLog.shared.log(.info,
            "SCROLLARM next2x2 cond=\(c.0) "
            + "idx=\(next) action=exit-reenter "
            + "src=scroll-arm")
    }

    private func report(range: CGFloat,
                        viewH: CGFloat) {
        let sorted = dts.sorted()
        let p95 = sorted.isEmpty ? 0
            : sorted[min(sorted.count - 1,
                         Int(Double(sorted.count)
                             * 0.95))]
        let gt33 = dts.filter { $0 > 33 }.count
        let gt83 = dts.filter { $0 > 8.3 }.count
        let cold = mode2x2
            ? condIdx < 4
            : !seenArms.contains(currentArm.rawValue)
        seenArms.insert(currentArm.rawValue)
        let appearBlk = ScrollPerfBuckets
            .cumulative("blockRowAppear") - appearBlk0
        let appearMd = ScrollPerfBuckets
            .cumulative("mdPreviewAppear") - appearMd0
        // churn 可判门（A/B 窗口化在位会话
        // 验）：range 够、appear 合计够、
        // 起滚未全物化；门不过 lazy 判读
        // 记未测不记无效。C/D resident
        // 全物化为预期，门记 na。
        let lazy = ScrollLazyGate.off
        let gate = lazy ? "na"
            : (range >= 0.8 * viewH
               && appearBlk + appearMd >= blocksN
               && matRows0 < blocksN)
                ? "pass" : "fail-unmeasured"
        DiagLog.shared.log(.info,
            "SCROLLARM session arm="
            + "\(currentArm.rawValue) "
            + "cond=\(mode2x2 ? condName : "-") "
            + "seedKind=\(seedKind) "
            + "cold=\(cold ? 1 : 0) "
            + "frames=\(dts.count) "
            + "p95=\(String(format: "%.1f", p95)) "
            + "gt33=\(gt33) "
            + "gt8pct="
            + "\(dts.isEmpty ? 0 : gt83 * 100 / dts.count) "
            + "range=\(Int(range)) "
            + "viewH=\(Int(viewH)) "
            + "startY=\(startY) flips=\(flips) "
            + "restoreOff="
            + "\(ScrollRestoreGate.off ? 1 : 0) "
            + "lazyOff=\(lazy ? 1 : 0) "
            + "matRows0=\(matRows0) "
            + "matRows1=\(matRowsFn()) "
            + "blocks=\(blocksN) "
            + "appearBlk=\(appearBlk) "
            + "appearMd=\(appearMd) "
            + "entryBlockMs=\(entryBlockMs) "
            + "churnGate=\(gate) "
            + "src=scroll-arm")
    }
}

// ── SCROLLPERF 分带账（308 扩桶判别，
// 2026-12-31）：306 真机 B 开三篇 finger
// p95=20.8、gt33≈0，稳态税约 4.1ms；
// 旧长帧归因只统计 dt>25ms 帧，p95 所在
// 16.7–25ms 带无构成账、残差不可外推。
// 本账只扩量测不动产品行为：三带帧数+
// 帧时+顶层桶工作和（残差=帧时-工作，
// 口径同 longResidNote）、dt 累计直方图、
// gt8.3 占比、入窗/无入窗 finger 帧分开
// p95（物化 churn 假说判别：入窗帧 p95
// 显著高于无入窗才支持 churn 为稳态税
// 主源，两者同档则证伪转查合成/观察者）。
// 计数税：每帧常数次整数/浮点累加，
// finger 帧多存一个 Double 入分账数组
// （与 frameDts 同量级），会话收口排序
// 一次；未起臂零执行（tick 只在会话内）。
struct ScrollBandLedger {
    struct Band {
        var frames = 0
        var dtMs = 0.0
        var workMs = 0.0
    }
    private(set) var band167_25 = Band()
    private(set) var band25_33 = Band()
    private(set) var band33p = Band()
    private(set) var histLe84 = 0
    private(set) var histLe167 = 0
    private(set) var histLe209 = 0
    private(set) var histLe25 = 0
    private(set) var histLe333 = 0
    private(set) var histGt333 = 0
    private(set) var gt83 = 0
    private var matFingerDts: [Double] = []
    private var noMatFingerDts: [Double] = []

    mutating func record(dtMs: Double,
                         topWorkMs: Double,
                         origin: String,
                         matN: Int) {
        if dtMs <= 8.4 { histLe84 += 1 }
        if dtMs <= 16.7 { histLe167 += 1 }
        if dtMs <= 20.9 { histLe209 += 1 }
        if dtMs <= 25 { histLe25 += 1 }
        if dtMs <= 33.3 {
            histLe333 += 1
        } else {
            histGt333 += 1
        }
        if dtMs > 8.3 { gt83 += 1 }
        if dtMs > 16.7, dtMs <= 25 {
            band167_25.frames += 1
            band167_25.dtMs += dtMs
            band167_25.workMs += topWorkMs
        } else if dtMs > 25, dtMs <= 33 {
            band25_33.frames += 1
            band25_33.dtMs += dtMs
            band25_33.workMs += topWorkMs
        } else if dtMs > 33 {
            band33p.frames += 1
            band33p.dtMs += dtMs
            band33p.workMs += topWorkMs
        }
        // 入窗分账只认 finger：idle 尾帧与
        // reveal/compose 帧混入会稀释判别。
        if origin == "finger" {
            if matN > 0 {
                matFingerDts.append(dtMs)
            } else {
                noMatFingerDts.append(dtMs)
            }
        }
    }

    static func p95(_ dts: [Double]) -> Double {
        guard !dts.isEmpty else { return 0 }
        let s = dts.sorted()
        return s[min(s.count - 1,
                     Int(Double(s.count) * 0.95))]
    }

    /// 会话行扩桶字段（缺席记 0，零值可读）：
    /// churn 三计数认既有桶（rowSnap 已有
    /// 显式字段不重复），量测税自报认
    /// churnNote（起臂才 stamp、未起臂零
    /// 时间读，与既有桶同门控）。
    func fields(
        maxFps: Int, frames: Int,
        buckets: [String: ScrollFrameMeter
            .BucketStat]) -> String {
        func f(_ v: Double) -> String {
            String(format: "%.1f", v)
        }
        func band(_ name: String,
                  _ b: Band) -> String {
            "\(name)N=\(b.frames) "
                + "\(name)Ms=\(f(b.dtMs)) "
                + "\(name)WorkMs=\(f(b.workMs)) "
                + "\(name)ResidMs="
                + f(max(0, b.dtMs - b.workMs))
        }
        let upd = buckets["mdUpdateUIView"]
        let grpMs = buckets.filter { $0.key.hasPrefix("mdBody-") }.values.reduce(0) { $0 + $1.totalMs }
        let grpN = buckets.filter { $0.key.hasPrefix("mdBody-") }.values.reduce(0) { $0 + $1.count }
        return "maxFps=\(maxFps) "
            + "gt83=\(gt83) gt83Pct="
            + "\(frames > 0 ? gt83 * 100 / frames : 0) "
            + "histLe84=\(histLe84) "
            + "histLe167=\(histLe167) "
            + "histLe209=\(histLe209) "
            + "histLe25=\(histLe25) "
            + "histLe333=\(histLe333) "
            + "histGt333=\(histGt333) "
            + band("band167_25", band167_25) + " "
            + band("band25_33", band25_33) + " "
            + band("band33p", band33p) + " "
            + "matFingerN=\(matFingerDts.count) "
            + "matFingerP95="
            + f(Self.p95(matFingerDts)) + " "
            + "noMatFingerN=\(noMatFingerDts.count) "
            + "noMatFingerP95="
            + f(Self.p95(noMatFingerDts)) + " "
            + "mdUpdateUIViewMs="
            + f(upd?.totalMs ?? 0) + " "
            + "mdUpdateUIViewN=\(upd?.count ?? 0) "
            + "mdCompileMs="
            + f(grpMs) + " "
            + "mdCompileN=\(grpN) "
            + "churnNote=armedOnly-stamp"
    }
}

// ── 残差分责诊断臂（309，用户 2027-01-01
// 「还是没分到」令开线）：308 三篇 finger
// p95=20.8 未达 16.7，16.7–25 带 work
// 仅 4–11ms、resid 约 96% 无账，指向
// 玻璃合成面或系统 VRR 降档、现有桶分
// 不清。两臂默认关=现行逐字不变，只量
// Δ 不改默认；臂态起臂快照入会话行
// （armGlass/armSb），中途置键不污染本
// 会话判读。判别矩阵：
//  臂G 玻璃整关（ultraThinMaterial 内容
//    面+控件系统玻璃同退实色 parity 面）：
//    Δp95≥一档（20.8→16.7）或 band167_25
//    ResidMs 降≥50% ⇒ 玻璃合成为残差主
//    源；Δ 落噪声（p95 同档且 Resid 变化
//    <20%）⇒ 玻璃证伪（与波0 去玻璃
//    ABBA 噪声带结论互证）。
//  臂S 状态栏评估整关（evaluate 早退冻
//    结末态）：sbEval 桶已量 0–0.2ms/帧，
//    预期 Δ≈0；若 Δ 显著 ⇒ 评估的桶外
//    副作用（采样链/发布 churn）为源，
//    转查 sbSample 链；Δ≈0 ⇒ 状态栏
//    逐帧评估正式销项。
//  双臂同开仍 p95=20.8 且 comp 计数与
//    现行同量级 ⇒ 残差认系统 VRR 降档/
//    渲染服务器，app 侧无可削项，判据
//    改认 gt33/hitch 不再追 16.7 档。
// AB 协议：同篇同速同程 ABBA（关-开-
// 开-关），每会话 finger≥300 帧，冷首
// 会话弃，认 fingerP95/band167_25ResidMs
// /fingerGt33 三数。
enum ScrollDiagArms {
    static let glassOffKey = "moment.diagGlassOff"
    static let sbOffKey = "moment.diagSbOff"
    static let hz120Key = "moment.diag120Hz"
    static var glassOff: Bool {
        UserDefaults.standard.bool(forKey: glassOffKey)
    }
    static var sbOff: Bool {
        UserDefaults.standard.bool(forKey: sbOffKey)
    }
    /// 臂H 120Hz 提示（用户 09:03 裁定A）：
    /// 量测链 CADisplayLink 挂 80–120
    /// preferredFrameRateRange 只量 Δ 不改
    /// 默认呈现（生产三链未设提示、
    /// CADisableMinimumFrameDurationOnPhone
    /// 已在生产包）。判据：histLe84 占比显
    /// 著升且 fingerP95≤16.7、gt33 不劣化
    /// ⇒ 常驻提示可行；8.3 带不升或 gt33
    /// 升 ⇒ resid 在合成面、回玻璃臂判读。
    static var hz120: Bool {
        UserDefaults.standard.bool(forKey: hz120Key)
    }
    /// 起臂快照串（会话行单点拼入）。
    static func snapshotFields() -> String {
        "armGlass=\(glassOff ? "off" : "on") "
            + "armSb=\(sbOff ? "off" : "on") "
            + "armHz=\(hz120 ? "120" : "def")"
    }
}

/// 合成面帧账 census（309 ③）：会话收口
/// 一次遍历 keyWindow 图层树计数（非逐
/// 帧，零滚动期税）：总层/遮罩/投影/
/// 栅格化/半透明/滤镜。判读：臂G 开后
/// compTranslucent/compFilter 应显著降，
/// 不降=玻璃面未真退（臂失效先查此账，
/// 不拿 Δ≈0 误判玻璃证伪）；双臂同开
/// comp 与现行同量级且 resid 不降 ⇒
/// 系统侧。离屏渲染无公开计数 API，认
/// mask+shadow+raster+filter 四代理项。
enum CompositeCensus {
    static func fields() -> String {
        var layers = 0, mask = 0, shadow = 0
        var raster = 0, translucent = 0, filter = 0
        let scenes = UIApplication.shared
            .connectedScenes.compactMap {
                $0 as? UIWindowScene }
        let windows = scenes.flatMap(\.windows)
        var stack: [CALayer] = windows.map(\.layer)
        while let l = stack.popLast() {
            layers += 1
            if l.mask != nil { mask += 1 }
            if l.shadowOpacity > 0 { shadow += 1 }
            if l.shouldRasterize { raster += 1 }
            if l.opacity < 1 { translucent += 1 }
            if let f = l.filters, !f.isEmpty {
                filter += 1
            }
            if let subs = l.sublayers {
                stack.append(contentsOf: subs)
            }
        }
        return "compLayers=\(layers) "
            + "compMask=\(mask) "
            + "compShadow=\(shadow) "
            + "compRaster=\(raster) "
            + "compTranslucent=\(translucent) "
            + "compFilter=\(filter)"
    }
}

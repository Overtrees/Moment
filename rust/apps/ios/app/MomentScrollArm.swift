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
    /// 与 headingExtraTop 同值）。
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

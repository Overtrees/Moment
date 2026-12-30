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
// 波0 单宿主判别模式：moment.singleHost-
// Measure 与 scrollArmMeasure 同置驱动
// [现行,原型,原型,现行]×cycles ABBA，
// 驱动自动翻 moment.singleHostProto 键、
// 逐会话重捕获表面、落定 1.8s 起滚归一
// 顶，跑完/abort 强制关 proto 键；臂0
// 恢复窗口化生产默认（lazyOff 关）。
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
    /// 单宿主判别模式账：proto 队列与现行
    /// 臂队列并行消费；表面逐会话重捕获
    /// （臂切换旧面回收，onAppear 登记新面
    /// 入 pending，落定拍认 pending 不认
    /// 会话起捕获的陈旧面）。
    private var singleHostMode = false
    private var protoQueue: [Bool] = []
    private var currentProto = false
    private var seenProto: Set<Bool> = []
    private weak var pendingSurface: UIScrollView?
    private weak var pendingHost: UIView?
    private var rebuilds0 = 0

    func maybeStart(host: UIView, seedKind: String,
                    matRows: @escaping () -> Int,
                    blocks: Int) {
        if running {
            // 臂切换后新面 onAppear 登记：
            // 逐会话重捕获的表面来源（原型面
            // 直认 UIScrollView、现行面认宿主
            // 沿链找 SwiftUI 滚动面）。
            if singleHostMode {
                noteSurface(host: host)
            }
            return
        }
        guard UserDefaults.standard.bool(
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
        singleHostMode = !mode2x2
            && SingleHostGate.measureOn
        if singleHostMode,
           !SingleHostGate.seedEligible(seedKind) {
            // 非种子永不入原型：量帧不启动，
            // 键保留待进种子篇（logOnce 防
            // onAppear 逐行刷账）。
            singleHostMode = false
            running = false
            DiagLog.shared.logOnce(
                "single-host-measure-skip-"
                    + seedKind, .info,
                "SINGLEHOST measure-skip "
                + "seedKind=\(seedKind) "
                + "src=single-host-proto")
            return
        }
        if singleHostMode {
            // ABBA：[现行,原型,原型,现行]×
            // cycles（缺省 3 = 12 会话/篇，
            // 冷热分账：首现行/首原型 cold）。
            let cyclesRaw = UserDefaults.standard
                .object(forKey: ScrollArmGate.cyclesKey)
                as? Int
            let cycles = max(1, cyclesRaw ?? 3)
            protoQueue = Array(
                repeating: [false, true, true, false],
                count: cycles).flatMap { $0 }
            queue = Array(
                repeating: ScrollArm.current,
                count: protoQueue.count)
            seenProto = []
            DiagLog.shared.log(.info,
                "SCROLLARM beginSingleHost "
                + "seedKind=\(seedKind) "
                + "sessions=\(queue.count) "
                + "src=scroll-arm")
        } else if mode2x2 {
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

    /// 表面登记（noteSurface）：原型承载/
    /// 现行预览 onAppear 经 maybeStart 转入
    /// 本点，落定拍逐会话重捕获认最新登记。
    func noteSurface(host: UIView) {
        if let sv = host as? UIScrollView {
            pendingSurface = sv
        } else {
            pendingHost = host
        }
    }

    /// 逐会话重捕获单点（落定拍与 tick 重
    /// 试同认）：原型臂认登记表/pending 原
    /// 型面；编译整篇回退时原型面不入席、
    /// 现行面在席，认 pending 宿主沿链的
    /// 回退宿主滚动面滚（295 判读红：旧形
    /// 原型臂只认原型面，fallback 臂
    /// svFound=0 有界 abort，ABBA 整轮作
    /// 废）。回退会话行认 fallback/hostKind
    /// =fallback 分账，不冒充原型帧账。现
    /// 行臂认 pending 宿主沿链。陈旧面不
    /// 跨臂复用：登记表面已 dismantle 清空。
    private func recaptureSurface()
        -> UIScrollView? {
        if currentProto,
           let proto = SingleHostRegistry.shared
               .surface ?? pendingSurface,
           proto.window != nil {
            return proto
        }
        return HostScroll.view(from: pendingHost)
            ?? HostScroll.view(from: host)
    }

    private func finishAll() {
        if singleHostMode {
            // 跑完强制关 proto+measure 双键，
            // 不留原型面在生产路径。
            SingleHostGate.setProto(false)
            SingleHostGate.setMeasure(false)
            singleHostMode = false
            protoQueue = []
        }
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
        if singleHostMode {
            currentProto = protoQueue.isEmpty
                ? false : protoQueue.removeFirst()
            // 臂0 恢复窗口化生产默认：现行
            // 会话恒 LazyVStack+臂0，原型会话
            // 同关三臂开关只翻 proto 键。
            ScrollLazyGate.set(false)
            SingleHostGate.setProto(currentProto)
            rebuilds0 = SingleHostCompile.rebuilds
            DiagLog.shared.log(.info,
                "SCROLLARM session-arm proto="
                + "\(currentProto ? 1 : 0) "
                + "seedKind=\(seedKind) "
                + "src=scroll-arm")
        }
        dts = []
        dir = 1
        flips = 0
        lastTs = 0
        // 落定：2×2 认 1.8s（恢复重试窗
        // 1.5s 外+余量），三臂认 0.6s；
        // 实际延迟超落定量=进入阻塞成本
        // （resident 臂同报防成本搬移）。
        let settle = (mode2x2 || singleHostMode)
            ? 1.8 : 0.6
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
            if singleHostMode {
                scrollView = recaptureSurface()
            } else if scrollView == nil {
                scrollView =
                    HostScroll.view(from: host)
            }
            if let sv = scrollView {
                if singleHostMode {
                    // 起滚归一顶：两臂同起位，
                    // startY 入账认归一后顶位。
                    let lo = -sv.adjustedContentInset
                        .top
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: lo),
                        animated: false)
                }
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
        if singleHostMode {
            // abort 强制关 proto 键；measure
            // 双键同清——翻回现行面触发预览
            // onAppear，若键保留即同篇自重启
            // 成环，重试认桥重新置键。
            SingleHostGate.setProto(false)
            SingleHostGate.setMeasure(false)
            UserDefaults.standard.set(
                false,
                forKey: ScrollArmGate.measureKey)
            singleHostMode = false
            protoQueue = []
        }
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
            scrollView = singleHostMode
                ? recaptureSurface()
                : HostScroll.view(from: host)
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

    /// 单宿主会话行扩字段（非单宿主模式
    /// 空串、现行会话行逐字不变）：proto/
    /// hostKind/tk2/viewportLen/contentH/
    /// faceN/attrLen/mathPending/rebuilds
    /// （本会话增量）/fallback。现行臂
    /// hostKind=swiftui、面账零值。
    private func singleHostFields(
        range: CGFloat) -> String {
        guard singleHostMode else { return "" }
        if currentProto {
            let snap = SingleHostRegistry.shared
                .snapshot()
            return "proto=1 "
                + "hostKind=\(snap.hostKind) "
                + "tk2=\(snap.tk2) "
                + "viewportLen=\(snap.viewportLen) "
                // 回退宿主无原型面账：contentH
                // 认实滚面 range+viewH（同现行
                // 臂口径），不记 0 冒充空篇。
                + "contentH="
                + "\(snap.tk2 == 1 ? snap.contentH : Int(range + viewHCache)) "
                + "faceN=\(snap.faceN) "
                + "attrLen=\(snap.attrLen) "
                + "mathPending=\(snap.mathPending) "
                + "foldingN=\(snap.foldingN) "
                + "rebuilds="
                + "\(SingleHostCompile.rebuilds - rebuilds0) "
                + "fallback=\(snap.fallback) "
        }
        return "proto=0 hostKind=swiftui tk2=0 "
            + "viewportLen=-1 "
            + "contentH=\(Int(range + viewHCache)) "
            + "faceN=0 attrLen=0 mathPending=0 "
            + "foldingN=0 "
            + "rebuilds=0 fallback=- "
    }
    private var viewHCache: CGFloat = 0

    private func report(range: CGFloat,
                        viewH: CGFloat) {
        viewHCache = viewH
        let sorted = dts.sorted()
        let p95 = sorted.isEmpty ? 0
            : sorted[min(sorted.count - 1,
                         Int(Double(sorted.count)
                             * 0.95))]
        let gt33 = dts.filter { $0 > 33 }.count
        let gt83 = dts.filter { $0 > 8.3 }.count
        let cold = mode2x2
            ? condIdx < 4
            : singleHostMode
                ? !seenProto.contains(currentProto)
                : !seenArms.contains(
                    currentArm.rawValue)
        seenArms.insert(currentArm.rawValue)
        seenProto.insert(currentProto)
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
        let gate = singleHostMode && currentProto
            ? "na-proto"
            : lazy ? "na"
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
            // 内容层去玻璃态入会话行（波0
            // §13）：无此字段 A/B 日志不可判读。
            + "contentGlass="
            + (ContentGlassGate.off ? "off " : "on ")
            + singleHostFields(range: range)
            + "src=scroll-arm")
    }
}

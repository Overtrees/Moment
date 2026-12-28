// ── 首页滚动探针/页眉数学/偏移消毒器（上帝文件第二轮拆分 自 MomentHome.swift 迁出，
// 纯搬移零行为变更；访问级变更与只移证明见本线交付报告） ──
import Foundation
import SwiftUI
import UIKit

/// 门带须两读确认、毛刺废弃记 Diag 行），呈现层
/// compactP 收敛为纯函数 HomeHeaderMath（见下）。
struct HomeScrollProbe: UIViewRepresentable {
    /// 形态切换待恢复距顶量消费口（捕获单点
    /// syncHomeSize、持有 HomeScrollOffset）：
    /// 挂载新滚动面时取走并恢复，nil 恒无事。
    var restore: () -> CGFloat? = { nil }
    var onScroll: (CGFloat) -> Void

    func makeUIView(context: Context) -> ProbeView {
        let v = ProbeView()
        v.isUserInteractionEnabled = false
        v.onScroll = onScroll
        v.restore = restore
        return v
    }

    func updateUIView(_ v: ProbeView, context: Context) {
        v.onScroll = onScroll
        v.restore = restore
        v.tryAttach()
    }

    final class ProbeView: UIView {
        var onScroll: ((CGFloat) -> Void)?
        var restore: (() -> CGFloat?)?
        /// 本次挂载待落定的恢复目标（内容高未
        /// 落定时首设被钳，120ms 复读拍重试
        /// 一次后清零，不与用户滚动抢位）。
        private var restoreTarget: CGFloat?
        private weak var scrollView: UIScrollView?
        private var offsetObs: NSKeyValueObservation?
        private var insetObs: NSKeyValueObservation?
        /// 出口消毒状态机（fix_home_header_vanish）：
        /// 全部原始读数经它才许发布到呈现层。
        private var sanitizer = ScrollOffsetSanitizer()
        /// 入树等待登记（补丁债偿还批一 A-5）：滚动
        /// 视图未入子树时经 ViewTreeWait 等待，达成
        /// 或离窗时注销；非空即等待中（防重复登记）。
        private var treeWait: ViewTreeWait.Token?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window == nil {
                detach()
            } else {
                tryAttach()
            }
        }

        func tryAttach() {
            guard window != nil else { return }
            if let sv = scrollView, sv.window != nil {
                return
            }
            detach()
            guard let root = owningRootView(),
                  let found = Self.findScroll(root) else {
                // 滚动视图尚未落定（形态切换同周期）：
                // 经入树等待共享工具（ViewTreeWait）等
                // 其入树——逐帧复查、到期（1s，与旧
                // 20×0.05 同预算）静默降级（scroll-
                // Offset 保持 0、页眉恒展开，后续
                // update/入窗仍可再驱动本函数）。旧
                // 定时重试已收口（补丁债偿还批一
                // A-5）。
                if treeWait == nil {
                    treeWait = ViewTreeWait.shared.wait(
                        condition: { [weak self] in
                            guard let self,
                                  let root =
                                    self.owningRootView()
                            else { return false }
                            return Self.findScroll(root)
                                != nil
                        },
                        action: { [weak self] in
                            self?.treeWait = nil
                            self?.tryAttach()
                        })
                }
                return
            }
            if let t = treeWait {
                ViewTreeWait.shared.cancel(t)
                treeWait = nil
            }
            scrollView = found
            let report: (UIScrollView) -> Void = {
                [weak self] sv in
                guard let self else { return }
                self.feed(sv)
            }
            offsetObs = found.observe(
                \.contentOffset, options: [.new]) { sv, _ in
                report(sv)
            }
            insetObs = found.observe(
                \.adjustedContentInset, options: [.new]) {
                sv, _ in
                report(sv)
            }
            // 形态切换滚动位恢复（2026-12-28）：
            // 新滚动面挂载拍消费待恢复距顶量直
            // 设 contentOffset（距顶量口径扣回
            // adjustedContentInset.top），消毒器
            // 两读确认照常把关发布；内容高未落
            // 定被钳时 120ms 复读拍重试一次。
            if let target = restore?(), target > 0 {
                restoreTarget = target
                applyRestore(found, target: target)
            }
            report(found)
            // 挂载复读（消毒两读确认的第二读来源之一）：
            // 首读若跨入命中门带未获确认，120ms 后以
            // 落定读数复核——落定值仍在带内即确认发
            // 布（真滚动/挂载时已滚动态），已落回静
            // 止带即按毛刺废弃并记行（首帧假偏移）。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.12) {
                [weak self, weak found] in
                guard let self, let found,
                      self.scrollView === found else { return }
                if let target = self.restoreTarget {
                    self.restoreTarget = nil
                    let now = found.contentOffset.y
                        + found.adjustedContentInset.top
                    if now < target - 1 {
                        self.applyRestore(
                            found, target: target)
                    }
                }
                self.feed(found)
            }
            DiagLog.shared.log(.trace,
                "APP home scrollprobe attach inset="
                + "\(Int(found.adjustedContentInset.top))")
        }

        /// 原始读数入口（KVO 双观察 + 挂载首读/复读
        /// 共用）：距顶量原始值 = contentOffset.y +
        /// adjustedContentInset.top（钳零在消毒器
        /// 内）；布局未落定（bounds 任一维为 0）不
        /// 发布。发布与毛刺废弃均经消毒器单点裁决。
        private func feed(_ sv: UIScrollView) {
            let raw = sv.contentOffset.y
                + sv.adjustedContentInset.top
            let laidOut = sv.bounds.width > 0
                && sv.bounds.height > 0
            let out = sanitizer.feed(raw: raw,
                                     laidOut: laidOut)
            if let peak = out.discardedPeak {
                DiagLog.shared.log(.trace,
                    "APP home scrollprobe spike discarded"
                    + " raw=\(Int(peak)) pub="
                    + "\(Int(sanitizer.published))")
            }
            if let d = out.publish {
                onScroll?(d)
            }
        }

        /// 恢复落点单点：距顶量 → contentOffset
        /// 换算只此一处，记行供真机判读恢复量
        /// 与落点（src=home）。
        private func applyRestore(
            _ sv: UIScrollView, target: CGFloat
        ) {
            sv.setContentOffset(CGPoint(
                x: sv.contentOffset.x,
                y: target
                    - sv.adjustedContentInset.top),
                animated: false)
            DiagLog.shared.log(.info,
                "HOME scroll restore target="
                + "\(Int(target)) actual="
                + "\(Int(sv.contentOffset.y + sv.adjustedContentInset.top))"
                + " src=home")
        }

        private func detach() {
            restoreTarget = nil
            offsetObs?.invalidate()
            offsetObs = nil
            insetObs?.invalidate()
            insetObs = nil
            scrollView = nil
            sanitizer = ScrollOffsetSanitizer()
            if let t = treeWait {
                ViewTreeWait.shared.cancel(t)
                treeWait = nil
            }
        }

        /// 自身宿主控制器的根视图（响应链上行，与
        /// EditorNavProbe 同走法）：搜索域限于本控
        /// 制器子树，编辑器/设置等被 push 的控制器
        /// 各有其根、不入本域。
        private func owningRootView() -> UIView? {
            var r: UIResponder? = self
            while let cur = r {
                if let vc = cur as? UIViewController {
                    return vc.view
                }
                r = cur.next
            }
            return nil
        }

        /// 目标滚动视图选取（fix_home_header_vanish
        /// 硬化）：子树内面积最大者——承载面恒为全
        /// 屏主滚动面，嵌套小滚动面（若日后卡内容
        /// 引入）不得夺目标；全员 bounds 未定（面积
        /// 皆 0）时先序首个胜出（祖先即承载面，与
        /// 旧先序语义同结果）。
        private static func findScroll(_ v: UIView)
            -> UIScrollView? {
            var best: UIScrollView?
            var bestArea: CGFloat = -1
            func visit(_ v: UIView) {
                if let sv = v as? UIScrollView {
                    let a = sv.bounds.width
                        * sv.bounds.height
                    if a > bestArea {
                        bestArea = a
                        best = sv
                    }
                }
                for sub in v.subviews { visit(sub) }
            }
            visit(v)
            return best
        }
    }
}

/// 页眉紧凑进度纯函数（fix_home_header_vanish 收
/// 敛为单源）：硬不变量——距顶量 ≤0 恒 0（静止于
/// 顶页眉恒展开）、≥30 恒 1、其间线性。逐档期望：
/// −10→0、0→0、7.5→0.25、15→0.5、30→1、90→1
/// （纯函数执行实证见 fix_home_header_vanish.md）。
enum HomeHeaderMath {
    static func compactP(forOffset d: CGFloat)
        -> CGFloat {
        min(max(d / 30, 0), 1)
    }

    /// 首组头顶距动态规则（AUD-A-08，用户
    /// 2026-11-28 裁定动态适应，fix_home_
    /// header_gap_adaptive）：组头文字顶与上方
    /// 相邻可见元素底之间的视觉间隔恒等于基准
    /// 节奏，不再由各邻居态各写死一个合成数。
    /// 账面（窄屏 List，首组头邻域占位）：
    /// spacer 占位行 insets 0/0、横幅行 0/6、
    /// notice 行 0/6、新建卡行 3/3、组头行
    /// top=T/bottom 3；间隔 = 紧邻行 bottom
    /// inset + T（行距由 insets 唯一合成——
    /// F30-13 零默认依赖锁；组头 Text 无内
    /// padding、行顶≈文字顶，与既有 28/6 账
    /// 同近似）。基准节奏 28 = Web 组间合成
    /// 定案值（前卡 bottom 3 + 组头 top 25，
    /// 见 groupHeader 账）。旧合成：常态
    /// 3+25=28、横幅/notice 紧邻 6+25=31、
    /// loadFailed 时 spacer 紧邻 0+25=25——
    /// 三态漂移。本式以紧邻行 bottom 为唯一
    /// 输入反推 T：T = max(28 − b, 3)，间隔
    /// = b + T ≥ 28 恒成立（横幅强视觉块在
    /// 位时间隔不低于无横幅态、不贴脸）；
    /// 下限 3 = 本 List 卡行 top inset 同值
    /// （行间最小呼吸），仅当 b > 25 的未
    /// 来邻居出现时触发钳制、现行四邻居均
    /// 不触发。补偿项 22（横幅态）= 28 −
    /// 横幅行自身 bottom 6，逐项可追溯、
    /// 非另加数。量测断言见 verify [57]。
    static let groupRhythm: CGFloat = 28
    static let groupTopFloor: CGFloat = 3
    static func firstGroupTopInset(
        aboveBottomInset b: CGFloat) -> CGFloat {
        max(groupRhythm - b, groupTopFloor)
    }
    static func firstGroupGap(
        aboveBottomInset b: CGFloat) -> CGFloat {
        b + firstGroupTopInset(aboveBottomInset: b)
    }
}

/// 距顶量出口消毒状态机（fix_home_header_vanish）：
/// HomeScrollProbe 的全部原始读数经此单点才许发
/// 布到呈现层。病灶：旧出口零消毒——attach 同步
/// 首读/KVO 单帧读数直达 @Published，滚动视图首
/// 帧/重挂瞬间 contentOffset 未落静止值时的假偏
/// 移（可达 inset.top 全量 ≈59）一帧即整隐页眉，
/// 且无从判读。本状态机三条机制：
/// ① 未落定不发布：布局未定（bounds 任一维 0）
/// 的读数整批丢弃；
/// ② 两读确认：已发布值在静止带（<30，compactP
/// <1、命中门未关）时，单读跨入命中门带（≥30）
/// 只记候选不发布，须下一读（KVO 续报或挂载复
/// 读）仍在带内才确认发布——真滚动的 KVO 序列
/// 稠密、确认只迟一读；孤立毛刺无第二读、随即
/// 被回落读废弃。带内移动与回落发布不设确认
/// （迟滞只加在「关门」方向）；
/// ③ 毛刺留痕：候选被回落读废弃时经 discarded-
/// Peak 报出，由探针记 Diag 行（真机再犯凭导
/// 出定因，不靠抓现行）。
/// 发布死区 0.5（沿旧探针口径）。逐序列期望
/// （发布列，门带 30 口径）：[0,59,0]→{0} +
/// 废弃 59；[0,8,25,60,120]→{8,25,120}；
/// [0,5,10,14,16,20,40]→{5,10,14,16,20}（40
/// 只记候选未确认）；[200,200]→{200}（挂载
/// 复读确认）；[100,0]→{0} + 废弃 100（回落
/// 即时）。序列随 AUD-A-04 门带 15→30 改判
/// 重算；机制实证见 fix_home_header_vanish.md。
struct ScrollOffsetSanitizer {
    /// 命中门带下界：距顶量 ≥30 ⇔ compactP ≥1
    /// ⇔ 头像/胶囊命中关门（呈现后果带）。
    /// 与页眉命中阈值同值联动（AUD-A-04 改判：
    /// 旧值 15 ⇔ p≥0.5 关门、页眉 [0.5,1) 成
    /// 命中死区；阈值对齐 p<1 后关门点即满格
    /// 点，本带随之改判 30，两处勿单独改）。
    static let hitGateBand: CGFloat = 30
    static let deadband: CGFloat = 0.5
    private(set) var published: CGFloat = 0
    private var candidate: CGFloat?

    struct Output {
        var publish: CGFloat?
        var discardedPeak: CGFloat?
    }

    mutating func feed(raw: CGFloat, laidOut: Bool)
        -> Output {
        var out = Output()
        guard laidOut else { return out }
        let d = max(0, raw)
        if d < Self.hitGateBand {
            // 静止带/回落：即时发布；待确认候选被
            // 回落废弃 = 孤立毛刺，报峰值留痕。
            if let peak = candidate {
                candidate = nil
                out.discardedPeak = peak
            }
            if abs(d - published) >= Self.deadband
                || out.discardedPeak != nil {
                published = d
                out.publish = d
            }
            return out
        }
        if published >= Self.hitGateBand {
            // 带内移动：无确认、死区过滤后即时发布。
            if abs(d - published) >= Self.deadband {
                published = d
                out.publish = d
            }
            return out
        }
        // 静止带 → 命中门带跨入：两读确认。
        if candidate != nil {
            candidate = nil
            published = d
            out.publish = d
        } else {
            candidate = d
        }
        return out
    }
}


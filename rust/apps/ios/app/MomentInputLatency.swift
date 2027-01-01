// ── 输入延迟量测（量测口径统一批，audit_dev_
// dimensions §七.3 输入延迟改判）──
// 缺口沿革：原生此前无输入延迟量测面——桥正文级
// 工具因正文过中继的加密评审被刻意扣留，uitest
// 驱动无打字延迟场景，Web 有整串口径实数（首响
// 20–23ms）而原生恒缺位不可判。本模块立不依赖
// 正文回传的量测法：只记时间戳对与聚合值，绝不
// 碰文本内容——
//   t0 = 文本变更落模型点（Coordinator 的
//        textViewDidChange 组字守卫后，即变更已
//        提交、非组字中间态；与 Web 非组字整串
//        输入同语境）；
//   t1 = 其后首个呈现帧的出示时刻（CADisplayLink
//        回调的 targetTimestamp——含该变更的帧
//        真上屏的时刻）。
// 单键时 dt ≈ Web 首响口径；连打时首键起算、整
// 串随首个呈现帧落定 ≈ 整串落定口径。样本按窗
// 聚合（窗满 24 或失焦收口）出一行 INPUTLAT，
// 桥 metrics_input_latency 解析回读（解析单源
// 在 MomentBridgeScenariosTools 的 BridgeInput-
// LatParser）。量测恒开但成本有界：一窗至多一
// 条 Diag 行、显示链仅在「有待落定变更」的一帧
// 窗内在册。

import Foundation
import QuartzCore
import UIKit

final class InputLatencyMeter: NSObject {
    /// 聚合窗样本上限（满窗即出账一行）。
    private static let windowSize = 24
    /// 待落定变更的起点（CACurrentMediaTime 族，
    /// 与 DisplayLink 时间戳同族可直减）；0 = 无
    /// 待落定变更。
    private var pendingT0: CFTimeInterval = 0
    private var link: CADisplayLink?
    /// 当前窗样本（毫秒）。
    private var samples: [Double] = []
    private var memoId = ""

    /// 变更落模型记点（Coordinator 提交点调用）：
    /// 窗内已有待落定变更时不覆写起点——连打以
    /// 首键起算（整串口径，见文件头）。
    func noteChange(memoId: String) {
        self.memoId = memoId
        guard pendingT0 == 0 else { return }
        pendingT0 = CACurrentMediaTime()
        if link == nil {
            let l = CADisplayLink(
                target: self,
                selector: #selector(frameTick(_:)))
            FrameRateHint.apply(to: l)
            l.add(to: .main, forMode: .common)
            link = l
        }
    }

    /// 呈现帧到达：待落定变更随本帧上屏，样本落
    /// 窗；显示链一帧即销（不在无变更时空转）。
    @objc private func frameTick(_ link: CADisplayLink) {
        let t0 = pendingT0
        pendingT0 = 0
        link.invalidate()
        if self.link === link { self.link = nil }
        guard t0 > 0 else { return }
        let ms = max(0, (link.targetTimestamp - t0) * 1000)
        samples.append(ms)
        if samples.count >= Self.windowSize {
            flush()
        }
    }

    /// 出账一行 INPUTLAT 并清窗（满窗自动、失焦
    /// 由 Coordinator 收口调用）：空窗不出行。
    func flush() {
        guard !samples.isEmpty else { return }
        let sorted = samples.sorted()
        let n = sorted.count
        let avg = samples.reduce(0, +) / Double(n)
        let p95 = sorted[min(n - 1,
            Int(ceil(0.95 * Double(n))) - 1)]
        let mx = sorted[n - 1]
        func f1(_ v: Double) -> String {
            String(format: "%.1f", v)
        }
        DiagLog.shared.log(.trace,
            "INPUTLAT id=\(memoId) n=\(n) "
            + "avg=\(f1(avg))ms p95=\(f1(p95))ms "
            + "max=\(f1(mx))ms")
        samples.removeAll()
    }

    /// 收口（Coordinator deinit 调用）：停链、弃
    /// 待落定样本（不出账——量测面收尾不冒充数
    /// 据），已落窗样本保留待下次 flush 语义不
    /// 适用（实例随即释放，窗内样本一并弃置，
    /// 满窗/失焦两路已保证正常编辑窗必出账）。
    func invalidate() {
        link?.invalidate()
        link = nil
        pendingT0 = 0
    }
}

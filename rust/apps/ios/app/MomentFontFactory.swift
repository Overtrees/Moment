// ── 字体缩放单源工厂（fix_dynamic_type_follow）──
// 背景：0.9.58 的 DT 全量批把字面字号换成 SwiftUI
// 语义样式 / @ScaledMetric / Marks.dynFont 三路，真
// 机（0.9.58）实报只有 @ScaledMetric 喂点跟随、语义
// 样式面与 UIKit 快照面纹丝不动；且全应用没有任何
// 内容尺寸类别变更的传播机制（无 didChange 监听、
// 无 trait 重刷），UIKit 面的字体在 attributed
// string 构建时定格、重建门只认内容变化。
//
// 本文件收口为单源：
// - FontHub：字体环境变更的唯一发布源——监听
//   UIContentSizeCategory.didChangeNotification
//   与 UIAccessibility.boldTextStatusDidChange-
//   Notification（UIKit 通道，不经 SwiftUI 环
//   境），发布 category / legibility 与单调递
//   增 epoch；变更记 Diag 一行，下次同类回归
//   在日志里可见。
// - FontFactory：缩放数学唯一出处——UIFontMetrics
//   以 hub 的显式 trait collection 计算（不依赖
//   调用点当时的环境 trait），UIFont 构造全应用
//   只此一处（MomentApp.capsuleHeight 的两处未缩
//   放基准字体为 DT36-1 在册白名单：缩放基准本身
//   不可缩放）。
// SwiftUI 路同账：各视图 @ScaledMetric(relativeTo:)
// 与本工厂共用 UIFontMetrics 的分样式缩放表；语
// 义样式字体已全量改走 ScaledMetric 喂点（见报告
// fix_dynamic_type_follow.md）。

import SwiftUI
import UIKit

/// 内容尺寸类别中枢：当前类别 + 变更代次（epoch）。
/// UIKit representable 面以 epoch 为字体失效键：
/// 类别一变 epoch 必增，持有快照字体的视图据此重
/// 刷（BlockTextView / MdTextGroupView 链）。
final class FontHub: ObservableObject {
    static let shared = FontHub()

    @Published private(set) var category: UIContentSizeCategory
    /// 系统「粗体文本」可达性档（legibility）：
    /// 与类别同为字体环境输入——开启时工厂正常
    /// 档按 preferredFont 标准响应取重（见
    /// FontFactory.effectiveWeight），粗体档恒粗。
    @Published private(set) var legibility:
        UITraitLegibilityWeight
    /// 字体代次：每次类别变更 +1。初值 0 与各视图
    /// 协调器的初始登记值（-1）恒不同，首帧即对齐
    /// 一次现行类别。
    @Published private(set) var epoch: Int = 0

    private var observer: NSObjectProtocol?
    private var legibilityObserver: NSObjectProtocol?

    private init() {
        category = UIApplication.shared
            .preferredContentSizeCategory
        legibility = UIAccessibility.isBoldTextEnabled
            ? .bold : .regular
        observer = NotificationCenter.default.addObserver(
            forName: UIContentSizeCategory
                .didChangeNotification,
            object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            // 通知到达时应用级类别已是新值（不依
            // 赖 userInfo 键名口径）。
            let new = UIApplication.shared
                .preferredContentSizeCategory
            guard new != self.category else { return }
            self.category = new
            self.epoch += 1
            DiagLog.shared.log(
                .info,
                "FONT category -> \(new.rawValue) "
                    + "epoch=\(self.epoch)")
        }
        legibilityObserver = NotificationCenter.default
            .addObserver(
                forName: UIAccessibility
                    .boldTextStatusDidChangeNotification,
                object: nil, queue: .main) { [weak self] _ in
                guard let self else { return }
                let new: UITraitLegibilityWeight =
                    UIAccessibility.isBoldTextEnabled
                        ? .bold : .regular
                guard new != self.legibility else { return }
                self.legibility = new
                self.epoch += 1
                DiagLog.shared.log(
                    .info,
                    "FONT legibility -> "
                        + "\(new == .bold ? "bold" : "regular") "
                        + "epoch=\(self.epoch)")
            }
    }

    /// 当前字体环境的显式 trait collection（类别
    /// + legibility 合成）：工厂全部缩放计算以此
    /// 为准，调用点环境不参与。
    var traits: UITraitCollection {
        UITraitCollection(traitsFrom: [
            UITraitCollection(
                preferredContentSizeCategory: category),
            UITraitCollection(legibilityWeight: legibility),
        ])
    }
}

/// 缩放字体工厂：UIFontMetrics 分样式缩放表的单
/// 一消费点。SwiftUI 侧的 @ScaledMetric 与此处共
/// 用同一张系统缩放表（同账），数值口径恒一致。
enum FontFactory {
    /// 基准字号按样式缩放后的点数（SwiftUI 侧需
    /// 要纯数值时用；视图内优先 @ScaledMetric）。
    static func scaledSize(_ base: CGFloat,
                           style: UIFont.TextStyle)
        -> CGFloat {
        UIFontMetrics(forTextStyle: style)
            .scaledValue(for: base,
                         compatibleWith: FontHub.shared.traits)
    }

    /// 未缩放基准字体构造（全应用 UIFont 构造单
    /// 点）：缩放由 uiFont 的 metrics 段施加，基准
    /// 本身不带类别信息。
    static func baseFont(size: CGFloat,
                         weight: UIFont.Weight = .regular,
                         mono: Bool = false) -> UIFont {
        mono
            ? UIFont.monospacedSystemFont(ofSize: size,
                                          weight: weight)
            : UIFont.systemFont(ofSize: size,
                                weight: weight)
    }

    /// 派生等宽字体：输入已是缩放后的点数（由工厂
    /// 字体的 pointSize 派生，如公式源码回退 = 基
    /// 字 × 0.85）——不再过 metrics 二次缩放，仅
    /// 收口构造点。字重经 effectiveWeight 归档
    /// （入参若已是响应后字重、非 .regular，映射
    /// 恒等不二次施加）。
    static func derivedMono(pointSize: CGFloat,
                            weight: UIFont.Weight) -> UIFont {
        UIFont.monospacedSystemFont(
            ofSize: pointSize,
            weight: effectiveWeight(weight, style: .body))
    }

    /// legibility 映射（字重「跟随系统粗体开关」
    /// 的唯一落点）：系统「粗体文本」开启时，正
    /// 常档按系统口径响应——响应值不自造，运行
    /// 时向 UIFont.preferredFont 实取该样式在
    /// legibility=.bold 下的描述符 weight trait
    /// （preferredFont 族的标准响应本体）；粗体
    /// 档恒粗、开关关闭时全档恒等。派生值按样
    /// 式缓存（进程内恒定），锁见 verify [94]。
    static func effectiveWeight(
        _ weight: UIFont.Weight,
        style: UIFont.TextStyle) -> UIFont.Weight {
        guard weight == .regular,
              FontHub.shared.legibility == .bold
        else { return weight }
        return legibilityResponseWeight(for: style)
    }

    private static let legibilityLock = NSLock()
    private static var legibilityCache:
        [String: UIFont.Weight] = [:]

    private static func legibilityResponseWeight(
        for style: UIFont.TextStyle) -> UIFont.Weight {
        legibilityLock.lock()
        defer { legibilityLock.unlock() }
        if let cached = legibilityCache[style.rawValue] {
            return cached
        }
        let traits = UITraitCollection(traitsFrom: [
            UITraitCollection(
                preferredContentSizeCategory: .large),
            UITraitCollection(legibilityWeight: .bold),
        ])
        let preferred = UIFont.preferredFont(
            forTextStyle: style, compatibleWith: traits)
        var result: UIFont.Weight = .bold
        if let traitDict = preferred.fontDescriptor
                .object(forKey: .traits)
                as? [UIFontDescriptor.TraitKey: Any],
           let num = traitDict[.weight] as? NSNumber {
            result = UIFont.Weight(
                rawValue: CGFloat(truncating: num))
        }
        legibilityCache[style.rawValue] = result
        return result
    }

    /// 字重两档（用户 2026-11-29 改判，feat_
    /// font_weight_system_two_grade）：全局字重
    /// 只留跟随系统的正常（.regular）与粗体
    /// （.bold）两档，自定梯度一律退役——原 CSS
    /// 650 口径的真 650 定义（rawValue 0.35）与
    /// 一切中间档（semibold / medium / heavy 等）
    /// 已全量按语义归档改判（强调/标题→粗体、
    /// 正文/次级→正常），普查锁在 verify [94]。
    /// 本工厂不另立字重常量：消费点经
    /// font(size:weight:) / uiFont 传 .regular
    /// 或 .bold 字面档。「粗体文本」可达性档不
    /// 由显式字重字体自响应（diag_home_system_
    /// follow §二 proven），由 effectiveWeight
    /// 在本工厂出口单点映射（见下）。

    /// SwiftUI 字体单点（喂点字号面）：入参 size
    /// 已由调用点 @ScaledMetric 喂点缩放（与
    /// .system(size:) 同账、类别变更随喂点重演
    /// 算），本处只收口字重构造——UIFont 构造仍
    /// 经 baseFont 全应用单点、经 CTFont 桥入
    /// SwiftUI Font（Font 的 CTFont 入口为系统
    /// 桥接正路）。
    static func font(size: CGFloat,
                     weight: UIFont.Weight) -> Font {
        Font(baseFont(
            size: size,
            weight: effectiveWeight(weight, style: .body))
            as CTFont)
    }

    /// 随系统缩放的 UIFont：基准字号经 UIFont-
    /// Metrics 按 style 的缩放表、以 hub 类别显式
    /// 计算——构建时机与调用点 trait 无关，类别变
    /// 更后重算即得新档（重刷触发由 FontHub.epoch
    /// 驱动，见 BlockTextView）。
    static func uiFont(size: CGFloat,
                       weight: UIFont.Weight = .regular,
                       style: UIFont.TextStyle = .body,
                       mono: Bool = false) -> UIFont {
        UIFontMetrics(forTextStyle: style)
            .scaledFont(
                for: baseFont(
                    size: size,
                    weight: effectiveWeight(weight,
                                            style: style),
                    mono: mono),
                compatibleWith: FontHub.shared.traits)
    }
}

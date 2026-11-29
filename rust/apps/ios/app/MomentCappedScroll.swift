// ── 设置族限高内滚面单点（fix_bridge_calls_
// safearea）──
// 限高算式与「实测内容高派生帧高」机制的唯一
// 落点：Diag 当天日志卡与桥最近调用两面共用
// 上限令牌；桥最近调用的内滚容器走本构件派生
// 帧高。旧形态两面各写一份屏高 × 0.52 字面式
// 且容器只有 maxHeight 上限式——上限
// 式下 ScrollView 的高由布局提议协商决定、非
// 内容决定：首入提议未落定时可取到上限值，
// 内容悬空在容器上半、容器下半成整段实心带
// （编辑器菜单面板同根实证：ScrollView 被撑
// 满到上限、内容悬空，fix_lift_spacing 截
// 图四）；滚动或退页重挂触发重排才落回内容
// 高——即桥页「偶发底部实心栏、退页重进 +
// 滚动才消」的机制。本构件把高度权威收归内
// 容量测单点（与编辑器菜单/斜杠/导出面板的
// 实测回写同机制）：内容高由内容根在每次布
// 局时经 onGeometryChange 回写（内容根高 =
// 自身理想高、与容器提议无关，首过即真值），
// 呈现高恒等派生式 min(内容高, 上限)，空带
// 在构造上不存在；首帧实测未达时以消费方估
// 高占位、同帧内即被实测替换，不用延时补丁。

import SwiftUI
import UIKit

/// 限高算式单点（用户 2026-11-28 定值）：屏
/// 高 × 0.52。字面式全仓恰一处（本定义），两
/// 消费面只许引用本令牌（BC82/CS88 锁）。
enum CappedScrollMetrics {
    static var cardListCap: CGFloat {
        UIScreen.main.bounds.height * 0.52
    }
}

/// 限高内滚面的量测回写面：内容高（内容根写
/// 入）与呈现高（容器帧同机制写入），供消费
/// 页注册面与 Diag 回读三态（首入/滚动后/重
/// 入）对账——呈现高恒等 min(内容高, 上限)
/// 为本机制的不变量断言面。
final class CappedScrollMeasure: ObservableObject {
    @Published var contentH: CGFloat = 0
    @Published var renderedH: CGFloat = 0
}

/// 限高内滚面（设置族共用）：纵向内滚、无指
/// 示器、帧高 = min(实测内容高, 上限)；条少
/// 时随内容矮、条多封顶内滚（用户 2026-11-28
/// 定的形态不变，变的只是高度权威：由提议协
/// 商改为内容量测单点）。
struct CappedScrollView<Content: View>: View {
    var cap: CGFloat = CappedScrollMetrics.cardListCap
    var measure: CappedScrollMeasure
    /// 首帧估高（实测回写到达前的占位，消费
    /// 方按内容形态给近似值；缺省取上限，与
    /// 旧形态首帧同值、实测到达即替换）。
    var estimatedH: CGFloat? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            content()
                .onGeometryChange(
                    for: CGFloat.self
                ) { proxy in
                    proxy.size.height
                } action: { newH in
                    if abs(newH - measure.contentH) > 0.5 {
                        measure.contentH = newH
                    }
                }
        }
        .frame(height: min(
            measure.contentH > 0
                ? measure.contentH
                : (estimatedH ?? cap),
            cap))
        .onGeometryChange(
            for: CGFloat.self
        ) { proxy in
            proxy.size.height
        } action: { newH in
            if abs(newH - measure.renderedH) > 0.5 {
                measure.renderedH = newH
            }
        }
    }
}

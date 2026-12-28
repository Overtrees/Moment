// 编辑器滚动状态（SZ216 拆分自 MomentEditorModel，纯搬移）。
import Foundation
import SwiftUI
import UIKit

struct ImageTarget: Identifiable {
    let id = UUID()
    var fileId: String?
    var urlString: String?
    var name: String
}

/// 编辑页滚动状态（独立对象，0.9.6 隔离定案）：
/// 连续量 scrollY 非发布（写者 updateScrollY 不变，
/// 读方自检面/阈值派生），页眉只认紧凑布尔边沿
/// ——逐帧发布整删（滚动优化 A，2026-12-25）。
final class EditorScrollState: ObservableObject {
    var scrollY: CGFloat = 0 {
        didSet {
            let c = scrollY > 30
            if c != dockCompact { dockCompact = c }
        }
    }
    /// 紧凑坞布尔（阈值字面单点）：仅翻转发布。
    @Published var dockCompact = false
    var maxScrollY: CGFloat = 0
    /// 静止基线捕获制（首个有效探针值+形态，切换重捕）。
    var baseY: CGFloat?
    var baseMode = -1
    /// 双栏逐栏账+恢复种子（2026-12-28）。
    var baseYByCol: [CGFloat?] = [nil, nil]
    var colY: [CGFloat] = [0, 0]
    var lastRawByCol: [CGFloat] = [.nan, .nan]
    var seedY: [CGFloat?] = [nil, nil, nil]
    var seedMode = -1
    /// SCROLL 轨迹打点节流（诊断用）：上次记行值与时刻。
    var traceY: CGFloat = .nan
    var traceAt: Date = .distantPast
}

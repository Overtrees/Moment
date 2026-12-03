// ── 跨栏拖拽落点核心（P-08，impl_cross_column_
// drag_20261203）──
// 纯函数、无 UI 依赖（Double 域）：independent
// 双栏下把「拾起时快照的各行窗口帧 + 当前指针
// 窗口位」算成文档序落点下标与目标栏归属。判据
// 逐项对齐 Web editor.js 的 computeTarget：
// ① 全部单元（含被拖块自身）按指针到 rect 的
// 二维距离取最近（在内距离 0）；② 最近即被拖
// 块自身 → 落回原位；③ 前后按指针 y 与最近单
// 元中点比对；④ 返回下标 = 摘除被拖块后的名
// 单中的插入位（remove+insert 的终位，与
// commitDrag 既有 to 语义一致）。
// 栏归属：一刀切模型下栏 = 下标与分界的相对位
// 置；分界线 x 由快照帧派生（左栏右缘与右栏左
// 缘中点），指针 x 落其左/右定目标栏——仅供视
// 觉跟随与打点，落点下标不依赖它（与 Web 的
// index 单轨一致）。
// 本文件由 verify [218] 与内嵌断言体一起以宿
// 主 swiftc 编译运行（行为表驱动，同 XSelCore/
// UndoHistoryCore 先例）。

/// 快照帧（窗口坐标，Double 域）。
struct DragTargetRect {
    var x: Double
    var y: Double
    var w: Double
    var h: Double

    var maxX: Double { x + w }
    var maxY: Double { y + h }
    var midY: Double { y + h / 2 }
}

enum DragTargetCore {

    /// 指针到 rect 的平方距离（在内为 0）。
    static func dist2(_ r: DragTargetRect,
                      px: Double, py: Double) -> Double {
        let dx = px < r.x ? r.x - px
            : (px > r.maxX ? px - r.maxX : 0)
        let dy = py < r.y ? r.y - py
            : (py > r.maxY ? py - r.maxY : 0)
        return dx * dx + dy * dy
    }

    /// 落点下标（终位口径）：rects 与文档序同
    /// 序、from 为被拖块下标。rects 空或 from
    /// 越界 → 回 from（不移动）。
    static func targetIndex(rects: [DragTargetRect],
                            from: Int,
                            px: Double,
                            py: Double) -> Int {
        guard rects.indices.contains(from) else {
            return from
        }
        var best = from
        var bestD = Double.greatestFiniteMagnitude
        for (i, r) in rects.enumerated() {
            let d = dist2(r, px: px, py: py)
            if d < bestD {
                bestD = d
                best = i
            }
        }
        if best == from { return from }
        let before = py < rects[best].midY
        // 摘除被拖块后的名单中，nearest 的下标。
        let rest = best > from ? best - 1 : best
        let pos = before ? rest : rest + 1
        return min(max(pos, 0), rects.count - 1)
    }

    /// 分界线 x：左栏（下标 < boundary）右缘最
    /// 大值与右栏左缘最小值的中点。单栏为空
    /// （boundary ≤ 0 或 ≥ count）时回 nil（无
    /// 跨栏可言）；一侧无帧时以另一侧缘为界。
    static func dividerX(rects: [DragTargetRect],
                         boundary: Int) -> Double? {
        guard boundary > 0, boundary < rects.count
        else { return nil }
        let leftRight = rects[..<boundary]
            .map { $0.maxX }.max()
        let rightLeft = rects[boundary...]
            .map { $0.x }.min()
        switch (leftRight, rightLeft) {
        case let (l?, r?): return (l + r) / 2
        case let (l?, nil): return l
        case let (nil, r?): return r
        default: return nil
        }
    }

    /// 指针目标栏（0 = 左、1 = 右）；无分界回
    /// 下标栏归属的单栏口径（恒 0 侧不可达，
    /// 调用方以 dividerX == nil 先行分流）。
    static func pointerColumn(rects: [DragTargetRect],
                              boundary: Int,
                              px: Double) -> Int {
        guard let dx = dividerX(rects: rects,
                                boundary: boundary)
        else { return 0 }
        return px < dx ? 0 : 1
    }

    /// 下标的栏归属（0 = 左、1 = 右）。
    static func column(of index: Int,
                       boundary: Int) -> Int {
        index < boundary ? 0 : 1
    }
}

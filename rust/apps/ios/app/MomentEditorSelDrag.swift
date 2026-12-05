// ── 触摸跨块拖动交接（fix_selection_cross_empty_20261205）──
// 定因（用户 0.9.117 装机真手指实报 + Diag 对账，
// docs/reports/fix_selection_cross_empty_20261205.md）：
// 逐块 UITextView 的原生选区被平台钳在宿主块内——
// 手指拖过块尾，落点封顶于块尾偏移、选区钉死不
// 再扩展（实报篇首块 243 字、选区 loc=2 len=241
// 恰封顶块尾）。F-09 虚拟选区（xsel）自立项只有
// 全选与键盘 Shift 扩展两条驱动面，纯核心文件头
// 明载「触摸跨块拖选缓做」——触摸相从未实现交
// 接；117 的拖动相只补了观测与锁滚让行，同样不
// 交接。用户路径上最先撞到的块界形态是空段
// （零长文本块），故报为「跨不了空行」——截断
// 点不是某个空段守卫，而是交接缺失本身。
//
// 本面即 F-09 缓做的触摸相：EditorTextView 的
// 选区识别器 .changed 把窗口点转发至此——
// 1. 拖点越出宿主块文本行盒（活动端一侧）→ 会
//    话建立：锚 = 原生选区固定端（双固定端 +
//    活动端推定，推定源与键盘面同为 EditorText-
//    View 的 xselFocusAtEnd），焦点经跨块命中
//    测试落位，选区交接给 xsel（setXSel 单点，
//    guardSpan 源码钳制与键盘面同口径）。
// 2. 会话存续期焦点全由命中测试驱动（含跨锚
//    换向：焦点越过宿主块到另一侧时锚换到对侧
//    固定端）；空段命中恒为其零位偏移、被 span
//    连续跨越，复制文本按既有 selectedText 逐
//    单元 "\n\n" join 口径（空单元贡献空串、
//    不多不少一个分隔——负对照由桥景锁）。
// 3. 手势终态收口：span 仍跨块 → 保 xsel、原
//    生选区收拢到锚点（F-09 不变量，与 xsel-
//    Extend 的 placeXSelCaret 同纪律，但本面在
//    识别器终态后同步直设——手势已终、平台不再
//    相争，不经焦点投递面以免改动 focusBlockId）；
//    span 已回到宿主块内 → 交还原生选区（清
//    xsel、原生选区复原为 span 本身），与纯块
//    内拖选行为等价。
// 会话存续期 noteXSelNativeSelection 对账暂停
// （MomentXSelBridge 守卫单点）：平台在拖动中
// 持续以宿主块内选区覆写 selectedRange，对账
// 照常执行会把刚立起的 xsel 当「原生选区离锚」
// 误清——暂停面与会话同生命周期，终态/离窗两
// 面兜底清除（selDragEnded/selDragAbort），不
// 悬空。会话不经 @Published：呈现只认 xsel。
// Diag：EDIT sel xdrag engage/focus/end/nohit
// （决策点全覆盖：建立、焦点迁移、终态三形、
// 命中落空）。

import UIKit

/// 触摸跨块拖动会话状态：宿主块 id、原生选区
/// 双固定端（块内 UTF-16 偏移，小/大端）、交接
/// 时的活动端推定、xsel 是否已立起、Diag 焦点
/// 记行节流签名。
struct SelDragSession {
    var originId: String
    var fixedLo: Int
    var fixedHi: Int
    var wasFocusAtEnd: Bool
    var engaged: Bool
    var lastFocusKey: String
}

extension EditorModel {

    /// 拖动点转发入口（选区识别器 .changed 与桥
    /// 景程序化驱动共用同一入口）：point 为窗口
    /// 坐标；focusAtEndHint 为宿主视图的活动端
    /// 推定（xselFocusAtEnd，识别器面传入）。
    func selDragMoved(tv: EditorTextView, originId: String,
                      focusAtEndHint: Bool, point: CGPoint) {
        guard editingBlockId == originId,
              blocks.contains(where: { $0.id == originId })
        else { return }
        if selDrag == nil {
            // 出口判定：拖点须越出宿主块文本行盒
            // 的活动端一侧；未越出 = 纯块内拖选，
            // 平台原生路径独占，本面不介入。
            let boxes = lineBoxes(tv)
            guard let first = boxes.first,
                  let last = boxes.last else { return }
            let sel = tv.selectedRange
            let exited = focusAtEndHint
                ? point.y > last.rect.maxY
                : point.y < first.rect.minY
            guard exited else { return }
            selDrag = SelDragSession(
                originId: originId,
                fixedLo: sel.location,
                fixedHi: sel.location + sel.length,
                wasFocusAtEnd: focusAtEndHint,
                engaged: false, lastFocusKey: "")
            DiagLog.shared.log(.info,
                "EDIT sel xdrag engage \(originId)"
                + " lo=\(sel.location)"
                + " hi=\(sel.location + sel.length)"
                + " end=\(focusAtEndHint ? 1 : 0)")
        }
        guard let s = selDrag, s.originId == originId
        else { return }
        guard let focus = selDragHitTest(
            point: point, movingDown: s.wasFocusAtEnd)
        else {
            if s.lastFocusKey != "nohit" {
                selDrag?.lastFocusKey = "nohit"
                DiagLog.shared.log(.info,
                    "EDIT sel xdrag nohit")
            }
            return
        }
        // 锚点按焦点相对宿主块的位置选固定端：
        // 焦点在宿主块之后 → 锚取小端；在之前 →
        // 锚取大端（跨锚换向）；同块内按焦点与双
        // 固定端的关系定（越出原选区取对侧端、
        // 落在原选区内沿交接时的活动端收缩）。
        let units = xselUnits()
        guard let originIdx = units.firstIndex(
            where: { $0.block.id == s.originId }),
              let focusIdx = units.firstIndex(
            where: { $0.block.id == focus.id })
        else { return }
        let anchorOff: Int
        if focusIdx > originIdx {
            anchorOff = s.fixedLo
        } else if focusIdx < originIdx {
            anchorOff = s.fixedHi
        } else if focus.off >= s.fixedHi {
            anchorOff = s.fixedLo
        } else if focus.off <= s.fixedLo {
            anchorOff = s.fixedHi
        } else {
            anchorOff = s.wasFocusAtEnd
                ? s.fixedLo : s.fixedHi
        }
        let anchor = XSelPos(id: s.originId, off: anchorOff)
        // 无变化不重立：setXSel 每次赋值都发布
        // xsel 并触发全编辑器重渲染，拖动 .changed
        // 高频——仅锚/焦实际变化时才立。
        if let xs = xsel {
            if xs.anchorId == anchor.id
                && xs.anchorOff == anchor.off
                && xs.focusId == focus.id
                && xs.focusOff == focus.off { return }
        } else if anchor == focus { return }
        setXSel(anchor: anchor, focus: focus, whole: nil)
        selDrag?.engaged = xsel != nil
        let key = "\(focus.id)@\(focus.off) a\(anchorOff)"
        if selDrag?.lastFocusKey != key {
            selDrag?.lastFocusKey = key
            DiagLog.shared.log(.info,
                "EDIT sel xdrag focus \(key)")
        }
    }

    /// 手势终态收口（选区识别器终态面调用）：
    /// span 跨块 → 保 xsel 并把宿主块原生选区收
    /// 拢到锚点；span 回到宿主块内 → 交还原生选
    /// 区（清 xsel、原生选区 = span 本身）。无会
    /// 话时恒无操作（纯块内拖选不经本面）。
    func selDragEnded(tv: EditorTextView) {
        guard let s = selDrag else { return }
        selDrag = nil
        if s.engaged, let xs = xsel {
            if xs.anchorId == s.originId
                && xs.focusId == s.originId {
                // 全程回到宿主块内：交还原生选区。
                let lo = min(xs.anchorOff, xs.focusOff)
                let hi = max(xs.anchorOff, xs.focusOff)
                clearXSel()
                tv.selectedRange = NSRange(
                    location: lo, length: hi - lo)
                DiagLog.shared.log(.info,
                    "EDIT sel xdrag end state=native"
                    + " via=end")
            } else {
                tv.selectedRange = NSRange(
                    location: min(xs.anchorOff,
                        tv.textStorage.length),
                    length: 0)
                DiagLog.shared.log(.info,
                    "EDIT sel xdrag end state=xsel"
                    + " a=\(xs.anchorId)@\(xs.anchorOff)"
                    + " f=\(xs.focusId)@\(xs.focusOff)")
            }
        } else {
            DiagLog.shared.log(.info,
                "EDIT sel xdrag end state=native via=end")
        }
    }

    /// 异常面兜底（视图离窗）：只清会话、对账恢
    /// 复；xsel 本身保留（其失效由恢复后的对账按
    /// 既有口径判定），不悬空暂停面。
    func selDragAbort() {
        guard selDrag != nil else { return }
        selDrag = nil
        DiagLog.shared.log(.info,
            "EDIT sel xdrag end state=abort")
    }

    /// 跨块命中测试：窗口点 → 虚拟选区焦点。
    /// 点落在某单元文本视图纵向范围内 → 该单元
    /// 内按行盒 + hitOffset 取偏移（空单元文本
    /// 长 0、恒落 0——空段由此被透明跨越）；点
    /// 落在单元间空隙/原子行上 → 按拖动方向取
    /// 最近单元的边界端（原子块不作端点，其覆
    /// 盖呈现由 xselRowCovered 整行面承担，与键
    /// 盘面同口径）。无任何单元视图在席 → nil
    /// （调用方记 nohit 决策行）。
    func selDragHitTest(point: CGPoint,
                        movingDown: Bool) -> XSelPos? {
        let units = xselUnits()
        var frames: [(unit: XSelUnit, tv: EditorTextView,
                      frame: CGRect)] = []
        for u in units {
            if let tv = tvForBlock(u.block.id) {
                frames.append((u, tv,
                    tv.convert(tv.bounds, to: nil)))
            }
        }
        guard let firstF = frames.first,
              let lastF = frames.last else { return nil }
        for f in frames
        where point.y >= f.frame.minY
            && point.y <= f.frame.maxY {
            let lines = lineBoxes(f.tv)
            guard let firstLine = lines.first else {
                return XSelPos(id: f.unit.block.id, off: 0)
            }
            var line = lines.last!
            if point.y < firstLine.rect.minY {
                line = firstLine
            } else {
                for l in lines where point.y <= l.rect.maxY {
                    line = l
                    break
                }
            }
            let off = hitOffset(tv: f.tv, line: line,
                                xWindow: point.x)
            return XSelPos(
                id: f.unit.block.id,
                off: min(off, f.unit.block.text.utf16.count))
        }
        if movingDown {
            var cand: XSelUnit?
            for f in frames where f.frame.maxY <= point.y {
                cand = f.unit
            }
            if let c = cand {
                return XSelPos(
                    id: c.block.id,
                    off: c.block.text.utf16.count)
            }
            return XSelPos(id: firstF.unit.block.id, off: 0)
        }
        for f in frames where f.frame.minY >= point.y {
            return XSelPos(id: f.unit.block.id, off: 0)
        }
        return XSelPos(id: lastF.unit.block.id,
                       off: lastF.unit.block.text.utf16.count)
    }
}

// 竖屏 List 左滑景（SZ216 拆分自
// MomentSimHomeGridSwipe，线 AJ）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS

extension ListView {
    /// 竖屏 List 左滑/长按回归景（线 V）：长按
    /// 进多选（真长按）→ 景内退出 → 左滑删除
    /// → 左滑置顶。workflow 以 idb 真长按/真滑
    /// 动 + AX 树点按左滑钮，景内轮询模型落账。
    func openHomeListSwipeScene() {
        DiagLog.shared.setTraceEnabled(true)
        var lines: [String] = []
        func flush(done: Bool = false) {
            var out = lines
            if done { out.append("DONE") }
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask).first
            if let dir {
                try? out.joined(separator: "\n")
                    .write(
                        to: dir.appendingPathComponent(
                            "audit-md-home-list-swipe"
                            + ".txt"),
                        atomically: true,
                        encoding: .utf8)
            }
        }
        func snap(_ phase: Int) -> String {
            let m1 = library.memos.first {
                $0.id == "sim-many-1"
            }
            let alive0 = library.memos.contains {
                $0.id == "sim-many-0"
            }
            return "listswipe snap phase=\(phase)"
                + " multi="
                + "\(multiSelect.active ? 1 : 0)"
                + " sel=\(multiSelect.selection.count)"
                + " alive0=\(alive0 ? 1 : 0)"
                + " pin1=\(m1?.pinned == true ? 1 : 0)"
                + " wide=\(nav.homeWide ? 1 : 0)"
        }
        openHomeManyScene()
        if let i = library.memos.firstIndex(
            where: { $0.id == "sim-many-1" }) {
            library.memos[i].pinned = false
            library.touchMemos()
        }
        var phase = 1
        var published = false
        var lastFrame: CGRect?
        var stable = 0
        var lastSnap = ""
        var exited = false
        func targetId() -> String {
            phase == 3 ? "sim-many-1" : "sim-many-0"
        }
        func poll(_ left: Int) {
            if left <= 0 {
                lines.append(
                    "listswipe FAIL timeout"
                    + " phase=\(phase)")
                lines.append(snap(phase))
                flush(done: true)
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) { [self] in
                let s = snap(phase)
                if s != lastSnap {
                    lines.append(s)
                    lastSnap = s
                    flush()
                }
                if phase == 1, multiSelect.active,
                   multiSelect.selection
                       .contains("sim-many-0") {
                    lines.append(
                        "listswipe longpress PASS")
                    flush()
                    if !exited {
                        exited = true
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 1) {
                            exitMultiSelect()
                            phase = 2
                            published = false
                            stable = 0
                            lastFrame = nil
                            lines.append(
                                "listswipe exited")
                            flush()
                        }
                    }
                } else if phase == 2,
                          !library.memos.contains(
                            where: {
                                $0.id == "sim-many-0"
                            }) {
                    lines.append(
                        "listswipe swipe-delete PASS")
                    phase = 3
                    published = false
                    stable = 0
                    lastFrame = nil
                    flush()
                } else if phase == 3,
                          library.memos.first(where: {
                              $0.id == "sim-many-1"
                          })?.pinned == true {
                    lines.append(
                        "listswipe swipe-pin PASS")
                    flush(done: true)
                    return
                }
                // 靶未发布前滚回顶部：共享种子场景
                // 程序化偏移 360 会把首行靶推出
                // 屏外（列表形态靶行在顶部）。
                if !published, !nav.homeWide,
                   let win = UIApplication.shared
                       .windows.first(where: {
                           $0.isKeyWindow
                       }) {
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
                        for s in v.subviews {
                            visit(s)
                        }
                    }
                    visit(win)
                    if let sv = best {
                        sv.setContentOffset(
                            CGPoint(
                                x: 0,
                                y: -sv
                                    .adjustedContentInset
                                    .top),
                            animated: false)
                    }
                }
                if !published, !nav.homeWide,
                   let f = rowFrameStore
                       .frames[targetId()] {
                    let win = UIApplication.shared
                        .windows.first(where: {
                            $0.isKeyWindow
                        })?.bounds ?? .zero
                    let onScreen = f.midX > 0
                        && f.midX < win.width
                        && f.midY > 80
                        && f.midY < win.height - 40
                    if onScreen {
                        if f == lastFrame {
                            stable += 1
                        } else {
                            stable = 0
                            lastFrame = f
                        }
                        if stable >= 3 {
                            published = true
                            lines.append(
                                "listswipe target"
                                + "\(phase) id="
                                + "\(targetId())"
                                + " x=\(Int(f.midX))"
                                + " y=\(Int(f.midY))"
                                + " winW="
                                + "\(Int(win.width))"
                                + " winH="
                                + "\(Int(win.height))")
                            flush()
                        }
                    }
                }
                poll(left - 1)
            }
        }
        poll(480)
    }
}
#endif

// 首页网格列数景（2026-12-17 二列网格 SZ216 拆分）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 首页网格列数景（2026-12-17 二列网格）：
    /// 满笔记首页落定后读窗尺寸与 nav 派生，
    /// 按公式（宽≥600 或横屏 h≤560 入网格；
    /// ≥1100 四列、≥768 三列、余二列）判读
    /// wide/cols，写 audit 行供 CI 断言。Duo
    /// 展开竖 669 须 cols=2；折叠 466 须单列。
    func openHomeGridColsScene() {
        openHomeManyScene()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3.0) { [self] in
            let win = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first
            let s = win?.bounds.size ?? .zero
            let expectWide = s.width >= 600
                || (s.width > s.height
                    && s.height <= 560)
            let expectCols = s.width >= 1100 ? 4
                : (s.width >= 768 ? 3 : 2)
            let pass = nav.homeWide == expectWide
                && (!expectWide
                    || nav.homeCols == expectCols)
            let line = "grid-cols"
                + " \(pass ? "PASS" : "FAIL")"
                + " w=\(Int(s.width))"
                + " h=\(Int(s.height))"
                + " wide=\(nav.homeWide ? 1 : 0)"
                + " cols=\(nav.homeCols)"
                + " expectWide=\(expectWide ? 1 : 0)"
                + " expectCols=\(expectCols)"
                + "\nDONE"
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask).first
            if let dir {
                try? line.write(
                    to: dir.appendingPathComponent(
                        "audit-md-home-grid-cols.txt"),
                    atomically: true,
                    encoding: .utf8)
            }
        }
    }

    /// 网格卡左滑/长按景（线 V）：横屏网格与
    /// 竖屏网格（iPad/Duo 展开）同口径——左滑
    /// 揭示置顶/删除双钮、长按 0.45s 进多选、
    /// 纵向滚动不误触揭示。景发布卡片实测帧
    /// 靶并轮询模型/Diag 落账，workflow 以
    /// idb 真左滑/真长按/真滚动 + AX 树判读
    /// 双钮并真点。阶段：1 左滑 sim-many-0
    /// 点置顶（种子先去置顶）；2 左滑
    /// sim-many-1 点删除；3 长按 sim-many-2
    /// 进多选（判读后景内退出多选）；4 对
    /// sim-many-3 纵向滚动，窗口内不得出现
    /// 该卡揭示决策行。旧口径（长按出菜单、
    /// 无左滑）阶段 1 恒超时红。
    func openHomeGridSwipeScene(portrait: Bool) {
        DiagLog.shared.setTraceEnabled(true)
        let file = portrait
            ? "home-grid-swipe-portrait"
            : "home-grid-swipe"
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
                            "audit-md-\(file).txt"),
                        atomically: true,
                        encoding: .utf8)
            }
        }
        func swipeOpen3() -> Bool {
            DiagLog.shared.today.contains {
                $0.text.contains(
                    "HOME grid swipe open id=sim-many-3")
            }
        }
        func snap(_ phase: Int) -> String {
            let m0 = library.memos.first {
                $0.id == "sim-many-0"
            }
            let alive1 = library.memos.contains {
                $0.id == "sim-many-1"
            }
            return "gridswipe snap phase=\(phase)"
                + " multi="
                + "\(multiSelect.active ? 1 : 0)"
                + " sel=\(multiSelect.selection.count)"
                + " pin0=\(m0?.pinned == true ? 1 : 0)"
                + " alive1=\(alive1 ? 1 : 0)"
                + " swipeOpen3=\(swipeOpen3() ? 1 : 0)"
                + " cols=\(nav.homeCols)"
                + " form=\(duo.homeForm.rawValue)"
        }
        if !portrait,
           let ws = UIApplication.shared
               .connectedScenes.compactMap({
                   $0 as? UIWindowScene
               }).first {
            ws.requestGeometryUpdate(
                .iOS(interfaceOrientations:
                        .landscapeRight)) { _ in }
        }
        openHomeManyScene()
        if let i = library.memos.firstIndex(
            where: { $0.id == "sim-many-0" }) {
            library.memos[i].pinned = false
            library.touchMemos()
        }
        var phase = 1
        var published = false
        var publishedAt = 0
        var lastFrame: CGRect?
        var stable = 0
        var lastSnap = ""
        func targetId() -> String {
            phase == 1 ? "sim-many-0"
                : phase == 2 ? "sim-many-1"
                : phase == 3 ? "sim-many-2"
                : "sim-many-3"
        }
        func advance(_ verdict: String) {
            lines.append(verdict)
            phase += 1
            published = false
            stable = 0
            lastFrame = nil
            flush()
        }
        func poll(_ left: Int, _ elapsed: Int) {
            if left <= 0 {
                lines.append(
                    "gridswipe FAIL timeout"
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
                if phase == 1,
                   library.memos.first(where: {
                       $0.id == "sim-many-0"
                   })?.pinned == true {
                    advance("gridswipe pin PASS")
                } else if phase == 2,
                          !library.memos.contains(
                            where: {
                                $0.id == "sim-many-1"
                            }) {
                    advance("gridswipe delete PASS")
                } else if phase == 3,
                          multiSelect.active,
                          multiSelect.selection
                              .contains("sim-many-2") {
                    advance("gridswipe multi PASS")
                    // 阶段 4 滚动判读在常态面。
                    exitMultiSelect()
                } else if phase == 4 {
                    if swipeOpen3() {
                        lines.append(
                            "gridswipe scroll FAIL"
                            + " swipe-open-on-scroll")
                        flush(done: true)
                        return
                    }
                    if published,
                       elapsed - publishedAt >= 24 {
                        lines.append(
                            "gridswipe scroll PASS")
                        flush(done: true)
                        return
                    }
                }
                if !published, nav.homeWide,
                   let f = rowFrameStore
                       .frames[targetId()] {
                    let win = UIApplication.shared
                        .windows.first(where: {
                            $0.isKeyWindow
                        })?.bounds ?? .zero
                    let onScreen = f.midX > 0
                        && f.midX < win.width
                        && f.midY > 60
                        && f.midY < win.height - 20
                    if onScreen {
                        if f == lastFrame {
                            stable += 1
                        } else {
                            stable = 0
                            lastFrame = f
                        }
                        if stable >= 3 {
                            published = true
                            publishedAt = elapsed
                            lines.append(
                                "gridswipe target"
                                + "\(phase) id="
                                + "\(targetId())"
                                + " x=\(Int(f.midX))"
                                + " y=\(Int(f.midY))"
                                + " winW="
                                + "\(Int(win.width))"
                                + " winH="
                                + "\(Int(win.height))"
                                + " cols="
                                + "\(nav.homeCols)"
                                + " form="
                                + duo.homeForm.rawValue)
                            flush()
                        }
                    }
                }
                poll(left - 1, elapsed + 1)
            }
        }
        poll(600, 0)
    }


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

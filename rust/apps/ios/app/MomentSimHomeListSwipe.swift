// 竖屏 List 左滑/长按回归景（线 V）：仅 sim
// 构建编入。自 MomentSimHomeGridSwipe 拆出
// （单文件 1000 行上限，SZ216 拆分同例）。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS

extension ListView {
    /// 竖屏 List 左滑/长按回归景（线 V）：长按
    /// 进多选（真长按）→ 景内退出 → 左滑删除
    /// → 左滑置顶。workflow 以 idb 真长按/真滑
    /// 动 + AX 树点按左滑钮，景内轮询模型落账。
    ///
    /// 靶发布机制（fix_listswipe_phase3_frame
    /// 定因）：靶帧来自行帧通道（List 细胞
    /// GeometryReader onAppear/onChange 写
    /// rowFrameStore），发布门认屏内落定帧
    /// （midY 在带内 + 连续 3 轮同帧）。阶段 3
    /// 靶 sim-many-1 在景始被置 unpinned——呈
    /// 现归组置顶组在前（assembleGroups），它
    /// 排在 16 张置顶卡之后、屏外约 1800pt：
    /// List 细胞未挂载则帧通道无帧可写，旧景
    /// 靶未发布时恒滚回顶部、永不把靶行带入
    /// 视口，target3 恒缺失（CI #1222 实证，
    /// 非帧被误清竞态：17c62e2d 后仍复现）。
    /// 根治：滚动锚定改目标驱动——帧在屏外按
    /// 帧位移滚向带内，帧缺失按靶行序相对已
    /// 挂载行集步进滚动直至细胞挂载写帧；帧
    /// 入带即停滚，落定门照旧。snap 带帧诊断
    /// 字段（tgtY/f2Y/framesN/tgtIdx/off），
    /// 帧通道状态在景账内可读（L1 决策面）。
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
        // 最大滚动视图直读（List 本体）：滚动
        // 锚定与 snap 偏移同源。
        func largestSV() -> UIScrollView? {
            guard let win = UIApplication.shared
                .windows.first(where: {
                    $0.isKeyWindow
                }) else { return nil }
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
                for s in v.subviews { visit(s) }
            }
            visit(win)
            return best
        }
        // 呈现卡序（派生核心 cardRows 单点，
        // 与 List 行阵卡行段同源）：靶行序判读
        // 与步进方向的唯一出处。
        func cardOrder() -> [String] {
            HomeRows.cardRows(
                groups: groups.map {
                    HomeGroupShape(
                        id: $0.id,
                        imageIds: $0.images.map {
                            $0.id
                        },
                        textIds: $0.texts.map {
                            $0.id
                        })
                },
                expandedKeys: nav.expandedKeys,
                folding: true)
                .compactMap { $0.memoId }
        }
        func snap(_ phase: Int) -> String {
            let m1 = library.memos.first {
                $0.id == "sim-many-1"
            }
            let alive0 = library.memos.contains {
                $0.id == "sim-many-0"
            }
            let tgt = phase == 3
                ? "sim-many-1" : "sim-many-0"
            return "listswipe snap phase=\(phase)"
                + " multi="
                + "\(multiSelect.active ? 1 : 0)"
                + " sel=\(multiSelect.selection.count)"
                + " alive0=\(alive0 ? 1 : 0)"
                + " pin1=\(m1?.pinned == true ? 1 : 0)"
                + " wide=\(nav.homeWide ? 1 : 0)"
                // 帧通道诊断（fix_listswipe_
                // phase3_frame）：靶帧位/邻行帧
                // 位（删除后位移收敛证人）/帧集
                // 规模/靶行序/滚动偏移。
                + " tgtY="
                + "\(Int(rowFrameStore.frames[tgt]?.midY ?? -1))"
                + " f2Y="
                + "\(Int(rowFrameStore.frames["sim-many-2"]?.midY ?? -1))"
                + " framesN=\(rowFrameStore.frames.count)"
                + " tgtIdx="
                + "\(cardOrder().firstIndex(of: tgt) ?? -1)"
                + " off="
                + "\(Int(largestSV()?.contentOffset.y ?? -9999))"
        }
        // 竖屏形态自证（线 CS-①）：同轮前
        // 景可留横屏窗（wide=1 时发布门恒
        // 不开、景空等超时，50802782491
        // 实证）。景始请求竖屏，poll 期
        // wide 未退逐轮重发（同 search-
        // rotate rotate 式），不靠驱动序
        // 保证窗形态。
        func requestPortrait() {
            if let ws = UIApplication.shared
                .connectedScenes.compactMap({
                    $0 as? UIWindowScene
                }).first {
                ws.requestGeometryUpdate(
                    .iOS(interfaceOrientations:
                        .portrait)) { _ in }
            }
        }
        requestPortrait()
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
        // 目标驱动滚动锚定：帧在发布带外时按
        // 实测帧位移滚至带内（落点 = 带边内缩
        // 半帧高，帧高认实测帧、非比例估算；夹
        // 于可滚域）；帧缺失（细胞未挂载）时按
        // 靶行序相对已挂载帧集步进 320pt（靶
        // 在已挂载集内而帧缺失的过渡态步进
        // 160pt）；帧入带即不动，落定门（连续
        // 同帧）接管。
        func scrollTowardTarget() {
            guard let sv = largestSV(),
                  let win = UIApplication.shared
                      .windows.first(where: {
                          $0.isKeyWindow
                      }) else { return }
            let minOff = -sv.adjustedContentInset.top
            let maxOff = max(
                minOff,
                sv.contentSize.height
                    - sv.bounds.height
                    + sv.adjustedContentInset.bottom)
            func clamped(_ y: CGFloat) -> CGFloat {
                min(max(y, minOff), maxOff)
            }
            let cur = sv.contentOffset.y
            var next = cur
            if let f = rowFrameStore
                .frames[targetId()] {
                // 发布带认安全区派生（顶安全区下
                // 内缩、底安全区上内缩），不写死
                // 单机带界。
                let bandTop = win.safeAreaInsets.top
                    + 20
                let bandBottom = win.bounds.height
                    - win.safeAreaInsets.bottom - 8
                if f.midY <= bandTop {
                    next = clamped(
                        cur + f.midY
                            - (bandTop + f.height / 2))
                } else if f.midY >= bandBottom {
                    next = clamped(
                        cur + f.midY
                            - (bandBottom
                                - f.height / 2))
                }
            } else {
                let order = cardOrder()
                guard let ti = order.firstIndex(
                    of: targetId()) else { return }
                let mounted = rowFrameStore.frames
                    .keys.compactMap {
                        order.firstIndex(of: $0)
                    }
                if let lo = mounted.min(),
                   let hi = mounted.max() {
                    if ti > hi {
                        next = clamped(cur + 320)
                    } else if ti < lo {
                        next = clamped(cur - 320)
                    } else {
                        next = clamped(cur + 160)
                    }
                } else {
                    next = minOff
                }
            }
            if abs(next - cur) > 4 {
                sv.setContentOffset(
                    CGPoint(x: 0, y: next),
                    animated: false)
            }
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
                // wide 未退逐轮重发竖屏请求
                // （线 CS-①）：请求可被转场吞，
                // 重发至形态落定（发布门自带
                // !homeWide 前置，落定前不发靶）。
                if nav.homeWide, left % 8 == 0 {
                    requestPortrait()
                }
                let s = snap(phase)
                if s != lastSnap {
                    lines.append(s)
                    lastSnap = s
                    flush()
                }
                if phase == 1, multiSelect.active,
                   multiSelect.selection
                       .contains("sim-many-0") {
                    // 判读行只在状态迁移点记一次：
                    // 退出多选的 asyncAfter 窗内本
                    // 条件电平持续成立，逐轮追加会
                    // 使 PASS 计数溢出门禁等值
                    // （run 50449762910 实证 P=4）。
                    if !exited {
                        exited = true
                        lines.append(
                            "listswipe longpress PASS")
                        flush()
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
                // 靶未发布前目标驱动滚动：把靶行
                // 带入视口（帧通道只对已挂载细胞
                // 写帧，离屏靶须先滚入屏）。
                if !published, !nav.homeWide {
                    scrollTowardTarget()
                }
                if !published, !nav.homeWide,
                   let f = rowFrameStore
                       .frames[targetId()] {
                    let keyWin = UIApplication.shared
                        .windows.first(where: {
                            $0.isKeyWindow
                        })
                    let win = keyWin?.bounds ?? .zero
                    let bandTop = (keyWin?
                        .safeAreaInsets.top ?? 0) + 20
                    let bandBottom = win.height
                        - (keyWin?.safeAreaInsets
                            .bottom ?? 0) - 8
                    let onScreen = f.midX > 0
                        && f.midX < win.width
                        && f.midY > bandTop
                        && f.midY < bandBottom
                    if onScreen {
                        // 稳定判据容差式（线 CS-①，
                        // 同 gridswipe 发布稳定性
                        // 根治）：帧漂移 ≤1pt 计
                        // 稳定，亚像素抖动不清零。
                        if let lf = lastFrame,
                           abs(f.midX - lf.midX) <= 1,
                           abs(f.midY - lf.midY) <= 1,
                           abs(f.width - lf.width)
                               <= 1,
                           abs(f.height - lf.height)
                               <= 1 {
                            stable += 1
                            lastFrame = f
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

// 场景落定路由（线 BU 退役 first-line-enter/measure 临时景后保留落定信号机制，
// 2026-12-11 合流拆分：MomentSimScenes 超 1000 行
// 上限，按作用拆出）。仅 sim 构建定义
// MOMENT_SIM_SCREENSHOTS 时编入，生产包零残留
// （build-app2 不登记本文件，与 MomentSimScenes
// 同口径）。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS

extension SimScene {
    /// 场景落定信号（2026-12-11 模拟器加速）：
    /// workflow 条件等待本文件（场景名+落定时刻）
    /// 代替每景固定 sleep。ready 谓词 = 最小驻
    /// 留（settleSeconds 表：各景内部异步链
    /// 无统一可观测锚的下界，如联网抓取/索引
    /// 物化）∧ 窗帧稳定（winSize+安全区连续
    /// 3 轮不变）；帧未稳时在驻留后继续等至
    /// 上界（驻留+10s）才发信号，不以表值到
    /// 期冒充落定。
    static func markReady(_ scene: String,
                          after settle: Double) {
        let start = Date()
        var lastSig = ""
        var stable = 0
        func poll() {
            let duo = DuoChrome.shared
            let sig = "\(Int(duo.winSize.width))"
                + "x\(Int(duo.winSize.height))"
                + "-\(Int(duo.insets.top))"
                + "-\(Int(duo.insets.trailing))"
            if sig == lastSig,
               duo.winSize.width > 0 {
                stable += 1
            } else {
                stable = 0
                lastSig = sig
            }
            let elapsed = Date()
                .timeIntervalSince(start)
            let ready = elapsed >= settle
                && (stable >= 3
                    || elapsed >= settle + 10)
            if ready {
                let dir = FileManager.default.urls(
                    for: .documentDirectory,
                    in: .userDomainMask)[0]
                let stamp = "\(scene) "
                    + "\(Int(Date().timeIntervalSince1970))"
                try? stamp.write(
                    to: dir.appendingPathComponent(
                        "sim-ready.txt"),
                    atomically: true,
                    encoding: .utf8)
                DiagLog.shared.log(
                    .info, "SIM ready \(stamp)")
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.25) { poll() }
        }
        poll()
    }

    static func settleSeconds(_ scene: String)
        -> Double {
        switch scene {
        case "home-search", "home-search-hit",
             "home-search-empty":
            return 7
        case "sys27-spotlight":
            // 实体索引提交+物化轮询窗（12 轮×2s
            // 上界内判读，落定窗覆盖全窗）。
            return 30
        case "scroll-short", "scroll-long",
             "statusbar-flip", "subpage-settings",
             "recycle", "recycle-select",
             "recycle-confirm",
             "subpage-recycle-dark",
             "subpage-recycle-empty",
             "subpage-recycle-empty-dark",
             "subpage-language",
             "subpage-language-dark":
            return 5
        case "imgtext-sheet-kb", "imgtext-sheet-kb-dark", "kb-paint-appearance", "panel-menu-dark", "panel-export-dark", "panel-slash-dark", "glass-subtitle-dark", "glass-subtitle-light", "panel-menu-light", "export-md-dark", "export-md-light", "export-html-dark", "export-html-light", "export-main-dark", "export-main-light", "kb-corner2-search", "kb-corner2-weather", "kb-corner2-search-off", "kb-corner2-weather-off", "kb-corner2-search-dark", "kb-corner2-weather-dark", "kb-corner2-search-rootred2", "kb-corner2-weather-rootred2", "kb-corner2-editor", "kb-corner2-editor-off", "kb-corner2-plain", "kb-corner2-plain-off", "dino-dark-line12", "dino-light-line22", "dino-light-white4", "kb-corner2-search-winred", "kb-corner2-search-rootred", "kb-corner2-search-conred", "kb-corner2-search-transred", "kb-corner2-weather-conred", "kb-corner2-weather-transred", "kb-corner2-weather-winred", "kb-corner2-search-clearhost", "kb-corner2-weather-clearhost", "kb-corner2-search-clearhost-dark", "kb-corner2-weather-clearhost-dark", "kb-corner2-search-clearhost2", "kb-corner2-weather-clearhost2", "kb-corner2-search-reprbg", "kb-corner2-weather-reprbg", "kb-corner2-search-reprbg-dark", "kb-corner2-weather-reprbg-dark", "kb-corner2-search-drawbg", "kb-corner2-weather-drawbg", "kb-corner2-search-drawbg-dark", "kb-corner2-weather-drawbg-dark", "kb-corner2-search-bgonly", "kb-corner2-weather-bgonly", "kb-corner2-search-xhost":
            return 10
        case "export-progress",
             "export-progress-done":
            return 6
        case "launch-underlay":
            return 6
        case "launch-underlay-top":
            return 10
        case "first-line-enter",
             "audit-md-mix", "audit-md-lift":
            return 6
        case "readme-studio":
            return 24
        case "readme-music":
            // 音乐卡 meta 与封面经代理联网抓取，
            // 落定窗须覆盖抓取+图片落盘渲染。
            return 35
        case "readme-gestures":
            return 8
        case "scheme-toggle-home",
             "scheme-toggle-settings",
             "scheme-toggle-subpage":
            // 四拍切换+采样链约 9s，落定窗覆盖
            // 全链后截图认末拍（浅）状态。
            return 12
        case "readme-home":
            return 6
        case "measure-kb":
            return 9
        case "measure-formula-light":
            return 8
        case "measure-formula-dark":
            return 12
        case "measure-formula-pending":
            return 25
        case "measure-plain-tap":
            return 7
        case "next-attach":
            return 12
        case "next-caret":
            return 22
        case "next-search-kb":
            return 11
        default:
            return 2
        }
    }
}


extension ListView {
    // 双栏滚动恢复景（266，用户裁定以模拟器
    // 为准）：宽屏长笔记滚动→真 pop 离开→
    // 重进，flow 整页面与 independent 双栏面
    // 逐腿断言 offset 恢复（旧 guard wide 整
    // 段跳过时恒重置顶部、双腿红，负对照）。
    // 程序化置 offset 只驱动位置，capture/
    // restore 走产品 onDisappear/onAppear 真链。
    func openScrollRestoreWideScene() {
        let id = "sim-scroll-restore-wide"
        var dict = UserDefaults.standard
            .dictionary(forKey: "scrollRestoreAnchors")
            as? [String: String] ?? [:]
        dict.removeValue(forKey: id)
        UserDefaults.standard.set(
            dict, forKey: "scrollRestoreAnchors")
        let now = Clock.isoNow()
        let blocks = (0..<80).map { i in
            BlockState(node: [
                "id": "\(id)-b\(i)",
                "type": "paragraph",
                "children": [["text":
                    "双栏滚动恢复自验第\(i)段："
                    + "长笔记在宽屏双栏下滚动后"
                    + "离开重进，位置应恢复到离开"
                    + "时的块与比例，而不是重置到"
                    + "顶部。本段文字只为撑高。"]],
            ])
        }
        func makeItem(mode: String) -> MemoItem {
            var item = MemoItem(
                id: id, title: "双栏滚动恢复",
                pinned: false, createdAt: now,
                updatedAt: now, blocks: blocks)
            item.raw["layout"] = ["mode": mode]
            return item
        }
        var lines: [String] = []
        func chk(_ name: String, _ ok: Bool,
                 _ extra: String = "") {
            lines.append(
                "\(ok ? "PASS" : "FAIL") \(name)"
                + (extra.isEmpty ? "" : " \(extra)"))
        }
        func ui() -> EditorView.EditorUI? {
            EditorView.EditorUI.simCurrent
        }
        func push(_ mode: String) {
            let ed = EditorModel(
                item: makeItem(mode: mode),
                library: library)
            ed.wantsInitialFocus = false
            nav.editorHost.pushEditor(
                ed, kind: "open") { item in
                openLinkedMemo(item)
            }
        }
        func pop() {
            EditorHostingController.active?
                .navigationController?
                .popViewController(animated: false)
        }
        // 腿1 flow：整页滚 1500 离开重进恢复。
        push("flow")
        svWait(20, {
            ui()?.wide == true
                && ui()?.scrollViewByKey["flow"]?.sv
                    != nil
        }) { [self] ok in
            chk("wide-flow-surface", ok,
                "wide=\(ui()?.wide == true ? 1 : 0)")
            guard let sv = ui()?
                .scrollViewByKey["flow"]?.sv
            else { finish(); return }
            sv.contentOffset.y = 1500
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.6) { [self] in
                pop()
                svWait(15, {
                    EditorHostingController.active
                        == nil
                }) { [self] _ in
                    push("flow")
                    svWait(20, {
                        (ui()?.scrollViewByKey["flow"]?
                            .sv?.contentOffset.y ?? 0)
                            > 800
                    }) { [self] ok2 in
                        let off = ui()?
                            .scrollViewByKey["flow"]?
                            .sv?.contentOffset.y ?? -1
                        chk("wide-flow-restore", ok2,
                            "offset=\(Int(off))")
                        pop()
                        svWait(15, {
                            EditorHostingController
                                .active == nil
                        }) { [self] _ in leg2() }
                    }
                }
            }
        }
        // 腿2 independent：左右栏各滚 900 离开
        // 重进双栏各自恢复。
        func leg2() {
            push("independent")
            svWait(20, {
                ui()?.wide == true
                    && ui()?.scrollViewByKey["col0"]?
                        .sv != nil
                    && ui()?.scrollViewByKey["col1"]?
                        .sv != nil
            }) { [self] ok in
                chk("wide-ind-surface", ok)
                guard let s0 = ui()?
                        .scrollViewByKey["col0"]?.sv,
                      let s1 = ui()?
                        .scrollViewByKey["col1"]?.sv
                else { finish(); return }
                s0.contentOffset.y = 900
                s1.contentOffset.y = 900
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.6) { [self] in
                    pop()
                    svWait(15, {
                        EditorHostingController.active
                            == nil
                    }) { [self] _ in
                        push("independent")
                        svWait(20, {
                            (ui()?.scrollViewByKey[
                                "col0"]?.sv?
                                .contentOffset.y ?? 0)
                                > 450
                            && (ui()?.scrollViewByKey[
                                "col1"]?.sv?
                                .contentOffset.y ?? 0)
                                > 450
                        }) { [self] ok2 in
                            let o0 = ui()?
                                .scrollViewByKey["col0"]?
                                .sv?.contentOffset.y
                                ?? -1
                            let o1 = ui()?
                                .scrollViewByKey["col1"]?
                                .sv?.contentOffset.y
                                ?? -1
                            chk("wide-ind-restore",
                                ok2,
                                "col0=\(Int(o0)) "
                                + "col1=\(Int(o1))")
                            pop(); leg3()
                        }
                    }
                }
            }
        }

        // 腿3 文末尾区（2026-12-26 真机纯块长
        // 笔记文末偏差）：滚过末块底入尾区
        // （focusHotZone/底距不在块高内）离开
        // 重进，offset 应回到内容底（钳 maxY），
        // 不短缺尾区量、更不回顶部。旧 pick
        // 间隙回 nil 删锚/尾区钳 frac=1 时本
        // 腿红（负对照）。
        func leg3() {
            svWait(15, {
                EditorHostingController.active
                    == nil
            }) { [self] _ in leg3push() }
        }
        func leg3push() {
            push("flow")
            svWait(20, {
                ui()?.scrollViewByKey["flow"]?.sv
                    != nil
            }) { [self] _ in
                guard let sv = ui()?
                    .scrollViewByKey["flow"]?.sv
                else { finish(); return }
                let maxY = max(
                    -sv.adjustedContentInset.top,
                    sv.contentSize.height
                        + sv.adjustedContentInset
                            .bottom
                        - sv.bounds.height)
                sv.contentOffset.y = maxY + 400
                pop()
                svWait(15, {
                    EditorHostingController.active
                        == nil
                }) { [self] _ in
                    push("flow")
                    svWait(20, {
                        (ui()?.scrollViewByKey["flow"]?
                            .sv?.contentOffset.y ?? 0)
                            > maxY - 40
                    }) { [self] ok3 in
                        let off = ui()?
                            .scrollViewByKey["flow"]?
                            .sv?.contentOffset.y ?? -1
                        chk("wide-tail-restore", ok3,
                            "offset=\(Int(off)) "
                            + "maxY=\(Int(maxY))")
                        pop()
                        svWait(15, {
                            EditorHostingController
                                .active == nil
                        }) { [self] _ in finish() }
                    }
                }
            }
        }
        func finish() {
            lines.append(svDone(
                "scroll-restore-wide", lines,
                passHead: "PASS wide",
                failHead: "FAIL wide"))
            svWrite("scroll-restore-wide", lines)
        }
    }
}

#endif

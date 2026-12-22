// 背景色保持景分册（SZ216 体量拆分自
// MomentSimCaretJump.swift 迁出，纯搬移零
// 行为变更）：bg-color-hold 景族，仅 sim
// 编入，不改产品。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

// 背景色保持景（线 H，用户 2026-12-17 真机报
// 8 色选后瞬间变回默认、图片正常）：真点按全
// 链——更多→背景行→色点（workflow idb 逐个真
// 点本景落盘坐标），逐色断言模型生效+落盘保持
// +渲染面底色逐值（memo-background 层解析色
// = memoBgUI(hex)）；pop 重进回读+渲染保持；
// 点色后立即 pop 的快速退出单独一支；图↔色
// 互切不串、移除色回落默认。旧景（undo-blocks
// 等）直调模型生效单点绕过点按路，本景只认真
// 点按序列。定因账（自验批 a0f9ce86 对账）：
// 根因 = 线 D 采样链清链误清备忘背景层合法满
// 幅绘制面（模型/落盘全对、渲染被抹，图片面
// 有 contents 不受清），修复 = 清链豁免该层；
// 本景早期轮次的错周期迟到经点按时刻对账定
// 性为 idb 驱动停滞使断言窗错位（49958010791
// dot-c2 迟到 48s），断言改锚底表卸载落地。
extension AuditMdRunner {
    var bgcUI: EditorView.EditorUI? {
        EditorView.EditorUI.simCurrent
    }
    /// 色点帧安全取（开表失败时帧未量得，可选
    /// 链不护数组下标——CI 50024190599 trap
    /// 定因）：帧缺失/未量得返 nil，调用方记
    /// FAIL 续跑，不崩景。
    func bgcDotFrame(_ idx: Int) -> CGRect? {
        let frames = bgcUI?.bgDotFrames ?? []
        guard frames.count > idx,
              frames[idx].width > 0 else { return nil }
        return frames[idx]
    }
    /// 色点点按认落定帧（线 AB）：底表进场动画期
    /// 色点帧仍在移动（R1 dot-c0 实测 y=373 vs
    /// 落定 299），单次量测点按落空致 bg=nil 假红。
    /// 轮询至连续两读帧差 ≤1pt 才点，超时点最新帧
    /// 并记账（断言照判，不静默）。
    func bgcTapDotStable(_ idx: Int, _ tag: String,
                         _ failLog: String) {
        var last: CGRect?
        stepWait(10, {
            guard let f = self.bgcDotFrame(idx)
            else { return false }
            defer { last = f }
            guard let p = last else { return false }
            return abs(f.midX - p.midX) <= 1
                && abs(f.midY - p.midY) <= 1
        }) { ok in
            guard let f = self.bgcDotFrame(idx)
            else {
                self.log(failLog)
                self.bgFlush()
                return
            }
            if !ok {
                self.log("bgcolor dotstable timeout"
                    + " tag=\(tag)")
            }
            self.bgcTap("dot-\(tag)", f.midX, f.midY)
        }
    }
    func bgcTap(_ tag: String,
                        _ x: CGFloat, _ y: CGFloat) {
        log("bgcolor tap tag=\(tag)"
            + " x=\(Int(x)) y=\(Int(y))")
        bgFlush()
    }
    private func bgcPersisted() -> String? {
        library.memos.first {
            $0.id == ed.item.id
        }?.bgColor
    }
    /// 快轮询步（20ms）：rapidexit 支须在点按落
    /// 定后 220ms 生效窗内 pop，stepWait 的
    /// 250ms 轮询粒度不够。
    func stepFast(
        _ timeout: Double,
        _ cond: @escaping () -> Bool,
        _ body: @escaping (Bool) -> Void) {
        var left = max(1, Int(timeout / 0.02))
        steps.append((0.02, {
            if cond() { body(true); return true }
            left -= 1
            if left <= 0 { body(false); return true }
            return false
        }))
    }
    func bgcOpenSheet(_ tag: String,
                              _ attempt: Int = 0) {
        // 等帧窗 120s 锚 idb 派发延迟上界（线 S）：
        // 帧未量得不回落估式坐标，超时显式 FAIL
        // 记 frame-missing，红可归因。
        stepWait(120, {
            guard let f = self.bgcUI?.moreBtnFrame
            else { return false }
            return f.width > 0 && f.height > 0
        }) { _ in
            // ••• 真点认钮实测帧中心（editor.
            // moreBtn 量测通道）：安全区估式在
            // Duo 双屏窗与布局安全区脱钩落空
            // （CI 50030099753 定因）。
            if self.bgcUI?.showMenu == true {
                // 菜单已开（上轮误开导出等残留态）：
                // 不再点 •••，点按 toggle 会关菜单
                // 使恢复路断链（CI 50043618063）。
                self.log("bgcolor more-skip tag=\(tag)"
                    + " showExport="
                    + "\(self.bgcUI?.showExport == true ? 1 : 0)")
                self.bgFlush()
            } else if let f = self.bgcUI?.moreBtnFrame,
               f.width > 0 {
                self.log("bgcolor more-frame tag=\(tag)"
                    + " f=\(Int(f.minX)),\(Int(f.minY))"
                    + ",\(Int(f.width))x\(Int(f.height))")
                self.bgFlush()
                self.bgcTap("more-\(tag)", f.midX, f.midY)
            } else {
                // 帧缺失显式 FAIL（线 S）：旧回落
                // 安全区估式正是 CI 50030099753
                // 落空点，静默点估式不可归因。
                self.log("bgcolor more-frame FAIL"
                    + " frame-missing tag=\(tag)")
                self.bgFlush()
            }
        }
        // 导出面板误开恢复：等菜单面在位后，导出
        // 在位则真点返回钮实测帧回菜单（帧稳定
        // 判据同背景行，防动画期坐标陈旧）。
        stepWait(120, {
            self.bgcUI?.showMenu == true
        }) { _ in }
        var backLast: CGRect? = nil
        var backStable = 0
        stepWait(120, {
            guard let ui = self.bgcUI else {
                return false
            }
            if !ui.showExport { return true }
            guard let f = ui.exportBackFrame,
                  f.width > 0 else { return false }
            if f == backLast {
                backStable += 1
            } else {
                backLast = f
                backStable = 0
            }
            return backStable >= 2
        }) { _ in
            guard let ui = self.bgcUI,
                  ui.showExport,
                  let f = ui.exportBackFrame,
                  f.width > 0 else { return }
            self.log("bgcolor expback-frame tag=\(tag)"
                + " f=\(Int(f.minX)),\(Int(f.minY))"
                + ",\(Int(f.width))x\(Int(f.height))")
            self.bgFlush()
            self.bgcTap("expback-\(tag)",
                        f.midX, f.midY)
        }
        // 背景行真点须认稳定帧：面板进场动画期
        // 行帧逐帧漂移（147,238,213x49 →
        // 127,270,232x54），动画期采样 tap 落
        // 导出行（CI 50043618063 定因）。连续
        // 两轮轮询帧不变才认落定。
        var rowLast: CGRect? = nil
        var rowStable = 0
        stepWait(120, {
            guard let ui = self.bgcUI,
                  ui.showMenu, !ui.showExport,
                  let f = ui.bgRowFrame,
                  f.width > 0, f.height > 0 else {
                rowLast = nil
                rowStable = 0
                return false
            }
            if f == rowLast {
                rowStable += 1
            } else {
                rowLast = f
                rowStable = 0
            }
            return rowStable >= 2
        }) { _ in
            let ui = self.bgcUI
            // 背景行真点认行实测帧中心（bgRowFrame
            // 量测通道）：面板帧推算在开动画期陈
            // 旧落错行（CI 50037584257 c0 落导出
            // 行定因）。
            if let f = ui?.bgRowFrame, f.width > 0 {
                self.log("bgcolor bgrow-frame tag=\(tag)"
                    + " f=\(Int(f.minX)),\(Int(f.minY))"
                    + ",\(Int(f.width))x\(Int(f.height))"
                    + " showMenu=\(ui?.showMenu == true ? 1 : 0)")
                self.bgFlush()
                self.bgcTap("bgrow-\(tag)", f.midX, f.midY)
            } else {
                // 稳定帧未量得显式 FAIL（线 S）：旧
                // 回落面板帧推算在动画期陈旧落错
                // 行（CI 50037584257），不静默点。
                self.log("bgcolor bgrow-frame FAIL"
                    + " frame-missing tag=\(tag)"
                    + " showMenu=\(ui?.showMenu == true ? 1 : 0)"
                    + " showExport=\(ui?.showExport == true ? 1 : 0)")
                self.bgFlush()
            }
        }
        // 等待窗 120s 锚 idb 派发延迟：真点由
        // workflow 轮询量测文件后派发，idb 停滞
        // 实测达 108s（CI 50050217749 c3），30s
        // 窗会在点按执行前先超时误判落空。断言
        // 口径不变（落地锚定+33/33）。
        stepWait(120, {
            guard let ui = self.bgcUI,
                  ui.showBgSheet else { return false }
            return ui.bgDotFrames.count
                >= BgSheetView.bgColors.count
                && ui.bgDotFrames[0].width > 0
        }) { ok in
            if !ok {
                // 开表两试：菜单/背景行真点偶发落空
                // （CI 49951933767 c4 步）重发一轮，
                // 防景侧假红冒充产品红。
                if attempt == 0 {
                    // 重试步插队首：append 落队尾会
                    // 排在本色断言步之后，断言先跑
                    // 假红且重试时状态已错位（CI
                    // 50037584257 队列错位定因）。
                    let mark = self.steps.count
                    self.bgcOpenSheet(tag, 1)
                    let retry = Array(
                        self.steps[mark...])
                    self.steps.removeSubrange(mark...)
                    self.steps.insert(
                        contentsOf: retry, at: 0)
                } else {
                    let ui = self.bgcUI
                    self.log("bgcolor sheet-\(tag) FAIL"
                        + " showMenu="
                        + "\(ui?.showMenu == true ? 1 : 0)"
                        + " showBgSheet="
                        + "\(ui?.showBgSheet == true ? 1 : 0)"
                        + " dots="
                        + "\(ui?.bgDotFrames.count ?? -1)")
                    self.bgFlush()
                }
            }
        }
    }
    /// 落地锚定：底表卸载 = 色点真点落地证据。
    /// workflow idb 驱动偶发数十秒停滞（CI
    /// 49958010791 dot-c2 迟到 48s），断言窗锚
    /// 落地而非锚点按日志时刻，驱动延迟不冒充
    /// 产品红；点按落空时底表不卸载、断言照红。
    func bgcWaitDismissed() {
        stepWait(120, {
            self.bgcUI?.showBgSheet == false
        }) { _ in }
    }
    /// 渲染面判读（线 H 根因锁）：备忘背景层
    /// （memo-background）底色解析值须等于
    /// memoBgUI(hex)——采样链清链误清合法满幅
    /// 绘制面时模型/落盘全对而渲染回默认，本
    /// 断言是唯一能红的面（自验批定因）。
    func bgcRendered(_ hex: String)
        -> (Bool, String) {
        func find(_ v: UIView) -> UIView? {
            if v.accessibilityIdentifier
                == "memo-background" { return v }
            for c in v.subviews {
                if let r = find(c) { return r }
            }
            return nil
        }
        let win = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        guard let win, let bgv = find(win),
              let bgc = bgv.backgroundColor else {
            return (false, "layer-missing")
        }
        var r: CGFloat = 0, g: CGFloat = 0
        var b: CGFloat = 0, a: CGFloat = 0
        bgc.resolvedColor(with: bgv.traitCollection)
            .getRed(&r, green: &g, blue: &b, alpha: &a)
        var er: CGFloat = 0, eg: CGFloat = 0
        var eb: CGFloat = 0, ea: CGFloat = 0
        T.memoBgUI(hex)
            .resolvedColor(with: bgv.traitCollection)
            .getRed(&er, green: &eg, blue: &eb,
                    alpha: &ea)
        let ok = a > 0.95
            && abs(r - er) < 0.02
            && abs(g - eg) < 0.02
            && abs(b - eb) < 0.02
        return (ok, "rgb=\(Int(r * 255)),"
            + "\(Int(g * 255)),\(Int(b * 255))")
    }
    private func bgcPick(_ idx: Int, _ tag: String) {
        bgcOpenSheet(tag)
        bgcTapDotStable(idx, tag,
            "bgcolor c\(idx) dotframe FAIL"
            + " dots="
            + "\(bgcUI?.bgDotFrames.count ?? -1)")
        bgcWaitDismissed()
        let hex = BgSheetView.bgColors[idx]
        stepWait(8, { self.ed.bgColor == hex }) { ok in
            self.log("bgcolor c\(idx) applied"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        stepWait(8, {
            self.bgcPersisted() == hex
        }) { _ in
            let p = self.bgcPersisted()
            self.log("bgcolor c\(idx) persisted"
                + " \(p == hex ? "PASS" : "FAIL")"
                + " stored=\(p ?? "nil")")
            self.bgFlush()
        }
        stepWait(8, {
            self.bgcRendered(hex).0
        }) { _ in
            let (ok, rgb) = self.bgcRendered(hex)
            self.log("bgcolor c\(idx) rendered"
                + " \(ok ? "PASS" : "FAIL") \(rgb)")
            self.bgFlush()
        }
    }
    private func bgcPop() {
        EditorHostingController.active?
            .navigationController?
            .popViewController(animated: true)
    }
    private func bgcRepush() {
        stepWait(20, {
            EditorHostingController.active == nil
        }) { _ in
            guard let item = self.library.memos
                .first(where: {
                    $0.id == self.ed.item.id
                }) else { return }
            let fresh = EditorModel(
                item: item, library: self.library)
            fresh.wantsInitialFocus = false
            self.ed = fresh
            self.pushEditor?(fresh)
        }
        stepWait(20, {
            EditorHostingController.active != nil
        }) { _ in }
    }
    func planBgColorHold() {
        stepWait(30, { self.bgcUI != nil }) { ok in
            self.log("bgcolor setup"
                + " \(ok ? "ok" : "FAIL")"
                + " memo=\(self.ed.item.id)")
            self.bgFlush()
        }
        for i in BgSheetView.bgColors.indices {
            bgcPick(i, "c\(i)")
        }
        // 重进回读：pop 后以落盘项重建模型 push，
        // 认 init 回读值（真重进同路）。
        step(0.5) { self.bgcPop() }
        bgcRepush()
        let hex7 = BgSheetView.bgColors.last
            ?? BgSheetView.bgColors[0]
        stepWait(8, { self.ed.bgColor == hex7 }) { ok in
            self.log("bgcolor reenter"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        stepWait(8, {
            self.bgcRendered(hex7).0
        }) { _ in
            let (ok, rgb) = self.bgcRendered(hex7)
            self.log("bgcolor reenter-rendered"
                + " \(ok ? "PASS" : "FAIL") \(rgb)")
            self.bgFlush()
        }
        // 生命周期竞态：点色落定（bgClosing 置位）
        // 后立即 pop，生效若依赖 220ms 后回调+
        // 防抖落盘，本支必红。
        bgcOpenSheet("rx")
        bgcTapDotStable(3, "rx",
            "bgcolor rx dotframe FAIL")
        stepFast(120, {
            self.bgcUI?.bgClosing == true
        }) { ok in
            self.log("bgcolor rx-tap"
                + " \(ok ? "landed" : "FAIL")")
            self.bgFlush()
            self.bgcPop()
        }
        bgcRepush()
        let hex3 = BgSheetView.bgColors[3]
        stepWait(8, { self.ed.bgColor == hex3 }) { ok in
            self.log("bgcolor rapidexit"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        // 图↔色互切不串（选图回程在 sim 无真
        // picker，setBgImage 为选图落值同单点）。
        step(0.3) {
            self.ed.setBgImage("fid-bgcolor-sim")
            let ok = self.ed.bgImageFileId
                == "fid-bgcolor-sim"
            self.log("bgcolor img-set"
                + " \(ok ? "PASS" : "FAIL")")
            self.bgFlush()
        }
        bgcOpenSheet("ic")
        bgcTapDotStable(1, "ic",
            "bgcolor ic dotframe FAIL")
        bgcWaitDismissed()
        let hex1 = BgSheetView.bgColors[1]
        stepWait(8, {
            self.ed.bgColor == hex1
                && self.ed.bgImageFileId == nil
        }) { ok in
            self.log("bgcolor img-to-color"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")"
                + " fid=\(self.ed.bgImageFileId ?? "nil")")
            self.bgFlush()
        }
        step(0.3) {
            self.ed.setBgImage("fid-bgcolor-sim")
            let ok = self.ed.bgImageFileId != nil
                && self.ed.bgColor == hex1
            self.log("bgcolor color-kept"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        step(0.3) {
            self.ed.setBgImage(nil)
            let ok = self.ed.bgImageFileId == nil
                && self.ed.bgColor == hex1
            self.log("bgcolor img-remove"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        // 移除色回落默认（真点移除钮）。
        bgcOpenSheet("rm")
        var rmLast: CGRect?
        stepWait(120, {
            guard let f = self.bgcUI?.bgRemoveFrame,
                  f.width > 0 else { return false }
            defer { rmLast = f }
            guard let p = rmLast else { return false }
            return abs(f.midX - p.midX) <= 1
                && abs(f.midY - p.midY) <= 1
        }) { _ in
            guard let f = self.bgcUI?.bgRemoveFrame,
                  f.width > 0 else {
                self.log("bgcolor remove-frame FAIL"
                    + " frame-missing")
                self.bgFlush()
                return
            }
            self.bgcTap("remove", f.midX, f.midY)
        }
        bgcWaitDismissed()
        stepWait(8, { self.ed.bgColor == nil }) { ok in
            self.log("bgcolor remove-applied"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        stepWait(8, {
            self.bgcPersisted() == nil
        }) { _ in
            let p = self.bgcPersisted()
            self.log("bgcolor remove-persisted"
                + " \(p == nil ? "PASS" : "FAIL")"
                + " stored=\(p ?? "nil")")
            self.bgFlush()
        }
    }

}

#endif

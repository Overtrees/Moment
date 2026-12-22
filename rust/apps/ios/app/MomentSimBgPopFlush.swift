// bg-pop-flush 景（线 N）：点色后 220ms 生效窗内真 pop
// 卸载 + 模型析构，断言意图落盘/重进/渲染保持。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
enum BgPopState {
    static var memoId = ""
}
extension AuditMdRunner {
    // ── bg-pop-flush（线 N）：点色后 220ms 生效
    // 窗内真 pop 卸载 + 释放 runner 强引用使模型
    // 可析构，断言落盘/重进色保持。旧 rapidexit
    // 支 pop 动画 350ms > 220ms 生效窗、且 runner
    // 强引用 ed，session-end saveNow 恰在生效后
    // 救援，测不出析构丢失；本景以 animated:false
    // 模拟快速滑回在生效窗内完成卸载。pop 先行
    // 记账后置，记账耗时不把 pop 推出窗；窗证据
    // 行（pop 时刻生效未跑）只作账面、不计 PASS。
    private func bgcPopNowRelease() {
        BgPopState.memoId = ed.item.id
        EditorHostingController.active?
            .navigationController?
            .popViewController(animated: false)
        ed = nil
    }
    private func bgcPersistedById() -> String? {
        library.memos.first {
            $0.id == BgPopState.memoId
        }?.bgColor
    }
    private func bgcRepushById() {
        stepWait(20, {
            EditorHostingController.active == nil
        }) { _ in
            guard let item = self.library.memos
                .first(where: {
                    $0.id == BgPopState.memoId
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
    func planBgPopFlush() {
        stepWait(30, { self.bgcUI != nil }) { ok in
            self.log("bgpop setup"
                + " \(ok ? "ok" : "FAIL")"
                + " memo=\(self.ed.item.id)")
            self.bgFlush()
        }
        // 腿1：点色 → 生效窗内 pop+释放 → 落盘须
        // 已是所选色（意图即落盘），重进回读+渲染
        // 同色。修复前：session-end saveNow 存旧色、
        // 生效回调的防抖落盘随析构丢失。
        bgcOpenSheet("pf")
        step(1.0) {
            guard let f = self.bgcDotFrame(2) else {
                self.log("bgpop pf dotframe FAIL")
                self.bgFlush()
                return
            }
            self.bgcTap("dot-pf", f.midX, f.midY)
        }
        // 等待窗 120s 锚 idb 派发延迟（线 S）：
        // 40s 窗小于 48s/108s 停滞实证，快轮询
        // 粒度不变、窗内 pop 语义不变。
        stepFast(120, {
            self.bgcUI?.bgClosing == true
        }) { ok in
            let hex = BgSheetView.bgColors[2]
            let inWindow = ok
                && self.ed?.bgColor != hex
            self.bgcPopNowRelease()
            self.log("bgpop pf-window"
                + " inwindow=\(inWindow ? 1 : 0)")
            self.log("bgpop pf-tap"
                + " \(ok ? "landed" : "FAIL")")
            self.bgFlush()
        }
        let hex2 = BgSheetView.bgColors[2]
        stepWait(8, {
            self.bgcPersistedById() == hex2
        }) { _ in
            let p = self.bgcPersistedById()
            self.log("bgpop persisted"
                + " \(p == hex2 ? "PASS" : "FAIL")"
                + " stored=\(p ?? "nil")")
            self.bgFlush()
        }
        bgcRepushById()
        stepWait(8, {
            self.ed != nil && self.ed.bgColor == hex2
        }) { ok in
            self.log("bgpop reenter"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed?.bgColor ?? "nil")")
            self.bgFlush()
        }
        stepWait(8, {
            self.bgcRendered(hex2).0
        }) { _ in
            let (ok, rgb) = self.bgcRendered(hex2)
            self.log("bgpop rendered"
                + " \(ok ? "PASS" : "FAIL") \(rgb)")
            self.bgFlush()
        }
        // 腿2：移除色同窗 pop，落盘须已摘除。
        bgcOpenSheet("pr")
        stepWait(120, {
            (self.bgcUI?.bgRemoveFrame?.width ?? 0)
                > 0
        }) { _ in
            guard let f = self.bgcUI?.bgRemoveFrame,
                  f.width > 0 else {
                self.log("bgpop remove-frame FAIL"
                    + " frame-missing")
                self.bgFlush()
                return
            }
            self.bgcTap("remove-pf", f.midX, f.midY)
        }
        stepFast(120, {
            self.bgcUI?.bgClosing == true
        }) { ok in
            let inWindow = ok
                && self.ed?.bgColor != nil
            self.bgcPopNowRelease()
            self.log("bgpop pr-window"
                + " inwindow=\(inWindow ? 1 : 0)")
            self.log("bgpop pr-tap"
                + " \(ok ? "landed" : "FAIL")")
            self.bgFlush()
        }
        stepWait(8, {
            self.bgcPersistedById() == nil
        }) { _ in
            let p = self.bgcPersistedById()
            self.log("bgpop remove-persisted"
                + " \(p == nil ? "PASS" : "FAIL")"
                + " stored=\(p ?? "nil")")
            self.bgFlush()
        }
        bgcRepushById()
        stepWait(8, {
            self.ed != nil && self.ed.bgColor == nil
        }) { ok in
            self.log("bgpop remove-reenter"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed?.bgColor ?? "nil")")
            self.bgFlush()
        }
        // 腿3：取消关闭不改色（正常选色落定后开表
        // 点遮罩取消，落盘与模型恒保持所选色）。
        bgcOpenSheet("pc")
        step(1.0) {
            guard let f = self.bgcDotFrame(5) else {
                self.log("bgpop pc dotframe FAIL")
                self.bgFlush()
                return
            }
            self.bgcTap("dot-pc", f.midX, f.midY)
        }
        bgcWaitDismissed()
        let hex5 = BgSheetView.bgColors[5]
        stepWait(8, {
            self.ed != nil && self.ed.bgColor == hex5
        }) { _ in }
        bgcOpenSheet("px")
        step(1.0) {
            let win = UIApplication.shared
                .connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .first(where: \.isKeyWindow)
            let w = win?.bounds.width ?? 393
            let top = win?.safeAreaInsets.top ?? 59
            self.bgcTap("scrim-px", w / 2, top + 100)
        }
        bgcWaitDismissed()
        // 取消不改色认关闭链落定信号（底表卸
        // 载+closing 清账）后断言，不睡固定时。
        stepWait(8, {
            self.bgcUI?.showBgSheet == false
                && self.bgcUI?.bgClosing != true
        }) { _ in
            let p = self.bgcPersistedById()
            let ok = p == hex5
                && self.ed?.bgColor == hex5
            self.log("bgpop cancel-kept"
                + " \(ok ? "PASS" : "FAIL")"
                + " stored=\(p ?? "nil")")
            self.bgFlush()
        }
    }
}
#endif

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
    // 模拟快速滑回在生效窗内完成卸载。
    // pop 后重进断言的目标篇 id（景内单例态）。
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
    private func bgcPopLeg1(attempt: Int) {
        let idx = 2 + attempt
        let hex = BgSheetView.bgColors[idx]
        bgcOpenSheet("pf")
        step(1.0) {
            let f = self.bgcUI?.bgDotFrames[idx]
                ?? .zero
            self.bgcTap("dot-pf", f.midX, f.midY)
        }
        stepFast(40, {
            self.bgcUI?.bgClosing == true
        }) { ok in
            let inWindow = ok
                && self.ed?.bgColor != hex
            self.log("bgpop pf-window"
                + " attempt=\(attempt)"
                + " inwindow=\(inWindow ? 1 : 0)")
            self.bgFlush()
            if !inWindow && attempt < 2 {
                self.bgcWaitDismissed()
                self.bgcPopLeg1(attempt: attempt + 1)
                return
            }
            self.log("bgpop pf-tap"
                + " \(ok ? "landed" : "FAIL")")
            self.bgFlush()
            self.bgcPopNowRelease()
            self.step(1.8) {
                let p = self.bgcPersistedById()
                self.log("bgpop persisted"
                    + " \(p == hex ? "PASS" : "FAIL")"
                    + " stored=\(p ?? "nil")")
                self.bgFlush()
            }
            self.bgcRepushById()
            self.stepWait(8, {
                self.ed != nil
                    && self.ed.bgColor == hex
            }) { ok2 in
                self.log("bgpop reenter"
                    + " \(ok2 ? "PASS" : "FAIL")"
                    + " bg=\(self.ed?.bgColor ?? "nil")")
                self.bgFlush()
            }
            self.step(1.0) {
                let (ok3, rgb) = self.bgcRendered(hex)
                self.log("bgpop rendered"
                    + " \(ok3 ? "PASS" : "FAIL") \(rgb)")
                self.bgFlush()
                self.bgcPopLeg2(attempt: 0)
            }
        }
    }
    private func bgcPopLeg2(attempt: Int) {
        bgcOpenSheet("pr")
        stepWait(10, {
            (self.bgcUI?.bgRemoveFrame?.width ?? 0)
                > 0
        }) { _ in
            let f = self.bgcUI?.bgRemoveFrame ?? .zero
            self.bgcTap("remove-pf", f.midX, f.midY)
        }
        stepFast(40, {
            self.bgcUI?.bgClosing == true
        }) { ok in
            let inWindow = ok
                && self.ed?.bgColor != nil
            self.log("bgpop pr-window"
                + " attempt=\(attempt)"
                + " inwindow=\(inWindow ? 1 : 0)")
            self.bgFlush()
            if !inWindow && attempt < 2 {
                // 生效已跑（色已摘）：正常重选一色
                // 落定后再试移除腿。
                self.bgcWaitDismissed()
                self.bgcOpenSheet("pr")
                self.step(1.0) {
                    let f = self.bgcUI?.bgDotFrames[2]
                        ?? .zero
                    self.bgcTap("dot-pr", f.midX, f.midY)
                }
                self.bgcWaitDismissed()
                self.stepWait(8, {
                    self.ed?.bgColor
                        == BgSheetView.bgColors[2]
                }) { _ in }
                self.bgcPopLeg2(attempt: attempt + 1)
                return
            }
            self.log("bgpop pr-tap"
                + " \(ok ? "landed" : "FAIL")")
            self.bgFlush()
            self.bgcPopNowRelease()
            self.step(1.8) {
                let p = self.bgcPersistedById()
                self.log("bgpop remove-persisted"
                    + " \(p == nil ? "PASS" : "FAIL")"
                    + " stored=\(p ?? "nil")")
                self.bgFlush()
            }
            self.bgcRepushById()
            self.stepWait(8, {
                self.ed != nil
                    && self.ed.bgColor == nil
            }) { ok2 in
                self.log("bgpop remove-reenter"
                    + " \(ok2 ? "PASS" : "FAIL")"
                    + " bg=\(self.ed?.bgColor ?? "nil")")
                self.bgFlush()
                self.bgcPopLeg3()
            }
        }
    }
    private func bgcPopLeg3() {
        // 腿3：取消关闭不改色（正常选色落定后开表
        // 点遮罩取消，落盘与模型恒保持所选色）。
        bgcOpenSheet("pc")
        step(1.0) {
            let f = self.bgcUI?.bgDotFrames[5]
                ?? .zero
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
        step(0.8) {
            let p = self.bgcPersistedById()
            let ok = p == hex5
                && self.ed?.bgColor == hex5
            self.log("bgpop cancel-kept"
                + " \(ok ? "PASS" : "FAIL")"
                + " stored=\(p ?? "nil")")
            self.bgFlush()
        }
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
        // 同色。修复前：onDisappear/session-end
        // saveNow 存旧色、生效回调的防抖落盘随析构
        // 丢失，本腿必红。窗内判据：pop 时刻模型
        // bgColor 尚未翻转为所选色（生效未跑）；
        // CI 慢拍使生效先跑时换色重试（≤3 次），
        // 窗证据行不计入 PASS 计数。
        // 腿2/腿3 由腿1/腿2 收尾闭包链式入队
        // （重试入队不越序）。
        bgcPopLeg1(attempt: 0)
    }
}
#endif

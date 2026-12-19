// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── PDF 失败支桥路探针（自 MomentBridge-
// ExportProbe.swift 按作用拆分迁出）：本体
// 串行制链扩围后破 SZ216 体量锁，失败支
// 独立成册（判据与计数逐字不变）。
import Foundation

// ── PDF 失败支桥路探针（diag-gap S1）：受控注入
// PdfFailInject，经真链失败出口断言三条决策行
// （create / nav / draw）。负对照：未注入时同
// 窗口内不得新出这三条失败前缀。不动 export_
// probe 成功面既有判据与计数。
enum BridgeExportFailProbe {
    private static var retainedMaker: PdfMaker?
    private static var retainedDrawMaker: PdfDrawMaker?

    static func run(
        completion: @escaping ([String: Any]) -> Void) {
        var checks: [[String: Any]] = []
        func ck(_ name: String, _ pass: Bool,
                _ detail: String = "") {
            checks.append(["name": name, "pass": pass,
                           "detail": detail])
        }
        func marker(_ tag: String) -> String {
            let m = "EXPORT failprobe \(tag) "
                + String(Int(Date().timeIntervalSince1970
                    * 1000))
            DiagLog.shared.log(.info, m)
            return m
        }
        func after(_ mark: String,
                   contains needle: String) -> Bool {
            DiagLog.shared.loadIfNeeded()
            let entries = DiagLog.shared.today
            guard let idx = entries.lastIndex(where: {
                $0.text == mark || $0.text.contains(mark)
            }) else { return false }
            let start = entries.index(after: idx)
            return entries[start...].contains {
                $0.text.contains(needle)
            }
        }
        func finish() {
            PdfFailInject.clear()
            retainedMaker = nil
            retainedDrawMaker = nil
            let failed = checks.filter {
                ($0["pass"] as? Bool) == false
            }
            DiagLog.shared.log(
                failed.isEmpty ? .info : .error,
                "EXPORT failprobe checks=\(checks.count) "
                    + "failed=\(failed.count)")
            completion([
                "checks": checks,
                "passed": checks.count - failed.count,
                "failed": failed.count,
            ])
        }

        // ── 负对照：武装后直接 take 消费、不经
        // 导出出口——三条失败前缀不得新出；另验
        // 未武装时 take* 皆空。
        PdfFailInject.clear()
        ck("fail_neg_take_idle_create",
           PdfFailInject.takeCreateReason() == nil)
        ck("fail_neg_take_idle_nav",
           !PdfFailInject.takeNav())
        ck("fail_neg_take_idle_draw",
           !PdfFailInject.takeDraw())
        PdfFailInject.arm(.createZeroPages)
        _ = PdfFailInject.takeCreateReason()
        PdfFailInject.arm(.nav)
        _ = PdfFailInject.takeNav()
        PdfFailInject.arm(.draw)
        _ = PdfFailInject.takeDraw()
        let mNeg = marker("neg")
        ck("fail_neg_create",
           !after(mNeg, contains: "PDF make create failed"),
           "consumed inject must not log create")
        ck("fail_neg_nav",
           !after(mNeg, contains: "PDF make nav failed"),
           "consumed inject must not log nav")
        ck("fail_neg_draw",
           !after(mNeg, contains: "PDF draw failed"),
           "consumed inject must not log draw")

        // ── create failed（zero pages）──
        let mCreate = marker("create")
        PdfFailInject.arm(.createZeroPages)
        let makerCreate = PdfMaker()
        retainedMaker = makerCreate
        makerCreate.make(
            html: "<html><body>x</body></html>",
            fileName: "export-fail-create.pdf") { _ in
            ck("fail_create_zero_pages",
               after(mCreate,
                     contains: "PDF make create failed: zero pages"),
               "expect create failed zero pages")
            PdfFailInject.clear()

            // ── nav failed ──
            let mNav = marker("nav")
            PdfFailInject.arm(.nav)
            let makerNav = PdfMaker()
            retainedMaker = makerNav
            makerNav.make(
                html: "<html><body>y</body></html>",
                fileName: "export-fail-nav.pdf") { _ in
                ck("fail_nav",
                   after(mNav,
                         contains: "PDF make nav failed"),
                   "expect nav failed")
                PdfFailInject.clear()

                // ── draw failed ──
                let mDraw = marker("draw")
                PdfFailInject.arm(.draw)
                let ctx = BridgeExportProbe.makeContext(
                    avatar: nil)
                let drawMaker = PdfDrawMaker()
                retainedDrawMaker = drawMaker
                drawMaker.make(
                    ctx: ctx,
                    fileName: "export-fail-draw.pdf") { url in
                    ck("fail_draw",
                       after(mDraw,
                             contains: "PDF draw failed"),
                       "expect draw failed url=\(String(describing: url))")
                    // 负对照续：注入已清，inject
                    // 原因字面不得再出现。
                    let mPost = marker("post")
                    PdfFailInject.clear()
                    ck("fail_neg_draw_inject_cleared",
                       !after(mPost,
                              contains: "PDF draw failed: inject"),
                       "inject reason must not linger")
                    finish()
                }
            }
        }
    }
}
#endif

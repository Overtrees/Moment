// 模拟器截图 harness（Actions 严格 27.2 机位出图，
// 2026-12-10，仿 Moment-simshots faces harness）：
// 仅 sim 构建定义 MOMENT_SIM_SCREENSHOTS 时编入，
// 生产包零残留。启动参数 -momentScene substitutes
// 驱动既有导航漏斗落到三替身场景（段首 run-in /
// 键值 chip / 行内公式加面 + 负对照），workflow
// 等待后 simctl screenshot。内存构造篇，不落库；
// 不置编辑态，截预览面兑现。
#if MOMENT_SIM_SCREENSHOTS
import Foundation
import SwiftUI

enum SimScene {
    static var current: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-momentScene"),
              i + 1 < a.count else { return "home" }
        return a[i + 1]
    }
}

extension ListView {
    func simScreenshotScene() {
        guard SimScene.current == "substitutes"
        else { return }
        // 等开屏地板+开库种子落定再导航（有界重试）。
        func attempt(_ left: Int) {
            guard left > 0 else { return }
            if library.memos.isEmpty {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1) {
                    attempt(left - 1)
                }
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2.5) {
                openSubstitutesScene()
            }
        }
        attempt(15)
    }

    private func openSubstitutesScene() {
        let texts = [
            "**结论** 本次量测达标，段首标题领起"
                + "正文同段混排，不占独立标题行。",
            "参数 `宽 466 · 高 678 · 重 12g`"
                + " 已记录，键值串成 chip 面。",
            "由 $E=mc^2$ 可得行内公式加面，"
                + "与正文同行呈现。",
            "**结论** 本次量测达标，参数"
                + " `宽 466 · 高 678`，由"
                + " $E=mc^2$ 可得（三替身同段）。",
            "负对照：前文 **强调** 与"
                + " `let x = 1` 普通代码不命中。",
        ]
        let blocks: [BlockState] = texts.enumerated()
            .map { i, t in
                BlockState(node: [
                    "id": "sim-sub-\(i)",
                    "type": "paragraph",
                    "children": [["text": t]],
                ])
            }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-substitutes", title: "三替身",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
    }
}
#endif

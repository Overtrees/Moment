// compose-real 真键组字（2026-12-28 用户
// 裁定立项）：拼音键盘逐键真点按走系统
// IME 组字→候选上屏，覆盖程序化
// setMarkedText 景（caret-anchor）覆盖
// 不了的系统滞后与 caret 显示帧责任面。
// 目标 app 为同 job 已装的 sim 构建
// （-momentScene compose-real 只做落焦
// setup+快照，零注入）；数值判读认 app
// 侧 audit-md-compose-real.txt，CI
// verdict 脚本收口，本测试只驱动与留证
// （截图附件），不断言产品数值。
// 残差：模拟器 IME≠真机、点按节奏合成、
// 候选栏无无障碍元素须坐标点按——绿不
// 冒充真机终判。
import XCTest

final class ComposeRealTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testComposeRealLongPinyinCommit() {
        let app = XCUIApplication(
            bundleIdentifier: "app.tiger4240.lychee1720")
        app.launchArguments = [
            "-momentScene", "compose-real"]
        app.launch()

        // 等编辑页落焦调起软件键盘；未调起
        // 时点按正文区上部补落焦（有界重试）。
        let keyboard = app.keyboards.firstMatch
        if !keyboard.waitForExistence(timeout: 20) {
            app.coordinate(withNormalizedOffset:
                CGVector(dx: 0.5, dy: 0.30)).tap()
            XCTAssertTrue(
                keyboard.waitForExistence(timeout: 20),
                "software keyboard never appeared")
        }
        attach(app, "compose-real-keyboard")

        // 拼音键盘判别：试打 ni，候选栏应现
        // 中文候选；不现则点地球键切换重试
        // （有界 4 轮，CI 预置键盘序为主路）。
        XCTAssertTrue(ensurePinyin(app),
                      "pinyin keyboard not reached")

        // 长拼音逐键真点按：marked 折多行
        // （真机 bug 形态：长 marked 折行后
        // 候选上屏 caret 落末字左侧）。
        let pinyin = String(repeating:
            "zheshiwomendechangpinyinshuruceshi",
            count: 5)
        for ch in pinyin {
            let key = app.keys[String(ch)]
            XCTAssertTrue(
                key.waitForExistence(timeout: 5),
                "key \(ch) missing")
            key.tap()
        }
        attach(app, "compose-real-marked")

        // 候选栏首候选坐标点按上屏（候选
        // 栏不暴露无障碍元素，认键盘帧上方
        // 候选带几何；坐标稳定性首跑校准）。
        let kb = keyboard.frame
        let appFrame = app.frame
        let dx = 0.20
        let dy = (kb.minY - 24) / appFrame.height
        app.coordinate(withNormalizedOffset:
            CGVector(dx: dx, dy: dy)).tap()

        // 上屏落定留证：caret 显示帧认截图
        // 人眼/像素判读，数值认 app 快照。
        Thread.sleep(forTimeInterval: 2.5)
        attach(app, "compose-real-committed")
        XCTAssertTrue(keyboard.exists,
                      "keyboard gone after commit")
    }

    private func ensurePinyin(
        _ app: XCUIApplication) -> Bool {
        for _ in 0..<4 {
            for ch in "ni" {
                let key = app.keys[String(ch)]
                if key.waitForExistence(timeout: 5) {
                    key.tap()
                }
            }
            // 候选栏中文候选（你/尼/呢任一）。
            let cand = app.staticTexts.matching(
                NSPredicate(format:
                    "label IN {'你','尼','呢','拟'}")
            ).firstMatch
            if cand.waitForExistence(timeout: 3) {
                // 清试打 marked：退格两键。
                tapDelete(app, times: 2)
                return true
            }
            tapDelete(app, times: 2)
            // 地球键切换下一键盘。
            let globe = app.keys.matching(
                NSPredicate(format:
                    "label CONTAINS[c] 'keyboard' "
                    + "OR label CONTAINS '键盘'")
            ).firstMatch
            if globe.exists { globe.tap() }
            Thread.sleep(forTimeInterval: 1)
        }
        return false
    }

    private func tapDelete(
        _ app: XCUIApplication, times: Int) {
        let del = app.keys.matching(
            NSPredicate(format:
                "label CONTAINS[c] 'delete' "
                + "OR label CONTAINS '删除'")
        ).firstMatch
        for _ in 0..<times where del.exists {
            del.tap()
        }
    }

    private func attach(
        _ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(
            screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}

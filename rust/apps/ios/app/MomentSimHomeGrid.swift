// 首页网格列数景（2026-12-17 二列网格 SZ216 拆分）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 首页网格列数景（2026-12-17 二列网格，
    /// 2026-12-18 判定源改窗宽 + 列数公式
    /// 600/950/1600 三档）：满笔记首页落定
    /// 后读窗尺寸（判定源）、量测宽
    /// （nav.homeW，安全区内宽，仅记账）与
    /// nav 派生，按公式（窗宽 ≥600 或手机
    /// 横屏入网格；≥1600 五列、≥950 四列、
    /// 余三列）判读 wide/cols，写 audit 行
    /// 供 CI 断言。手机横屏须 cols=3（852
    /// 横屏量测宽约 734 亦三列）；Duo 展开
    /// 竖 669 须 cols=3、展开横 951 须
    /// cols=4；折叠 466 须单列。
    func openHomeGridColsScene() {
        openHomeManyScene()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3.0) { [self] in
            let win = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first
            let s = win?.bounds.size ?? .zero
            let mw = nav.homeW
            let land = s.width > s.height
                && s.height <= 560
            let expectWide = s.width >= 600 || land
            let expectCols = s.width >= 1600 ? 5
                : (s.width >= 950 ? 4 : 3)
            let pass = nav.homeWide == expectWide
                && (!expectWide
                    || nav.homeCols == expectCols)
                && (!land || nav.homeCols == 3)
            let duo = DuoChrome.shared
            let line = "grid-cols"
                + " \(pass ? "PASS" : "FAIL")"
                + " w=\(Int(s.width))"
                + " h=\(Int(s.height))"
                + " mw=\(Int(mw))"
                + " land=\(land ? 1 : 0)"
                + " wide=\(nav.homeWide ? 1 : 0)"
                + " cols=\(nav.homeCols)"
                + " expectWide=\(expectWide ? 1 : 0)"
                + " expectCols=\(expectCols)"
                + " form=\(duo.homeForm.rawValue)"
                + " safeT=\(Int(duo.insets.top))"
                + " safeB=\(Int(duo.insets.bottom))"
                + " safeL=\(Int(duo.insets.leading))"
                + " safeR=\(Int(duo.insets.trailing))"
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

}
#endif

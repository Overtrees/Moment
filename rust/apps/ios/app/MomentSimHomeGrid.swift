// 首页网格列数景（2026-12-17 二列网格 SZ216 拆分）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 首页网格列数景（2026-12-17 二列网格，
    /// 2026-12-18 横屏恒三列 + 判定源改窗宽）：
    /// 满笔记首页落定后读窗尺寸（判定源）、
    /// 量测宽（nav.homeW，安全区内宽，仅记
    /// 账）与 nav 派生，按公式（窗宽 ≥600 或
    /// 手机横屏入网格；≥1100 四列、手机横屏
    /// 或 ≥768 三列、竖屏余二列）判读
    /// wide/cols，写 audit 行供 CI 断言。手
    /// 机横屏须 cols=3（852 横屏量测宽约
    /// 734 亦三列）；Duo 展开竖 669 须入网
    /// 格 cols=2（量测宽约 589 旧口径落单
    /// 列为负对照）；折叠 466 须单列。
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
            let expectCols = s.width >= 1100 ? 4
                : (land || s.width >= 768 ? 3 : 2)
            let pass = nav.homeWide == expectWide
                && (!expectWide
                    || nav.homeCols == expectCols)
                && (!land || nav.homeCols == 3)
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

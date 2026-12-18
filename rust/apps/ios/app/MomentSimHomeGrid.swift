// 首页网格列数景（2026-12-17 二列网格 SZ216 拆分）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 首页网格列数景（2026-12-17 二列网格，
    /// 2026-12-18 判定源改窗宽；同日平滑公式
    /// 改判）：满笔记首页落定后读窗尺寸（判
    /// 定源）、量测宽（nav.homeW，安全区内
    /// 宽）与 nav 派生，按平滑公式独立判读
    /// wide/cols/cap/cardW，写 audit 行供 CI
    /// 断言。公式：≥1600 五列；Duo 展开横
    /// （duoRail 宽>高）与 iPad 横屏（pad 宽
    /// >高）形态谓词强制四列；余 ≥1130 四
    /// 列、余三列；三列容器封顶 856（卡宽
    /// 上限 260）、余 1240。手机横屏须
    /// cols=3；Duo 展开竖 669 须 cols=3、
    /// 展开横 951 须 cols=4 f4=1；iPad 横
    /// 须 f4=1；折叠 466 须单列。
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
            // 独立判读：设备事实（idiom/形态/窗
            // 尺寸）重算平滑公式，不读产品派生。
            let forced = (s.width > s.height)
                && (UIDevice.current
                    .userInterfaceIdiom == .pad
                    || DuoChrome.shared.homeForm
                        == .duoRail)
            let expectCols = s.width >= 1600 ? 5
                : (forced ? 4
                    : (s.width >= 1130 ? 4 : 3))
            let expectCap: CGFloat =
                expectCols == 3 ? 856 : 1240
            // 手机横屏预留独立重算：中心线 48
            // + 半钮 28 + 间隙 14 = 90（预留随
            // 中心线反推，旧写死静态量已退役）。
            let trailPad: CGFloat = land
                ? DuoChrome.railCenterFromTrailing
                    + 28 + 14 : 24
            let contentW = min(mw, expectCap)
                - 24 - trailPad
            let cardW = expectWide
                ? (contentW
                    - CGFloat(expectCols - 1) * 14)
                    / CGFloat(expectCols)
                : 0
            let duo = DuoChrome.shared
            // 形态期望（Duo 展开竖入栏锁）：手机
            // 横屏 phoneLandscapeRail；系统竖栏
            // （safeR≥60）或展开竖签名（竖屏宽
            // 600–767、高≤1024、顶安全区≥40）
            // duoRail；余 inline。旧判定展开竖
            // form=inline 即红（负对照）。
            let duoP = s.height > s.width
                && s.width >= 600 && s.width < 768
                && s.height <= 1024
                && duo.insets.top >= 40
                && duo.insets.trailing < 60
            let expectForm = land
                ? "phoneLandscapeRail"
                : (duo.insets.trailing >= 60 || duoP
                   ? "duoRail" : "inline")
            let pass = nav.homeWide == expectWide
                && (!expectWide
                    || nav.homeCols == expectCols)
                && (!land || nav.homeCols == 3)
                && (!expectWide
                    || DuoChrome.shared
                        .gridContainerCap == expectCap)
                && (!expectWide || expectCols != 3
                    || cardW <= 260.5)
                && duo.homeForm.rawValue == expectForm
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
                + " cap=\(Int(expectCap))"
                + " f4=\(forced ? 1 : 0)"
                + " cardW=\(String(format: "%.1f", cardW))"
                + " form=\(duo.homeForm.rawValue)"
                + " expectForm=\(expectForm)"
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

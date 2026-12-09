import Foundation
import SwiftUI
import UIKit

// ── Duo 竖栏铬面（fix_duo_folded_immersive）──
// iPhone Duo 折叠/展开时系统把状态栏移到侧边竖
// 栏（vertical bar，iOS 27.1）：窗口仍满幅，竖栏
// 以非对称安全区呈现（折叠态 trailing 约 80pt，
// 内含摄像头/时钟/WiFi 系统簇）。旧形态背景只填
// 安全区，竖栏露系统黑底与浅色页底割裂（用户
// 2026-12-09 实报「侧边怎么是黑的」）。沉浸口径：
// 背景延展进竖栏（根层 T.bg ignoresSafeArea），
// 返回/更多等圆钮迁入竖栏系统簇下方竖排成玻璃
// 栏；编辑页标题胶囊与头像恢复原 iPhone 布局居
// 中于内容区（用户 2026-12-09 裁定）。
// 判定单点：根 GeometryReader 量测 safeAreaInsets
// .trailing ≥60 即竖栏在位（非 Duo 设备恒 0、零
// 行为变更）；量测变化记 Diag DUO 行供判读。
final class DuoChrome: ObservableObject {
    static let shared = DuoChrome()
    @Published private(set) var barTrailing: CGFloat = 0
    @Published private(set) var winSize: CGSize = .zero

    var hasRail: Bool { barTrailing >= 60 }

    /// 大屏铬面缩放令牌（用户 2026-12-09 裁定）：
    /// 按窗口宽分档——iPhone/折叠单列基准 1.0，
    /// Duo 展开/小平板 1.18，iPad 大屏 1.3。头像/
    /// 标题胶囊/返回/更多/完成/贴键盘胶囊/选中
    /// 工具栏同乘此令牌，单点派生防散写。
    var chromeScale: CGFloat {
        if winSize.width >= 1000 { return 1.3 }
        if winSize.width >= 700 { return 1.18 }
        return 1.0
    }

    /// 标题截断位数随档放大：10 / 14 / 18。
    var titleLimit: Int {
        if winSize.width >= 1000 { return 18 }
        if winSize.width >= 700 { return 14 }
        return 10
    }

    /// 竖栏系统簇（摄像头/时钟/WiFi）底缘估算：
    /// 折叠态截图量测簇底约 176pt，栏首钮顶距取
    /// 188 留 12 间隔，与顶栏钮 46 径、栏内距 14
    /// 同节奏。
    static let railTop: CGFloat = 188
    static let railSpacing: CGFloat = 14

    func update(size: CGSize, insets: EdgeInsets) {
        let bar = insets.trailing
        guard abs(bar - barTrailing) > 0.5
            || size != winSize else { return }
        barTrailing = bar
        winSize = size
        DiagLog.shared.log(.info,
            "DUO chrome win=\(Int(size.width))x"
            + "\(Int(size.height)) safeT="
            + "\(Int(insets.top)) safeB="
            + "\(Int(insets.bottom)) safeL="
            + "\(Int(insets.leading)) safeR="
            + "\(Int(insets.trailing)) rail="
            + "\(hasRail ? 1 : 0)")
    }
}

/// 根量测探针：GeometryReader 只量测不命中，把
/// 窗口尺寸（安全区内尺寸 + 四边 insets 还原满幅）
/// 与四边安全区送 DuoChrome 单点。不得
/// ignoresSafeArea——忽略后 geo.safeAreaInsets 恒
/// 0，竖栏判定永不触发（27.2 全幅实证定因）。
struct DuoChromeProbe: View {
    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { report(geo) }
                .onChange(of: geo.size) { _ in
                    report(geo)
                }
                .onChange(of: geo.safeAreaInsets) { _ in
                    report(geo)
                }
        }
        .allowsHitTesting(false)
    }

    private func report(_ geo: GeometryProxy) {
        let i = geo.safeAreaInsets
        DuoChrome.shared.update(
            size: CGSize(
                width: geo.size.width
                    + i.leading + i.trailing,
                height: geo.size.height
                    + i.top + i.bottom),
            insets: i)
    }
}

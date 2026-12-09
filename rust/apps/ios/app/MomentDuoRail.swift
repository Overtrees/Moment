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
// 顶栏圆钮迁入竖栏系统簇下方竖排成玻璃栏，标题
// 胶囊留内容区顶部居中（阅读焦点不进窄栏）。
// 判定单点：根 GeometryReader 量测 safeAreaInsets
// .trailing ≥60 即竖栏在位（非 Duo 设备恒 0、零
// 行为变更）；量测变化记 Diag DUO 行供判读。
final class DuoChrome: ObservableObject {
    static let shared = DuoChrome()
    @Published private(set) var barTrailing: CGFloat = 0
    @Published private(set) var winSize: CGSize = .zero

    var hasRail: Bool { barTrailing >= 60 }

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

/// 根量测探针：满幅 GeometryReader 只量测不命中，
/// 把窗口尺寸与四边安全区送 DuoChrome 单点。
struct DuoChromeProbe: View {
    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear {
                    DuoChrome.shared.update(
                        size: geo.size,
                        insets: geo.safeAreaInsets)
                }
                .onChange(of: geo.size) { _ in
                    DuoChrome.shared.update(
                        size: geo.size,
                        insets: geo.safeAreaInsets)
                }
                .onChange(of: geo.safeAreaInsets) { _ in
                    DuoChrome.shared.update(
                        size: geo.size,
                        insets: geo.safeAreaInsets)
                }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

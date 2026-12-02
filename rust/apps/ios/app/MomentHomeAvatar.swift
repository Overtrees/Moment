// ── 首页头像（DinoView/AvatarHolder/AvatarView/头像变更通知名）（上帝文件第二轮拆分 自 MomentHome.swift 迁出，
// 纯搬移零行为变更；访问级变更与只移证明见本线交付报告） ──
import Foundation
import SwiftUI
import UIKit

// ── 恐龙线稿头像（与 Web icons.rs DINO_PATHS 同一份
// path 数据，viewBox 512，描边 icon-muted/22/圆头） ──
struct DinoView: View {
    var size: CGFloat

    static let paths: [String] = [
        "M 90,460 L 90,170 C 90,110 140,70 210,70 L 380,95 C 440,95 470,130 470,185 C 470,225 450,240 410,245 C 350,250 280,230 210,265 C 190,275 190,295 210,310 C 270,350 350,380 410,360 C 435,350 440,325 410,315",
        "M 160,330 C 180,380 230,440 280,460",
        "M 240,365 C 220,400 240,440 310,460",
        "M 90,460 L 310,460",
        "M 415,135 C 425,140 435,150 435,160",
        "M 230,115 C 260,95 310,120 355,140",
        "M 255,140 C 255,170 290,195 320,185 C 345,175 350,150 335,135",
        "M 290,145 C 290,165 315,165 315,150",
        "M 250,243 L 255,265 L 265,243 M 275,245 L 282,270 L 292,245 M 302,246 L 310,273 L 320,247 M 330,248 L 340,275 L 350,248 M 360,249 L 370,274 L 380,248 M 390,248 L 400,270 L 408,246 M 415,244 L 425,263 L 432,240 M 438,235 L 448,252 L 452,228",
        "M 250,323 L 255,305 L 263,326 M 273,329 L 280,308 L 288,333 M 298,336 L 306,313 L 314,340 M 324,343 L 333,318 L 341,346 M 351,348 L 361,323 L 369,351 M 379,352 L 389,328 L 396,353 M 404,351 L 413,330 L 418,348",
    ]

    /// 极简 SVG path 解析（仅 M/L/C，与 DINO_PATHS 实际
    /// 用到的命令集一致），坐标按 viewBox 512 缩放。
    static func parse(_ d: String, scale s: CGFloat) -> Path {
        var path = Path()
        let tokens = d.replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: { $0 == " " || $0 == "\n" })
            .map(String.init)
        var i = 0
        var cmd = ""
        func num() -> CGFloat {
            defer { i += 1 }
            return (CGFloat(Double(tokens[i]) ?? 0)) * s
        }
        while i < tokens.count {
            if tokens[i].allSatisfy({ $0.isLetter }) {
                cmd = tokens[i]
                i += 1
                if cmd == "M" {
                    let x = num(), y = num()
                    path.move(to: CGPoint(x: x, y: y))
                    cmd = "L"
                }
                continue
            }
            switch cmd {
            case "L":
                let x = num(), y = num()
                path.addLine(to: CGPoint(x: x, y: y))
            case "C":
                let x1 = num(), y1 = num()
                let x2 = num(), y2 = num()
                let x = num(), y = num()
                path.addCurve(
                    to: CGPoint(x: x, y: y),
                    control1: CGPoint(x: x1, y: y1),
                    control2: CGPoint(x: x2, y: y2))
            default:
                i += 1
            }
        }
        return path
    }

    var body: some View {
        let s = size / 512
        ZStack {
            ForEach(0..<Self.paths.count, id: \.self) { i in
                Self.parse(Self.paths[i], scale: s)
                    .stroke(T.iconMuted,
                            style: StrokeStyle(
                                lineWidth: 22 * s,
                                lineCap: .round,
                                lineJoin: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

/// 头像面：玻璃圆 + 恐龙线稿；备忘有自定义头像
/// （avatars 通道，data URL）时整圆贴图（Web 同口径）。
final class AvatarHolder: ObservableObject {
    @Published var custom: UIImage?

    func refresh(memoId: String?, library: Library?) {
        guard let id = memoId, let library else {
            custom = nil
            return
        }
        library.loadAvatar(for: id)
        if let url = library.avatarDataURL(for: id) {
            // 解码收口 MediaDecode 头像单点
            // （feat_media_scheduling）：旧形
            // 消费方直解全尺寸、每 holder 各
            // 解一份、无缓存无记账——现经头
            // 像桶解码 + 头像池（调度契约
            // ②③）。
            custom = MediaDecode.avatarImage(
                fromDataURL: url)
        } else {
            custom = nil
        }
    }
}

struct AvatarView: View {
    var size: CGFloat
    var memoId: String? = nil
    var library: Library? = nil
    @StateObject private var holder = AvatarHolder()

    // 圆内恐龙构图常数（相对圆径 D，用户
    // 2026-11-28 参考图定案，fix_avatar_dino_
    // position）：恐龙描边外接框在 viewBox
    // 512 口径为 x 79…481（宽 402）/ y 59…471
    // （路径坐标 ± 描边半宽 11）；目标占 D 比
    // 例——描边宽 0.698、左距 0.191、顶距
    // 0.337、底边越圆底 0.052 由圆裁切（下巴/
    // 颈部贴圆下缘）。画布 = 0.698÷402×512 =
    // 0.8891；offsetX = 0.191 − 79×0.698÷402
    // = 0.0538；offsetY = 0.337 − 59×0.698÷
    // 402 = 0.2346。首页/编辑页共用本组件，
    // 常数单点、两处同值同源。
    static let dinoCanvasScale: CGFloat = 0.8891
    static let dinoOffsetX: CGFloat = 0.0538
    static let dinoOffsetY: CGFloat = 0.2346

    var body: some View {
        Group {
            if let custom = holder.custom {
                Image(uiImage: custom)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                // 回退恐龙：圆框本体（尺寸/glass/
                // 点按）零改动，只按上方构图常数
                // 摆圆内绘图。旧 Web 口径（size−8
                // 底对齐，list.rs:1599-1652）下绘
                // 图顶距仅 0.214D、底悬空 0.071D，
                // 与参考图（顶距 0.337D、底贴圆
                // 下缘裁切）分叉，本批改判；Web
                // 侧未动、分叉登记于报告。
                DinoView(size: size * Self.dinoCanvasScale)
                    .offset(x: size * Self.dinoOffsetX,
                            y: size * Self.dinoOffsetY)
                    .frame(width: size, height: size,
                           alignment: .topLeading)
                    .glassControl(radius: Radius.pill)
            }
        }
        .onAppear {
            holder.refresh(memoId: memoId, library: library)
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: .momentAvatarChanged)) { note in
            if (note.object as? String) == memoId {
                holder.refresh(memoId: memoId,
                               library: library)
            }
        }
    }
}

extension Notification.Name {
    static let momentAvatarChanged =
        Notification.Name("momentAvatarChanged")
}

// ── 列表 ───────────────────────────────────────────
/// 首页滚动探针（fix_home_regressions_0957）：直读
/// 承载滚动视图的 contentOffset + adjustedContent-
/// Inset 得「距顶滚动量」，替代旧基线捕获制（旧制
/// 以 spacerRow 几何首读定基线 firstRowMinY：基线
/// 本应在静止于顶时采，却在启动首帧/导航转场等几
/// 何未定帧被首读毒化——误差 ≥30pt 令 compactP
/// 满格、头像与胶囊整隐且命中关死（关门点 = 满
/// 格点，AUD-A-04 阈值对齐后两事同点），
/// 且基线终生不重采、无任何恢复路径，0.9.57 真机
/// 实报 S2/S3）。本探针量测对象即所需量本身：距
/// 顶量 = max(0, offset.y + inset.top)，静止于顶
/// 恒 0、下拉过冲钳 0，无基线、无捕获窗、无可毒
/// 化状态。探针视图挂根 ZStack 背景（与 Editor-
/// NavProbe 同点位族），入窗后经响应链定位自身宿
/// 主控制器、自其视图向下找到首页子树唯一的滚动
/// 视图（窄屏 List / 宽屏 ScrollView 二选一恒在，
/// 编辑器等其它控制器的滚动视图不在本子树内）并
/// KVO 观察；形态切换换滚动视图时经 updateUIView
/// 与有界重试重找；被编辑器覆盖期间探针离窗自动
///  detach、返回时重挂并直读现值（返回瞬间的紧凑
/// 态由滚动视图真值决定，不靠历史状态）。找不到
/// 时只留待后续重试、scrollOffset 保持 0（页眉恒
/// 展开，无害降级），不猜基线。
/// 改判补注（fix_home_header_vanish，0.9.58 用户
/// 装机复报头像/胶囊仍偶尔不见）：直读本身无误，
/// 但旧出口零消毒——attach 同步首读与 KVO 单帧读
/// 数直达呈现层，滚动视图首帧/重挂瞬间 content-
/// Offset 尚未落到静止值（−inset.top）时首读即假
/// 偏移（inset.top≈59 → 距顶量 ≈59，整隐/命中关
/// 死皆可达），且 15–29 的命中带无 Diag 留痕、无
/// 从下手。本批在探针出口加消毒单点（Scroll-
/// OffsetSanitizer：未落定不发布、静止带跨入命中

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
    /// 四边安全区全量（形态判定与景量测同源；
    /// barTrailing 为其 trailing 派生、旧消费
    /// 不变）。
    @Published private(set) var insets: EdgeInsets
        = EdgeInsets()

    var hasRail: Bool { barTrailing >= 60 }

    /// Duo 展开竖屏判定单点（用户 2026-12-18
    /// 裁定展开竖页眉入状态栏侧边栏）：展开竖
    /// 系统状态栏横置于顶、trailing 安全区为
    /// 0，hasRail 不触发，须以几何签名认领——
    /// 竖屏宽 600–767（iPhone 竖恒 <600、iPad
    /// 全屏竖恒 ≥768）、高 ≤1024（iPad 分屏/
    /// 台前窗高恒 ≥1024 且顶安全区为 iPad 档
    /// 24）、顶安全区 ≥40（iPhone 档状态栏，
    /// iPad 档 24 不入）。三条件同立才认领，
    /// 任一漂移即回 inline（负对照：iPad 竖/
    /// 分屏景 form 恒 inline）。
    var duoUnfoldedPortrait: Bool {
        winSize.height > winSize.width
            && winSize.width >= 600
            && winSize.width < 768
            && winSize.height <= 1024
            && insets.top >= 40
            && !hasRail
    }

    /// 首页形态单点（用户 2026-12-11 真机终判
    /// 分流，取代 12-10 全形态键盘胶囊）：手机
    /// 竖屏/iPad = inline（页眉原地向左展开）；
    /// 手机横屏（宽>高且高≤560，iPad 横屏高
    /// 恒 >560 不入）= 右侧竖栏页眉 + 键盘胶
    /// 囊；Duo 折叠/展开横（系统竖栏安全区在
    /// 位）与 Duo 展开竖（几何签名认领，应用
    /// 竖栏）= 竖栏页眉 + 键盘胶囊。消费方只
    /// 读本派生，禁散布宽高/安全区谓词。
    enum HomeForm: String {
        case inline, phoneLandscapeRail, duoRail
    }
    var homeForm: HomeForm {
        // 手机横屏先判：横屏 trailing 安全区
        // （灵动岛侧）可达 ≥60，hasRail 单判会
        // 误认 Duo 竖栏（2026-12-11 模拟器实证
        // 钮列落 railTop 188）；Duo 折叠/展开高
        // 恒 >560，不与本档冲突。
        if winSize.height > 0
            && winSize.width > winSize.height
            && winSize.height <= 560 {
            return .phoneLandscapeRail
        }
        if hasRail || duoUnfoldedPortrait {
            return .duoRail
        }
        return .inline
    }
    /// 搜索呈现模式单点：inline 原地展开，其
    /// 余贴键盘上方胶囊（间距 1）。
    var searchUsesKeyboardCapsule: Bool {
        homeForm != .inline
    }
    /// 双栏形态分档单点（用户 2026-12-27
    /// 裁定）：手机默认关、横屏手动开；Duo/
    /// iPad 默认可开。存量 layout.mode 优先、
    /// 不回改（决议在 EditorModel 单点）。
    enum TwoPaneForm: String {
        case phone, duoFolded, duoPad
    }
    /// Duo 展开判别：展开竖几何签名，或竖栏
    /// 在位且短边 ≥600（展开横 951×669）；
    /// 折叠态短边为手机档（约 430）不入。
    var duoUnfolded: Bool {
        duoUnfoldedPortrait
            || (hasRail
                && min(winSize.width,
                       winSize.height) >= 600)
    }
    var twoPaneForm: TwoPaneForm {
        if UIDevice.current.userInterfaceIdiom
            == .pad { return .duoPad }
        if homeForm == .duoRail {
            return duoUnfolded
                ? .duoPad : .duoFolded
        }
        return .phone
    }
    static func twoPaneDefaultOn(
        _ form: TwoPaneForm) -> Bool {
        form == .duoPad
    }
    /// 开关显隐单点（2026-12-27 11:46 修订）：
    /// 手机横屏长边 ≥844（6.1 档起，含
    /// 852/874/932）显示默认关手动开，6.1
    /// 以下横屏（667/812）不显示且不呈现
    /// 双栏（存量 mode 不回改数据）；竖屏
    /// 窄屏隐藏；Duo 折叠不显示、展开与
    /// iPad 宽 ≥600 显示默认可开；通用宽屏
    /// 式（768×600 或宽 ≥1100）恒显示，
    /// Duo 折叠恒不显示优先于宽屏式。
    static func twoPaneVisible(
        width: CGFloat, height: CGFloat,
        form: TwoPaneForm) -> Bool {
        if form == .duoFolded { return false }
        if (width >= 768 && height >= 600)
            || width >= 1100 { return true }
        if form == .duoPad {
            return width >= 600
        }
        return width >= 844 && width > height
            && height <= 560 && height > 0
    }
    func twoPaneVisibleNow(
        _ size: CGSize) -> Bool {
        // 阈值认窗口长边（6.1 档 844 为窗宽口
        // 径）：调用方传的是编辑 ZStack 安全区
        // 尺寸，横屏左右安全区各扣约 59 后
        // 874→756，恒低于 844 致菜单双栏行永
        // 不出现（2026-12-27 真机横屏菜单无双
        // 栏项定因）。窗尺寸单源在本类 winSize
        // （根探针满幅还原），在位时恒认它，
        // 入参只作探针未报时回落。
        let s = winSize.width > 0 ? winSize : size
        return Self.twoPaneVisible(
            width: s.width,
            height: s.height,
            form: twoPaneForm)
    }
    /// 双栏设备能力单点（设置通用-编辑组开
    /// 关显隐）：长边达 6.1 档或大屏形态即
    /// 可设默认，竖屏亦显（默认偏好与横屏
    /// 菜单即时开关分工）；6.1 以下与 Duo
    /// 折叠恒不显，与菜单口径同源。
    var twoPaneCapable: Bool {
        if twoPaneForm == .duoFolded { return false }
        if twoPaneForm == .duoPad { return true }
        return max(winSize.width, winSize.height)
            >= 844
    }
    /// 网格列数单点（2026-12-18 平滑公式，
    /// 取代 950 四列阈值的 −26% 卡宽台阶）：
    /// 通用窗宽路径三列容器封顶 856（卡宽上限
    /// 260），四列阈值后移至卡宽连续点 1130
    /// （四列卡 =(1130−90)/4=260.0，台阶≈0）；
    /// ≥1600 五列（容器 1240 四列卡 291→五列
    /// 卡 291，连续）。设备裁定以形态谓词强制
    /// 四列：Duo 展开横（duoRail 且宽>高）与
    /// iPad 横屏（pad 且宽>高）恒四列，不随通
    /// 用阈值后移；Duo 展开竖 669 与 iPad 竖
    /// 768–834 落通用三列。消费方（syncHome
    /// Size/网格框/页眉收轴）只读本派生与
    /// gridContainerCap，禁散布阈值谓词。Web
    /// 无设备谓词、纯窗宽同公式（--grid-cap
    /// 令牌同值）。
    var gridForcedFour: Bool {
        let land = winSize.width > winSize.height
        if homeForm == .duoRail && land { return true }
        if UIDevice.current.userInterfaceIdiom == .pad
            && land { return true }
        return false
    }
    var gridCols: Int {
        if winSize.width >= 1600 { return 5 }
        if gridForcedFour { return 4 }
        return winSize.width >= 1130 ? 4 : 3
    }
    /// 网格容器上限单点：三列档封顶 856 使卡
    /// 宽上限 260（内容 808：(808−28)/3=260）；
    /// 四/五列档 1240（iOS 无 ≥1600 硬件，五
    /// 列档不放宽与 Web 1560 的差异为不可达
    /// 档保底）。网格框与页眉收轴同消费本值。
    var gridContainerCap: CGFloat {
        gridCols == 3 ? 856 : 1240
    }
    /// 手机横屏右侧竖栏顶距（旧紧凑顶栏顶距
    /// 4 贴顶，用户实报）：20。右距与内容预
    /// 留不再自定常数，统一由中心线令牌反推
    /// （见 railCenterFromTrailing）。
    static let landscapeRailTopPad: CGFloat = 20

    /// 竖栏中心线单点：系统状态环心距窗口
    /// trailing 边 48pt（三形态截图像素圆拟
    /// 合：折叠 47.84、展开横 48.00、展开竖
    /// 47.67；折叠全幅 466 环心 x=418 同账）。
    /// 三竖栏形态钮心恒对齐此线：系统竖栏经
    /// railCenterOffsetX 探入安全区对齐环心；
    /// 应用竖栏右距由中心线反推（中心线 −
    /// 列宽/2），禁各形态自定右距——旧展开
    /// 竖右距写死 20 致钮心距右缘 53、偏环
    /// 心 5.2pt（用户 2026-12-18 实报偏左，
    /// 像素量测环心 621.3pt/钮心 615.8pt）。
    static let railCenterFromTrailing: CGFloat = 48

    /// 竖栏几何令牌单点（三竖栏形态同消费，
    /// 禁消费方按形态散算）：系统竖栏（Duo
    /// 折叠/展开横，trailing 安全区在位）列宽
    /// = 安全区宽、钮列以 offset 探入安全区
    /// 外对齐中心线、顶距 railTop 落簇下；
    /// 应用竖栏（手机横屏/Duo 展开竖，无
    /// trailing 安全区）列宽 = 首页栏钮径
    /// 56×缩放（编辑钮 46×缩放同列居中、两
    /// 页钮心同线）、右距 = 中心线 − 列宽/2
    /// （手机横屏 48−28=20 逐值不变；展开竖
    /// 48−33.04≈15）、offset 0。顶距：手机
    /// 横屏 20；Duo 展开竖认 chromeTopPad
    /// （状态栏横置于顶、安全区已排除其高，
    /// 钮列与标题坞顶同线）。
    var railColumnWidth: CGFloat {
        hasRail ? barTrailing : 56 * chromeScale
    }
    var railTopPad: CGFloat {
        if hasRail { return Self.railTop }
        if homeForm == .phoneLandscapeRail {
            return Self.landscapeRailTopPad
        }
        return chromeTopPad
    }
    var railTrailingPad: CGFloat {
        hasRail ? 0
            : Self.railCenterFromTrailing
                - railColumnWidth / 2
    }
    /// 手机横屏钮心距屏右缘（2026-12-28 真
    /// 机红圈：钮右空一处浪费）：栏钮层在安
    /// 全区内（trailing 59），旧 offset 0 +
    /// 右距 20 致钮心距屏缘 107、钮右缘空
    /// 84，安全区与右距双扣（同双栏右预留
    /// 同族，hasRail 阈值 60 恰漏 59）。钮
    /// 径 46，钮心 35 即钮右缘距屏 12 边距
    /// （2026-12-28 用户改判：8 太贴边改 12，
    /// 正文缘距随之 66→70 对称）、热区完
    /// 整在屏内；灵动岛在侧边纵向居中，钮
    /// 列顶区不重叠。offset 探入安全区 =
    /// inset + (48−35)。
    static let phoneRailCenterFromTrailing:
        CGFloat = 35
    var railOffsetX: CGFloat {
        if hasRail {
            return barTrailing + railCenterOffsetX
        }
        if homeForm == .phoneLandscapeRail {
            return insets.trailing
                + Self.railCenterFromTrailing
                - Self.phoneRailCenterFromTrailing
        }
        return 0
    }
    /// 网格内容右预留单点（安全区内距口径）：
    /// 系统竖栏恒 24；Duo 展开竖列宽+右距+
    /// 间隙 14≈95；手机横屏钮右移后栏列左
    /// 界距屏 63（钮心 35+列半宽 28），内容
    /// 右缘让至左界+14、扣已计安全区 59 后
    /// 内距 18，取网格标准下限 24（旧 90 为
    /// 安全区内再叠全预留双扣）。
    var railContentReserve: CGFloat {
        if hasRail { return 24 }
        if homeForm == .phoneLandscapeRail {
            return max(24,
                Self.phoneRailCenterFromTrailing
                    + railColumnWidth / 2 + 14
                    - insets.trailing)
        }
        return railColumnWidth + railTrailingPad + 14
    }

    /// 编辑正文左右内距单点（2026-12-28 对
    /// 称右扩定版）：手机横屏正文缘距屏恒
    /// 70 = 钮心距缘 35 + 钮半径 23 + 正文
    /// 与钮左缘净空 12，内距 = 70 − 本侧
    /// 安全区、下限 7（852 横屏安全区 59
    /// → 内距 11、左右缘距屏 70，单
    /// 列正文宽 712、双栏每栏 342，分隔线
    /// 恒居屏心）；844 档内距随式放大保净
    /// 空与线居中。双栏不呈现档（667/812）
    /// 无中线约束，左距恒 16 不为对称白让
    /// 可视宽，右距仍认净空式。Duo 展开竖
    /// 右距认 railContentReserve（见下）；
    /// 其余形态恒 16 逐值不变。消费方禁散算。
    var editorContentLeadingPad: CGFloat {
        if homeForm == .phoneLandscapeRail
            && !twoPaneVisibleNow(winSize) {
            return 16
        }
        return editorContentPad(insets.leading)
    }
    var editorContentTrailingPad: CGFloat {
        // Duo 展开竖应用竖栏无 trailing 安全
        // 区，正文右内距认 railContentReserve
        // 单源（同首页/子页预留 95）：右缘距屏
        // 95、与编辑钮左缘（距屏 75.1）净空
        // 19.9≥12，单列/双栏/flow 三面同消费
        // 本令牌、滚动不钻钮下。旧恒 16 致正
        // 文右缘与钮列重叠 59.1、只靠顶距避让
        // （2026-12-28 审计定因，锁 [380]）。
        // 系统竖栏（折叠/展开横）内容已在安
        // 全区内、iPad inline 恒 16 不动。
        if duoUnfoldedPortrait {
            return railContentReserve
        }
        return editorContentPad(insets.trailing)
    }
    private func editorContentPad(
        _ inset: CGFloat) -> CGFloat {
        homeForm == .phoneLandscapeRail
            ? max(7, Self.phoneRailCenterFromTrailing
                + 23 + 12 - inset) : 16
    }
    /// 编辑滚动条右净空单点（2026-12-28 真
    /// 机：钮贴边后给滚动条留协调空间）：单
    /// 列/flow 滚动框在安全区内、框右缘距屏
    /// insets.trailing（852 横屏 59），指示
    /// 条默认贴框右缘（右内距约 3），钮左缘
    /// 距屏 35+23=58，无 margin 净空仅 8。
    /// 经 contentMargins scrollIndicators
    /// 把指示条左移至与钮左缘净空 12，指示
    /// 条落内容右缘（距屏 70）与钮左缘之间
    /// 的间隙带；852 横屏 margin=8，指示条
    /// 右缘与正文右缘同距屏 70、与钮净空
    /// 同为 12。双栏 independent 两栏指示
    /// 条恒隐藏（2026-12-28 定版：左栏条贴
    /// 分隔线成伪栏界、右栏条压正文右缘，
    /// 隐藏后栏界只认中分隔线，每栏扩得的
    /// 5 不被指示条预留回收，滚动独立不
    /// 变），不加 margin。其余形态恒 0。
    var editorScrollIndicatorTrailingMargin:
        CGFloat {
        guard homeForm == .phoneLandscapeRail
        else { return 0 }
        return max(0,
            Self.phoneRailCenterFromTrailing
                + 23 + 12 - insets.trailing - 3)
    }
    /// 手机横屏坞横排单点（2026-12-28 真机：
    /// 矮高 393 下竖排坞 144 占屏高近四成、
    /// 页眉区呈实心栏）：横屏恒认紧凑横排坞
    /// （头像与胶囊同行），不待滚动触发；其
    /// 余形态认滚动紧凑态不变。
    var editorDockLandscapeCompact: Bool {
        homeForm == .phoneLandscapeRail
    }

    /// 大屏铬面缩放令牌（用户 2026-12-09 裁定，
    /// 2026-12-13 全页顶栏审计统一）：全页面顶
    /// 栏控件唯一缩放源——首页头像/搜索、编辑
    /// 返回/更多/完成/头像/标题胶囊、子页页头
    /// （SubpageTier.chromeScale 改读本令牌）、
    /// 贴键盘胶囊/选中工具栏同乘。分档与 Web
    /// --chrome-scale 同谓词：高 <560 横屏手机
    /// 竖向空间先行恒 1.0（旧纯宽判定令横屏
    /// 852×393 误入 1.18、坞高 185 占屏高近
    /// 半）；宽 ≥600 入 1.18（旧 700 阈值漏
    /// Duo 展开 669 与 iPad 分屏 2/3，子页已
    /// 600 分档致同页头两钮一放大一不放大）；
    /// 宽 ≥1000 入 1.3。iPhone 竖屏/Duo 折叠
    /// 466 恒 1.0 逐值不变。
    var chromeScale: CGFloat {
        if winSize.height > 0
            && winSize.height < 560 { return 1.0 }
        if winSize.width >= 1000 { return 1.3 }
        if winSize.width >= 600 { return 1.18 }
        return 1.0
    }

    /// 贴键盘 MD 胶囊高单源（体检线3 A3③）：
    /// 呈现面（Menus 样式钮高）与滚动跟随余量
    /// （ViewContent targetBottom）同消费本值，
    /// 禁再写死 32——大屏 1.18/1.3 档胶囊高
    /// 37.8/41.6，写死余量令光标行底被胶囊
    /// 压 5.8/9.6pt。选中工具栏高（13 档字 +
    /// 上下 6 内距，随同一令牌缩放）不超本值，
    /// 余量按本值预留双态恒不压行。
    var mdBarCapsuleH: CGFloat {
        32 * chromeScale
    }

    /// 搜索贴键盘胶囊高单源（HomeSearchKey-
    /// boardCapsule 呈现面与景量测共读，禁景
    /// 侧再写死 52）。
    var searchKbCapsuleH: CGFloat {
        52 * chromeScale
    }

    /// 搜索 inline 展开字段宽单源（呈现面
    /// 0↔本值与景量测共读，禁景侧写死 140）。
    var searchFieldExpandedW: CGFloat {
        140 * chromeScale
    }

    /// 首页搜索胶囊高单源（inline 展开面与
    /// 触发钮同高，呈现面共读）。
    var homeSearchCapsuleH: CGFloat {
        66 * chromeScale
    }

    /// 编辑页标题胶囊基高单源（默认档帧高，
    /// 字号增量由呈现面另加；景几何发布共读
    /// 基高，禁景侧写死 66）。手机横屏认呼
    /// 吸档坞高 64 与头像同高。
    var editorTitleCapsuleBaseH: CGFloat {
        editorDockLandscapeCompact
            ? Self.landscapeDockHeight
            : 66 * chromeScale
    }

    /// 贴键盘胶囊底距键盘顶的间距单源：呈现面
    /// （Menus mdBarLayer 底距）与滚动跟随目标
    /// （ViewContent targetBottom）同消费，禁再
    /// 各写字面量 1。
    var kbCapsuleGap: CGFloat { 1 }

    /// 斜杠样式钮横向停靠单点（2026-12-28
    /// 用户真机：横屏居中未适配、打字主要在
    /// 右侧）：竖栏形态（手机横屏/Duo）钮心
    /// 对齐右竖栏钮中心线（手机横屏距屏右
    /// 缘 35、Duo 48，同 rail 令牌），落键盘
    /// 上方右栏下、右手就近；inline（手机
    /// 竖屏/iPad）居中不变。offset 探入
    /// trailing 安全区同 railOffsetX 口径：
    /// 层在安全区内、右内距 10，钮右缘目标
    /// 距屏 = 中心线 − 半钮宽（20×缩放），
    /// offset = 安全区 + 10 − 目标右缘距。
    var mdBarSlashRightAligned: Bool {
        homeForm != .inline
    }
    var mdBarSlashOffsetX: CGFloat {
        guard mdBarSlashRightAligned else {
            return 0
        }
        let center = homeForm
            == .phoneLandscapeRail
            ? Self.phoneRailCenterFromTrailing
            : Self.railCenterFromTrailing
        return insets.trailing + 10
            - (center - 20 * chromeScale)
    }

    /// 光标行底与胶囊顶之间的避让余量单源：
    /// 跟随目标 = kbTop − (胶囊高 + 间距 + 本
    /// 余量)，行底恰停胶囊上方本值处
    /// （fix_ios_kb_avoid_tail 令牌化，原内联
    /// 常数 8 行为等价迁入）。
    var caretRevealMargin: CGFloat { 8 }

    /// 标题截断位数随档放大：10 / 14 / 18，
    /// 与 chromeScale 同谓词（横屏手机 10、
    /// Duo 展开 14）。
    var titleLimit: Int {
        if winSize.height > 0
            && winSize.height < 560 { return 10 }
        if winSize.width >= 1000 { return 18 }
        if winSize.width >= 600 { return 14 }
        return 10
    }

    /// 竖栏系统簇（摄像头/时钟/WiFi）底缘估算：
    /// 折叠态截图量测簇底约 176pt，栏首钮顶距取
    /// 188 留 12 间隔，与顶栏钮 46 径、栏内距 14
    /// 同节奏。
    static let railTop: CGFloat = 188
    static let railSpacing: CGFloat = 14

    /// 系统竖栏钮列水平修正：安全区竖栏宽约
    /// 84、栏心距右缘 42，系统状态环心距右
    /// 缘 48（railCenterFromTrailing）不在栏
    /// 心——钮按栏心居中即偏右约 6pt（用户
    /// 2026-12-09 实报）。修正 = barTrailing/2
    /// − 中心线，钮心恒对齐环心；首页/编辑/
    /// 子页竖栏钮同消费此单点，禁各页自算。
    var railCenterOffsetX: CGFloat {
        barTrailing / 2 - Self.railCenterFromTrailing
    }

    /// 手机横屏上下间距呼吸档令牌单源
    /// （2026-12-28 用户定版持平档+呼吸间
    /// 距）：坞顶距 14、坞高 64、坞下间隙
    /// 12、内容顶 90、底距 32；分隔线只在
    /// 正文区，线顶 = 内容顶与首行持平、线
    /// 底距屏 32（852×393 线 90–361），页眉
    /// 区无竖线穿过。旧账顶距 7/坞高 72/
    /// 内容顶 87/底距双栏 24 单列 40、分隔
    /// 线全高顶到屏缘（「线太顶」）整替退
    /// 役。编辑/首页/设置/子页同消费本组令
    /// 牌，Web --landscape-* 同值；边距 12
    /// 横向几何不变。
    static let landscapeChromeTopPad:
        CGFloat = 14
    static let landscapeDockHeight:
        CGFloat = 64
    static let landscapeDockContentGap:
        CGFloat = 12
    static let landscapeBottomPad:
        CGFloat = 32
    /// 横屏内容顶（派生单源，禁消费方散算
    /// 14+64+12）：852×393 恒 90。
    static var landscapeContentTop: CGFloat {
        landscapeChromeTopPad
            + landscapeDockHeight
            + landscapeDockContentGap
    }

    /// 大屏顶距令牌：iPhone 基准 7（安全区已含
    /// 灵动岛高）；手机横屏认呼吸档 14（见上
    /// 令牌组）；Duo 展开/小平板 16、iPad 22
    /// ——大屏状态栏矮（iPad 安全区约 24），沿用
    /// 7 则头像/胶囊距状态栏仅约 7pt 贴顶（用户
    /// 2026-12-09 实报 iPad 截图量测）。首页/
    /// 编辑/子页页头同消费。
    var chromeTopPad: CGFloat {
        if homeForm == .phoneLandscapeRail {
            return Self.landscapeChromeTopPad
        }
        if winSize.height > 0
            && winSize.height < 560 { return 7 }
        if winSize.width >= 1000 { return 22 }
        if winSize.width >= 600 { return 16 }
        return 7
    }

    /// 编辑坞高单点：手机横屏横排坞认呼吸档
    /// 64（头像/胶囊同高，呈现面同读本值）；
    /// 其余形态竖排坞头像 72×chromeScale 不
    /// 变（紧凑横排同 72）。
    var editorDockHeight: CGFloat {
        editorDockLandscapeCompact
            ? Self.landscapeDockHeight
            : 72 * chromeScale
    }

    /// 编辑正文顶距单点（横屏首行被标题胶囊
    /// 盖住根治）：页眉坞高=顶距+(头像72+距6
    /// +胶囊66)×chromeScale。顶距=max(155,
    /// 坞底+8)：竖屏/Duo 折叠档 1.0 坞底
    /// 151→159，Duo 展开/iPad 随坞高走
    /// （展开 16+170+8=194、iPad 大屏
    /// 22+187+8=217），首行恒在坞下 8。
    var editorTopPad: CGFloat {
        // 手机横屏呼吸档：内容顶认令牌派生
        // 90（坞顶距 14+坞高 64+间隙 12），不
        // 沿用竖排 159 账在矮高下压出实心栏。
        if editorDockLandscapeCompact {
            return Self.landscapeContentTop
        }
        return max(155, chromeTopPad
            + 144 * chromeScale + 8)
    }

    /// 横屏输入态内容顶单点（2026-12-28 真
    /// 机：双栏打字键盘占下半、页眉坞 90 顶
    /// 距再吃一截，可见带只剩约三行、光标
    /// 行被顶到屏顶切掉）：正文键盘在位时
    /// 标题坞让位（页眉同谓词隐藏）、内容
    /// 顶回收至坞顶距 14，可见带由约 75
    /// 扩至约 150（约五行上下文）；收键盘
    /// 回呼吸档 90。谓词（横屏∧键盘∧正文
    /// 焦点，标题编辑不入）由消费方组装、
    /// 本点只认布尔入参不散算几何。
    func editorTopPad(inputBand: Bool)
        -> CGFloat {
        editorDockLandscapeCompact && inputBand
            ? Self.landscapeChromeTopPad
            : editorTopPad
    }

    /// 编辑正文底距单点：手机横屏呼吸档恒
    /// 32（单列/flow/independent 同值，旧
    /// 单列 40/双栏 24 分叉退役）；其余形态
    /// 逐值不变（单列 40、双栏 24）。键盘补
    /// 偿 kbPad 由消费方另加。
    func editorBottomPad(dual: Bool) -> CGFloat {
        if homeForm == .phoneLandscapeRail {
            return Self.landscapeBottomPad
        }
        return dual ? 24 : 40
    }

    /// 光标揭示底预留单源：胶囊高+间距+余量
    /// （followCaret targetBottom 同式）。键盘
    /// 在位内容底距须 ≥ kbPad+本预留，否则文
    /// 末/栏尾光标推滚被 contentSize 钳短
    /// （短缺=预留−静息底距：双栏 24 档约
    /// 17、大屏缩放档约 27、横屏 32 档约 9、
    /// 单列 40 档约 1，2026-12-28 双栏跟随
    /// 全面审计定因）；静息底距呼吸档不变，
    /// 只补键盘期滚动余量，与竖屏同账。
    var caretRevealReserve: CGFloat {
        mdBarCapsuleH + kbCapsuleGap
            + caretRevealMargin
    }
    func editorKbBottomPad(dual: Bool,
                           kbPad: CGFloat) -> CGFloat {
        kbPad > 0
            ? kbPad + max(editorBottomPad(dual: dual),
                          caretRevealReserve)
            : editorBottomPad(dual: dual)
    }

    /// 双栏分隔线纵向内收单点（持平档）：
    /// 手机横屏线顶 = 内容顶（与首行持平）、
    /// 线底距屏 = 底距 32，只在正文区呈现；
    /// 其余形态恒 0 全高逐值不变。子页双栏
    /// 线在滚动内容内、线顶天然认内容顶，只
    /// 消费底内收。
    var dividerTopInset: CGFloat {
        homeForm == .phoneLandscapeRail
            ? editorTopPad : 0
    }
    /// 输入态线顶随内容顶回收（持平不变量
    /// 不变：线顶恒 = 当刻内容顶）。
    func dividerTopInset(inputBand: Bool)
        -> CGFloat {
        homeForm == .phoneLandscapeRail
            ? editorTopPad(inputBand: inputBand)
            : 0
    }
    var dividerBottomInset: CGFloat {
        homeForm == .phoneLandscapeRail
            ? Self.landscapeBottomPad : 0
    }

    /// 双栏栏距单点（Web editor.css 同式）：
    /// clamp(28, 3.2vw, 52)，flow/independent
    /// 与面板栏界同消费，禁消费方散算。
    func editorColumnGap(viewW: CGFloat)
        -> CGFloat {
        min(52, max(28, viewW * 0.032))
    }
    /// 面板栏界单点（线E F2，Web 栏钳同账）：
    /// 入参 viewW 为浮层 geo 安全区宽，返回
    /// 同系 (左界, 右界) 已含 12 内收。双栏
    /// 认锚块所在栏（内容封顶 1440 居中、左
    /// 右内距令牌、栏距单点派生等宽栏），单
    /// 列栏界即视口界。面板宽先钳栏界宽、左
    /// 再钳栏内（EditorView.panelPlacement），
    /// 斜杠/原子/链接/卡菜单同消费，不溢邻栏。
    func editorPanelColumnBounds(
        viewW: CGFloat, wide: Bool,
        rightColumn: Bool)
        -> (left: CGFloat, right: CGFloat) {
        guard wide, viewW > 0 else {
            return (12, max(12, viewW - 12))
        }
        let contentW = min(viewW, 1440)
        let contentX = (viewW - contentW) / 2
        let innerL = contentX
            + editorContentLeadingPad
        let innerR = contentX + contentW
            - editorContentTrailingPad
        let gap = editorColumnGap(viewW: viewW)
        let colW = max(0,
            (innerR - innerL - gap) / 2)
        let colL = rightColumn
            ? innerL + colW + gap : innerL
        return (colL + 12,
                max(colL + 12, colL + colW - 12))
    }

    /// 双栏媒体限高谓词单点（2026-12-28）：
    /// 仅手机窄屏横屏且双栏呈现中给 220，
    /// 单列/Duo/iPad 恒 nil 现行高度不变。
    func dualNarrowMediaCap(
        columnsActive: Bool) -> CGFloat? {
        homeForm == .phoneLandscapeRail
            && columnsActive
            ? MediaGeom.dualNarrowCap : nil
    }

    func update(size: CGSize, insets: EdgeInsets) {
        let bar = insets.trailing
        guard abs(bar - barTrailing) > 0.5
            || size != winSize
            || abs(insets.top - self.insets.top) > 0.5
            || abs(insets.bottom - self.insets.bottom)
                > 0.5
            || abs(insets.leading - self.insets.leading)
                > 0.5 else { return }
        let prevForm = homeForm
        barTrailing = bar
        winSize = size
        self.insets = insets
        if homeForm != prevForm {
            // 形态切换清键盘通知账（旋转 churn
            // 使 willHide/didShow 账跨形态陈旧，
            // 见 SearchFocusGate 清账注）。
            SearchFocusGate.shared
                .resetKeyboardAccount()
            DiagLog.shared.log(.info,
                "HOME form=\(homeForm.rawValue) "
                + "searchMode="
                + (searchUsesKeyboardCapsule
                   ? "keyboardCapsule" : "inline")
                + " reason=win"
                + "\(Int(size.width))x"
                + "\(Int(size.height))"
                + " rail=\(hasRail ? 1 : 0)")
        }
        DiagLog.shared.log(.info,
            "DUO chrome win=\(Int(size.width))x"
            + "\(Int(size.height)) safeT="
            + "\(Int(insets.top)) safeB="
            + "\(Int(insets.bottom)) safeL="
            + "\(Int(insets.leading)) safeR="
            + "\(Int(insets.trailing)) rail="
            + "\(hasRail ? 1 : 0) duoP="
            + "\(duoUnfoldedPortrait ? 1 : 0) form="
            + "\(homeForm.rawValue) railC="
            + "\(Int(Self.railCenterFromTrailing))")
    }
}

/// 根量测探针：GeometryReader 只量测不命中，把
/// 窗口尺寸（安全区内尺寸 + 四边 insets 还原满幅）
/// 与四边安全区送 DuoChrome 单点。不得
/// ignoresSafeArea——忽略后 geo.safeAreaInsets 恒
/// 0，竖栏判定永不触发（27.2 全幅实证定因）。
/// 变化路认 onGeometryChange 原子快照（2026-12-28
/// 用户真机：点插件详情后扩展页概率变单列、横屏
/// 偶发单列）：旧路双 onChange 各自 report 闭包
/// 捕获的 geo 快照，旋转/sheet 呈现时 size 与
/// insets 分拍变化，两路先后写入新旧混合值，末写
/// 可能把陈旧竖屏尺寸盖回 winSize 且其后无几何
/// 变化再纠正——形态谓词（wide 阈值裕量大）只
/// 有陈旧竖屏宽能翻单列，与概率/偶发吻合。新路
/// size+insets 同一快照同拍送达，action 认的恒
/// 为新值，无混合写；onAppear 仍报首帧。
struct DuoChromeProbe: View {
    /// 几何原子快照：尺寸与安全区同拍同源。
    private struct Snapshot: Equatable {
        var size: CGSize
        var insets: EdgeInsets
    }
    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear {
                    report(Snapshot(
                        size: geo.size,
                        insets: geo.safeAreaInsets))
                }
                .onGeometryChange(
                    for: Snapshot.self) { proxy in
                    Snapshot(
                        size: proxy.size,
                        insets: proxy.safeAreaInsets)
                } action: { snapshot in
                    report(snapshot)
                }
        }
        .allowsHitTesting(false)
    }

    private func report(_ snapshot: Snapshot) {
        let i = snapshot.insets
        DuoChrome.shared.update(
            size: CGSize(
                width: snapshot.size.width
                    + i.leading + i.trailing,
                height: snapshot.size.height
                    + i.top + i.bottom),
            insets: i)
    }
}

/// 键盘帧事实单点（2026-12-28 真机 281 横
/// 屏斜杠钮被键盘盖约 21pt 定因）：通知帧
/// 在屏幕坐标系（Apple 官方 keyboardFrame-
/// EndUserInfoKey 文档：须转换到视图坐标
/// 系再与窗求交、底距认窗底−交叠顶），帧
/// 高本身不等于键盘遮挡高——横屏帧底止于
/// 安全区底（主屏指示条区不入帧高），直认
/// frame.height 令停靠底距短缺底安全区一
/// 截、胶囊主体沉入键盘后只露顶。编辑页
/// kbHeight 与首页搜索胶囊同消费本单点，
/// 禁各面直读帧高。overlap = 窗底−转换后
/// 帧顶（钳 [0, 窗高]），top = 转换后帧
/// 顶窗位；无窗/无帧回 nil 由调用方守卫。
enum KeyboardFrameFact {
    struct Fact {
        var top: CGFloat
        var overlap: CGFloat
        var frameHeight: CGFloat
        var windowHeight: CGFloat
    }
    static func from(_ n: Notification) -> Fact? {
        guard let frame = n.userInfo?[
            UIResponder
                .keyboardFrameEndUserInfoKey]
            as? CGRect else { return nil }
        let window = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        guard let window else { return nil }
        let screen = (n.object as? UIScreen)
            ?? window.windowScene?.screen
        let converted = screen.map {
            $0.coordinateSpace.convert(
                frame, to: window.coordinateSpace)
        } ?? frame
        let winH = window.bounds.height
        let overlap = min(max(
            window.bounds.maxY - converted.minY,
            0), winH)
        return Fact(top: converted.minY,
                    overlap: overlap,
                    frameHeight: frame.height,
                    windowHeight: winH)
    }
}

extension View {
    /// 编辑滚动条净空应用单点：单列/flow 滚动
    /// 面同消费 DuoChrome 令牌（非手机横屏恒
    /// 0），双栏两栏不挂（指示条隐藏，见令牌
    /// 注与 ViewContent 双栏面）。
    func editorIndicatorMargin(
        _ duo: DuoChrome) -> some View {
        contentMargins(.trailing,
            duo.editorScrollIndicatorTrailingMargin,
            for: .scrollIndicators)
    }
}

/// 门面返回钮定位：竖屏左上（16/7 逐值不
/// 变）；非 inline 入右竖栏与编辑页同位——
/// 列宽/顶距/右距/offset 全认 DuoChrome 竖
/// 栏令牌，手机横屏钮心距屏缘 35、顶距 20。
struct RailBackPlacement: ViewModifier {
    let railForm: Bool
    let duo: DuoChrome
    func body(content: Content) -> some View {
        if railForm {
            content
                .frame(width: duo.railColumnWidth)
                .padding(.top, duo.railTopPad)
                .padding(.trailing, duo.railTrailingPad)
                .offset(x: duo.railOffsetX)
        } else {
            content
                .padding(.leading, 16)
                .padding(.top, 7)
        }
    }
}

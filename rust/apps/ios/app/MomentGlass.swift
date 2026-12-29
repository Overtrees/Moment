// 玻璃族（2026-12-28 自 MomentTokens.swift 拆出守 SZ216 体量锁，
// 纯搬移零行为变更）：玻璃面/形状/按压样式单源，令牌数值仍认
// MomentTokens.swift 的 T/Radius，不双轨。
import Foundation
import SwiftUI
import UIKit

extension View {
    /// 宽屏收窄钳：限宽值改读子页布局令牌单点（MomentSubpageLayout，档位随窗宽），
    /// 本处只留入口名供既有消费方；720 字面退役。
    func wideNarrowClamp() -> some View {
        subpageClamp(.standard)
    }

    /// 设置族内容框：横内距/顶距/限宽全读子页布
    /// 局令牌（compact 档逐值等于既有 20/81/720，
    /// 窄屏零变化；大屏随档放宽并与页头同列对
    /// 齐）。column 区分列表列/设置双栏列/日志
    /// 终端列，页头 ChromeView 传同值对齐。
    func settingsContentFrame(
        _ column: SubpageColumn = .standard
    ) -> some View {
        modifier(SubpageContentFrame(column: column))
    }
}

/// 内容层去玻璃开关（波0，方案 §13，用户
/// 2026-12-29 裁定内容层先去玻璃、实测无关
/// 加回；导航层玻璃保留）：单键默认关=现行
/// 逐字不变；开则内容分类面改实色（GlassCard
/// content 支/MD 面令牌预合成），导航/浮层
/// 两态不变。桥 toggle 白名单置键，不挂
/// @AppStorage 观察、不热切换，退篇重进
/// （新渲染）生效。
enum ContentGlassGate {
    static let key = "moment.contentGlassOff"
    static var off: Bool {
        // 导出 Raw 钉住域内恒关（产品终态，
        // 不随开关）：线程域作用域、同步
        // 导出链内生效，不污染编辑面渲染。
        if Thread.current.threadDictionary[
            "moment.contentGlassRawPin"] as? Bool
            == true {
            return false
        }
        return UserDefaults.standard.bool(forKey: key)
    }
    static func set(_ v: Bool) {
        UserDefaults.standard.set(v, forKey: key)
    }
    /// 导出钉住域进/出（配对 defer 调用）：
    /// 返回入域前状态供恢复，嵌套安全。
    static func beginRawPin() -> Bool {
        let prev = Thread.current.threadDictionary[
            "moment.contentGlassRawPin"] as? Bool
            ?? false
        Thread.current.threadDictionary[
            "moment.contentGlassRawPin"] = true
        return prev
    }
    static func endRawPin(_ prev: Bool) {
        Thread.current.threadDictionary[
            "moment.contentGlassRawPin"] = prev
    }
}

/// 面分类单点（波0 §13）：content=正文/面板
/// 内容承载面（去玻璃开关覆盖），control=
/// 导航/浮层/控件面（两态不变）。分类与旧
/// 渲染档（control/systemGlass）分开：关态
/// 渲染认旧档逐字不变，开态只认分类分叉，
/// 消费方不逐点加谓词。LiftFrame 拾起框
/// 归 control 豁免（不入去玻璃范围）。
enum GlassFaceKind {
    case content
    case control
}

/// 玻璃面单点：仅控件面 26+ 系统玻璃直挂内容
/// （interactive，用户 2026-12-10 纠正：首页内容
/// 卡面不得上系统玻璃）；内容面恒 parity 合成栈
/// （Material+罩层透出 16%，GL80 锁）。旧系统
/// 控件面同走合成栈。去玻璃开且分类 content
/// 时整替实色填充（RT 实色档同源，圆角/描边/
/// 裁切不变，无 Material/glassEffect 可达）。
struct GlassCard: ViewModifier {
    var radius: CGFloat = Radius.cardL
    var control: Bool = false
    // systemGlass=false：control 罩层 parity 合成面
    // 不上系统玻璃（卡片标签 chip，用户 2026-12-10
    // 纠正恢复原样式、与卡面同口径）。
    var systemGlass: Bool = true
    var face: GlassFaceKind = .content
    // 外观失效依赖（2026-12-22 深浅滞后根治）：读 colorScheme/降低
    // 透明度，深浅或 RT 变更即失效重绘，不靠滚动单元复用刷新。
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency)
    private var reduceTransparency
    func body(content: Content) -> some View {
        let _ = colorScheme
        // 去玻璃分叉单点：开且 content 分类走
        // 实色支（下方合成面 solid 档），系统
        // 玻璃支不可达；关或 control 分类现行
        // 逐字不变。
        let solidContent = ContentGlassGate.off
            && face == .content
        // 控件直挂不裁切：旧 background Color.clear
        // 层 + clipShape 裁掉镜面边/折射读作白丸
        // （fix_ios_glass2）；内容面不进此支。
        if !solidContent, #available(iOS 26.0, *),
           systemGlass,
           GlassFace.usesSystemGlass(control: control) {
            // pill 用 Capsule 本体（999 圆角形路径
            // 越界）；其余连续圆角。
            if radius >= Radius.pill {
                content.glassEffect(
                    .regular.interactive(), in: Capsule())
            } else {
                content.glassEffect(.regular.interactive(),
                    in: RoundedRectangle(cornerRadius: radius,
                                         style: .continuous))
            }
        } else {
        // 回退玻璃档：控件面旧系统低罩层+镜面边+
        // 投影显形；内容/标签恒 parity 合成。
        // 去玻璃实色支不挂镜面边/投影（同 RT）。
        let fallbackGlass = control && systemGlass
            && !solidContent
        content
            .background {
                GlassCompositeFace(
                    shape: RoundedRectangle(
                        cornerRadius: radius),
                    control: control,
                    systemGlass: systemGlass,
                    face: face)
            }
            .overlay {
                // RT 实色面不挂镜面边/投影（玻璃显形
                // 层随 Material 一并退场，描边归
                // glassBorder 与内容面同口径）。
                if fallbackGlass && !reduceTransparency {
                    RoundedRectangle(cornerRadius: radius)
                        .strokeBorder(LinearGradient(
                            colors: [.white.opacity(0.95),
                                     .white.opacity(0.25),
                                     .black.opacity(0.10)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing),
                            lineWidth: 1)
                } else {
                    RoundedRectangle(cornerRadius: radius)
                        .strokeBorder(T.glassBorder, lineWidth: 0.5) }
            }
            .clipShape(RoundedRectangle(cornerRadius: radius))
            .shadow(color: .black.opacity(
                        fallbackGlass && !reduceTransparency
                            ? 0.14 : 0),
                    radius: 12, y: 4)
        }
    }
}

/// 系统玻璃分支单点：仅控件面 26+ 系统玻璃、
/// 内容面 parity 合成栈；Diag 记分支/降低透明度。
enum GlassFace {
    static func usesSystemGlass(control: Bool) -> Bool {
        if control, #available(iOS 26.0, *) { return true }
        return false
    }
    static func logDecision() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        let system = usesSystemGlass(control: true)
        let reduce = UIAccessibility.isReduceTransparencyEnabled
        // 原因单点：辅助功能压实色与旧系统回退
        // 分开记（前者不可越过用户设置）。
        let reason = !system ? "osBelow26" : (reduce ? "reduceTransparency" : "ok")
        DiagLog.shared.log(.info, "GLASS branch="
            + (system ? "system" : "composite")
            + " reason=" + reason
            + " os=\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
            + " reduceTransparency=\(reduce ? 1 : 0)"
            + " contentGlass="
            + (ContentGlassGate.off ? "off" : "on")
            + " src=design-glass")
    }
}

/// 玻璃合成面单点：面纱+罩层合成只此一处，
/// GlassCard 与首页封面占位共用；罩层档位由
/// control 分派。系统玻璃只认 GlassCard 控件
/// 直挂一支（2026-12-23 收敛：本面旧系统支在
/// 两调用点恒不可达——GlassCard 回退支已排除
/// 系统条件、占位面 control=false——整替删除，
/// 本面恒合成/RT 实色，行为等价）。
struct GlassCompositeFace<S: Shape>: View {
    let shape: S
    var control: Bool = false
    var systemGlass: Bool = true
    /// 面分类（波0 §13）：缺省 content（首页
    /// 封面占位等内容面直消费同账）；导航/
    /// 控件直消费点显式 control 豁免。
    var face: GlassFaceKind = .content
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency)
    private var reduceTransparency
    var body: some View {
        let _ = colorScheme
        // 去玻璃实色支与 RT 整替同面：不透明
        // dyn 令牌填充（内容面 contentBg、
        // 控件档 glassControlSolid），无
        // Material 采样。
        if reduceTransparency
            || (ContentGlassGate.off
                && face == .content) {
            // RT 整替（2026-12-22 真机：降低透明度开时深浅切换卡面
            // 滞后、滚动才正常）：Material 变不透明系统面后其背景层
            // trait 变更不失效、沿用旧外观捕获色；面改不透明 dyn
            // 令牌填充（内容面与罩层底色同源、控件面实色档）。
            shape.fill(control
                ? T.glassControlSolid : T.contentBg)
        } else {
            shape.fill(.ultraThinMaterial)
                .overlay {
                    shape.fill(control
                        ? (systemGlass
                            ? T.glassControlFallbackTint
                            : T.glassControlTint)
                        : T.glassTint)
                }
        }
    }
}

/// 「完成」打勾（矢量勾线，用户 2026-11-27 规格）：编辑页完成胶囊
/// 下段勾形，不用文字/字符/SF 字形，纯 Path 三点折线（起笔左中、
/// 谷点左下、收笔右上，短长臂比约 1:2.2）；描边使用点 StrokeStyle
/// 给（线宽 2.8、圆头圆角，与页眉 SF 图标粗体 22 量级对齐）。
/// 坐标按设计框相对值，frame 缩放即等比。
struct CheckmarkGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + w * 0.27,
                           y: rect.minY + h * 0.54))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.43,
                              y: rect.minY + h * 0.70))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.75,
                              y: rect.minY + h * 0.30))
        return p
    }
}

/// 复合卡子面按位取角（内角规矩，用户 2026-11-27 裁定，
/// fix_lift_spacing.md）：拼合卡只有外轮廓四角取卡半径、内部交界
/// 角一律直角，子面按位置显式取角（贴顶只圆上角、贴底只圆下角、
/// 居中全直角、左右分栏同理）。不靠「无裁切即直角」默认（图文卡
/// 占位子面真机底角呈圆、交界露白缺口实证），一律显式裁切锁形；
/// 纯 Path 弧线实现，不依赖新版 SwiftUI 形状类型。
struct CornerRect: Shape {
    var tl: CGFloat = 0
    var tr: CGFloat = 0
    var bl: CGFloat = 0
    var br: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        // 角以二次 Bézier 构造（控制点 = 角点本
        // 身）：方向约定零歧义；与真圆弧的偏差
        // ≤0.06r 且只出现在外轮廓角、恒被父级卡
        // 裁切（contentCard/glassCard/格网 clip）
        // 遮蔽，交界角半径恒 0、不涉偏差。
        let rTl = min(tl, rect.width / 2, rect.height / 2)
        let rTr = min(tr, rect.width / 2, rect.height / 2)
        let rBl = min(bl, rect.width / 2, rect.height / 2)
        let rBr = min(br, rect.width / 2, rect.height / 2)
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rTl, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - rTr,
                               y: rect.minY))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rTr),
            control: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX,
                               y: rect.maxY - rBr))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX - rBr, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + rBl,
                               y: rect.maxY))
        p.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - rBl),
            control: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX,
                               y: rect.minY + rTl))
        p.addQuadCurve(
            to: CGPoint(x: rect.minX + rTl, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

/// 拾起框（Web .mn-lifted::before 口径，用户 2026-11-26 点名补
/// 齐）：视觉面四边等距外扩 LIFT_INSET 4、框半径 = 面半径 + 4
/// （同心嵌套、随面适配），材质 glass-content、无投影。挂视觉面
/// background 层随行缩放同步变换（渲染外扩 ≈4×scale，与 Web 逆
/// 映射精确 ⊕4 差 <0.2pt）。面半径调用方按块型给出（文本系行盒、
/// 图面 22、卡面 32），解析口径对 Web resolveLiftSurface。
struct LiftFrame: View {
    var faceRadius: CGFloat
    /// 四边外扩量（DragLift.frameInsets 单点派
    /// 生）：有面块恒 liftInset 等距；无面块按
    /// 墨迹界归一留白（负值 = 框内收进盒内空
    /// 白带）。缺省等距、旧调用点零改动。
    var insets: EdgeInsets? = nil
    /// 框半径覆写（无面块 previewRadius）；nil
    /// 走面半径同心派生。
    var radiusOverride: CGFloat? = nil
    var body: some View {
        let ins = insets ?? EdgeInsets(
            top: Radius.liftInset,
            leading: Radius.liftInset,
            bottom: Radius.liftInset,
            trailing: Radius.liftInset)
        Color.clear
            // 拾起框不入去玻璃范围（波0 §13
            // 裁定）：分类 control 豁免，两态
            // 恒现行玻璃框。
            .glassCard(radius: radiusOverride
                ?? Radius.lift(face: faceRadius),
                face: .control)
            .shadow(color: .black.opacity(0.16), radius: 14, y: 6) // 任务34 升起投影
            .padding(EdgeInsets(
                top: -ins.top, leading: -ins.leading,
                bottom: -ins.bottom,
                trailing: -ins.trailing))
    }
}

/// 卡编辑态蓝框（Web .card-editing 口径，fix_card_edit_chrome_
/// lifecycle）：2px accent、面外 offset 3；框半径同心派生
/// （Radius.concentric 以 −offset 反算 = 面半径 + 3），与 Web
/// outline 随 border-radius + offset 同几何。面半径调用方单点
/// 派生（BlockRow.editStrokeFaceRadius），本构件只做换算与描边；
/// 出现与否调用方状态机谓词（EditorModel.isCardEditing）判定。
struct EditStroke: View {
    var faceRadius: CGFloat
    /// 面外偏移（Web outline-offset 3px）。
    static let offset: CGFloat = 3
    /// 框实际圆角半径（渲染与自检回读同源）。
    static func radius(face: CGFloat) -> CGFloat {
        Radius.concentric(outer: face, inset: -offset)
    }
    var body: some View {
        RoundedRectangle(
            cornerRadius: Self.radius(face: faceRadius))
            .stroke(T.accentFg, lineWidth: 2)
            .padding(-Self.offset)
            .allowsHitTesting(false)
    }
}

/// 选中态高亮面（fix_square_highlight_corners_20261204，用户
/// 2026-12-04 真机实报定因）：底色以宿主面同半径圆角形填充作
/// background，不用裸 Color 矩形（裸色层不吃卡 clipShape、四角
/// 直角突出于胶囊卡圆角之外）。形状与色值收本单点：半径调用方
/// 按宿主面令牌给出（行卡 cardL、方卡 grid，与 glassCard 同值），
/// 本构件不读状态；未选中不落任何层（负对照口径）。
struct SelectionTint: ViewModifier {
    let selected: Bool
    let radius: CGFloat
    func body(content: Content) -> some View {
        content.background {
            if selected {
                RoundedRectangle(cornerRadius: radius)
                    .fill(T.accent.opacity(0.08))
            }
        }
    }
}

/// 内容卡面（Web .link-card-block 等编辑器内卡片口径）：
/// 实色 content 底 + 0.5 边 + 圆角裁切（不用浮层玻璃
/// 的材质半透底——那是菜单/底表的面）。
struct ContentCard: ViewModifier {
    var radius: CGFloat = Radius.cardL
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency)
    private var reduceTransparency
    func body(content: Content) -> some View {
        let _ = (colorScheme, reduceTransparency)
        content
            .background(T.contentBg)
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(T.glassBorder, lineWidth: 0.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: radius))
    }
}

/// 浮层面（Web --glass-overlay）：菜单/导出/斜杠/卡菜单/确认底表专用，无阴影。
/// 26+ 系统玻璃直挂（tint 染调性、interactive 供钮面，fix_backup_dialog_glass：
/// 确认钮蓝调/定删钮红调 tinted glass、取消钮中性玻璃）；旧系统 Material+罩层
/// 回退（tint 钮 0.78 染层保白字对比、中性钮 glassOverlayTint，降低透明度自适应）。
struct OverlayCard: ViewModifier {
    var radius: CGFloat = Radius.cardS
    var tint: Color? = nil
    var interactive: Bool = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency)
    private var reduceTransparency
    @available(iOS 26.0, *)
    private var glass: Glass {
        var g = Glass.regular
        // 中性浮层不染（2026-12-28 用户裁定回退：
        // tint 染层把所有弹窗染白；恢复裸系统玻璃，
        // 仅显式 tint 钮面认调性。权限调整全透异常
        // 靠 sheet 玻璃底在位修复，不靠染层。）
        if let tint { g = g.tint(tint) }
        if interactive { g = g.interactive() }
        return g
    }
    func body(content: Content) -> some View {
        let _ = colorScheme
        if #available(iOS 26.0, *) {
            // 系统玻璃支不动（系统自适应深浅/RT）；
            // 玻璃分支补裁剪与回退分支同规（线H）：
            // glassEffect 不裁内容，超帧内容（面板
            // 按钮行）曾溢出卡面底缘外呈现。
            if radius >= Radius.pill {
                content.glassEffect(glass, in: Capsule())
                    .clipShape(Capsule())
            } else {
                let shape = RoundedRectangle(
                    cornerRadius: radius, style: .continuous)
                content.glassEffect(glass, in: shape)
                    .clipShape(shape)
            }
        } else if reduceTransparency {
            // RT 回退整替（同 GlassCompositeFace 定因）：不走
            // Material，中性面实色 cardBg、tint 钮实色保白字对比。
            let shape = RoundedRectangle(cornerRadius: radius)
            content
                .background {
                    shape.fill(tint ?? T.cardBg)
                }
                .overlay {
                    shape.strokeBorder(T.overlayBorder,
                                       lineWidth: 0.5)
                }
                .clipShape(shape)
        } else {
            let shape = RoundedRectangle(cornerRadius: radius)
            content
                .background {
                    shape.fill(.ultraThinMaterial)
                        .overlay {
                            shape.fill(tint?.opacity(0.78)
                                       ?? T.glassOverlayTint) }
                }
                .overlay {
                    shape.strokeBorder(T.overlayBorder,
                                       lineWidth: 0.5)
                }
                .clipShape(shape)
        }
    }
}

struct GlassCircleBadge: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency)
    private var reduceTransparency
    func body(content: Content) -> some View {
        let _ = colorScheme
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: Circle())
                .clipShape(Circle())
        } else if reduceTransparency {
            content
                .background(Circle().fill(T.glassControlSolid))
                .overlay {
                    Circle().strokeBorder(
                        T.glassBorder, lineWidth: 0.5)
                }
        } else {
            content
                .background(Circle().fill(.ultraThinMaterial))
                .overlay {
                    Circle().strokeBorder(
                        T.glassBorder, lineWidth: 0.5)
                }
        }
    }
}

extension View {
    func overlayCard(radius: CGFloat = Radius.cardS) -> some View {
        modifier(OverlayCard(radius: radius))
    }
    /// 弹窗钮玻璃单点：tint 主钮调性、nil 中性取消。
    func dialogButtonGlass(tint: Color? = nil) -> some View {
        modifier(OverlayCard(radius: Radius.pill,
                             tint: tint, interactive: true))
    }
    func contentCard(radius: CGFloat = Radius.cardL) -> some View {
        modifier(ContentCard(radius: radius))
    }
    /// 内容/面板面（分类缺省 content，去玻璃
    /// 开关覆盖）；豁免面显式 face: .control
    /// （LiftFrame 拾起框）。
    func glassCard(radius: CGFloat = Radius.cardL,
                   face: GlassFaceKind = .content)
        -> some View {
        modifier(GlassCard(radius: radius, face: face))
    }
    /// 控件面（分类缺省 control，导航层两态
    /// 不变）；内容层 chip 误归 control 的
    /// A 类面显式 face: .content 改归内容
    /// （关态渲染档不变、开态实色）。
    func glassControl(radius: CGFloat,
                      face: GlassFaceKind = .control)
        -> some View {
        modifier(GlassCard(radius: radius,
                           control: true, face: face))
    }
    /// 圆形小标玻璃面（2026-12-28 用户定版）：
    /// 26+ 系统 glassEffect 圆面替自绘实心圆，
    /// 旧系统材质+描边回退，降低透明度实色。
    func glassCircleBadge() -> some View {
        modifier(GlassCircleBadge())
    }
    /// 卡片标签 chip 面：parity 合成（control 罩层
    /// +描边），不上系统玻璃（用户 2026-12-10）。
    /// 分类 content（内容层 chip）：去玻璃开
    /// 同支实色覆盖，关态逐字不变。
    func glassTag(radius: CGFloat) -> some View {
        modifier(GlassCard(radius: radius, control: true,
                           systemGlass: false,
                           face: .content))
    }
    func selectionTint(_ selected: Bool,
                       radius: CGFloat) -> some View {
        modifier(SelectionTint(selected: selected,
                               radius: radius))
    }
}

/// 按下态体系（M25，Web :active 口径）：行/菜单项给背景
/// 按下态，胶囊/卡片类给 0.975 缩放，过渡 0.15s。
struct RowPressStyle: ButtonStyle {
    var radius: CGFloat = 12
    func makeBody(
        configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: radius)
                    .fill(configuration.isPressed
                          ? T.pressBg : Color.clear))
            .animation(.easeOut(duration: 0.15),
                       value: configuration.isPressed)
    }
}

struct CardPressStyle: ButtonStyle {
    func makeBody(
        configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed
                         ? 0.975 : 1)
            .animation(.easeOut(duration: 0.15),
                       value: configuration.isPressed)
    }
}

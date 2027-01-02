// 令牌族（上帝文件拆分 B7 自 MomentApp.swift 迁出；2026-12-28 玻璃族
// 再拆 MomentGlass.swift 守 SZ216 体量锁，纯搬移零行为变更）。全局样式
// 变量单源（用户 2026-11-29 裁定：独立成文件、消费面全量引此单源、不
// 散落字面量）——令牌 T + Radius + MediaGeom；玻璃/形状/按压样式见
// MomentGlass.swift（同为样式单源分册）。
import Foundation
import SwiftUI
import UIKit

/// 媒体卡几何单一令牌（两端同规；Web --media-gap 同值 4）：画廊瓦间缝唯一出处
/// （有图/空态同值）；媒体块卡缘侧内缩已退役，该面无令牌消费点、登记防回潮。
enum MediaGeom {
    static let gap: CGFloat = 4
    /// 手机窄屏横屏双栏媒体卡限高（2026-12-28
    /// 用户定版）：仅该形态栏内生效（环境注入
    /// 单点在 blockColumn），单列/Duo/iPad 不注
    /// 入恒 nil 不变；限的只是显示高——图按栏
    /// 宽原比例 fill 居中裁切、解码桶与原图不
    /// 动，点按进图片页看全图。Web 同值令牌
    /// --media-dual-narrow-cap。
    static let dualNarrowCap: CGFloat = 220
}

/// 双栏窄屏媒体限高环境（nil = 不限、现行高
/// 度口径逐值不变）：注入面只认手机横屏双栏，
/// 消费面（图块/画廊瓦/图文卡图区）只读本值。
private struct DualNarrowMediaCapKey:
    EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}
extension EnvironmentValues {
    var dualNarrowMediaCap: CGFloat? {
        get { self[DualNarrowMediaCapKey.self] }
        set { self[DualNarrowMediaCapKey.self] = newValue }
    }
}

// ── 设计令牌（与 Web tokens.css 逐值对齐，明暗双写） ──
enum T {
    static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? dark : light)
        })
    }
    /// 根背景（背景层级模型单源）：浅色默认底色
    /// 2026-11-28 改判为 #DAE3F0（原为 iOS 系统
    /// 灰）；深色纯黑不变。bgUI 与本值恒同。
    static var bg: Color {
        let pair = ThemePalette.rootBackground(
            ThemeLayoutStore.shared.effective)
        return dyn(pair.light, pair.dark)
    }
    /// 根背景 UIColor 变体（与 bg 同值）：根色是
    /// 全应用唯一背景色源（背景层级模型）；本变
    /// 体供 memoBgUI 无底色时回落与 UIKit 侧取色。
    static var bgUI: UIColor {
        let pair = ThemePalette.rootBackground(
            ThemeLayoutStore.shared.effective)
        return UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? pair.dark : pair.light)
        }
    }
    static var textMain: Color { dyn(0x1A1A1A, 0xFFFFFF) }
    static var textSecondary: Color { dyn(0x626267, 0x98989D) }
    /// 玻璃控件标签色（Web --glass-label-color
    /// #48494F/#D1D1D6）：展开钮等玻璃药丸文字专用，
    /// 与 textSecondary 色值不同、不可代用（C-A6 前
    /// 提；线 4 C2 同面令牌缺口，设置族随批 E 收编）。
    static var glassLabel: Color { dyn(0x48494F, 0xD1D1D6) }
    /// 玻璃面副标题/次级文（2026-12-14 真机图；
    /// 2027-01-02 斜杠面板叠图片真机图改判）：
    /// 深色 #D8D8DE、浅色 #48494F（同 glassLabel
    /// 档）——旧浅值 #626267 压饱和图片底对比
    /// 不足次级文糊，提一档保可读。
    static var glassSubtitle: Color {
        dyn(0x48494F, 0xD8D8DE)
    }
    /// glassSubtitle 的 UIColor 面（308 单宿
    /// 主代码面语言 chip 栅格消费，同值单源）。
    static var glassSubtitleUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0xD8D8DE)
                : UIColor(rgb: 0x48494F)
        }
    }
    /// 玻璃标签强调色（Web --glass-label-accent
    /// #005BBB/#72B7FF，tokens.css:54/251）：标签
    /// chip 文字专用（.glass-tag 口径）——与系统
    /// accent 蓝、glassLabel 均不同值，不可代用
    /// （B2 登记项，与 glassLabel 同属标签令牌族）。
    static var glassLabelAccent: Color {
        dyn(0x005BBB, 0x72B7FF)
    }
    static var accent: Color {
        let pair = ThemePalette.accent(
            ThemeLayoutStore.shared.effective)
        return dyn(pair.light, pair.dark)
    }
    /// 开关开态浅蓝（2026-12-28 用户裁定接近
    /// App 图标色）：图标渐变实测频色 #2697F8
    /// （深 #0864E9→浅 #38B6FC 中段），明暗同值；
    /// 白钮对比 3.06、深卡底 5.31，双过图形
    /// 3:1。全 app Toggle 认此令牌，accent 本体
    /// 仍认主动作/滑杆/进度。Web
    /// --color-switch-on 同值。
    static var switchOn: Color {
        let v = ThemePalette.switchOn(
            ThemeLayoutStore.shared.effective)
        return dyn(v, v)
    }
    /// 系统开关轨道宽 63（真机照片量测）、
    /// 布局固有宽 61，绘制右溢 2pt；高级卡
    /// DisclosureGroup 裁内容至行右缘，展开
    /// 段右内距认此溢出，圆头不被裁平。
    static let switchTrackOverflow: CGFloat = 2
    /// 面板图标族（线 AT，更多/斜杠/卡菜单/导出徽章）：
    /// accent/purple/danger 明暗同值在深色玻璃亮透出合成
    /// （约 #404042）对比 2.5–2.6:1 低于图形 3:1 下限，
    /// 深色提亮一档（同色相族）；accent 本体不动（填充面
    /// 白字对比分工）。量测账见线 AT 报告。
    static var panelIcon: Color {
        let pair = ThemePalette.accentFg(
            ThemeLayoutStore.shared.effective)
        return dyn(pair.light, pair.dark)
    }
    static var panelIconPurple: Color { dyn(0xAF52DE, 0xC77DFF) }
    static var panelIconDanger: Color { dyn(0xE0433A, 0xFF453A) }
    /// 前景/填充分工（2026-12-28 深色排查，与 Web
    /// --color-*-fg 同值）：accent/danger 本体认实心
    /// 填充，图标/字形/文字前景认提亮档（面板族
    /// 同值别名，浅色与本体一致零回归）。
    static var accentFg: Color { panelIcon }
    static var dangerFg: Color { panelIconDanger }
    /// 背景色点选中对勾：承载底是八色浅粉彩点
    /// （明暗同值），对勾须恒深蓝压点对比
    /// 4.5–6.0——认 accentFg 深色提亮档反压浅点
    /// 仅约 1.9。Web --bg-dot-check 同值。
    static var bgDotCheck: Color { dyn(0x005BBB, 0x005BBB) }
    /// warning 实色面上的字形/文字：白压
    /// #FF9500 仅 2.20，深字达 7.9（左滑置顶钮）。
    /// Web --color-on-warning 同值。
    static var onWarning: Color { dyn(0x1A1A1A, 0x1A1A1A) }
    static var dangerBrightFg: Color { dangerBright }
    /// 弱字形（chevron/空态图标）：alpha 双态 0.72
    /// （旧 0.45 深约 2.8:1、浅约 2.0:1），仍弱于正文。
    static var panelGlyphMuted: Color { dynA(0x626267, 0.72, 0xD8D8DE, 0.72) }
    /// 卡片行 chevron 小圆弱底（272 批用户
    /// 22:57 裁定）：直径认 IconToken.chevron
    /// 圆径令牌，箭头认 textSecondary 次级
    /// 色；弱底明暗双值与 Web
    /// --icon-chevron-bg 同账，消费面只经
    /// RowChevron 单源组件、禁散写圆底。
    static var chevronCircleBg: Color {
        dynA(0x000000, 0.12, 0xFFFFFF, 0.16)
    }
    /// chevron 字形色（2026-12-28 菜单压图卡
    /// 真机图：弱底 0.05/0.09+次级灰箭头近
    /// 不可见）：认玻璃标签档 48494F/D1D1D6，
    /// 圆底升 0.12/0.16，最差背板合成后对比
    /// 浅 ≥4.8/深 ≥4.3（Web --icon-chevron-*
    /// 同值）。
    static var chevronFg: Color {
        dyn(0x48494F, 0xD1D1D6)
    }
    /// 分类色（图标令牌批：设置入口与插件共用映射）：运维/诊断/
    /// 创作/连接器四类单源，浅色取系统同族深一档
    /// 保图形对比、深色提亮；消费面禁裸系统色。
    /// 数据靛深色 8582FF（2026-12-28 裕量：旧
    /// 7D7AFF 压最差合成底恰 3.00 贴线，提一档
    /// 达 3.27，与 Web --cat-ops 同值）。
    static var catOps: Color {
        let pair = ThemePalette.category(
            ThemeLayoutStore.shared.effective,
            "ops")
        return dyn(pair.light, pair.dark)
    }
    static var catDiag: Color {
        let pair = ThemePalette.category(
            ThemeLayoutStore.shared.effective,
            "diag")
        return dyn(pair.light, pair.dark)
    }
    static var catCreate: Color {
        let pair = ThemePalette.category(
            ThemeLayoutStore.shared.effective,
            "create")
        return dyn(pair.light, pair.dark)
    }
    static var catConnector: Color {
        let pair = ThemePalette.category(
            ThemeLayoutStore.shared.effective,
            "connector")
        return dyn(pair.light, pair.dark)
    }
    /// 子页功能项图标语义色表单源（2026-12-27 用户裁定按功能/模块/语义适配，
    /// 与 Web --icon-* 同名同值）：创作粉/数据靛/诊断青/连接橙/插件紫/天气黄/
    /// 安全绿/警告黄/危险红；accent 只表查看/选中/主动作，次级灰只表空态弱项。
    /// 消费面认语义别名不直认 cat*，同卡撞色由 verify g366/§163 锁。
    static var iconCreate: Color { catCreate }
    static var iconData: Color { catOps }
    static var iconDiag: Color { catDiag }
    static var iconConnect: Color { catConnector }
    static var iconPlugin: Color { panelIconPurple }
    static var iconWeather: Color { warning }
    static var iconSafe: Color { success }
    static var iconWarn: Color { warning }
    /// 危险图标认面板提亮档（2026-12-28 深色排查：
    /// danger 明暗同值压最差合成底仅 2.48，面板档
    /// 浅色同 danger、深色 FF453A 达 3.04）。
    static var iconDanger: Color { panelIconDanger }
    /// 语言代码字标国旗色（2026-12-28 深色可辨性：
    /// 浅色认国旗主色不变，深色同色相提亮——旧单值
    /// tw/us/kr/jp 压深玻璃常态底 #202024 对比
    /// 1.11–2.46、zh 3.43 临界，低于图形 3:1 下限；
    /// 深色档压最差合成底 #404042 均 ≥3.2，与 Web
    /// --lang-* 同名同值，消费面只认本令牌）。
    static var langZh: Color { dyn(0xDE2910, 0xF25F4B) }
    static var langTw: Color { dyn(0x000095, 0x8383FF) }
    static var langUs: Color { dyn(0x3C3B6E, 0x8C8BC1) }
    static var langJp: Color { dyn(0xBC002D, 0xFF4C77) }
    static var langKr: Color { dyn(0x0047A0, 0x358FFF) }
    /// 胶囊淡染底透明度单源（状态/必选/签名同
    /// 组件，退役 .12/.14 双档）。
    static let capsuleTintOpacity: Double = 0.12
    static var warning: Color { dyn(0xFF9500, 0xFF9500) }
    static var danger: Color { dyn(0xE0433A, 0xE0433A) }
    /// 可更新胶囊填充（2026-12-28 用户裁定）：
    /// 浅色认 danger 红实心白字，深色适当
    /// 压暗一档（与 Web --update-badge-bg
    /// 同值）；只表真有可更新插件的计数徽标，
    /// 无更新整胶囊隐藏不占位。
    static var updateBadgeBg: Color {
        dyn(0xE0433A, 0xB92E28)
    }
    /// 成功色（Web --color-success #34C759，tokens.css:81
    /// 单点定义、明暗同值）：备份 toast 成功图标专用——
    /// 此前误用 accent 蓝（审计二轮 S4）。
    static var success: Color { dyn(0x34C759, 0x34C759) }
    /// 玻璃罩层（内容档）：alpha 是面纱之上的罩层
    /// 而非合成透出；三档统一目标透出 16%（用户
    /// 2026-11-28 再改判），t = 1 − 0.16/(1−m)
    /// （m 浅 0.60/暗 0.65）反推 0.60/0.543，GL80 锁。
    static var glassTint: Color {
        let a = ThemePalette.glassTintAlpha(
            ThemeLayoutStore.shared.effective)
        return dynA(0xFFFFFF, a.light,
                    0x202024, a.dark)
    }
    /// 玻璃罩层（控件档）：同补偿口径透出 16%
    /// （标签 chip parity 面消费；控件回退另档）。
    static var glassControlTint: Color {
        let a = ThemePalette.glassTintAlpha(
            ThemeLayoutStore.shared.effective)
        return dynA(0xFFFFFF, a.light,
                    0x38383C, a.dark)
    }
    /// 控件实色面（降低透明度整替，2026-12-22）：与控件罩层底色逐值
    /// 同源的不透明档，RT 时面不走 Material（trait 变更不失效滞后）。
    static var glassControlSolid: Color {
        dyn(0xFFFFFF, 0x38383C)
    }
    /// 控件回退罩层（fix_ios_glass_realdevice）：
    /// 旧回退 0.60 罩层透出 16% 真机与卡面同色实心
    /// 白（12-11 像素实证）；压至 0.10/0.18 透出约
    /// 36%/23% + 镜面边显形。卡面/标签不走本档。
    static var glassControlFallbackTint: Color {
        dynA(0xFFFFFF, 0.10, 0x38383C, 0.18)
    }
    /// 玻璃罩层（浮层档）：三档统一透出 16%，
    /// t 浅 0.60 / 暗 0.543。仅 OverlayCard
    /// 旧系统回退罩层消费；26+ 系统玻璃中性
    /// 浮层不染（2026-12-28 用户裁定回退染层，
    /// 染层曾把所有弹窗染白）。
    static var glassOverlayTint: Color {
        let a = ThemePalette.glassTintAlpha(
            ThemeLayoutStore.shared.effective)
        return dynA(0xFFFFFF, a.light,
                    0x1C1C1E, a.dark)
    }
    /// 可读浮层底衬（2027-01-02 斜杠菜单叠图
    /// 片真机图）：26+ 裸系统玻璃无底衬时饱和
    /// 图片透出压次级文；大面积文本面板玻璃下
    /// 垫深浅双档罩层（浅白/深黑 0.62）保对比，
    /// 玻璃边与折射保留。钮面/小浮层不认本档
    /// （2026-12-28 全弹窗染白回退裁定不重开，
    /// 本档只经 OverlayCard readable 显式消费）。
    static var overlayReadableScrim: Color {
        dynA(0xFFFFFF, 0.62, 0x1C1C1E, 0.62)
    }
    static var glassBorder: Color {
        dynA(0x000000, 0.16, 0xFFFFFF, 0.16)
    }
    /// 色点未选边（Web --color-black-12）。
    static var dotBorder: Color {
        dynA(0x000000, 0.12, 0xFFFFFF, 0.14)
    }
    /// 亮危险色（Web --color-danger-bright #FF3B30）。
    static var dangerBright: Color { dyn(0xFF3B30, 0xFF453A) }
    /// 浅危险色（Web --color-danger-light #FF6B6B，
    /// tokens.css:79 明暗同值）：失败 toast ERROR
    /// 图标专用，与 dangerBright 分工（J2-F29 沿革）。
    static var dangerLight: Color { dyn(0xFF6B6B, 0xFF6B6B) }
    /// 紫（Web --color-purple #AF52DE，tokens.css:82
    /// 明暗同值）：菜单背景行 palette 图标专用
    /// （J2-F08）。
    static var purple: Color { dyn(0xAF52DE, 0xAF52DE) }
    /// 强占位色（Web --color-placeholder-strong
    /// #C0C0C6，tokens.css:84 明暗同值）：导出行
    /// chevron 专用（J2-F13）。
    static var placeholderStrong: Color {
        dyn(0xC0C0C6, 0xC0C0C6)
    }
    /// 内容卡底（Web --card-bg #FFFFFF/#1C1C1E，
    /// tokens.css:11/218）：MD 表格外框底专用
    /// （J2-M04），与浮层玻璃底分开。
    static var cardBg: Color { dyn(0xFFFFFF, 0x1C1C1E) }
    /// 浮层档边（Web --glass-overlay-border）。
    static var overlayBorder: Color {
        dynA(0x000000, 0.18, 0xFFFFFF, 0.20)
    }
    /// 引用面底旧名（任务39 改引 mdFaceBg
    /// 单源，本名仅作历史消费过渡——新消费
    /// 面直引 T.mdFaceBg）。
    static var quoteBg: Color { mdFaceBg }
    /// quoteBg 的 UIColor 变体（与 quoteBg 同
    /// 值）：游程段面饰（TextKit 片段绘制）专用。
    static var quoteBgUI: UIColor { mdFaceBgUI }
    /// 代码块底旧名（任务39 改引
    /// mdFaceCodeBg 玻璃合成面，实灰退役）。
    static var codeBg: Color { mdFaceCodeBg }
    /// 待办未选圈边（Web --md-checkbox-border：
    /// 浅 #73737A / 深 #B5B5BB，tokens.css:28/227）。
    /// 此前深值误抄浅值——深色下圈边恒中灰、在深
    /// 底上几乎不可见（fix_dark_mode_full 定案）。
    static var checkBorder: Color { dyn(0x73737A, 0xB5B5BB) }
    /// 填充强调面/暗面上的标签色（Web 钮面白字
    /// 口径）：accent/danger/warning 实色胶囊钮、
    /// 卡来源徽章与 overlay 暗渐变上的文字专用，
    /// 明暗同值。此前各使用点散写 .white 字面
    /// （fix_dark_mode_full 归令；卡面徽章/overlay
    /// 与样式预览暗面同认本令牌，DM45-2）。
    static var onAccent: Color { dyn(0xFFFFFF, 0xFFFFFF) }
    /// 诊断终端卡字色（绿 #7CFC9A，明暗同值）：终
    /// 端审美为固定调色，与 termBg 成对（此前两
    /// Diag 页各散写字面，归令）。
    static var termText: Color { dyn(0x7CFC9A, 0x7CFC9A) }
    /// 诊断终端卡底（#111，明暗同值）。
    static var termBg: Color { dyn(0x111111, 0x111111) }
    /// 按下态背景（Web :active/--fill-hover 口径）。
    static var pressBg: Color {
        dynA(0x000000, 0.05, 0xFFFFFF, 0.09)
    }
    /// 内容卡底（Web --glass-content-bg：实色白/深灰，
    /// 编辑器内卡片专用，与浮层玻璃的半透底分开）。
    static var contentBg: Color { dyn(0xFFFFFF, 0x202024) }
    /// 边色/分隔/骨架线条（Web --border-color）：
    /// 现只供边框、分隔线与骨架文字线条。
    static var borderSoft: Color {
        dynA(0x000000, 0.05, 0xFFFFFF, 0.10)
    }
    /// 强悬停填充（Web --fill-hover-strong：中灰 10%）。
    static var fillHoverStrong: Color {
        dynA(0x7F7F7F, 0.10, 0x7F7F7F, 0.10)
    }
    /// 悬停填充（Web --fill-hover：快捷键/kbd 胶囊底）。
    static var fillHover: Color {
        dynA(0x7F7F7F, 0.06, 0x7F7F7F, 0.06)
    }
    /// 微填充（Web --fill-subtle：斜杠链接输入框底）。
    static var fillSubtle: Color {
        dynA(0x000000, 0.03, 0xFFFFFF, 0.04)
    }
    static var quoteText: Color { dyn(0x626267, 0xB4B4B9) }
    static var iconMuted: Color { dyn(0x8A9BB0, 0xE5E7EB) }

    /// 备忘专属底色（Web bgColor 口径）：浅色原色、深色
    /// 压暗；无色回根背景。UIColor 本体单源于 memoBgUI
    /// （压暗比只此一处，防两处漂移）。
    static func memoBg(_ hex: String?) -> Color {
        Color(uiColor: memoBgUI(hex))
    }

    /// 备忘专属底色 UIColor 变体（与 memoBg 同值）：
    /// 浅色原色、深色 ×0.55 压暗的本体实现，memoBg
    /// 为其 Color 包装。
    static func memoBgUI(_ hex: String?) -> UIColor {
        guard let hex, let rgb = rgbOf(hex) else {
            return bgUI
        }
        return UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(
                    red: rgb.0 * 0.55, green: rgb.1 * 0.55,
                    blue: rgb.2 * 0.55, alpha: 1)
            }
            return UIColor(red: rgb.0, green: rgb.1,
                           blue: rgb.2, alpha: 1)
        }
    }

    static func rgbOf(_ hex: String)
        -> (CGFloat, CGFloat, CGFloat)? {
        var s = hex.trimmingCharacters(in: .whitespaces)
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, let v = Int(s, radix: 16)
        else { return nil }
        return (CGFloat((v >> 16) & 0xFF) / 255,
                CGFloat((v >> 8) & 0xFF) / 255,
                CGFloat(v & 0xFF) / 255)
    }

    static func colorOf(_ hex: String) -> Color {
        guard let rgb = rgbOf(hex) else { return .clear }
        return Color(red: rgb.0, green: rgb.1, blue: rgb.2)
    }

    /// Callout 五变体（Web editor.css .callout-* 口径）。
    static func calloutBg(_ v: String) -> Color {
        mdFaceCalloutBg(v)
    }
    /// Callout 图标色（Web --md-callout-*-icon 令牌，
    /// tokens.css:37-41 浅色五值 / 236-240 深色五值；
    /// J2-M06 逐值对齐，此前为系统色近似）。
    static func calloutAccent(_ v: String) -> Color {
        switch v {
        case "tip": return dyn(0x1C7A34, 0x75E29A)
        case "warning": return dyn(0xAD5F00, 0xFFBD66)
        case "important": return dyn(0x8436AA, 0xD39BED)
        case "caution": return dyn(0xB3261E, 0xFF8178)
        default: return dyn(0x005BBB, 0x72B7FF)
        }
    }
    /// 正文色 UIColor 变体（与 textMain 同值）：
    /// MD 文本组承载 UITextView 的默认字色（属
    /// 性串未显式给色的 run 取视图 textColor）。
    static var textMainUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0xFFFFFF : 0x1A1A1A)
        }
    }
    static var quoteTextUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0xB4B4B9 : 0x626267)
        }
    }
    /// 勾选圆深色 258FFF（圆面压最差底 3.18、
    /// 白勾压圆面 3.25 双过；旧 0A84FF 圆面 2.84）。
    static var checkChecked: Color { dyn(0x0066CC, 0x258FFF) }
    /// 勾选框边/已选色 UIColor 变体（与 check-
    /// Border/checkChecked 同值）：导出 CSS 变量
    /// 面专用（MD 任务项圆形勾选面，与编辑页
    /// 单宿主预览 / 真型 todo 同口径）。
    static var checkBorderUI: UIColor { UIColor { tc in
        UIColor(rgb: tc.userInterfaceStyle == .dark ? 0xB5B5BB : 0x73737A) } }
    static var checkCheckedUI: UIColor { UIColor { tc in
        UIColor(rgb: tc.userInterfaceStyle == .dark ? 0x258FFF : 0x0066CC) } }
    static var linkBlue: Color { dyn(0x005BBB, 0x72B7FF) }
    /// 玻璃标签强调色 UIColor 变体（与 glassLabelAccent
    /// 逐值同源，Web --glass-label-accent）：正文行内
    /// 标签胶囊字色专用（HT236）——与 linkBlueUI 同值
    /// 不同令牌、不可代用（glassLabelAccent 头注同旨）。
    static var glassLabelAccentUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0x72B7FF : 0x005BBB)
        }
    }
    /// 链接色 UIColor 变体（与 linkBlue 同值）：MD
    /// 属性串 _link 段前景专用（J2-M01，Web
    /// --md-link-color）。
    static var linkBlueUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0x72B7FF : 0x005BBB)
        }
    }
    /// 悬停填充 UIColor 变体（与 fillHover 同值）：
    /// MD 删除线段底专用（J2-M03，Web .moment-
    /// strikethrough 的 --fill-hover 底）。
    static var fillHoverUI: UIColor {
        UIColor(rgb: 0x7F7F7F).withAlphaComponent(0.06)
    }
    /// 公式失败原码色：浅色 #CC0000、深色提亮
    /// FF453A（2026-12-28 深色排查：旧同值压深
    /// 玻璃仅 2.76，Web .math-source 已认
    /// --icon-danger 深色同值）。
    static var mathFail: Color { dyn(0xCC0000, 0xFF453A) }
    static var mathFailUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0xFF453A : 0xCC0000)
        }
    }
    /// 高亮底（Web --fill-highlight rgba(255,204,0,
    /// 0.25)，tokens.css:105）：MD 渲染侧 mark 底，
    /// 与编辑面 applyHighlightTint 同值同源。
    static var fillHighlight: Color {
        mdFaceHighlight
    }
    static var fillHighlightUI: UIColor {
        mdFaceHighlightUI
    }
    /// 斜杠命中段底（Web --fill-accent-18 rgba(0,122,
    /// 255,0.18)，tokens.css:97）：.slash-match 专用。
    static var fillAccent18: Color {
        dynA(0x007AFF, 0.18, 0x007AFF, 0.18)
    }
    static var fillAccent18UI: UIColor {
        UIColor(red: 0, green: 122.0 / 255, blue: 1,
                alpha: 0.18)
    }
    /// 待办完成态文字色 UIColor 变体（Web
    /// --md-text-muted：浅 #626267 / 深 #B4B4B9，
    /// tokens.css:25/224）：编辑面 applyDoneStyle
    /// 专用。此前使用点内联 trait 闭包散写同值，
    /// 归令单源（fix_dark_mode_full）。
    static var doneTextUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0xB4B4B9 : 0x626267)
        }
    }
    /// 代码块底 UIColor 变体（与 codeBg 同值）：
    /// 行内代码底专用（Marks.attributed 的 code
    /// run）。此前 Marks 内自持一份 trait 闭包散
    /// 写同值，归令单源（fix_dark_mode_full）。
    static var codeBgUI: UIColor { mdFaceCodeBgUI }
    // ── 导出面 UIColor 变体（impl_export_snapshot_
    // rewrite）：导出 CSS 变量须按导出模式解析令牌
    // 字面值，UIColor 变体与上方 Color 本体逐值同
    // 源（与 textMainUI 等既有变体同模式），消费面
    // 仅 ExportTheme 解析点。──
    static var textSecondaryUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0x98989D : 0x626267)
        }
    }
    static var glassControlTintUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x38383C)
                    .withAlphaComponent(0.543)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.60)
        }
    }
    static var glassBorderUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.16)
                : UIColor(rgb: 0x000000)
                    .withAlphaComponent(0.16)
        }
    }
    /// 玻璃控件边框 UIColor 变体（Web --glass-
    /// control-border，tokens.css:64/301：浅
    /// rgba(0,0,0,0.20) / 暗 rgba(255,255,255,
    /// 0.24)）：正文行内标签胶囊描边专用
    /// （.mn-tag 的 border 单点）——与 glass-
    /// BorderUI（--glass-content-border 系
    /// 0.16/0.16）同族不同令牌、不可代用
    /// （fix_run_present_residuals_20261205
    /// F-3：drawPills 旧消费 glassBorderUI
    /// 为异令牌串用）。
    static var glassControlBorderUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.24)
                : UIColor(rgb: 0x000000)
                    .withAlphaComponent(0.20)
        }
    }
    static var contentBgUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0x202024 : 0xFFFFFF)
        }
    }
    static var borderSoftUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.10)
                : UIColor(rgb: 0x000000)
                    .withAlphaComponent(0.05)
        }
    }
    static var iconMutedUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0xE5E7EB : 0x8A9BB0)
        }
    }
    static func calloutBgUI(_ v: String) -> UIColor {
        mdFaceCalloutBgUI(v)
    }
    static func calloutAccentUI(_ v: String) -> UIColor {
        UIColor { tc in
            let dark = tc.userInterfaceStyle == .dark
            switch v {
            case "tip":
                return UIColor(rgb: dark ? 0x75E29A : 0x1C7A34)
            case "warning":
                return UIColor(rgb: dark ? 0xFFBD66 : 0xAD5F00)
            case "important":
                return UIColor(rgb: dark ? 0xD39BED : 0x8436AA)
            case "caution":
                return UIColor(rgb: dark ? 0xFF8178 : 0xB3261E)
            default:
                return UIColor(rgb: dark ? 0x72B7FF : 0x005BBB)
            }
        }
    }

    static func dynA(_ light: UInt32, _ la: Double,
                     _ dark: UInt32, _ da: Double) -> Color {
        Color(UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: dark).withAlphaComponent(da)
                : UIColor(rgb: light).withAlphaComponent(la)
        })
    }
}

/// hex 色解析单源（上帝文件拆分附带收编 B17，
/// 自 MomentApp.swift 段 45 开屏族的 private
/// Color(hex:) 收编，B7 列账项）：全仓 Color
/// (hex:) 定义只此一处，消费点签名同形、一字
/// 未改。解析分两支、逐值等价于旧 private init：
/// 规范形（去 # 后恰 6 位十六进制数字）走
/// T.rgbOf 同一解析核；其余一切形态（3/8 位、
/// 空串、非法字、带空白、超长溢出等）走旧本
/// 体的 UInt64(radix:16) 低 24 位掩码支，失
/// 败回退恒 0xFFFFFF 白——旧 init 的回白是既
/// 有行为，不随收编改判为 T.colorOf 的回
/// .clear（两者消费面不同、不可互代）。两支
/// 恒 sRGB + opacity 1，与旧 init 逐项同。
extension Color {
    init(hex: String) {
        let raw = hex.hasPrefix("#")
            ? String(hex.dropFirst()) : hex
        if raw.count == 6,
           raw.allSatisfy({ $0.isHexDigit }),
           let rgb = T.rgbOf(hex) {
            self.init(
                .sRGB,
                red: Double(rgb.0),
                green: Double(rgb.1),
                blue: Double(rgb.2),
                opacity: 1)
            return
        }
        let value = UInt64(raw, radix: 16) ?? 0xFFFFFF
        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: 1)
    }
}

extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
    }
}

/// 玻璃面（Web --glass-content：材质模糊+染色+0.5px 边、无投影）。圆角派生
/// （fix_card_radius 定案）：全仓面半径唯一入口、与 Web --radius-* 逐值同源；
/// 嵌套内面只许 concentric 派生，渲染点不写第二数（拾起面旧第二表漂移即圆角
/// 不配根因）。微装饰半径（≤6 单元素）不入表。贴边面用 displayFlush
/// + concentric，机型表/SPI 排除（plan_dynamic_radius）。
enum Radius {
    /// --radius-22：图文卡/混排卡/gallery 网格与瓦/图片面/视频面、附件文件行宽屏态。
    static let cardS: CGFloat = 22
    /// --radius-32：内容卡（链接卡与音乐 ready/error 态、附件图片与文件行常态、
    /// 首页行卡）与玻璃卡默认。
    static let cardL: CGFloat = 32
    /// --radius-26：首页网格方卡。
    static let grid: CGFloat = 26
    /// MD 块面半径改归 T.mdFaceRadius 18（任务39，quote 10/block 12 分裂退役）。
    /// --radius-10：MD 图片裁切（.markdown-render img）。
    static let mdImage: CGFloat = 10
    /// --radius-999：胶囊面（音乐输入丸/链接输入丸）。
    static let pill: CGFloat = 999
    /// --radius-33：编辑页标题胶囊。
    static let titleCapsule: CGFloat = 33
    /// 拾起玻璃框外扩量（Web LIFT_INSET）。
    static let liftInset: CGFloat = 4
    /// --radius-28：面板卡（设置族/Diag/桥设置/救援各卡、备份行卡、吐司、背景色底表）。
    static let panel: CGFloat = 28
    /// --radius-30：备份 hero 卡及其内幅面。
    static let panelHero: CGFloat = 30
    /// --radius-20：小面板（Diag 面板、救援小卡、紧凑标题胶囊、设置小卡、开屏图标）。
    static let panelS: CGFloat = 20
    /// --radius-14：小方钮（glassControl 方钮面）。
    static let controlS: CGFloat = 14

    /// 同心派生：内面半径 = 外半径 − 内边距，钳 0。
    /// inset 为 0（出血贴边）时内面即外半径、由外层
    /// 裁切成形，不另给第二个数。
    static func concentric(outer: CGFloat,
                           inset: CGFloat) -> CGFloat {
        max(outer - inset, 0)
    }

    /// 拾起框半径：面外扩 liftInset 的同心逆运算（玻璃框 = 视觉面 ⊕ LIFT_INSET 等距外扩）。
    static func lift(face: CGFloat) -> CGFloat {
        concentric(outer: face, inset: -liftInset)
    }

    /// 附件文件行面半径（Web .attachment-file）：常态 --radius-32；宽屏 spread 段
    /// （editor.css:726，(min-width:768 且 min-height:600) 或 min-width:1100）
    /// --radius-22。宽屏判据由 EditorView.syncWide 同媒体式单点喂入
    /// （columnsActive），行面与拾起面（cardLiftRadius 同令牌绑此派生）共用恒同值；
    /// 附件图片面不吃宽屏变值（Web 宽屏段对 .atomic.attachment 只有 break-inside）。
    static func attachmentFile(wide: Bool) -> CGFloat {
        wide ? cardS : cardL
    }
}


// 令牌与玻璃族（上帝文件拆分 B7 自 MomentApp.swift 迁出，纯搬移零行为
// 变更；总图见 docs/reports/plan_godfile_split.md）。全局样式变量单源
// （用户 2026-11-29 裁定：独立成文件、消费面全量引此单源、不散落字面
// 量）——令牌 T + Radius + MediaGeom + 玻璃族 + 形状/按压样式。
import Foundation
import SwiftUI
import UIKit

/// 媒体卡几何单一令牌（两端同规；Web --media-gap 同值 4）：画廊瓦间缝唯一出处
/// （有图/空态同值）；媒体块卡缘侧内缩已退役，该面无令牌消费点、登记防回潮。
enum MediaGeom {
    static let gap: CGFloat = 4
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
    static var bg: Color { dyn(0xDAE3F0, 0x000000) }
    /// 根背景 UIColor 变体（与 bg 同值）：根色是
    /// 全应用唯一背景色源（背景层级模型）；本变
    /// 体供 memoBgUI 无底色时回落与 UIKit 侧取色。
    static var bgUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0x000000 : 0xDAE3F0)
        }
    }
    static var textMain: Color { dyn(0x1A1A1A, 0xFFFFFF) }
    static var textSecondary: Color { dyn(0x626267, 0x98989D) }
    /// 玻璃控件标签色（Web --glass-label-color
    /// #48494F/#D1D1D6）：展开钮等玻璃药丸文字专用，
    /// 与 textSecondary 色值不同、不可代用（C-A6 前
    /// 提；线 4 C2 同面令牌缺口，设置族随批 E 收编）。
    static var glassLabel: Color { dyn(0x48494F, 0xD1D1D6) }
    /// 玻璃面副标题/次级文（2026-12-14 真机图）：
    /// 深色 #D8D8DE（textSecondary 压玻璃面对比
    /// 仅约 1.25:1），浅色同 textSecondary 零回归。
    static var glassSubtitle: Color {
        dyn(0x626267, 0xD8D8DE)
    }
    /// 玻璃标签强调色（Web --glass-label-accent
    /// #005BBB/#72B7FF，tokens.css:54/251）：标签
    /// chip 文字专用（.glass-tag 口径）——与系统
    /// accent 蓝、glassLabel 均不同值，不可代用
    /// （B2 登记项，与 glassLabel 同属标签令牌族）。
    static var glassLabelAccent: Color {
        dyn(0x005BBB, 0x72B7FF)
    }
    static var accent: Color { dyn(0x007AFF, 0x007AFF) }
    /// 面板图标族（线 AT，更多/斜杠/卡菜单/导出徽章）：
    /// accent/purple/danger 明暗同值在深色玻璃亮透出合成
    /// （约 #404042）对比 2.5–2.6:1 低于图形 3:1 下限，
    /// 深色提亮一档（同色相族）；accent 本体不动（填充面
    /// 白字对比分工）。量测账见线 AT 报告。
    static var panelIcon: Color { dyn(0x007AFF, 0x409CFF) }
    static var panelIconPurple: Color { dyn(0xAF52DE, 0xC77DFF) }
    static var panelIconDanger: Color { dyn(0xE0433A, 0xFF453A) }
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
        dynA(0x000000, 0.05, 0xFFFFFF, 0.09)
    }
    /// 分类色（图标令牌批：设置入口与插件共用映射）：运维/诊断/
    /// 创作/连接器四类单源，浅色取系统同族深一档
    /// 保图形对比、深色提亮；消费面禁裸系统色。
    static var catOps: Color { dyn(0x5856D6, 0x7D7AFF) }
    static var catDiag: Color { dyn(0x008080, 0x64D2FF) }
    static var catCreate: Color { dyn(0xD6336C, 0xFF6482) }
    static var catConnector: Color { dyn(0xC93400, 0xFF9F0A) }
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
    static var iconDanger: Color { danger }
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
        dynA(0xFFFFFF, 0.60, 0x202024, 0.543)
    }
    /// 玻璃罩层（控件档）：同补偿口径透出 16%
    /// （标签 chip parity 面消费；控件回退另档）。
    static var glassControlTint: Color {
        dynA(0xFFFFFF, 0.60, 0x38383C, 0.543)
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
    /// t 浅 0.60 / 暗 0.543。OverlayCard 专用。
    static var glassOverlayTint: Color {
        dynA(0xFFFFFF, 0.60, 0x1C1C1E, 0.543)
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
    /// 填充强调面上的标签色（Web 钮面白字口径）：
    /// accent/danger/warning 实色胶囊钮的文字专用，
    /// 明暗同值。此前各使用点散写 .white 字面
    /// （fix_dark_mode_full 归令）。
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
    static var checkChecked: Color { dyn(0x0066CC, 0x0A84FF) }
    /// 勾选框边/已选色 UIColor 变体（与 check-
    /// Border/checkChecked 同值）：导出 CSS 变量
    /// 面专用（MD 任务项圆形勾选面，与编辑页
    /// MdBlockView / 真型 todo 同口径）。
    static var checkBorderUI: UIColor { UIColor { tc in
        UIColor(rgb: tc.userInterfaceStyle == .dark ? 0xB5B5BB : 0x73737A) } }
    static var checkCheckedUI: UIColor { UIColor { tc in
        UIColor(rgb: tc.userInterfaceStyle == .dark ? 0x0A84FF : 0x0066CC) } }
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
    /// 公式失败原码色（Web .math-source #CC0000，
    /// editor.css:330 明暗同值）：行内/块级失败态共
    /// 用。此前误用 T.danger #E0433A（二轮 E6 附带）。
    static var mathFail: Color { dyn(0xCC0000, 0xCC0000) }
    static var mathFailUI: UIColor { UIColor(rgb: 0xCC0000) }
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

/// 玻璃面单点：仅控件面 26+ 系统玻璃直挂内容
/// （interactive，用户 2026-12-10 纠正：首页内容
/// 卡面不得上系统玻璃）；内容面恒 parity 合成栈
/// （Material+罩层透出 16%，GL80 锁）。旧系统
/// 控件面同走合成栈。
struct GlassCard: ViewModifier {
    var radius: CGFloat = Radius.cardL
    var control: Bool = false
    // systemGlass=false：control 罩层 parity 合成面
    // 不上系统玻璃（卡片标签 chip，用户 2026-12-10
    // 纠正恢复原样式、与卡面同口径）。
    var systemGlass: Bool = true
    // 外观失效依赖（2026-12-22 深浅滞后根治）：读 colorScheme/降低
    // 透明度，深浅或 RT 变更即失效重绘，不靠滚动单元复用刷新。
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency)
    private var reduceTransparency
    func body(content: Content) -> some View {
        let _ = colorScheme
        // 控件直挂不裁切：旧 background Color.clear
        // 层 + clipShape 裁掉镜面边/折射读作白丸
        // （fix_ios_glass2）；内容面不进此支。
        if #available(iOS 26.0, *), systemGlass,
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
        let fallbackGlass = control && systemGlass
        content
            .background {
                GlassCompositeFace(
                    shape: RoundedRectangle(
                        cornerRadius: radius),
                    control: control,
                    systemGlass: systemGlass)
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
            + " reduceTransparency=\(reduce ? 1 : 0) src=design-glass")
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
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency)
    private var reduceTransparency
    var body: some View {
        let _ = colorScheme
        if reduceTransparency {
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
            .glassCard(radius: radiusOverride
                ?? Radius.lift(face: faceRadius))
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
            .stroke(T.accent, lineWidth: 2)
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
    func glassCard(radius: CGFloat = Radius.cardL) -> some View {
        modifier(GlassCard(radius: radius))
    }
    func glassControl(radius: CGFloat) -> some View {
        modifier(GlassCard(radius: radius, control: true))
    }
    /// 卡片标签 chip 面：parity 合成（control 罩层
    /// +描边），不上系统玻璃（用户 2026-12-10）。
    func glassTag(radius: CGFloat) -> some View {
        modifier(GlassCard(radius: radius, control: true,
                           systemGlass: false))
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

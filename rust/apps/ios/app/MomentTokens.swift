// 令牌与玻璃族（上帝文件拆分 B7 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。全局样式变量单源（用户
// 2026-11-29 裁定：样式变量独立成文件做全局统一
// 环境、消费面全量引此单源、不散落字面量）——设计
// 令牌 T + 半径令牌 Radius + 媒体几何 MediaGeom +
// 玻璃族（GlassCard/GlassCompositeFace/ContentCard/
// OverlayCard）+ 形状/按压样式整段迁出，数值逐值不动。
import Foundation
import SwiftUI
import UIKit

/// 图区高钳布局（fix_imgtextcard_fill_corners
/// 高度核查改判）：子视图以「宽 = 提议宽、高
/// 不限」量自然尺寸，容器高 = min(自然高,
/// cap)，子视图按自然高垂直居中置入、超出
/// 部分由容器 clipShape 裁去——Web .itc-
/// img-wrap/img 的 max-height + overflow:
/// hidden + object-fit:cover 的同步等价：
/// 布局当场以容器宽派生高，无量测回写通道、
/// 无首帧未钳特例（与 FlowLayout 同为本仓
/// Layout 先例）。
struct HeightCappedLayout: Layout {
    var cap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        guard let v = subviews.first
        else { return .zero }
        let nat = v.sizeThatFits(
            ProposedViewSize(width: proposal.width,
                             height: nil))
        return CGSize(width: proposal.width
                        ?? nat.width,
                      height: min(nat.height, cap))
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        guard let v = subviews.first else { return }
        let nat = v.sizeThatFits(
            ProposedViewSize(width: bounds.width,
                             height: nil))
        // 垂直居中置入：钳高时上下对称裁切
        // （cover 居中口径），未钳时 nat 高
        // == 容器高、y 落 minY 不变。
        v.place(at: CGPoint(
                    x: bounds.minX,
                    y: bounds.minY
                        + (bounds.height
                           - nat.height) / 2),
                proposal: ProposedViewSize(
                    width: bounds.width,
                    height: nat.height))
    }
}

/// 媒体卡几何单一令牌（用户 2026-11-28 改判，
/// 两端同规；Web --media-gap 同值 4）：画廊瓦
/// 间缝唯一出处（有图/空态两态同值）。媒体块
/// （image/gallery）卡缘侧内缩同批退役（旧
/// 36 对称内缩 → 无内缩、面与行盒同源），该
/// 面无令牌消费点、只在此登记防回潮
/// （fix_native_gallery_batch.md）。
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
    static var textSecondary: Color { dyn(0x68686D, 0x98989D) }
    /// 玻璃控件标签色（Web --glass-label-color
    /// #48494F/#D1D1D6）：展开钮等玻璃药丸文字专用，
    /// 与 textSecondary 色值不同、不可代用（C-A6 前
    /// 提；线 4 C2 同面令牌缺口，设置族随批 E 收编）。
    static var glassLabel: Color { dyn(0x48494F, 0xD1D1D6) }
    /// 玻璃标签强调色（Web --glass-label-accent
    /// #005BBB/#72B7FF，tokens.css:54/251）：标签
    /// chip 文字专用（.glass-tag 口径）——与系统
    /// accent 蓝、glassLabel 均不同值，不可代用
    /// （B2 登记项，与 glassLabel 同属标签令牌族）。
    static var glassLabelAccent: Color {
        dyn(0x005BBB, 0x72B7FF)
    }
    static var accent: Color { dyn(0x007AFF, 0x007AFF) }
    static var warning: Color { dyn(0xFF9500, 0xFF9500) }
    static var danger: Color { dyn(0xE0433A, 0xE0433A) }
    /// 成功色（Web --color-success #34C759，tokens.css:81
    /// 单点定义、明暗同值）：备份 toast 成功图标专用——
    /// 此前误用 accent 蓝（审计二轮 S4）。
    static var success: Color { dyn(0x34C759, 0x34C759) }
    /// 玻璃罩层（内容档）：本 alpha 是「Material 面纱
    /// 之上的罩层」而非合成透出——合成口径与补偿式
    /// 见 GlassCard 注释（fix_glass_blur_census 及
    /// 其改判节）。用户 2026-11-28 再改判：三档统
    /// 一目标透出 16%（废止初改判 50/40/45 分档与
    /// parity 26/10/16）：按 t = 1 − 0.16 / (1−m)
    /// （m 浅 0.60 / 暗 0.65）反推——浅 1 −
    /// 0.16/0.40 = 0.60、暗 1 − 0.16/0.35 ≈
    /// 0.543；合成透出 16% 在面纱上限（1−m =
    /// 40% / 35%）内、构造可达、无钳制。沿革：初
    /// 代照抄 Web 罩层数叠面纱、合成 ≥0.92 读作实
    /// 色；parity 补偿代曾为 0.35 / 0.55；初改判代
    /// （目标 50%）反推 −0.25 / −0.43 钳 0。数值
    /// 只许在此处与 GlassCard 注释的补偿式同步
    /// 改，GL80 锁。
    static var glassTint: Color {
        dynA(0xFFFFFF, 0.60, 0x202024, 0.543)
    }
    /// 玻璃罩层（控件档）：同 glassTint 补偿口径。
    /// 再改判三档统一透出 16%：t 浅 0.60 / 暗
    /// 0.543（与内容档同式同值）；初改判代（目标
    /// 40%）反推 0 / −0.14 钳 0，parity 补偿代曾
    /// 为 0.75 / 0.88。
    static var glassControlTint: Color {
        dynA(0xFFFFFF, 0.60, 0x38383C, 0.543)
    }
    /// 玻璃罩层（浮层档）：同补偿口径。再改判三
    /// 档统一透出 16%：t 浅 0.60 / 暗 0.543（同
    /// 式同值）；初改判代（目标 45%）反推 −0.13 /
    /// −0.29 钳 0，parity 补偿代曾为 0.60 /
    /// 0.83。OverlayCard 专用（旧浮层走
    /// overlayBg 实色、无材质，0.9.68 前与 Web
    /// 「不支持模糊」回退形态同构而非支持形态）。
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
    static var quoteBg: Color {
        dynA(0x000000, 0.025, 0xFFFFFF, 0.045)
    }
    /// quoteBg 的 UIColor 变体（与 quoteBg 同
    /// 值）：游程段面饰（TextKit 片段绘制）专用。
    static var quoteBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.045)
                : UIColor(rgb: 0x000000)
                    .withAlphaComponent(0.025)
        }
    }
    /// 代码块底（Web --code-bg 实色 #F4F4F5/#2C2C2E，
    /// 线 1 #24——原中性淡染在备忘底色上分叉）。
    static var codeBg: Color { dyn(0xF4F4F5, 0x2C2C2E) }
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
    /// 边色/分隔/骨架线条（Web --border-color）。
    /// 沿革：旧兼作骨架/封面占位底——占位面已随
    /// fix_card_skeleton_face_color 改引卡面
    /// 变量（contentBg / 玻璃合成），本令牌现只
    /// 供边框、分隔线与骨架文字线条（字形占位）。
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
    /// 微填充（Web --fill-subtle：斜杠链接输入框
    /// 底）。沿革：旧兼作图文行图区/空瓦占位底，
    /// 已随 fix_card_skeleton_face_color 改引
    /// 卡面变量 contentBg、本令牌退出占位面；
    /// 其 2 号变体（空瓦右格底）同批零消费、已
    /// 删除（Web --fill-subtle-2 同步删除）。
    static var fillSubtle: Color {
        dynA(0x000000, 0.03, 0xFFFFFF, 0.04)
    }
    static var quoteBar: Color {
        dynA(0x005BBB, 0.62, 0x72B7FF, 0.72)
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
        switch v {
        case "tip": return dyn(0xEAF7EE, 0x14301C)
        case "warning": return dyn(0xFFF4E0, 0x3A2A10)
        case "important": return dyn(0xF1EAFB, 0x2A1E44)
        case "caution": return dyn(0xFDECEA, 0x3D1713)
        default: return dyn(0xEAF2FE, 0x12283F)
        }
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
        dynA(0xFFCC00, 0.25, 0xFFCC00, 0.25)
    }
    static var fillHighlightUI: UIColor {
        UIColor(red: 1.0, green: 0.8, blue: 0, alpha: 0.25)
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
    static var codeBgUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0x2C2C2E : 0xF4F4F5)
        }
    }
    // ── 导出面 UIColor 变体（impl_export_snapshot_
    // rewrite）：导出 CSS 变量须按导出模式解析令牌
    // 字面值，UIColor 变体与上方 Color 本体逐值同
    // 源（与 textMainUI 等既有变体同模式），消费面
    // 仅 ExportTheme 解析点。──
    static var textSecondaryUI: UIColor {
        UIColor { tc in
            UIColor(rgb: tc.userInterfaceStyle == .dark
                ? 0x98989D : 0x68686D)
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
    static var quoteBarUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x72B7FF)
                    .withAlphaComponent(0.72)
                : UIColor(rgb: 0x005BBB)
                    .withAlphaComponent(0.62)
        }
    }
    static func calloutBgUI(_ v: String) -> UIColor {
        UIColor { tc in
            let dark = tc.userInterfaceStyle == .dark
            switch v {
            case "tip":
                return UIColor(rgb: dark ? 0x14301C : 0xEAF7EE)
            case "warning":
                return UIColor(rgb: dark ? 0x3A2A10 : 0xFFF4E0)
            case "important":
                return UIColor(rgb: dark ? 0x2A1E44 : 0xF1EAFB)
            case "caution":
                return UIColor(rgb: dark ? 0x3D1713 : 0xFDECEA)
            default:
                return UIColor(rgb: dark ? 0x12283F : 0xEAF2FE)
            }
        }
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

/// 玻璃面（Web --glass-content 口径：材质模糊 + 染色 +
/// 0.5px 边；无投影，与原版一致）。
/// 圆角派生机制（0.9.52 卡片圆角根治，定案
/// docs/reports/fix_card_radius.md）：全仓「面」半径
/// 的唯一入口——值与 Web tokens.css --radius-* 逐值
/// 同源；嵌套内面半径只许经 concentric 由外半径与
/// 内边距派生，渲染点不再各自写死第二个数。旧况：
/// 拾起面 liftFaceRadius 自维护第二张表且已漂移
/// （图文/混排卡真面 22 而拾起框按 32、附件常态面
/// 32 而框按 22、音乐丸态真面胶囊而框按 32），拾起
/// 框与面不同心即用户点名的圆角不配。微装饰半径
/// （≤6 的骨架条/键盘键/竖条等单元素、非嵌套面）
/// 不入此表，逐项评估账见报告。
/// 贴边面政策（plan_dynamic_radius.md §3.3）：本
/// App 无自绘贴边面；将来自绘贴边面用 displayFlush
/// 定值令牌 + concentric 派生，机型表不采纳、
/// 屏角读取 SPI 永久排除。
enum Radius {
    /// --radius-22：图文卡/混排卡/gallery 网格与瓦/
    /// 图片面/视频面、附件文件行宽屏态。
    static let cardS: CGFloat = 22
    /// --radius-32：内容卡（链接卡与音乐 ready/error
    /// 态、附件图片与文件行常态、首页行卡）与玻璃卡
    /// 默认。
    static let cardL: CGFloat = 32
    /// --radius-26：首页网格方卡。
    static let grid: CGFloat = 26
    /// --radius-10：引用块面。
    static let quote: CGFloat = 10
    /// --radius-10：MD 图片裁切（.markdown-render img）。
    static let mdImage: CGFloat = 10
    /// --radius-12：callout/代码块/表格卡面与浮层卡
    /// 默认。
    static let block: CGFloat = 12
    /// --radius-999：胶囊面（音乐输入丸/链接输入丸）。
    static let pill: CGFloat = 999
    /// --radius-33：编辑页标题胶囊。
    static let titleCapsule: CGFloat = 33
    /// 拾起玻璃框外扩量（Web LIFT_INSET）。
    static let liftInset: CGFloat = 4
    /// --radius-28：面板卡（设置族/Diag/桥设置/
    /// 救援各卡、备份行卡、吐司、背景色底表）。
    static let panel: CGFloat = 28
    /// --radius-30：备份 hero 卡及其内幅面。
    static let panelHero: CGFloat = 30
    /// --radius-20：小面板（Diag 面板、救援小卡、
    /// 紧凑标题胶囊、设置小卡、开屏图标）。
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

    /// 拾起框半径：面外扩 liftInset 的同心逆运算
    /// （玻璃框 = 视觉面 ⊕ LIFT_INSET 等距外扩）。
    static func lift(face: CGFloat) -> CGFloat {
        concentric(outer: face, inset: -liftInset)
    }

    /// 附件文件行面半径（Web .attachment-file）：
    /// 常态 --radius-32；宽屏 spread 段（editor.css
    /// :726，媒体条件 (min-width:768 且 min-height:
    /// 600) 或 min-width:1100）--radius-22。宽屏判
    /// 据由 EditorView.syncWide 按同一媒体式单点喂
    /// 入（columnsActive），行面（AttachmentRow）
    /// 与拾起面（CardFace 文件行面型经 cardLift
    /// Radius 同令牌绑至此派生）共用、两面恒同
    /// 值。附件图片面不吃宽屏变值（Web
    /// 宽屏段对 .atomic.attachment 只有 break-
    /// inside），恒 cardL、不经此派生。
    static func attachmentFile(wide: Bool) -> CGFloat {
        wide ? cardS : cardL
    }
}

extension View {
    /// 宽屏收窄钳（720 居中单点）：总宽钳 720 后以
    /// 无限宽框居中；可用宽小于 720 时两框均不生效、
    /// 呈现零变化。设置族内容框与日志视窗页终端卡
    /// 共用此钳——720 字面主文件只此一处（救援页
    /// E-2 手抄一份为既定留置，R19-14 单独锁）。
    func wideNarrowClamp() -> some View {
        self
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
    }

    /// 设置族内容框（E-1 宽屏收窄，用户 2026-11-27
    /// 裁定）：横 20 / 顶 81 / 底 40 为设置六页共用
    /// 约定（原逐页手抄三行），宽屏总宽钳 720 居中；
    /// 窄屏时 720 框不生效、与原手抄逐值等价零变化。
    /// 诊断页 0.9.63 起同入收敛面（AUD-C-02，用户
    /// 2026-11-28 裁定）：DiagView 手抄三行改调本框。
    /// 顶距改判（用户 2026-11-28 裁定）：以用户设置
    /// 页上滑 ≈45pt 截图中的内容位置为标准，顶距由
    /// 126 改 81（= 126 − 45，截图三处偏移量测复核
    /// 见 fix_frame_top_inset_81.md）；图片页 L-4 呈
    /// 现顶让 126 自持、不随本框（自分叉登记同上）。
    func settingsContentFrame() -> some View {
        self
            .padding(.horizontal, 20)
            .padding(.top, 81)
            .padding(.bottom, 40)
            .wideNarrowClamp()
    }
}

/// 玻璃面单点（三档共用）：Material 采样层 + 罩层
/// + 0.5 边 + 圆角裁切，全 App 玻璃面只许经此
/// （glassCard/glassControl/OverlayCard 三入口同
/// 栈，GL80 锁）。
/// 合成口径（fix_glass_blur_census 定因 + 用户
/// 2026-11-28 透出两轮改判）：Web 玻璃 = 纯背
/// 板模糊（blur+saturate、无面纱）之上叠罩层，
/// 合成透出 = 1 − 罩层。原生 Material 自带面
/// 纱（ultraThin 浅档等效不透明度 m 约 0.6、暗
/// 档约 0.65，平台实现值、非规范值），合成透
/// 出 = (1−m)(1−t)：罩层照抄 Web 数时透出
/// ≤3%、真机读作实色（首轮定因，用户实报
/// 「跟没有一样」）；按 parity 目标反推罩层
/// （t = 1 − 透出/(1−m)，T 玻璃三令牌）曾得
/// 合成透出 26/10/16。初改判目标 50/40/45 时
/// 三档 t 反推均为负——面纱自身即透出上限
/// （1−m = 40% / 35%）、罩层钳 0、三档合成
/// 透出同为上限值。再改判废止分档：三档统一
/// 目标透出 16%，t 浅 0.60 / 暗 ≈0.543（三
/// 档同式同值），合成透出 16% 在上限内、构
/// 造可达（逐档账见 T 玻璃三令牌注释与报告
/// 再改判节）；越上限的候选构造（分数强度模
/// 糊 / 材质层稀释）仅在目标透出超过上限时才
/// 需要、本批不需要。终判 = 装机像素格（深色
/// 图压钮、钮面应明显透出图色，见自检矩阵玻
/// 璃格）；若装机实测透出偏离 16%（即真机 m
/// 与标称不符），按实测 m 重算 t（三档同式）。
struct GlassCard: ViewModifier {
    var radius: CGFloat = Radius.cardL
    var control: Bool = false
    func body(content: Content) -> some View {
        content
            .background {
                // 合成式本体在 GlassCompositeFace
                // 单点（fix_card_skeleton_face_
                // color 抽出：本修饰器与首页封面
                // 占位共用同一合成、杜绝手写栈
                // 回潮，GL80 单点纪律随迁该件）。
                GlassCompositeFace(
                    shape: RoundedRectangle(
                        cornerRadius: radius),
                    control: control)
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(T.glassBorder, lineWidth: 0.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: radius))
    }
}

/// 玻璃合成面单点（fix_card_skeleton_face_color
/// 抽出）：「面纱 + 罩层」的合成式只此一处定义
/// ——GlassCard 本体与首页封面占位（ItemImageView
/// 的 glassFace 支）共用同一合成，占位面不另起
/// 一色、也不手写第二份栈（GL80 玻璃栈单点纪
/// 律的落点随迁本件：全 App Material 采样层仍
/// 恰本件 + OverlayCard 两处）。形态与旧
/// GlassCard 内联式逐项等价：材质形 + 罩层形
/// 作其 overlay；罩层档位由 control 分派（内
/// 容面走内容罩层令牌、控件面走控件罩层令牌，
/// 与 GlassCard 旧三元同义）。
struct GlassCompositeFace<S: Shape>: View {
    let shape: S
    var control: Bool = false
    var body: some View {
        // iOS27 Liquid Glass 融合（任务37）：控件
        // 面（胶囊/工具栏）26+ 走系统 glassEffect，
        // 继承用户透明度滑杆与精修材质；内容面保
        // Web parity 合成栈（透出 16% 定案不回退）。
        if control, #available(iOS 26.0, *) {
            Color.clear
                .glassEffect(.regular, in: shape)
        } else {
            shape.fill(.ultraThinMaterial)
                .overlay {
                    shape.fill(control
                        ? T.glassControlTint
                        : T.glassTint)
                }
        }
    }
}

/// 「完成」打勾（矢量勾线，用户 2026-11-27 规
/// 格）：编辑页完成胶囊下段的勾形——不用文字、
/// 不用字符/SF 字形，纯 Path 三点折线（起笔左
/// 中、谷点左下、收笔右上，短长臂比约 1:2.2）；
/// 描边由使用点以 StrokeStyle 给（线宽 2.8、圆
/// 头圆角，与页眉 SF 图标粗体 22 的描边量
/// 级对齐、光学大小同为 22 框）。坐标按设计框
/// 取相对值，frame 缩放即等比。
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

/// 复合卡子面按位取角（内角规矩，用户 2026-11-27
/// 裁定，fix_lift_spacing.md）：由子面拼合的卡只有
/// 外轮廓四角取卡半径、内部交界角一律直角——子面
/// 按其在卡内的位置显式取角（贴顶只圆上角、贴底
/// 只圆下角、居中全直角、左右分栏同理）。不靠「无
/// 裁切即直角」的默认：图文卡占位子面在真机上底角
/// 呈圆、交界露白缺口（截图三实证），故一律显式
/// 裁切锁形。纯 Path 弧线实现，不依赖新版 SwiftUI
/// 形状类型（本工具链模块可见性有前科）。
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

/// 拾起框（Web .mn-lifted::before 口径，用户
/// 2026-11-26 点名补齐）：块被拾起时其视觉面四边等
/// 距外扩 LIFT_INSET 4、框半径 = 面半径 + 4（同心嵌
/// 套、随面动态适配），材质 = glass-content（与
/// GlassCard 同令牌）、无投影。挂视觉面的 background
/// 层，随行缩放同步变换（渲染外扩 ≈ 4×scale，与 Web
/// 逆映射精确 ⊕4 差 <0.2pt，不可感知）。面半径由
/// 调用方按块型给出（文本系面即行盒、图面 22、卡面
/// 32 等），解析口径对 Web resolveLiftSurface。
struct LiftFrame: View {
    var faceRadius: CGFloat
    var body: some View {
        Color.clear
            .glassCard(radius: Radius.lift(face: faceRadius))
            .padding(-Radius.liftInset)
    }
}

/// 卡编辑态蓝框（Web .card-editing 口径，fix_
/// card_edit_chrome_lifecycle）：2px accent、面
/// 外 offset 3；框半径由面半径同心派生——
/// Radius.concentric(outer:inset:) 以 −offset
/// 反算（= 面半径 + 3），与 Web outline 随
/// border-radius + offset 同几何。面半径由调
/// 用方单点派生（BlockRow.editStrokeFace-
/// Radius），本构件只做同心换算与描边；出现
/// 与否由调用方以状态机谓词（EditorModel.
/// isCardEditing）判定，本构件不读状态。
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

/// 选中态高亮面（fix_square_highlight_corners_
/// 20261204，用户 2026-12-04 真机实报定因）：底色
/// 以宿主面同半径圆角形填充作 background——不用
/// 裸 Color 矩形：裸色层挂在卡面之外、不吃卡自身
/// 的 clipShape，帧虽与卡同框、四角必成直角突出
/// 于胶囊卡圆角之外（多选选中态实报形态）。形状
/// 与色值收本单点：半径由调用方按宿主面令牌给出
/// （列表行卡 Radius.cardL、网格方卡 Radius.grid，
/// 与各面 glassCard 调用同值），本构件不读状态、
/// 不写第二个数；未选中不落任何层（负对照口径）。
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
    func body(content: Content) -> some View {
        content
            .background(T.contentBg)
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(T.glassBorder, lineWidth: 0.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: radius))
    }
}

/// 浮层面（Web --glass-overlay 口径）：与 GlassCard
/// 同栈（Material + glassOverlayTint 罩层）+ 0.5 边
/// + 圆角裁切。菜单/导出/斜杠/卡菜单/底表专用；
/// Web 的 --glass-overlay-shadow 变量从未定义、实
/// 际无阴影，故此处同样无阴影。旧形态为实色底
/// （overlayBg 已删）——那是 Web 在「不支持
/// backdrop-filter」时的回退形态，不是支持形态，
/// fix_glass_blur_census 改判入玻璃栈。
struct OverlayCard: ViewModifier {
    var radius: CGFloat = Radius.cardS
    func body(content: Content) -> some View {
        content
            .background {
                // 浮层面板同控件面融合口径（任务37）：
                // 26+ 系统 glassEffect 继承用户滑杆，
                // 旧系统保 parity 合成栈。
                if #available(iOS 26.0, *) {
                    Color.clear.glassEffect(
                        .regular,
                        in: RoundedRectangle(
                            cornerRadius: radius))
                } else {
                    RoundedRectangle(
                        cornerRadius: radius)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(
                                cornerRadius: radius)
                                .fill(T.glassOverlayTint)
                        }
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(T.overlayBorder,
                                  lineWidth: 0.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: radius))
    }
}

extension View {
    func overlayCard(radius: CGFloat = Radius.cardS) -> some View {
        modifier(OverlayCard(radius: radius))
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

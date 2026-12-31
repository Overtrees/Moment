// MD 面令牌族（任务39，MD 样式融合 P0；
// 2026-12-29 自 MomentMdFace.swift 拆出守
// SZ216 体量锁）：MD 预览/
// 编辑面饰/导出壳共用的「内容卡缩小同族」
// 面语言单源——玻璃内容罩同值面底、
// glass-content-border 同值描边、块面圆角
// 18（用户 2026-12-09 裁定）、行内面 8、
// chip 999。Web 对应 --md-face-*（同值登记
// 于 docs/reports/md_style_fusion_ios_
// 20261209.md 令牌表）；消费面全量改引
// 此处、不散落字面量。面构件/原子栅格见
// MomentMdFace.swift。
import Foundation
import SwiftUI
import UIKit

extension T {
    // ── 几何 ──────────────────────────────
    /// 块面圆角（引用/callout/代码/表格/块
    /// 公式统一 18，介于旧 block 12 与
    /// cardS 22 之间、与内距 14 同心派生）。
    static let mdFaceRadius: CGFloat = 18
    /// 行内面圆角（行内代码）。
    static let mdFaceInlineRadius: CGFloat = 8
    /// 高亮面圆角。
    static let mdFaceHighlightRadius: CGFloat = 6
    /// chip 圆角（标签/语言标签/callout 图标
    /// 圆）。
    static let mdFaceChipRadius: CGFloat = 999
    /// callout 图标玻璃 chip 径。
    static let mdFaceCalloutChip: CGFloat = 24
    /// callout 图标字形径（块面 chip 内）。
    static let mdFaceCalloutGlyph: CGFloat = 13
    /// callout 标题字号（块面）。
    static let mdFaceCalloutTitleSize: CGFloat = 15
    /// 混排紧凑档比例（线I 2026-12-15 统一：
    /// 混排面与单行块面共用同一令牌源、按
    /// 3/4 缩放——chip 24→18、字形 13→9.75、
    /// 标题 15→14（1.1.9 定档）；面色/图标底/
    /// 图标色/字色恒同源不分叉，旧混排 chip
    /// 暗实底 mdFaceBgUI 与块面玻璃 chip 分叉
    /// 即用户实报不协调主因）。
    static let mdFaceCalloutChipInline: CGFloat =
        mdFaceCalloutChip * 3 / 4
    static let mdFaceCalloutGlyphInline: CGFloat =
        mdFaceCalloutGlyph * 3 / 4
    static let mdFaceCalloutTitleInline: CGFloat = 14
    /// callout 图标 chip 底（玻璃包裹：块面
    /// SwiftUI glassControl 系统玻璃；UIKit
    /// 缘饰/混排栅格无材质通道，认控件回退
    /// 玻璃罩 glassControlFallbackTint 同值
    /// 浅白 0.10/深 38383C 0.18 + 镜面边，
    /// 透出面色显玻璃——旧 glassControlTintUI
    /// 实罩 0.60/0.543 无材质承托在背景图/
    /// 深色面呈暗实圆，与块面玻璃圆分叉，
    /// 用户 2026-12-15 12:26 真机实报二修）。
    static var mdFaceCalloutChipBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x38383C)
                    .withAlphaComponent(0.18)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.10)
        }
    }
    /// 行内面圆角（引用/callout/标题/块公式
    /// 混排档：块面 18 按行高缩放的紧凑值，
    /// 双端同值 Web --md-face-inline-face-
    /// radius；代码/行内公式恒 8 不随）。
    static let mdFaceInlineFaceRadius: CGFloat = 12
    /// 行内面内距（纵 3 定档不破行高、横 10，
    /// 双端同值）。
    static let mdFaceInlinePadH: CGFloat = 10
    static let mdFaceInlinePadV: CGFloat = 3
    /// 块面横内距（现行 14 保留）。
    static let mdFacePadH: CGFloat = 14
    /// 块面纵内距（12，块公式面双端同值单源：
    /// Web --md-face-pad-v 同值，预览/编辑/导出
    /// PDF 四面共引、不散写字面量）。
    static let mdFacePadV: CGFloat = 12
    /// 引用面纵内距（预览/编辑/真型行同值
    /// 10，Web 12 与 iOS 预览分叉以预览为
    /// 准保两态零跳变；宽屏预览 9 为宽档
    /// 变体不在本令牌）。
    static let mdFaceQuotePadV: CGFloat = 10
    /// 引用文起点（fix/quote-mark-overlap：
    /// 旧 17 = 左条时代文位，引号标 6 + 18pt
    /// 粗体字形宽≈9 后间隙仅 2、宽屏 15 时
    /// ≈0 且标随 Dynamic Type 缩放必压首字；
    /// 现 21 = 标位 6 + 字形 9 + 间隙 6，宽屏
    /// 19 同 -2 档（Web 34→32 同判据）。预览/
    /// 编辑行/游程缩进/PDF/导出壳全引本族，
    /// 不散写字面量。Web 对应
    /// --md-face-quote-text-x（34/32，标
    /// 13/20px）——双端预留带不变量同、绝对
    /// 值按各自面内距档。）。
    static let mdFaceQuoteTextX: CGFloat = 21
    static let mdFaceQuoteTextXWide: CGFloat = 19
    /// 引号标位/字号（面左上内距带）。
    static let mdFaceQuoteMarkX: CGFloat = 6
    static let mdFaceQuoteMarkY: CGFloat = 7
    static let mdFaceQuoteMarkSize: CGFloat = 18
    /// 引用正文字号（去灰字降级、正文色
    /// 15px；callout 正文 14 不随）。
    static let mdFaceQuoteSize: CGFloat = 15

    // ── 表格（fix/table-style-parity）─────
    /// 表格令牌族：Web --md-table-* 逐值同源
    /// （tokens.css 登记表）。行高恒 1.75×字号
    /// （minimumLineHeight 兑现，见 MdRender.
    /// attributed lineHeightFactor），不再走
    /// withRhythm 倍数乘自然行高（等效 ≈2.09、
    /// 每行高 Web 约 4pt，用户实报双端不一样
    /// 的主因之一）；cell max/min 为含 pad 的
    /// border-box 总宽（Web 同盒，frame 须在
    /// padding 外侧）；分隔线 1pt borderSoft
    /// （Web 1px --border-color 同值，旧系统
    /// Divider 深线退役）；外距 11.2=0.8×14 供
    /// 导出面，编辑预览外距归宿主 spacing。
    static let mdTableFontSize: CGFloat = 14
    static let mdTableHeadSize: CGFloat = 13
    static let mdTableLineHeight: CGFloat = 1.75
    static let mdTableCellPadV: CGFloat = 9
    static let mdTableCellPadH: CGFloat = 12
    static let mdTableCellPadVWide: CGFloat = 7
    static let mdTableCellPadHWide: CGFloat = 9
    /// 表格密度档（blockLayout tableDensity）：
    /// regular=现值（宽档认 Wide 现值），
    /// compact/roomy 只调 cell 内距、不动字号
    /// 行高（Web bls-table-* 同值）。
    static func mdTableCellPadV(
        density: String, wide: Bool = false
    ) -> CGFloat {
        switch density {
        case "compact": return wide ? 4 : 5
        case "roomy": return wide ? 11 : 13
        default:
            return wide ? mdTableCellPadVWide
                : mdTableCellPadV
        }
    }
    static func mdTableCellPadH(
        density: String, wide: Bool = false
    ) -> CGFloat {
        switch density {
        case "compact": return wide ? 6 : 8
        case "roomy": return wide ? 13 : 16
        default:
            return wide ? mdTableCellPadHWide
                : mdTableCellPadH
        }
    }
    static let mdTableMinWidth: CGFloat = 160
    static let mdTableCellMaxWidth: CGFloat = 288
    static let mdTableCellMinWidth: CGFloat = 80
    static let mdTableCellMinWidthWide: CGFloat = 80
    static let mdTableMarginV: CGFloat = 11.2
    static let mdTableSeparatorWidth: CGFloat = 1
    static var mdTableSeparator: Color { borderSoft }
    static var mdTableSeparatorUI: UIColor {
        borderSoftUI
    }

    /// 标题字阶单点（与标题胶囊呼应：26/21/
    /// 18，H4 17、H5 13、H6 11 尾档保留）。
    static func mdFaceHeadingSize(level: Int)
        -> CGFloat {
        level <= 1 ? 26 : level == 2 ? 21
            : level == 3 ? 18 : level == 4 ? 17
            : level == 5 ? 13 : 11
    }

    // ── 面底/描边 ─────────────────────────
    // 面填充族单源（Bg/BgNested/CodeBg/MathBg/
    // CalloutBg/CalloutChipBg/TagBg/InlineCodeBg）：
    // 内容层玻璃默认终态（2026-12-30 加回裁定，
    // 去玻璃开关/预合成双轨退役），预览/编辑行/
    // 游程 CALayer/原子栅格/导出共引同令牌，
    // 导出不随任何开关分叉。
    /// 块面底：玻璃内容罩同值（浅白 0.84 /
    /// 深 202024 0.84，Web --glass-content-bg
    /// backdrop 支同值）。
    static var mdFaceBg: Color {
        dynA(0xFFFFFF, 0.84, 0x202024, 0.84)
    }
    static var mdFaceBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x202024)
                    .withAlphaComponent(0.84)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.84)
        }
    }
    /// 嵌套引用面底（面色递进一档：罩层
    /// 0.84 → 0.92）。
    static var mdFaceBgNested: Color {
        dynA(0xFFFFFF, 0.92, 0x202024, 0.92)
    }
    static var mdFaceBgNestedUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x202024)
                    .withAlphaComponent(0.92)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.92)
        }
    }
    /// 代码面底：玻璃面叠 fill-subtle 一档的
    /// 合成值（浅：白 0.84 ⊕ 黑 0.03 =
    /// F6F6F6/0.845；深：202024 0.84 ⊕ 白
    /// 0.04 = 2A2A2E/0.846），不再实灰。
    static var mdFaceCodeBg: Color {
        mdFaceCodeBg(surface: "subtle")
    }
    /// 代码底色档（blockLayout codeSurface）：
    /// subtle=现值，contrast 加深一档（不反色、
    /// 编辑字色 textMain 双深浅可读），tinted
    /// 强调淡染。Web --md-face-code-bg-* 同值。
    static func mdFaceCodeBg(
        surface: String
    ) -> Color {
        switch surface {
        case "contrast":
            return dynA(0xE4E4EA, 0.95,
                        0x101014, 0.92)
        case "tinted":
            return dynA(0x007AFF, 0.10,
                        0x0A84FF, 0.16)
        default:
            return dynA(0xF6F6F6, 0.845,
                        0x2A2A2E, 0.846)
        }
    }
    static var mdFaceCodeBgUI: UIColor {
        mdFaceCodeBgUI(surface: "subtle")
    }
    static func mdFaceCodeBgUI(
        surface: String
    ) -> UIColor {
        UIColor { tc in
            let dark = tc.userInterfaceStyle == .dark
            switch surface {
            case "contrast":
                return UIColor(rgb: dark ? 0x101014
                    : 0xE4E4EA).withAlphaComponent(
                        dark ? 0.92 : 0.95)
            case "tinted":
                return UIColor(rgb: dark ? 0x0A84FF
                    : 0x007AFF).withAlphaComponent(
                        dark ? 0.16 : 0.10)
            default:
                return UIColor(rgb: dark ? 0x2A2A2E
                    : 0xF6F6F6).withAlphaComponent(
                        dark ? 0.846 : 0.845)
            }
        }
    }
    /// 块公式极淡面底（玻璃罩半档 0.45，
    /// 用户裁定默认开）。
    static var mdFaceMathBg: Color {
        dynA(0xFFFFFF, 0.45, 0x202024, 0.45)
    }
    static var mdFaceMathBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x202024)
                    .withAlphaComponent(0.45)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.45)
        }
    }
    /// 块面描边：glass-content-border 同值
    /// （0.5px 消费；有面色差的 callout 淡色
    /// 面去描边、不消费本令牌）。
    static var mdFaceBorder: Color {
        dynA(0x000000, 0.16, 0xFFFFFF, 0.16)
    }
    static var mdFaceBorderUI: UIColor {
        glassBorderUI
    }
    /// 引用引号标色（accent 同族
    /// glassLabelAccent 值）。
    static var mdFaceQuoteMark: Color {
        glassLabelAccent
    }
    static var mdFaceQuoteMarkUI: UIColor {
        glassLabelAccentUI
    }

    /// Callout 淡色面（语义色 7–9% 浅 /
    /// 16–18% 深，与 Web --md-callout-*-bg
    /// 逐值同源；旧实色近似退役）。去描边
    /// 留淡色面，语义靠图标 chip + 标题。
    static func mdFaceCalloutBg(_ v: String)
        -> Color {
        mdFaceCalloutBg(v, tone: "soft")
    }
    /// Callout 色档（blockLayout calloutTone）：
    /// soft=现值淡色面，vivid 语义 alpha 加深
    /// 约 2.2 倍，neutral 中性面（语义靠图标
    /// chip+标题）。Web --md-callout-*-bg-vivid
    /// /-neutral-bg 同值。
    static func mdFaceCalloutBg(
        _ v: String, tone: String
    ) -> Color {
        if tone == "neutral" {
            return dynA(0x000000, 0.05,
                        0xFFFFFF, 0.07)
        }
        let vivid = tone == "vivid"
        switch v {
        case "tip":
            return dynA(0x34C759, vivid ? 0.20 : 0.09,
                        0x30D158, vivid ? 0.34 : 0.16)
        case "warning":
            return dynA(0xFF9500, vivid ? 0.20 : 0.09,
                        0xFF9F0A, vivid ? 0.34 : 0.16)
        case "important":
            return dynA(0xAF52DE, vivid ? 0.18 : 0.08,
                        0xBF5AF2, vivid ? 0.36 : 0.17)
        case "caution":
            return dynA(0xE0433A, vivid ? 0.16 : 0.07,
                        0xFF453A, vivid ? 0.34 : 0.16)
        default:
            return dynA(0x007AFF, vivid ? 0.16 : 0.07,
                        0x0A84FF, vivid ? 0.38 : 0.18)
        }
    }
    static func mdFaceCalloutBgUI(_ v: String)
        -> UIColor {
        mdFaceCalloutBgUI(v, tone: "soft")
    }
    static func mdFaceCalloutBgUI(
        _ v: String, tone: String
    ) -> UIColor {
        UIColor { tc in
            let dark = tc.userInterfaceStyle == .dark
            if tone == "neutral" {
                return UIColor(rgb: dark ? 0xFFFFFF
                    : 0x000000).withAlphaComponent(
                        dark ? 0.07 : 0.05)
            }
            let vivid = tone == "vivid"
            switch v {
            case "tip":
                return UIColor(rgb: dark ? 0x30D158
                    : 0x34C759).withAlphaComponent(
                        dark ? (vivid ? 0.34 : 0.16)
                            : (vivid ? 0.20 : 0.09))
            case "warning":
                return UIColor(rgb: dark ? 0xFF9F0A
                    : 0xFF9500).withAlphaComponent(
                        dark ? (vivid ? 0.34 : 0.16)
                            : (vivid ? 0.20 : 0.09))
            case "important":
                return UIColor(rgb: dark ? 0xBF5AF2
                    : 0xAF52DE).withAlphaComponent(
                        dark ? (vivid ? 0.36 : 0.17)
                            : (vivid ? 0.18 : 0.08))
            case "caution":
                return UIColor(rgb: dark ? 0xFF453A
                    : 0xE0433A).withAlphaComponent(
                        dark ? (vivid ? 0.34 : 0.16)
                            : (vivid ? 0.16 : 0.07))
            default:
                return UIColor(rgb: dark ? 0x0A84FF
                    : 0x007AFF).withAlphaComponent(
                        dark ? (vivid ? 0.38 : 0.18)
                            : (vivid ? 0.16 : 0.07))
            }
        }
    }

    // ── 行内面 ────────────────────────────
    /// 行内代码底：fill-subtle 同值、去描边
    /// （圆角 mdFaceInlineRadius，属性串面
    /// 无圆角通道、导出 CSS 兑现）。
    static var mdFaceInlineCodeBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.04)
                : UIColor(rgb: 0x000000)
                    .withAlphaComponent(0.03)
        }
    }
    /// fill-subtle UIColor 变体（与
    /// mdFaceInlineCodeBgUI 同值，表头底等
    /// 导出变量消费）。
    static var fillSubtleUI: UIColor {
        mdFaceInlineCodeBgUI
    }
    /// 高亮底：accent 黄同族柔和档（浅
    /// 30% / 深 35%，圆角
    /// mdFaceHighlightRadius）。
    static var mdFaceHighlight: Color {
        dynA(0xFFCC00, 0.30, 0xFFCC00, 0.35)
    }
    static var mdFaceHighlightUI: UIColor {
        UIColor { tc in
            UIColor(red: 1.0, green: 0.8, blue: 0,
                    alpha: tc.userInterfaceStyle
                        == .dark ? 0.35 : 0.30)
        }
    }
    /// 标签 chip 底：fill-accent-10 同值
    /// （字 glassLabelAccent、圆角 999 与
    /// 首页标签同构；属性串面底色兑现、圆角
    /// 归导出 CSS）。
    static var mdFaceTagBg: Color {
        dynA(0x007AFF, 0.10, 0x007AFF, 0.10)
    }
    static var mdFaceTagBgUI: UIColor {
        UIColor(red: 0, green: 122.0 / 255, blue: 1,
                alpha: 0.10)
    }
    /// 链接下划线色：linkBlue 淡档（线厚
    /// 0.08em 属性串无通道、淡色兑现）。
    static var mdFaceLinkUnderlineUI: UIColor {
        UIColor { tc in
            (tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x72B7FF)
                : UIColor(rgb: 0x005BBB))
                .withAlphaComponent(0.35)
        }
    }
}


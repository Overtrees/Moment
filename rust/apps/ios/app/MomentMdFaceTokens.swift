// MD 面令牌族（任务39，MD 样式融合 P0；
// 2026-12-29 波0 去玻璃面令牌 Raw/预合成
// 双轨入册后自 MomentMdFace.swift 拆出守
// SZ216 体量锁，纯搬移+双轨定义）：MD 预览/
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
    static var mdFaceCalloutChipBgRawUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x38383C)
                    .withAlphaComponent(0.18)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.10)
        }
    }
    static var mdFaceCalloutChipBgUI: UIColor {
        mdFaceTokenUI(mdFaceCalloutChipBgRawUI)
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
    /// 面令牌去玻璃预合成单点（波0 §13）：
    /// 开关关恒回 Raw 原值（现行逐字不变）；
    /// 开则按 α·F+(1−α)·根底 T.bg 预合成
    /// 不透明值（浅/深成对、α=1），预览/
    /// 编辑行/游程 CALayer/原子栅格共引同
    /// 令牌自动同账。Raw 族为产品终态单源，
    /// 导出面恒认 Raw 不随开关。自定义底色
    /// 色移/背景图实色盖照片单列视觉格登记
    /// 待判（环境注入底色登记波1），不混帧账。
    /// 面填充族入册：Bg/BgNested/CodeBg/
    /// MathBg/CalloutBg/CalloutChipBg/TagBg/
    /// InlineCodeBg；描边/高亮/链接下划线非
    /// 面填充，两态不变。
    static func mdFaceTokenUI(
        _ raw: UIColor) -> UIColor {
        guard ContentGlassGate.off else {
            return raw
        }
        return UIColor { tc in
            let f = raw.resolvedColor(with: tc)
            let b = bgUI.resolvedColor(with: tc)
            var fr: CGFloat = 0, fg: CGFloat = 0
            var fb: CGFloat = 0, fa: CGFloat = 1
            var br: CGFloat = 0, bgc: CGFloat = 0
            var bb: CGFloat = 0, ba: CGFloat = 1
            f.getRed(&fr, green: &fg, blue: &fb,
                     alpha: &fa)
            b.getRed(&br, green: &bgc, blue: &bb,
                     alpha: &ba)
            return UIColor(
                red: fa * fr + (1 - fa) * br,
                green: fa * fg + (1 - fa) * bgc,
                blue: fa * fb + (1 - fa) * bb,
                alpha: 1)
        }
    }
    static func mdFaceToken(
        _ raw: Color, _ rawUI: UIColor) -> Color {
        ContentGlassGate.off
            ? Color(mdFaceTokenUI(rawUI)) : raw
    }
    /// 块面底：玻璃内容罩同值（浅白 0.84 /
    /// 深 202024 0.84，Web --glass-content-bg
    /// backdrop 支同值）。
    static var mdFaceBgRaw: Color {
        dynA(0xFFFFFF, 0.84, 0x202024, 0.84)
    }
    static var mdFaceBg: Color {
        mdFaceToken(mdFaceBgRaw, mdFaceBgRawUI)
    }
    static var mdFaceBgRawUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x202024)
                    .withAlphaComponent(0.84)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.84)
        }
    }
    static var mdFaceBgUI: UIColor {
        mdFaceTokenUI(mdFaceBgRawUI)
    }
    /// 嵌套引用面底（面色递进一档：罩层
    /// 0.84 → 0.92）。
    static var mdFaceBgNestedRaw: Color {
        dynA(0xFFFFFF, 0.92, 0x202024, 0.92)
    }
    static var mdFaceBgNested: Color {
        mdFaceToken(mdFaceBgNestedRaw,
                    mdFaceBgNestedRawUI)
    }
    static var mdFaceBgNestedRawUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x202024)
                    .withAlphaComponent(0.92)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.92)
        }
    }
    static var mdFaceBgNestedUI: UIColor {
        mdFaceTokenUI(mdFaceBgNestedRawUI)
    }
    /// 代码面底：玻璃面叠 fill-subtle 一档的
    /// 合成值（浅：白 0.84 ⊕ 黑 0.03 =
    /// F6F6F6/0.845；深：202024 0.84 ⊕ 白
    /// 0.04 = 2A2A2E/0.846），不再实灰。
    static var mdFaceCodeBgRaw: Color {
        dynA(0xF6F6F6, 0.845, 0x2A2A2E, 0.846)
    }
    static var mdFaceCodeBg: Color {
        mdFaceToken(mdFaceCodeBgRaw,
                    mdFaceCodeBgRawUI)
    }
    static var mdFaceCodeBgRawUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x2A2A2E)
                    .withAlphaComponent(0.846)
                : UIColor(rgb: 0xF6F6F6)
                    .withAlphaComponent(0.845)
        }
    }
    static var mdFaceCodeBgUI: UIColor {
        mdFaceTokenUI(mdFaceCodeBgRawUI)
    }
    /// 块公式极淡面底（玻璃罩半档 0.45，
    /// 用户裁定默认开）。
    static var mdFaceMathBgRaw: Color {
        dynA(0xFFFFFF, 0.45, 0x202024, 0.45)
    }
    static var mdFaceMathBg: Color {
        mdFaceToken(mdFaceMathBgRaw,
                    mdFaceMathBgRawUI)
    }
    static var mdFaceMathBgRawUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x202024)
                    .withAlphaComponent(0.45)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.45)
        }
    }
    static var mdFaceMathBgUI: UIColor {
        mdFaceTokenUI(mdFaceMathBgRawUI)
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
        mdFaceToken(mdFaceCalloutBgRaw(v),
                    mdFaceCalloutBgRawUI(v))
    }
    static func mdFaceCalloutBgRaw(_ v: String)
        -> Color {
        switch v {
        case "tip":
            return dynA(0x34C759, 0.09, 0x30D158, 0.16)
        case "warning":
            return dynA(0xFF9500, 0.09, 0xFF9F0A, 0.16)
        case "important":
            return dynA(0xAF52DE, 0.08, 0xBF5AF2, 0.17)
        case "caution":
            return dynA(0xE0433A, 0.07, 0xFF453A, 0.16)
        default:
            return dynA(0x007AFF, 0.07, 0x0A84FF, 0.18)
        }
    }
    static func mdFaceCalloutBgUI(_ v: String)
        -> UIColor {
        mdFaceTokenUI(mdFaceCalloutBgRawUI(v))
    }
    static func mdFaceCalloutBgRawUI(_ v: String)
        -> UIColor {
        UIColor { tc in
            let dark = tc.userInterfaceStyle == .dark
            switch v {
            case "tip":
                return UIColor(rgb: dark ? 0x30D158
                    : 0x34C759).withAlphaComponent(
                        dark ? 0.16 : 0.09)
            case "warning":
                return UIColor(rgb: dark ? 0xFF9F0A
                    : 0xFF9500).withAlphaComponent(
                        dark ? 0.16 : 0.09)
            case "important":
                return UIColor(rgb: dark ? 0xBF5AF2
                    : 0xAF52DE).withAlphaComponent(
                        dark ? 0.17 : 0.08)
            case "caution":
                return UIColor(rgb: dark ? 0xFF453A
                    : 0xE0433A).withAlphaComponent(
                        dark ? 0.16 : 0.07)
            default:
                return UIColor(rgb: dark ? 0x0A84FF
                    : 0x007AFF).withAlphaComponent(
                        dark ? 0.18 : 0.07)
            }
        }
    }

    // ── 行内面 ────────────────────────────
    /// 行内代码底：fill-subtle 同值、去描边
    /// （圆角 mdFaceInlineRadius，属性串面
    /// 无圆角通道、导出 CSS 兑现）。
    static var mdFaceInlineCodeBgRawUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.04)
                : UIColor(rgb: 0x000000)
                    .withAlphaComponent(0.03)
        }
    }
    static var mdFaceInlineCodeBgUI: UIColor {
        mdFaceTokenUI(mdFaceInlineCodeBgRawUI)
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
    static var mdFaceTagBgRaw: Color {
        dynA(0x007AFF, 0.10, 0x007AFF, 0.10)
    }
    static var mdFaceTagBg: Color {
        mdFaceToken(mdFaceTagBgRaw,
                    mdFaceTagBgRawUI)
    }
    static var mdFaceTagBgRawUI: UIColor {
        UIColor(red: 0, green: 122.0 / 255, blue: 1,
                alpha: 0.10)
    }
    static var mdFaceTagBgUI: UIColor {
        mdFaceTokenUI(mdFaceTagBgRawUI)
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


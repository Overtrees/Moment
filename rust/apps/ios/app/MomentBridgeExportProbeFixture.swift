// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥导出探针·合成夹具（自 MomentBridge-
// ExportProbe.swift 按作用拆分迁出，纯搬移 +
// 可见性随跨文件 extension 放宽）：export_
// probe 的全部合成上下文构造单点——全块型短
// 夹具 / 长文档夹具 / 背景覆盖夹具（fix_pdf_
// bg_fullpage）与文件表条目构造。夹具正文不
// 出桥、不写库、不动用户数据（与本体同纪律）。
import Foundation
import UIKit

extension BridgeExportProbe {
    /// 背景覆盖夹具图（240×80 纯色 #1e6fff 强
    /// 蓝）：与页底色（浅 #dae3f0 / 深色根色）
    /// 大色差、面纱合成后仍可分——覆盖采样以
    /// 合成期望色对账（fix_pdf_bg_fullpage）。
    /// 可见性放宽至 internal：探针判读面以此图
    /// 做刺激自检（pdf_bgimg_stimulus，解码 +
    /// 尺寸 + 中心色，fix_pdf_bgimg_probe_
    /// caliber——初版 base64 在源码中被截断、
    /// IDAT 不完整致刺激恒坏、正对照全灭的教
    /// 训，自检红须与覆盖红分立命名）。
    static let bgPngDataURL =
        "data:image/png;base64,"
        + "iVBORw0KGgoAAAANSUhEUgAAAPAAAABQCAIA"
        + "AACoK28rAAAAsElEQVR42u3SQQ0AAAgDsSnB"
        + "Iv5f4GNpUgWXy+xBjUiAocHQYGgwNIYGQ4Oh"
        + "wdBgaAwNhgZDg6HB0BgaDA2GBkODoTE0GBoM"
        + "DYYGQ2NoMDQYGgwNhsbQYGgwNBgaDI2hwdBg"
        + "aDA0hgZDg6HB0GBoDA2GBkODocHQGBoMDYYG"
        + "Q4OhMTQYGgwNhgZDY2gwNBgaDA2GxtBgaDA0"
        + "GBoMjaHB0GBoMDQYGkODocHQYGgMDR0ej6EK"
        + "zXhBSBYAAAAASUVORK5CYII="
    // ── 合成夹具 ──

    static func entry(_ name: String,
                              _ mime: String)
        -> ExportFileEntry {
        ExportFileEntry(name: name, mime: mime,
                        size: 68, dataURL: pngDataURL)
    }

    static func block(
        _ node: [String: Any]) -> BlockState {
        BlockState(node: node)
    }

    /// 长文档夹具（2026-12-04 补面）：28 段长
    /// 段落（每段约 380 字）+ 中段引用与图片，
    /// 内容高度达短夹具数倍量级——首布局时长
    /// 与 data: 图解码撑高同被拉长，专覆盖尺
    /// 寸落定等待面（短夹具布局早落定、竞态不
    /// 显形）。尾块 checked todo「长篇尾标」作
    /// 尾部落盘标的（todo 文本可抽已由短面证）。
    /// 其余上下文字段借短夹具组装（同文件表 /
    /// 同模式 / 同底色），只换正文与标题。
    static func makeLongContext()
        -> ExportContext {
        let base = makeContext(avatar: nil)
        let para = String(repeating:
            "长篇压测段落，量测布局落定与纸面生成。",
            count: 20)
        var blocks: [BlockState] = [
            block(["type": "heading",
                   "attrs": ["level": 1],
                   "children": [["text": "长篇题"]]]),
        ]
        for i in 0..<28 {
            blocks.append(block(["type": "paragraph",
                "children": [["text": para]]]))
            if i == 13 {
                blocks.append(block(["type": "quote",
                    "children": [["text": "长篇引言"]]]))
                blocks.append(block(["type": "image",
                    "attrs": ["fileId": "probe-img"]]))
            }
        }
        blocks.append(block(["type": "todo",
            "attrs": ["checked": true],
            "children": [["text": "长篇尾标"]]]))
        blocks.append(block(["type": "link-card",
            "url": "https://example.com",
            "meta": ["title": "示例站",
                     "source": "example.com"]]))
        return ExportContext(
            title: "长篇探针", displayTitle: "长篇探针",
            subtitle: base.subtitle,
            avatarDataURL: nil,
            dark: base.dark, pageBgCSS: base.pageBgCSS,
            bgImageDataURL: nil,
            bgVeilCSS: base.bgVeilCSS, bgVeilAlpha: 0,
            columns: nil, blocks: blocks,
            files: base.files,
            fileNames: base.fileNames,
            missingFiles: [],
            langCode: base.langCode)
    }

    /// MD 双态夹具（audit_export_md_fidelity_
    /// 20261205）：双态 MD 内容的存储形态 =
    /// paragraph 块 + MD 源文本（forgeMd 实证形）
    /// ——主夹具全为 typed 块、MD 源段落覆盖恒
    /// 零（F1 漏检的量法根源），本夹具逐语法源
    /// 形各一、专守导出解析树面；末两块为带行
    /// 内标记的 typed quote/todo（守两臂 runs
    /// 改判）。其余上下文字段借短夹具组装。
    static func makeMdContext()
        -> ExportContext {
        let base = makeContext(avatar: nil)
        func para(_ text: String) -> BlockState {
            block(["type": "paragraph",
                   "children": [["text": text]]])
        }
        let blocks: [BlockState] = [
            para("# MD一级标题"),
            para("正文含**粗体**与*斜体*与`码`与"
                + "==高亮==与[链接](https://example.com)"
                + "与#标签一枚"),
            para("- [ ] MD未办事项\n- [x] MD已办事项"),
            para("> MD引用一行\n> 引用第二行"),
            para("```\nlet x = 1\n```"),
            para("> [!WARNING] 自定义注意标题\n"
                + "> 标注正文一行"),
            para("| 列甲 | 列乙 |\n| --- | ---: |\n"
                + "| 甲一 | 乙一 |"),
            para("---"),
            para("$$\n\\\\frac{1}{2}\n$$"),
            para("- 父项\n  - 子项"),
            para("正文带脚注[^1]\n\n[^1]: 脚注内容一则"),
            block(["type": "quote", "children": [
                ["text": "引言"],
                ["text": "粗引", "bold": true],
            ]]),
            block(["type": "todo", "children": [
                ["text": "办"],
                ["text": "粗事", "bold": true],
            ]]),
        ]
        return ExportContext(
            title: "MD探针", displayTitle: "MD探针",
            subtitle: base.subtitle,
            avatarDataURL: nil,
            dark: base.dark, pageBgCSS: base.pageBgCSS,
            bgImageDataURL: nil,
            bgVeilCSS: base.bgVeilCSS, bgVeilAlpha: 0,
            columns: nil, blocks: blocks,
            files: base.files,
            fileNames: base.fileNames,
            missingFiles: [],
            langCode: base.langCode)
    }

    /// 背景覆盖夹具（fix_pdf_bg_fullpage）：纯
    /// 色背景图 + 高内容（10 段长段落 + 中段图
    /// 片，纸面高 ≈ 4,000pt 量级、远超旧 fixed
    /// 层 792pt 帧高与两页堆叠高）——背景层覆
    /// 盖缺口在页底/右缘采样下无可藏。其余上下
    /// 文借短夹具组装（同文件表/同模式），面纱
    /// 色 = 根色、alpha 钉 0.35（合成期望可算）。
    static func makeBgTallContext()
        -> ExportContext {
        let base = makeContext(avatar: nil)
        let para = String(repeating:
            "背景压测段落，量测背景层全页覆盖。",
            count: 20)
        var blocks: [BlockState] = [
            block(["type": "heading",
                   "attrs": ["level": 1],
                   "children": [["text": "背景题"]]]),
        ]
        for i in 0..<10 {
            blocks.append(block(["type": "paragraph",
                "children": [["text": para]]]))
            if i == 4 {
                blocks.append(block(["type": "image",
                    "attrs": ["fileId": "probe-img"]]))
            }
        }
        blocks.append(block(["type": "todo",
            "attrs": ["checked": true],
            "children": [["text": "背景尾标"]]]))
        return ExportContext(
            title: "背景探针", displayTitle: "背景探针",
            subtitle: base.subtitle,
            avatarDataURL: nil,
            dark: base.dark, pageBgCSS: base.pageBgCSS,
            bgImageDataURL: bgPngDataURL,
            bgVeilCSS: base.bgVeilCSS,
            bgVeilAlpha: 0.35,
            columns: nil, blocks: blocks,
            files: base.files,
            fileNames: base.fileNames,
            missingFiles: [],
            langCode: base.langCode)
    }

    /// 短篇背景矩阵形态集（fix_pdf_bgcanvas）：
    /// 浅色默认 / 深色默认 / 自定义色 / 背景
    /// 图——用户实报三形态 + 深色对照同集，探
    /// 针接线与检查命名共用本单点。
    static let bgShortVariants = ["light", "dark",
                                  "custom", "image"]

    /// 短篇背景夹具（fix_pdf_bgcanvas）：短内容
    /// （一级题 + 一段 + 已办/未办，内容高 ≈
    /// 450pt 量级）+ 标准页框——页框高于内容时
    /// 背景只画到内容尾即用户实报的短篇半白原
    /// 形，页底带采样下无可藏。四形态同内容、
    /// 只变背景面：light/dark 取 T.bgUI 按模式
    /// 解析的根色（与生产落值同源）、custom 钉
    /// 与默认色/白色都大色差的 #cf6b4f、image
    /// 用覆盖夹具同图 + 面纱 0.35（合成期望同
    /// 式）。
    static func makeBgShortContext(
        _ variant: String) -> ExportContext {
        let base = makeContext(avatar: nil)
        let dark = variant == "dark"
        let traits = UITraitCollection(
            userInterfaceStyle: dark ? .dark : .light)
        let root = ExportContextBuilder.cssColor(
            T.bgUI.resolvedColor(with: traits))
        var pageBg = root
        if variant == "custom" {
            pageBg = "#cf6b4f"
        }
        let image = variant == "image"
        let blocks: [BlockState] = [
            block(["type": "heading",
                   "attrs": ["level": 1],
                   "children": [["text": "短篇题"]]]),
            block(["type": "paragraph", "children": [
                ["text": "短篇正文，量测短内容下"
                    + "背景绘画域须满页框。"]]]),
            block(["type": "todo",
                   "attrs": ["checked": true],
                   "children": [["text": "短篇已办"]]]),
            block(["type": "todo",
                   "children": [["text": "短篇未办"]]]),
        ]
        return ExportContext(
            title: "短篇探针", displayTitle: "短篇探针",
            subtitle: base.subtitle,
            avatarDataURL: nil,
            dark: dark, pageBgCSS: pageBg,
            bgImageDataURL: image ? bgPngDataURL : nil,
            bgVeilCSS: root,
            bgVeilAlpha: image ? 0.35 : 0,
            columns: nil, blocks: blocks,
            files: base.files,
            fileNames: base.fileNames,
            missingFiles: [],
            langCode: base.langCode)
    }

    /// 微篇夹具（fix_pdf_bgcanvas 合并面）：单段
    /// 正文——两微篇合并后总高仍低于页框下限，
    /// 合并尾段（末篇之后到页框底）成为可判读
    /// 的独立区域。pageBg nil = 浅色根色落值。
    static func makeBgTinyContext(
        pageBg: String?) -> ExportContext {
        let base = makeContext(avatar: nil)
        let root = ExportContextBuilder.cssColor(
            T.bgUI.resolvedColor(with: UITraitCollection(
                userInterfaceStyle: .light)))
        let blocks: [BlockState] = [
            block(["type": "paragraph", "children": [
                ["text": "微篇正文，量测合并尾部"
                    + "绘画域。"]]]),
        ]
        return ExportContext(
            title: "微篇探针", displayTitle: "微篇探针",
            subtitle: base.subtitle,
            avatarDataURL: nil,
            dark: false, pageBgCSS: pageBg ?? root,
            bgImageDataURL: nil, bgVeilCSS: root,
            bgVeilAlpha: 0,
            columns: nil, blocks: blocks,
            files: base.files,
            fileNames: base.fileNames,
            missingFiles: [],
            langCode: base.langCode)
    }

    /// 内容几何夹具（fix_pdf_content_inset_
    /// 20261204）：一级题 + 段落 + 代码块 + 已
    /// 办/未办——代码块（pre）的代码底色带是满
    /// 列宽绘画带，其左右缘即内容列左右缘（屏
    /// 面/打印面同理），作内容列几何的标记带；
    /// 浅色默认底（与生产落值同源）、无背景图。
    /// columns=true 时代码块入左栏（左栏带左缘
    /// 仍为 shell 内缩、带宽为栏宽），右栏放段
    /// 落与待办——双栏形态同趟判读。
    static func makeGeoContext(
        columns: Bool = false) -> ExportContext {
        let base = makeContext(avatar: nil)
        let head = block(["type": "heading",
                   "attrs": ["level": 1],
                   "children": [["text": "几何题"]]])
        let para = block(["type": "paragraph",
            "children": [["text": "几何正文，量测"
                + "内容列内缩与列宽。"]]])
        let code = block(["type": "codeBlock",
            "children": [["text": "几何标记带"]]])
        let todoA = block(["type": "todo",
            "attrs": ["checked": true],
            "children": [["text": "几何已办"]]])
        let todoB = block(["type": "todo",
            "children": [["text": "几何未办"]]])
        // 圆角占比锁夹具（fix_pdf_card_
        // corners_20261219）：图文卡 + 标注
        // 卡供 html_corner_radius 量测。
        let itc = block(["type": "imgTextCard",
            "attrs": ["fileId": "probe-img"],
            "text": "几何图文说明"])
        let callout = block(["type": "callout",
            "calloutType": "warning",
            "children": [["text": "几何标注正文"]]])
        let all = [head, para, code, todoA, todoB,
                   itc, callout]
        let lightBg = ExportContextBuilder.cssColor(
            T.bgUI.resolvedColor(
                with: UITraitCollection(
                    userInterfaceStyle: .light)))
        return ExportContext(
            title: "几何探针", displayTitle: "几何探针",
            subtitle: base.subtitle,
            avatarDataURL: nil,
            dark: false, pageBgCSS: lightBg,
            bgImageDataURL: nil,
            bgVeilCSS: base.bgVeilCSS, bgVeilAlpha: 0,
            columns: columns
                ? [[head, code], [para, todoA, todoB]]
                : nil,
            blocks: all,
            files: base.files,
            fileNames: base.fileNames,
            missingFiles: [],
            langCode: base.langCode)
    }

    /// 自绘几何负对照夹具（fix_export_geo_
    /// converge2）：与 makeGeoContext 同形去
    /// 代码块——直绘产物上不应出现满列宽代码
    /// 带，供 pdf_draw_geo_noband_control 判
    /// 量测器在自绘面不虚报（其余字段与几何
    /// 夹具逐值同源、仅 blocks 过滤一处）。
    static func makeDrawGeoControlContext()
        -> ExportContext {
        let g = makeGeoContext()
        return ExportContext(
            title: g.title,
            displayTitle: g.displayTitle,
            subtitle: g.subtitle,
            avatarDataURL: g.avatarDataURL,
            dark: g.dark, pageBgCSS: g.pageBgCSS,
            bgImageDataURL: g.bgImageDataURL,
            bgVeilCSS: g.bgVeilCSS,
            bgVeilAlpha: g.bgVeilAlpha,
            columns: nil,
            blocks: g.blocks.filter {
                $0.type != "codeBlock"
            },
            files: g.files,
            fileNames: g.fileNames,
            missingFiles: g.missingFiles,
            langCode: g.langCode)
    }

    /// 待办几何负对照夹具（fix_export_todo_
    /// inset_20261204）：与 makeGeoContext 同
    /// 形（题/段/代码带在位）但去两待办、带下
    /// 补一段同文段落——待办行量测器在此须报
    /// 无行（段落行首墨贴列左、无勾选签名），
    /// 证 pdf_todo_geo / pdf_draw_todo_geo 的
    /// 正对照非虚报。其余字段与几何夹具逐值
    /// 同源（makeDrawGeoControlContext 同式）。
    static func makeGeoNoTodoContext()
        -> ExportContext {
        let g = makeGeoContext()
        let para2 = block(["type": "paragraph",
            "children": [["text": "几何正文，量测"
                + "内容列内缩与列宽。"]]])
        return ExportContext(
            title: g.title,
            displayTitle: g.displayTitle,
            subtitle: g.subtitle,
            avatarDataURL: g.avatarDataURL,
            dark: g.dark, pageBgCSS: g.pageBgCSS,
            bgImageDataURL: g.bgImageDataURL,
            bgVeilCSS: g.bgVeilCSS,
            bgVeilAlpha: g.bgVeilAlpha,
            columns: nil,
            blocks: g.blocks.filter {
                $0.type != "todo"
            } + [para2],
            files: g.files,
            fileNames: g.fileNames,
            missingFiles: g.missingFiles,
            langCode: g.langCode)
    }

    /// 自绘小样夹具（plan_pdf_selfdraw 阶段一）：
    /// 最硬特征集切片——28px 一级题 / 富文本段
    /// （粗/斜/高亮/代码/链接/上下标）/ 嵌套引
    /// 用（runs 含加粗段 + 换行次行）/ 图文卡
    /// （figcaption 面）/ 已办未办 / 独立图片 /
    /// 12 段分页长文（末段尾标），背景图全页 +
    /// 面纱 0.35（合成期望与 bgImgRGB 同账）、
    /// 头像 nil 走恐龙兜底。期望片段集单点 =
    /// drawCensusFragments（探针普查同源）。
    static let drawTitleFull =
        "自绘小样标题甲乙丙丁戊己庚辛"
    static let drawTitleShown =
        "自绘小样标题甲乙丙丁…"
    static let drawSubtitle = "自绘副标二零二六"
    static var drawCensusFragments: [String] {
        var out = [drawTitleShown, drawSubtitle,
                   "自绘一级题", "自绘正文",
                   "自绘粗体", "自绘斜体", "自绘高亮",
                   "drawCode", "自绘链接", "自绘上标",
                   "自绘下标", "自绘引言首段",
                   "自绘引言加粗", "自绘引言尾段",
                   "自绘引言次行", "自绘图文说明",
                   "自绘已办", "自绘未办",
                   "自绘标注正文", "列甲", "格甲",
                   "自绘MD提示", "自绘MD项一",
                   "自绘单行提示"]
        for i in 1...12 {
            out.append(String(format: "自绘段%02d", i))
        }
        out.append("自绘尾标")
        return out
    }

    static func makeDrawSliceContext()
        -> ExportContext {
        let base = makeContext(avatar: nil)
        let files: [String: ExportFileEntry] = [
            "probe-img": ExportFileEntry(
                name: "图.png", mime: "image/png",
                size: 68, dataURL: bgPngDataURL),
        ]
        var blocks: [BlockState] = [
            block(["type": "heading",
                   "attrs": ["level": 1],
                   "children": [["text": "自绘一级题"]]]),
            block(["type": "paragraph", "children": [
                ["text": "自绘正文"],
                ["text": "自绘粗体", "bold": true],
                ["text": "与"],
                ["text": "自绘斜体", "italic": true],
                ["text": "与"],
                ["text": "自绘高亮",
                 "highlight": true],
                ["text": "与"],
                ["text": "drawCode", "code": true],
                ["text": "与"],
                ["type": "link",
                 "attrs": ["url":
                    "https://example.com"],
                 "children": [["text": "自绘链接"]]],
                ["text": "及"],
                ["text": "自绘上标", "sup": true],
                ["text": "与"],
                ["text": "自绘下标", "sub": true],
            ]]),
            block(["type": "quote", "children": [
                ["text": "自绘引言首段"],
                ["text": "自绘引言加粗", "bold": true],
                ["text": "自绘引言尾段\n自绘引言次行"],
            ]]),
            block(["type": "imgTextCard",
                   "attrs": ["fileId": "probe-img"],
                   "text": "自绘图文说明"]),
            block(["type": "todo",
                   "attrs": ["checked": true],
                   "children": [["text": "自绘已办"]]]),
            block(["type": "todo",
                   "children": [["text": "自绘未办"]]]),
            // 线 AE2：typed 标注（chip 像素锁）+
            // MD 源段（表格/标注/列表树绘制锁）+
            // 单行 MD 标注（单行图标在位锁）。
            block(["type": "callout",
                   "calloutType": "warning",
                   "children": [["text": "自绘标注正文"]]]),
            block(["type": "paragraph", "children": [
                ["text": "| 列甲 | 列乙 |\n| --- | --- |\n| 格甲 | 格乙 |\n\n> [!NOTE]\n> 自绘MD提示\n\n- 自绘MD项一\n- 自绘MD项二"],
            ]]),
            block(["type": "paragraph", "children": [
                ["text": "> [!TIP]\n> 自绘单行提示"],
            ]]),
            block(["type": "image",
                   "attrs": ["fileId": "probe-img"]]),
        ]
        let filler = String(repeating:
            "分页压测填充文本，量测真分页与跨页背景一致。",
            count: 6)
        for i in 1...12 {
            var t = String(format: "自绘段%02d ", i)
                + filler
            if i == 12 { t += "自绘尾标" }
            blocks.append(block([
                "type": "paragraph",
                "children": [["text": t]]]))
        }
        return ExportContext(
            title: drawTitleFull,
            displayTitle: drawTitleFull,
            subtitle: drawSubtitle,
            avatarDataURL: nil,
            dark: false, pageBgCSS: "#dae3f0",
            bgImageDataURL: bgPngDataURL,
            bgVeilCSS: "#ffffff",
            bgVeilAlpha: 0.35,
            columns: nil, blocks: blocks,
            files: files,
            fileNames: base.fileNames,
            missingFiles: [],
            langCode: base.langCode)
    }

    static func makeContext(
        avatar: String?) -> ExportContext {
        let files: [String: ExportFileEntry] = [
            "probe-img": entry("图.png", "image/png"),
            "probe-att": entry("报告.pdf", "application/pdf"),
            "probe-vid": entry("片.mp4", "video/mp4"),
        ]
        let blocks: [BlockState] = [
            block(["type": "heading",
                   "attrs": ["level": 1],
                   "children": [["text": "一级题"]]]),
            block(["type": "heading",
                   "attrs": ["level": 3],
                   "children": [["text": "三级题"]]]),
            // 标记段与公式段分块（线 Y 定因）：
            // 同段含 $x^2$ 时双态门（isMdSource=
            // mdClassify 非 none）整段走 MD 解析
            // 树、typed 标记键无通道被吞——编辑
            // 页同门同行为，夹具混段属构造漂移。
            // 分块后标记段锁 runs 行内渲染、公式
            // 段锁 MD 树公式面，两路各锁其行为。
            block(["type": "paragraph", "children": [
                ["text": "粗", "bold": true],
                ["text": "斜", "italic": true],
                ["text": "删", "strikethrough": true],
                ["text": "码", "code": true],
                ["text": "高亮", "highlight": true],
                ["text": "x"],
                ["text": "2", "sup": true],
                ["text": "下", "sub": true],
            ]]),
            block(["type": "paragraph", "children": [
                ["text": "公式 $x^2$ 在此"],
            ]]),
            block(["type": "paragraph", "children": [
                ["text": "$$\n\\frac{1}{2}\n$$"],
            ]]),
            block(["type": "todo",
                   "attrs": ["checked": true],
                   "children": [["text": "已办"]]]),
            block(["type": "todo",
                   "children": [["text": "未办"]]]),
            block(["type": "quote",
                   "children": [["text": "引言"]]]),
            block(["type": "callout",
                   "calloutType": "warning",
                   "children": [["text": "小心"]]]),
            block(["type": "codeBlock",
                   "children": [["text": "含 ``` 围栏"]]]),
            block(["type": "bulleted-list", "children": [
                ["type": "list-item", "children": [
                    ["text": "父项"],
                    ["type": "bulleted-list", "children": [
                        ["type": "list-item",
                         "children": [["text": "子项"]]],
                    ]],
                ]],
            ]]),
            block(["type": "numbered-list",
                   "attrs": ["start": 3],
                   "children": [
                       ["type": "list-item",
                        "children": [["text": "甲项"]]],
                       ["type": "list-item",
                        "children": [["text": "乙项"]]],
                   ]]),
            block(["type": "divider"]),
            block(["type": "image",
                   "attrs": ["fileId": "probe-img"]]),
            block(["type": "image",
                   "attrs": ["url": "https://example.com/a.png"]]),
            block(["type": "gallery",
                   "attrs": ["items": [
                       ["fileId": "probe-img"],
                       ["url": "https://example.com/b.png"],
                   ]]]),
            block(["type": "imgTextCard",
                   "attrs": ["fileId": "probe-img"],
                   "text": "图文说明"]),
            block(["type": "imageTextRow",
                   "attrs": ["url": "https://example.com/c.png"],
                   "text": ""]),
            block(["type": "musicCard",
                   "url": "https://music.example.com/s/1",
                   "meta": ["title": "歌名",
                            "subtitle": "歌手",
                            "source": "示例音乐",
                            "cover": "https://example.com/cov.png"]]),
            // 未解析音乐卡（种子形，2026-12-09 裁
            // 定）：loading + meta 缺席 → 导出骨
            // 架、URL 不充标题（探针
            // html_music_skeleton 判读）。
            block(["type": "musicCard",
                   "url": "https://163cn.tv/7ceoWN8",
                   "status": "loading"]),
            block(["type": "link-card",
                   "url": "https://example.com",
                   "meta": ["title": "示例站",
                            "source": "example.com"]]),
            block(["type": "attachment",
                   "attrs": ["fileId": "probe-att",
                             "name": "报告.pdf"]]),
            block(["type": "video",
                   "url": "https://example.com/v.mp4"]),
            block(["type": "video",
                   "attrs": ["fileId": "probe-vid"]]),
            block(["type": "embedCard",
                   "children": [["text": "嵌入文本"]]]),
        ]
        let traits = UITraitCollection(
            userInterfaceStyle: ExportContextBuilder
                .currentDark ? .dark : .light)
        return ExportContext(
            title: "探针标题",
            displayTitle: "探针标题",
            subtitle: "刚刚 · 42 字",
            avatarDataURL: avatar,
            dark: ExportContextBuilder.currentDark,
            pageBgCSS: ExportContextBuilder.cssColor(
                T.bgUI.resolvedColor(with: traits)),
            bgImageDataURL: nil,
            bgVeilCSS: ExportContextBuilder.cssColor(
                T.bgUI.resolvedColor(with: traits)),
            bgVeilAlpha: 0,
            columns: nil,
            blocks: blocks,
            files: files,
            fileNames: ["probe-att": "报告.pdf"],
            missingFiles: [],
            langCode: LangStore.shared.code)
    }
}

extension BridgeExportProbe {
    // ── 正文标记段（否定断言面收口）──
    // 自 MomentBridgeExportProbe.swift 按作
    // 用迁出（体量锁分工，audit_export_md_
    // fidelity_20261205）：导出文档恒内联
    // ExportTheme.css 于 <head>，类名选择器
    // 在样式表段恒在位——「某标记不出现」类
    // 否定断言若对整文档取面永假（0.9.105 装
    // 机实测两红定性）。否定面收口至 <body
    // 起的正文标记段，判据意图不变。
    // 导出文档恒内联 ExportTheme.css 于 <head>，
    // 类名选择器在样式表段恒在位——「某标记不
    // 出现」类否定断言若对整文档取面永假（0.9.105
    // 装机实测 html_chrome_avatar_custom /
    // html_columns 两红定性）。否定面收口至
    // 判据意图（兜底头像/双栏容器在标记中缺失）
    // 不变。
    static func bodyMarkup(
        _ doc: String) -> String {
        guard let r = doc.range(of: "<body")
        else { return doc }
        return String(doc[r.lowerBound...])
    }

    // ── meta 落位判据 ──
    // 胶囊开标签与 meta 之间只许标题元素（</h1>
    // > 在位、无 </div> 闭合胶囊）——胶囊外兄
    // 弟行形态在 meta 前必有胶囊的 </div>，据此
    // 判别；meta 另须在更多钮之前（坞内序）。
    static func metaInsidePill(
        _ doc: String) -> Bool {
        let body = bodyMarkup(doc)
        guard let pill = body.range(
                of: "moment-export-title-pill"),
              let meta = body.range(
                of: "moment-export-meta"),
              let more = body.range(
                of: "moment-export-more")
        else { return false }
        let seg = body[pill.upperBound..<meta.lowerBound]
        return seg.contains("</h1>")
            && !seg.contains("</div>")
            && meta.lowerBound < more.lowerBound
    }

    /// MD 双态面判读（audit_export_md_
    /// fidelity_20261205）：MD 源段落须经解
    /// 析树渲染入 HTML（源符号不入正文）、
    /// MD 格式保源码形态（格式既定口径）、
    /// typed quote/todo 两臂行内标记保真。
    /// 夹具见 makeMdContext；调用点在探针
    /// run() 的 MD 面之后（体量锁分工迁出）。
    static func mdChecks(
        ck: (String, Bool) -> Void) {
        let mdCtx = makeMdContext()
        let mdBody = bodyMarkup(
            ExportHtml.document(ctx: mdCtx))
        let mdMd = ExportMarkdown.document(
            ctx: mdCtx)
        ck("html_md_heading",
           mdBody.contains("<h1>MD一级标题</h1>")
               && !mdBody.contains("# MD一级标题"))
        ck("html_md_inline",
           mdBody.contains("<b>粗体</b>")
               && mdBody.contains("<code>码</code>")
               && mdBody.contains("moment-highlight"))
        ck("html_md_tag",
           mdBody.contains(
               "<span class=\"mn-tag\">#标签一枚</span>"))
        ck("html_md_task",
           mdBody.contains("md-checkbox")
               && mdBody.contains("MD已办事项")
               && !mdBody.contains("- [ ]")
               && ExportTheme.css.contains(
                   ".md-checkbox::before{")
               && ExportTheme.css.contains(
                   "var(--check-border);border-radius:50%")
               && !ExportTheme.css.contains(
                   "width:.95em"))
        ck("html_md_quote",
           mdBody.contains("<blockquote>")
               && mdBody.contains("MD引用一行")
               && !mdBody.contains("&gt; MD引用"))
        ck("html_md_code",
           mdBody.contains("<pre><code>")
               && mdBody.contains("let x = 1")
               && !mdBody.contains("```"))
        ck("html_md_callout",
           mdBody.contains("note-callout")
               && mdBody.contains("自定义注意标题")
               && mdBody.contains("callout-icon"))
        ck("html_md_table",
           mdBody.contains("md-table")
               && mdBody.contains("甲一"))
        ck("html_md_divider",
           mdBody.contains("note-divider"))
        ck("html_md_math_display",
           mdBody.contains("math-display")
               || mdBody.contains("math-source"))
        ck("html_md_list_nested",
           mdBody.contains("父项")
               && mdBody.contains("子项"))
        ck("html_md_footnote",
           mdBody.contains("md-footnotes")
               && mdBody.contains("脚注内容一则")
               && !mdBody.contains("[^1]:"))
        ck("html_quote_marks",
           mdBody.contains(
               "<blockquote>引言<b>粗引</b></blockquote>"))
        ck("html_todo_marks",
           mdBody.contains("办<b>粗事</b>"))
        ck("md_md_source_form",
           mdMd.contains("# MD一级标题")
               && mdMd.contains("- [ ] MD未办事项")
               && mdMd.contains("#标签一枚"))
    }

    /// MD 大文件面（线 AO）：6×约 3MB 合成图
    /// 经真导出链（卡/图块/画廊/原子混排）——
    /// 行为锁：任意行 ≤200、BOM 在位、体积
    /// 引导判定真、资产包相对引用且行长有界、
    /// 导出耗时上限。回读等价由 core 断言锁
    /// （ao_large_mixed_line_bound_and_bom），
    /// 本面锁 iOS 真链同行为。
    static func largeChecks(
        ck: (String, Bool, String) -> Void) {
        let ctx = makeLargeContext()
        let t0 = Date()
        let md = ExportMarkdown.document(ctx: ctx)
        let ms = Int(Date().timeIntervalSince(t0) * 1000)
        let maxLine = md.split(separator: "\n")
            .map(\.count).max() ?? 0
        ck("md_large_made", md.utf8.count > 20_000_000,
           "bytes=\(md.utf8.count)")
        ck("md_large_line_bound", maxLine <= 200,
           "maxLine=\(maxLine)")
        ck("md_large_bom",
           md.utf8.starts(with: [0xEF, 0xBB, 0xBF]),
<<<<<<< HEAD
           "head=\(Array(md.utf8.prefix(3)))")
=======
           "bom=\(md.utf8.starts(with: [0xEF, 0xBB, 0xBF]))")
>>>>>>> origin/main
        ck("md_large_elapsed", ms < 30_000, "ms=\(ms)")
        // 体积引导：FFI 估算单源对大夹具判真。
        let docs: [[[String: Any]]] = [
            ctx.blocks.map { $0.flushedNode() }]
        let sizes: [String: Int] = Dictionary(
            uniqueKeysWithValues: ctx.files.map {
                ($0.key, $0.value.size) })
        let docJson = (try? JSONSerialization.data(
            withJSONObject: docs)).flatMap {
            String(data: $0, encoding: .utf8) } ?? ""
        let sizesJson = (try? JSONSerialization.data(
            withJSONObject: sizes)).flatMap {
            String(data: $0, encoding: .utf8) } ?? ""
        let est = mdSingleFileEstimateJson(
            docJson: docJson, sizesJson: sizesJson)
        ck("md_large_recommend",
           est.contains("\"recommendBundle\":true"),
           "est=\(est.prefix(80))")
        let bundle = ExportMarkdown.assetBundle(ctx: ctx)
        let bMaxLine = bundle?.markdown
            .split(separator: "\n").map(\.count).max() ?? 0
        ck("md_large_bundle",
           bundle != nil && bundle!.assets.count == 6
               && !bundle!.markdown.contains("data:image")
               && bMaxLine <= 200,
           "assets=\(bundle?.assets.count ?? -1) maxLine=\(bMaxLine)")
        imageOptionChecks(ck: ck)
    }

    /// 图片压缩面（线 AS）：真 JPEG 夹具（系统
    /// 编码的渐变+噪声图）经真导出链——行为
    /// 锁：关时逐字节等价、体积优先 WebP 更
    /// 小且行长有界、高保真尺寸等价、资产包
    /// .webp 扩展名、HTML 默认（PDF 出口同面）
    /// 恒原图。
    static func imageOptionChecks(
        ck: (String, Bool, String) -> Void) {
        let size = CGSize(width: 1200, height: 800)
        let img = UIGraphicsImageRenderer(size: size)
            .image { rc in
                for y in stride(from: 0, to: 800, by: 8) {
                    let c = UIColor(
                        red: CGFloat(y) / 800,
                        green: 0.45,
                        blue: 1 - CGFloat(y) / 800,
                        alpha: 1)
                    c.setFill()
                    rc.fill(CGRect(
                        x: 0, y: CGFloat(y),
                        width: 1200, height: 8))
                }
                var seed: UInt64 = 42
                for _ in 0..<4000 {
                    seed = seed &* 6364136223846793005
                        &+ 1442695040888963407
                    let x = CGFloat(seed % 1200)
                    let y = CGFloat((seed >> 20) % 800)
                    UIColor(white: CGFloat(seed % 100)
                        / 100, alpha: 0.5).setFill()
                    rc.fill(CGRect(x: x, y: y,
                                   width: 3, height: 3))
                }
            }
        guard let jpeg = img.jpegData(
            compressionQuality: 0.98) else {
            ck("img_opt_fixture", false, "jpeg nil")
            return
        }
        let dataURL = "data:image/jpeg;base64,"
            + jpeg.base64EncodedString()
        let entry = ExportFileEntry(
            name: "照片.jpg", mime: "image/jpeg",
            size: jpeg.count, dataURL: dataURL)
        var ctx = makeLargeContext()
        ctx = ExportContext(
            title: ctx.title, displayTitle: ctx.displayTitle,
            subtitle: ctx.subtitle,
            avatarDataURL: ctx.avatarDataURL,
            dark: ctx.dark, pageBgCSS: ctx.pageBgCSS,
            bgImageDataURL: nil, bgVeilCSS: ctx.bgVeilCSS,
            bgVeilAlpha: 0, columns: nil,
            blocks: [block(["type": "image",
                            "attrs": ["fileId": "photo-0"]])],
            files: ["photo-0": entry],
            fileNames: [:], missingFiles: [],
            langCode: ctx.langCode)
        let off = ExportMarkdown.document(ctx: ctx)
        let offExplicit = ExportMarkdown.document(
            ctx: ctx,
            optionsJSON: "{\"tier\":\"off\",\"format\":\"jpeg\"}")
        ck("img_opt_off_identical", off == offExplicit
            && off.contains(jpeg.base64EncodedString()
                .prefix(64)),
           "bytes=\(off.utf8.count)")
        let compact = ExportMarkdown.document(
            ctx: ctx,
            optionsJSON: "{\"tier\":\"compact\",\"format\":\"webp\"}")
        let cMax = compact.split(separator: "\n")
            .map(\.count).max() ?? 0
        ck("img_opt_compact_webp",
           compact.utf8.count < off.utf8.count
               && compact.contains("data:image/webp")
               && cMax <= 200,
           "off=\(off.utf8.count) compact=\(compact.utf8.count) maxLine=\(cMax)")
        let highURL = exportImageDataUrl(
            dataUrl: dataURL,
            optionsJson: "{\"tier\":\"high\",\"format\":\"jpeg\"}")
        let highData = Data(base64Encoded: String(
            highURL.dropFirst(
                "data:image/jpeg;base64,".count)))
        let highImg = highData.flatMap { UIImage(data: $0) }
        // 高保真行为锁：像素尺寸与源等价（不缩
        // 放；认 cgImage 像素面，UIImage.size 随
        // scale 元数据漂移不作判据）、体积不涨
        // （重编码不更小保留原图，PSNR 锁在
        // core 测试面）。
        let srcImg = UIImage(data: jpeg)
        let dimsEq = highImg?.cgImage?.width
            == srcImg?.cgImage?.width
            && highImg?.cgImage?.height
                == srcImg?.cgImage?.height
        ck("img_opt_high_dims",
           dimsEq
               && (highData?.count ?? Int.max) <= jpeg.count,
           "dims=\(String(describing: highImg?.size)) bytes=\(highData?.count ?? -1)/\(jpeg.count)")
        let bundle = ExportMarkdown.assetBundle(
            ctx: ctx,
            optionsJSON: "{\"tier\":\"compact\",\"format\":\"webp\"}")
        ck("img_opt_bundle_webp",
           bundle?.assets.first?.path.hasSuffix(".webp")
               == true,
           "path=\(bundle?.assets.first?.path ?? "-")")
        // PDF 出口同面（ExportHtml.document 缺省
        // 关）：恒原图保真；HTML 分享面传选项才压。
        let pdfFace = ExportHtml.document(ctx: ctx)
        let htmlFace = ExportHtml.document(
            ctx: ctx,
            imageOptionsJSON: "{\"tier\":\"compact\",\"format\":\"webp\"}")
        ck("img_opt_pdf_fidelity",
           pdfFace.contains(jpeg.base64EncodedString()
                .prefix(64))
               && !pdfFace.contains("data:image/webp")
               && htmlFace.contains("data:image/webp"),
           "pdfBytes=\(pdfFace.utf8.count)")
    }

    /// 大文件夹具：6 张约 3MB 合成 JPEG 字节
    /// （确定性图案填充，导出链只搬运字节），
    /// 卡/图块/画廊/原子混排各引用一路。
    static func makeLargeContext() -> ExportContext {
        var files: [String: ExportFileEntry] = [:]
        for i in 0..<6 {
            var data = Data([0xFF, 0xD8, 0xFF, 0xE0])
            let chunk = Data(repeating: UInt8(0x41 + i),
                             count: 65_536)
            while data.count < 3_000_000 {
                data.append(chunk)
            }
            data.append(Data([0xFF, 0xD9]))
            files["large-\(i)"] = ExportFileEntry(
                name: "大图\(i).jpg", mime: "image/jpeg",
                size: data.count,
                dataURL: "data:image/jpeg;base64,"
                    + data.base64EncodedString())
        }
        let blocks: [BlockState] = [
            block(["type": "heading",
                   "attrs": ["level": 1],
                   "children": [["text": "大文件题"]]]),
            block(["type": "imgTextCard",
                   "attrs": ["fileId": "large-0"],
                   "text": "卡一说明"]),
            block(["type": "imgTextCard",
                   "attrs": ["fileId": "large-1"],
                   "text": "卡二说明"]),
            block(["type": "image",
                   "attrs": ["fileId": "large-2"]]),
            block(["type": "gallery",
                   "attrs": ["items": [
                       ["fileId": "large-3"],
                       ["fileId": "large-4"],
                   ]]]),
            block(["type": "paragraph", "children": [
                ["text": "混排 "],
                ["type": "image",
                 "attrs": ["fileId": "large-5"]],
                ["text": " 尾"],
            ]]),
        ]
        let traits = UITraitCollection(
            userInterfaceStyle: ExportContextBuilder
                .currentDark ? .dark : .light)
        return ExportContext(
            title: "大文件篇",
            displayTitle: "大文件篇",
            subtitle: "刚刚 · 42 字",
            avatarDataURL: nil,
            dark: ExportContextBuilder.currentDark,
            pageBgCSS: ExportContextBuilder.cssColor(
                T.bgUI.resolvedColor(with: traits)),
            bgImageDataURL: nil,
            bgVeilCSS: ExportContextBuilder.cssColor(
                T.bgUI.resolvedColor(with: traits)),
            bgVeilAlpha: 0,
            columns: nil,
            blocks: blocks,
            files: files,
            fileNames: [:],
            missingFiles: [],
            langCode: LangStore.shared.code)
    }
}
#endif

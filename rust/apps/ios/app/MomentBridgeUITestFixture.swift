// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 夹具形态、场景定义与夹具模板 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

/// 夹具形态（U4a 目录化）：title = 单空段（标
/// 题景）；blocks = 全块型矩阵 + 填充段（块矩
/// 阵/斜杠景，填充保内容可滚）；tall = 多段高
/// 内容（紧凑坞景，保 scrollY 可越 30）。
enum UITestFixtureKind {
    case title, blocks, tall, media
    /// 图片页入口夹具（fix_image_tap_regression）：
    /// 图块（fid 形 + URL 形）+ 图文卡，与 .media
    /// 分开——.media 的 gallery 首位决定首页封面
    /// 派生，五景共用、不容入口景改动其块序。
    case mediaOpen
    /// 卡编辑铬层夹具（线 BU2 合并原 gallery
    /// 单卡景）：.mediaOpen 块集 + gallery 卡
    /// 一枚，card_edit_chrome_lifecycle 遍历
    /// 集含 gallery 面（格网面半径同心回读）；
    /// 与 .mediaOpen 分开——共用五景的封面派
    /// 生顺位不容本景块序改动。
    case chromeCards
    /// 图区点按矩阵夹具（fix_image_area_tap_
    /// matrix，EDT-65）：六面 × 空/成图/失败三
    /// 态的块集（失败 = 从未落库的 fid、loader
    /// 恒失败；加载态为时序态、由结构锁覆盖、
    /// 不入夹具）。与 .mediaOpen 分开——矩阵景
    /// 逐块设卡编辑态、块集与块序自有口径。
    case tapMatrix
    /// MD 公式渲染链夹具（fix_math_render_
    /// chain，EDT-21 呈现面兑现）：行内单式 /
    /// 混排行内 / 块级式 / 非公式 MD / 纯文本
    /// 五段 + 填充——对照段定「非聚焦块行内公
    /// 式是否渲染」，三路（Done/回车/斜杠）定
    /// 编辑→预览迁移与公式终态。无附件（公式
    /// 图为进程内快照、不落附件库）。
    case math
    /// 大图集篇（EDT-67，fix_img_skeleton_
    /// audit）：12 张 2048×1536 纯色图分布在
    /// 图块/图文卡/画廊/图文行全图面——整集
    /// 解码成本约 151MB 构造性溢出共享解码
    /// 缓存 96MB 上限，会话驻留层（在席篇整
    /// 集保证）是唯一能全集直达的机制，本篇
    /// 即其判读台。
    case mediaBig
    /// 种子占位文覆盖篇（feat_seed_placeholder_
    /// coverage）：38 个空段落作斜杠新建的消耗
    /// 池——每语言轮 7 段（图文卡/图文行/高亮/
    /// 加粗/链接/callout 负覆盖/列表负覆盖），
    /// 五轮共 35 段、余 3 段备荒；空段即用户新
    /// 建时的真实起点形态，无预置正文可污染
    /// 写入值判读。
    case seedBank
    /// 跨行选择夹具（fix_editor_crossline_
    /// selection）：一段长正文（恒折行 ≥6 行）
    /// + 一段短段落——选区门分工与跨行选区保
    /// 持的判读台；短段供焦点迁移负对照（焦点
    /// 离开后长段选区门须回关）。正文为夹具内
    /// 置模板、永不经中继。
    case longtext
    /// 跨空段选择夹具（fix_selection_cross_
    /// empty_20261205）：长段 A — 空段 — 段 C —
    /// 空段 — 空段 — 段 D 的块序：单空段居中、
    /// 连续两空段、焦点落空段本身三形态一台覆
    /// 盖；文本全内置模板、永不经中继。
    case selGap
    /// 列表面标签派生夹具（fix_hashtag_list_
    /// surface_20261204 + fix_hashtag_full-
    /// chain_20261204，线 BU2 合并）：整段单
    /// 标签 run 分段三变体（# 独立 run 居首
    /// 块标题位 / 标签中途分段 / 首 run 空
    /// 串）+ 普通形态跨段重复值（去重保
    /// 序）+ 一条待办含 #（负对照：派生口
    /// 径只扫段落、待办标签不入卡面——与
    /// Web summarize 同口径）。预期派生集
    /// = [独行, 远方, 空首]（文档序、恰满
    /// 上限 3）。
    case tags
}

/// 场景定义（目录条目）：名、夹具形态、证据分
/// 级、步表构造。begin() 只查目录，不再逐景硬
/// 编码（U4a 泛化，代 S1 单景特判）。
struct UITestScenarioDef {
    let name: String
    let fixture: UITestFixtureKind
    let grades: [String: Any]
    let steps: () -> [UITestStep]
}

/// 夹具模板（App 内建、桥参数不传正文）：块节
/// 点构造与 Library.create() 同式（id 前缀 +
/// type/children/attrs 键集）；未知类型块用虚
/// 构 type 验降级呈现与再保存保真（EDT-17）。
enum UITestFixtureTemplate {

    /// 媒体夹具（EDT-60/61）附件 id 与纯色：场
    /// 景以 1x1 平均色（imgToneHex）判图身份，
    /// 三色互不混淆；字节由驱动 setup 经
    /// Library.putAttachment 正式写面落库。
    static let mediaFids = ["att-uitest-ga",
                            "att-uitest-gb",
                            "att-uitest-gc"]
    static let mediaColors: [(Int, Int, Int)] = [
        (255, 0, 0), (0, 255, 0), (0, 0, 255),
    ]
    static let mediaTones = ["ff0000", "00ff00",
                             "0000ff"]

    /// 大图集篇图源（EDT-67）：12 fid、12 色
    /// 互异（tone 逐 fid 可判）；图面 2048×
    /// 1536 → 块桶解码成本 12.6MB/张、整集
    /// 约 151MB > 共享缓存 96MB 上限（构造
    /// 溢出量）；字节由驱动 setup 落库。
    static let bigFids: [String] =
        (0..<12).map { "att-uitest-b\($0)" }
    static let bigColors: [(Int, Int, Int)] = [
        (255, 0, 0), (0, 255, 0), (0, 0, 255),
        (255, 255, 0), (255, 0, 255),
        (0, 255, 255), (255, 128, 0),
        (128, 0, 255), (0, 128, 255),
        (128, 255, 0), (255, 0, 128),
        (0, 255, 128),
    ]
    static var bigTones: [String] {
        bigColors.map {
            String(format: "%02x%02x%02x",
                   $0.0, $0.1, $0.2)
        }
    }

    /// 取色身份容差（fix_scenario_adjudicate）：
    /// imgToneHex 以 1x1 上下文重采样整图，解码/
    /// 色彩转换管线对纯色面有实测 ≤2/通道的舍入
    /// （0.9.89 真机 ff0000→fd0100、0000ff→
    /// 0001fd）；逐值相等把舍入误判为串色。身份
    /// 判读改逐通道 ±8 容差带：夹具色板（media-
    /// Colors/bigColors）最小通道距 ≥127，带宽
    /// 远小于色距、绝不跨色命中；Web 封面探针
    /// 逐通道 ≤4 先例同向（彼为单像素直读、本面
    /// 为整图重采样，故带放宽一档）。解析失败
    /// （空串/nil）恒不命中。
    static func toneMatches(_ actual: String?,
                            _ expected: String) -> Bool {
        guard let actual,
              let a = toneRGB(actual),
              let e = toneRGB(expected)
        else { return false }
        return abs(a.0 - e.0) <= 8
            && abs(a.1 - e.1) <= 8
            && abs(a.2 - e.2) <= 8
    }

    private static func toneRGB(
        _ hex: String) -> (Int, Int, Int)? {
        guard hex.count == 6,
              let v = Int(hex, radix: 16)
        else { return nil }
        return ((v >> 16) & 0xff, (v >> 8) & 0xff,
                v & 0xff)
    }
    static func bigPNG(_ r: Int, _ g: Int,
                       _ b: Int) -> Data? {
        let size = CGSize(width: 2048,
                          height: 1536)
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        let img = UIGraphicsImageRenderer(
            size: size, format: fmt).image { _ in
            UIColor(red: CGFloat(r) / 255,
                    green: CGFloat(g) / 255,
                    blue: CGFloat(b) / 255,
                    alpha: 1).setFill()
            UIRectFill(CGRect(origin: .zero,
                              size: size))
        }
        return img.pngData()
    }

    /// 纯色 PNG 夹具图（默认 8x8 足够 tone 判
    /// 读；背景景 bg_apply_instant 传显式尺寸
    /// ——填充三态由宽高比决定，须真尺寸）。
    static func solidPNG(_ r: Int, _ g: Int,
                         _ b: Int,
                         width: Int = 8,
                         height: Int = 8) -> Data? {
        let size = CGSize(width: width,
                          height: height)
        let img = UIGraphicsImageRenderer(
            size: size).image { _ in
            UIColor(red: CGFloat(r) / 255,
                    green: CGFloat(g) / 255,
                    blue: CGFloat(b) / 255,
                    alpha: 1).setFill()
            UIRectFill(CGRect(origin: .zero,
                              size: size))
        }
        return img.pngData()
    }

    private static func nid() -> String {
        "b-" + UUID().uuidString.prefix(8)
            .lowercased()
    }

    private static func node(
        _ type: String, text: String? = nil,
        attrs: [String: Any]? = nil,
        children: [[String: Any]]? = nil
    ) -> [String: Any] {
        var n: [String: Any] = [
            "id": nid(), "type": type,
        ]
        if let children {
            n["children"] = children
        } else if let text {
            n["children"] = [["text": text]]
        } else {
            n["children"] = [[String: Any]]()
        }
        if let attrs { n["attrs"] = attrs }
        return n
    }

    /// 返回 (块集, 类型→首块 id, 顶层类型序）。
    static func build(
        _ kind: UITestFixtureKind
    ) -> (blocks: [BlockState],
          byType: [String: String],
          types: [String])? {
        let nodes: [[String: Any]]
        switch kind {
        case .title:
            return nil
        case .blocks:
            let item = { (t: String) in
                node("list-item", text: t)
            }
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("heading", text: "自检标题",
                     attrs: ["level": 1]),
                node("todo", text: "自检待办",
                     attrs: ["checked": false]),
                node("quote", text: "自检引用"),
                node("callout", text: "自检提示",
                     attrs: ["calloutType": "note"]),
                node("codeBlock", text: "let a = 1"),
                node("divider"),
                node("bulleted-list",
                     children: [item("自检项一"),
                                item("自检项二")]),
                node("numbered-list",
                     attrs: ["start": 1],
                     children: [item("自检序一"),
                                item("自检序二")]),
                node("futureWidget",
                     text: "自检未知块正文"),
                node("paragraph", text: "自检段落乙"),
            ] + (1...10).map {
                node("paragraph",
                     text: "自检填充 \($0)")
            }
        case .tags:
            // 线 BU2 合并：整段单标签 run 分段
            // 三变体（原 .tagOnly 夹具）并入本
            // 夹具，home_card_tags 一景三面同
            // 值守两形态（首块标题位变体居首）。
            nodes = [
                node("paragraph",
                     children: [["text": "#"],
                                ["text": "独行"]]),
                node("paragraph",
                     text: "周末去爬山 #独行 好天气"),
                node("todo",
                     text: "待办里的 #待办标签 不入卡面",
                     attrs: ["checked": false]),
                node("paragraph",
                     children: [["text": "#远"],
                                ["text": "方"]]),
                node("paragraph",
                     children: [["text": ""],
                                ["text": "#空首"]]),
                node("paragraph", text: "正文一段"),
            ]
        case .tall:
            nodes = [node("paragraph",
                          text: "自检段落甲")]
                + (1...14).map {
                    node("paragraph",
                         text: "自检填充 \($0)")
                }
        case .media:
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("gallery",
                     attrs: ["items": mediaFids.map {
                         ["fileId": $0]
                     }]),
                node("paragraph", text: "自检段落乙"),
            ]
        case .mediaOpen:
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("image",
                     attrs: ["fileId": mediaFids[0]]),
                node("image",
                     attrs: ["url":
                        "https://example.com/uitest.png"]),
                node("imgTextCard", text: "自检图文",
                     attrs: ["fileId": mediaFids[1]]),
                node("paragraph", text: "自检段落乙"),
            ]
        case .chromeCards:
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("image",
                     attrs: ["fileId": mediaFids[0]]),
                node("image",
                     attrs: ["url":
                        "https://example.com/uitest.png"]),
                node("imgTextCard", text: "自检图文",
                     attrs: ["fileId": mediaFids[1]]),
                node("gallery",
                     attrs: ["items": mediaFids.map {
                         ["fileId": $0]
                     }]),
                node("paragraph", text: "自检段落乙"),
            ]
        case .tapMatrix:
            // 附件单图：node 顶层 image=true +
            // attrs 单 fid（CardFace.derive 单图
            // 判别口径、与产线导入形态同构）。
            var tmAtt = node("attachment",
                             attrs: ["fileId":
                                mediaFids[0]])
            tmAtt["image"] = true
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("image",
                     attrs: ["fileId": mediaFids[0]]),
                node("image"),
                node("image",
                     attrs: ["fileId":
                        "att-uitest-missing"]),
                node("gallery",
                     attrs: ["items":
                        mediaFids.prefix(2).map {
                            ["fileId": $0]
                        }]),
                node("gallery",
                     attrs: ["items":
                        [[String: Any]]()]),
                node("imgTextCard", text: "自检图文卡",
                     attrs: ["fileId": mediaFids[1]]),
                node("imgTextCard", text: "自检图文卡空"),
                node("imgTextCard", text: "自检图文卡坏",
                     attrs: ["fileId":
                        "att-uitest-missing"]),
                node("imageTextRow", text: "自检图文行",
                     attrs: ["fileId": mediaFids[2]]),
                node("imageTextRow",
                     text: "自检图文行空"),
                node("imageTextRow",
                     text: "自检图文行坏",
                     attrs: ["fileId":
                        "att-uitest-missing"]),
                tmAtt,
                node("paragraph", text: "自检段落乙"),
            ]
        case .math:
            // 五段对照 + 填充：$q$ 单式（Done 路
            // 标的、tex 与斜杠占位 $x$ 错开保记
            // 行新鲜度）、混排行内（回车路）、块
            // 级式（对照：块级 store 路）、
            // 非公式 MD（预览分支对照）、纯文本
            // （source 分支对照 + 斜杠路标的）。
            nodes = [
                node("paragraph", text: "$q$"),
                node("paragraph",
                     text: "自检混排 前文 $E=mc^2$ 后文"),
                node("paragraph",
                     text: "$$\n\\frac{a}{b}\n$$"),
                node("paragraph",
                     text: "**自检粗体** 与 ==自检高亮=="),
                node("paragraph", text: "自检普通段落"),
            ] + (1...3).map {
                node("paragraph",
                     text: "自检填充 \($0)")
            }
        case .mediaBig:
            nodes = [
                node("paragraph", text: "自检段落甲"),
                node("image",
                     attrs: ["fileId": bigFids[0]]),
                node("image",
                     attrs: ["fileId": bigFids[1]]),
                node("imgTextCard", text: "自检图文甲",
                     attrs: ["fileId": bigFids[2]]),
                node("gallery",
                     attrs: ["items":
                        bigFids[3...6].map {
                            ["fileId": $0]
                        }]),
                node("image",
                     attrs: ["fileId": bigFids[7]]),
                node("imageTextRow",
                     text: "自检图文行",
                     attrs: ["fileId": bigFids[8]]),
                node("imgTextCard", text: "自检图文乙",
                     attrs: ["fileId": bigFids[9]]),
                node("gallery",
                     attrs: ["items":
                        bigFids[10...11].map {
                            ["fileId": $0]
                        }]),
                node("paragraph", text: "自检段落乙"),
            ]
        case .seedBank:
            nodes = (1...38).map { _ in
                node("paragraph", text: "")
            }
        case .longtext:
            // 长段恒折行多行（判读台前提，场景步
            // 以行盒实测复核 ≥3 行、不成立如实
            // 失败）：同一句意四遍连写、无换行
            // 字面，折行纯由承载宽度决定。
            let sentence = "正文区的文本选择应当能够"
                + "自由跨越视觉行边界，从第一行连续"
                + "扩展到任意后续行而不被行界截断。"
            nodes = [
                node("paragraph",
                     text: sentence + sentence
                         + sentence + sentence),
                node("paragraph", text: "自检段落乙"),
            ]
        case .selGap:
            // 块序即判读序：A（多行长段）— E1
            // （空段）— C — E2（空段）— E3（空
            // 段）— D。空段以 text:"" 落段——与
            // .seedBank 同形态、即用户新建空段
            // 的真实落盘形。
            let sA = "跨越空段的选择不应当在空白段落"
                + "处断住，从本段拖出的选区要能连续"
                + "覆盖空段并抵达后续段落。"
            nodes = [
                node("paragraph", text: sA + sA),
                node("paragraph", text: ""),
                node("paragraph",
                     text: "自检段落丙居于空段之后，"
                         + "用于验证选区跨越空段后在"
                         + "后续段落内的落点与复制内容。"),
                node("paragraph", text: ""),
                node("paragraph", text: ""),
                node("paragraph",
                     text: "自检段落丁居于连续空段之后。"),
            ]
        }
        let blocks = nodes.map { BlockState(node: $0) }
        var byType: [String: String] = [:]
        for b in blocks where byType[b.type] == nil {
            byType[b.type] = b.id
        }
        return (blocks, byType, blocks.map { $0.type })
    }
}

#endif

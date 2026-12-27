// MomentEditorModelSlashCmds.swift：斜杠命令表（SlashCmd + SlashCmds）
// 上帝文件第二轮·豁免清零件、纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，EditorModel 核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit

// ── 斜杠命令表（重构 C1 规格单源：act/oid/ty/文案
// 键/快捷键/分组/kw/py/命令族/源码构造数据全在 core
// SLASH_SPECS 一份表，Web 直消费、原生经 FFI
// slashSpecsJson 派生本表；旧双端逐项移植表退役。
// 图标名为平台呈现（SF Symbol），按 act 在本文件映
// 射，不入规格。标题/副标题存语言包键、呈现经
// Lang.t 解析（I4 批换键口径不变）） ──
struct SlashCmd {
    var act: String
    var oid: String
    /// 原版 type（过滤 haystack 一员，Web render.rs
    /// SLASH_CMDS.ty 逐项对表）。
    var ty: String
    var icon: String
    /// 标题/副标题存键（titleLangKey/subLangKey），
    /// title/sub 计算属性即解析面——rows 过滤/排序/
    /// 面板渲染等全部消费方零感知、随语言即时重演
    /// 算。字段名避与 PermKind.titleKey 同名（深检
    /// D4 按同名声明溯源、同名存储属性会遮蔽之）。
    var titleLangKey: String
    var subLangKey: String
    var title: String { Lang.t(titleLangKey) }
    var sub: String { subLangKey.isEmpty ? "" : Lang.t(subLangKey) }
    var shortcut: String
    var group: Int  // 0 基础、1 媒体
    var kw: String
    var py: String
    /// 命令族（core 规格 kind：md/inline/link/card/
    /// media，数据分类非执行路由）。
    var kind: String
    /// 源码构造数据（core 规格 sourceShape/Prefix/
    /// Suffix/seedKey，骨架规范形态）。
    var sourceShape: String
    var sourcePrefix: String
    var sourceSuffix: String
    var seedKey: String

    /// 斜杠行图标相对字号（标题梯度派生单点）：标题三
    /// 项共用同一 textformat.size 字形，此前与全表同号
    /// 渲染、三档无别。按编辑器标题字号梯度成比例——
    /// Marks.headingPointSize(level) / 26（梯度顶即 H1
    /// 本值）：H1 恒 1（与其余行同大）、H2 = 21/26、
    /// H3 = 18/26，单调递减且相邻差 ≥ 2.5pt（以行标准
    /// 字号 20–24 计），肉眼可辨。其余命令恒 1。消费
    /// 面（slashRow）只乘此值、不写档位数字。
    var iconScale: CGFloat {
        switch act {
        case "heading1":
            return Marks.headingPointSize(level: 1) / 26
        case "heading2":
            return Marks.headingPointSize(level: 2) / 26
        case "heading3":
            return Marks.headingPointSize(level: 3) / 26
        default: return 1
        }
    }
}

enum SlashCmds {
    /// core 规格行（FFI slashSpecsJson 解码形，字段
    /// 与 core SlashSpec 逐一对应）。
    private struct SpecRow: Decodable {
        var act: String
        var oid: String
        var ty: String
        var titleKey: String
        var subKey: String
        var shortcut: String
        var group: Int
        var kw: String
        var py: String
        var kind: String
        var sourceShape: String
        var sourcePrefix: String
        var sourceSuffix: String
        var seedKey: String
    }

    /// SF Symbol 图标映射（平台呈现，act → Icons 单
    /// 源名）；未知 act 回落 paragraph 图形（规格新增
    /// 项漏映射时面板不空行，门禁计数锁会先红）。
    static func iconName(_ act: String) -> String {
        switch act {
        case "heading1", "heading2", "heading3":
            return Icons.textformatSize
        case "paragraph": return Icons.textAlignleft
        case "quote": return Icons.quoteOpening
        case "todo": return Icons.checklist
        case "divider": return Icons.minus
        case "bold": return Icons.bold
        case "italic": return Icons.italic
        case "highlight": return Icons.highlighter
        case "hashtag": return Icons.number
        case "codeBlock", "code":
            return Icons.chevronLeftForwardslashChevronRight
        case "bulletList": return Icons.listBullet
        case "numberList": return Icons.listNumber
        case "callout": return Icons.exclamationmarkBubble
        case "link": return Icons.link
        case "strikethrough": return Icons.strikethrough
        case "formula": return Icons.function
        case "mathBlock": return Icons.sum
        case "table": return Icons.tablecells
        case "imgTextCard": return Icons.docRichtext
        case "imageTextRow": return Icons.rectangleSplit2x1
        case "musicCard": return Icons.musicNote
        case "image": return Icons.photo
        case "gallery": return Icons.photoOnRectangleAngled
        default: return Icons.textAlignleft
        }
    }

    /// 规格表派生单点：FFI JSON 解码失败回空表并记
    /// Diag（决策记行：面板为空的断点可读，不静默）。
    static let all: [SlashCmd] = {
        let json = slashSpecsJson()
        guard let data = json.data(using: .utf8),
              let rows = try? JSONDecoder().decode(
                [SpecRow].self, from: data),
              !rows.isEmpty
        else {
            DiagLog.shared.log(.warn,
                "EDIT slash specs decode failed src=editor-slash")
            return []
        }
        DiagLog.shared.log(.trace,
            "EDIT slash specs loaded \(rows.count)")
        return rows.map { r in
            SlashCmd(
                act: r.act, oid: r.oid, ty: r.ty,
                icon: iconName(r.act),
                titleLangKey: r.titleKey,
                subLangKey: r.subKey,
                shortcut: r.shortcut, group: r.group,
                kw: r.kw, py: r.py, kind: r.kind,
                sourceShape: r.sourceShape,
                sourcePrefix: r.sourcePrefix,
                sourceSuffix: r.sourceSuffix,
                seedKey: r.seedKey)
        }
    }()

    /// 按 act 查规格行（执行层骨架/标记/种子键单
    /// 源读面，波次 2 斜杠双轨收口）：forgeMd 与
    /// 行内套用读 sourcePrefix/sourceSuffix/seedKey，
    /// 不再手写第二份字面量。未知 act 回 nil，消费
    /// 方走既有兜底。
    static func spec(_ act: String) -> SlashCmd? {
        all.first { $0.act == act }
    }

    /// 面板行构成（过滤/分组/最近规则单源在 core
    /// slash_spec::slash_rows，低风险消融下沉）：面
    /// 板渲染、首帧估高、键盘导航三方共用同一序列
    /// ——组头行 + 命令行（cidx = 命令行序，选中态
    /// 按此索引）。本层只承接本地化标题表、最近存
    /// 储读、标题 collation 稳定排序（Foundation
    /// compare zh-Hans-CN，collation 留端侧；prefix
    /// 降序优先）与行形映射。解码失败回空表并记
    /// Diag（决策记行：面板为空的断点可读）。
    enum Row {
        case head(String)
        case cmd(SlashCmd, recent: Bool, cidx: Int)
    }

    private struct RowsPayload: Decodable {
        var grouped: Bool
        var rows: [RowItem]
    }

    private struct RowItem: Decodable {
        var head: String?
        var act: String?
        var recent: Bool?
        var prefix: Bool?
    }

    static func rows(_ q: String) -> [Row] {
        let titles = all.map { [$0.title, $0.sub] }
        let recentIds = UserDefaults.standard
            .stringArray(forKey: "slashRecentOids") ?? []
        guard let titlesData = try? JSONEncoder()
                .encode(titles),
              let titlesJson = String(
                data: titlesData, encoding: .utf8),
              let recentData = try? JSONEncoder()
                .encode(recentIds),
              let recentJson = String(
                data: recentData, encoding: .utf8),
              let payloadData = slashRowsJson(
                rawQuery: q,
                recentOidsJson: recentJson,
                titlesJson: titlesJson).data(using: .utf8),
              let payload = try? JSONDecoder().decode(
                RowsPayload.self, from: payloadData)
        else {
            DiagLog.shared.log(.warn,
                "EDIT slash rows decode failed src=editor-slash")
            return []
        }
        var items = payload.rows
        if !payload.grouped {
            // 查询命中稳定排序：prefix 降序、再标题
            // collation（与原复合键 sort 逐项等价）。
            items = items.sorted { a, b in
                let pa = (a.prefix ?? false) ? 0 : 1
                let pb = (b.prefix ?? false) ? 0 : 1
                if pa != pb { return pa < pb }
                let ta = a.act.flatMap { spec($0)?.title }
                    ?? ""
                let tb = b.act.flatMap { spec($0)?.title }
                    ?? ""
                return ta.compare(
                    tb,
                    locale: Locale(
                        identifier: "zh-Hans-CN"))
                    == .orderedAscending
            }
        }
        var out: [Row] = []
        var cidx = 0
        for item in items {
            if let key = item.head {
                out.append(.head(Lang.t(key)))
            } else if let act = item.act,
                      let cmd = spec(act) {
                out.append(.cmd(
                    cmd, recent: item.recent ?? false,
                    cidx: cidx))
                cidx += 1
            }
        }
        return out
    }

    /// 行序中的命令列（键盘导航/回车执行按 slashSel
    /// 索引此列）。
    static func rowCommands(_ q: String) -> [SlashCmd] {
        rows(q).compactMap { r in
            if case .cmd(let c, _, _) = r { return c }
            return nil
        }
    }

    /// 最近使用登记适配（规则单源在 core
    /// slash_spec::slash_recent_record）：存储读写
    /// 留本层，未知 act（FFI 回 null）不写存储。
    static func recordRecent(_ act: String) {
        let ids = UserDefaults.standard
            .stringArray(forKey: "slashRecentOids") ?? []
        guard let idsData = try? JSONEncoder()
                .encode(ids),
              let idsJson = String(
                data: idsData, encoding: .utf8),
              let outData = slashRecentRecordJson(
                idsJson: idsJson, act: act)
                .data(using: .utf8),
              let out = try? JSONDecoder().decode(
                [String].self, from: outData)
        else { return }
        UserDefaults.standard.set(
            out, forKey: "slashRecentOids")
    }
}

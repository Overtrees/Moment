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
    var sub: String { Lang.t(subLangKey) }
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
    /// Marks.headingPointSize(level) / 28（梯度顶即 H1
    /// 本值）：H1 恒 1（与其余行同大）、H2 = 23/28、
    /// H3 = 20/28，单调递减且相邻差 ≥ 2.5pt（以行标准
    /// 字号 20–24 计），肉眼可辨。其余命令恒 1。消费
    /// 面（slashRow）只乘此值、不写档位数字。
    var iconScale: CGFloat {
        switch act {
        case "heading1":
            return Marks.headingPointSize(level: 1) / 28
        case "heading2":
            return Marks.headingPointSize(level: 2) / 28
        case "heading3":
            return Marks.headingPointSize(level: 3) / 28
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
                "EDIT slash specs decode failed")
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

    /// 面板行单源（Web render.rs SlashPanel 的 rows
    /// 构成）：面板渲染、首帧估高、键盘导航三方共用
    /// 同一序列——组头行 + 命令行（cidx = 命令行序，
    /// 选中态按此索引）。空查询 = 最近（置顶）+ 基
    /// 础/媒体两组（组内剔除最近）；有查询 = 命中重
    /// 排（Web 口径）：hay = title+sub+kw+ty+py 小
    /// 写 contains；前缀命中（title+kw 或 py 前缀）
    /// 优先、余按标题 localeCompare zh-Hans-CN。
    enum Row {
        case head(String)
        case cmd(SlashCmd, recent: Bool, cidx: Int)
    }

    static func normQuery(_ q: String) -> String {
        q.trimmingCharacters(in: .whitespaces).lowercased()
    }

    static func rows(_ q: String) -> [Row] {
        let query = normQuery(q)
        var out: [Row] = []
        var cidx = 0
        if query.isEmpty {
            let recents = recents()
            let recentActs = Set(recents.map(\.act))
            if !recents.isEmpty {
                out.append(.head(Lang.t("slash.recent")))
                for c in recents {
                    out.append(.cmd(c, recent: true,
                                    cidx: cidx))
                    cidx += 1
                }
            }
            for (g, key) in [(0, "slash.group_basic"),
                             (1, "slash.group_media")] {
                let items = all.filter {
                    $0.group == g
                        && !recentActs.contains($0.act)
                }
                if items.isEmpty { continue }
                out.append(.head(Lang.t(key)))
                for c in items {
                    out.append(.cmd(c, recent: false,
                                    cidx: cidx))
                    cidx += 1
                }
            }
            return out
        }
        var hits = all.filter { c in
            (c.title + " " + c.sub + " " + c.kw + " "
                + c.ty + " " + c.py)
                .lowercased().contains(query)
        }
        hits.sort { a, b in
            func starts(_ c: SlashCmd) -> Int {
                ((c.title + " " + c.kw).lowercased()
                    .hasPrefix(query)
                    || c.py.hasPrefix(query)) ? 0 : 1
            }
            let sa = starts(a), sb = starts(b)
            if sa != sb { return sa < sb }
            return a.title.compare(
                b.title,
                locale: Locale(identifier: "zh-Hans-CN"))
                == .orderedAscending
        }
        for c in hits {
            out.append(.cmd(c, recent: false, cidx: cidx))
            cidx += 1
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

    /// 命中切分（Web slash_hl_parts 逐字移植）：首
    /// 个大小写不敏感命中切 pre/mid/post；q 须已规
    /// 范化（小写）；文本字符的小写形须恰为单字符
    /// 且与 q 对应字符全等。无命中 mid = nil。
    static func hlParts(_ text: String, _ q: String)
        -> (pre: String, mid: String?, post: String) {
        let miss = (text, nil as String?, "")
        if q.isEmpty || text.isEmpty { return miss }
        let t = Array(text)
        let p = Array(q)
        if p.isEmpty || p.count > t.count { return miss }
        outer: for i in 0...(t.count - p.count) {
            for (j, qc) in p.enumerated() {
                let low = String(t[i + j]).lowercased()
                if low.count != 1
                    || low.first != qc {
                    continue outer
                }
            }
            return (String(t[..<i]),
                    String(t[i..<(i + p.count)]),
                    String(t[(i + p.count)...]))
        }
        return miss
    }

    static func recents() -> [SlashCmd] {
        let ids = UserDefaults.standard
            .stringArray(forKey: "slashRecentOids") ?? []
        return ids.compactMap { oid in
            all.first { $0.oid == oid }
        }
    }

    static func recordRecent(_ act: String) {
        guard let cmd = all.first(where: { $0.act == act })
        else { return }
        var ids = UserDefaults.standard
            .stringArray(forKey: "slashRecentOids") ?? []
        ids.removeAll { $0 == cmd.oid }
        ids.insert(cmd.oid, at: 0)
        UserDefaults.standard.set(Array(ids.prefix(6)),
                                  forKey: "slashRecentOids")
    }
}

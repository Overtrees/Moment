// ── 首页派生（MemoItem 封面/摘要/相对时间/标签）（上帝文件第二轮拆分 自 MomentHome.swift 迁出，
// 纯搬移零行为变更；访问级变更与只移证明见本线交付报告） ──
import Foundation
import SwiftUI
import UIKit

extension MemoItem {
    func coverFileId(names: [String: String],
                     types: [String: String])
        -> String? { cover(names: names, types: types).0 }
    func coverURL(names: [String: String],
                  types: [String: String])
        -> String? { cover(names: names, types: types).1 }
    /// 封面（fileId, url）一次探针取齐：卡片同帧
    /// 需要两者时走此口，避免 coverFileId/coverURL
    /// 各跑一趟全树递归探针。
    func coverPair(names: [String: String],
                   types: [String: String])
        -> (String?, String?) {
        cover(names: names, types: types)
    }

    /// 节点序封面探针（fix_persist_premutation_
    /// leak 形态收口）：探针本体只吃节点序——实
    /// 例面喂活块 node、落盘面（账本对账 / row-
    /// sync 呈报）喂落盘节点序，两面同算法、逐
    /// 值同口径。
    static func coverPair(
        nodes: [[String: Any]],
        names: [String: String],
        types: [String: String])
        -> (String?, String?) {
        func probe(_ nodes: [[String: Any]])
            -> (String?, String?)? {
            for n in nodes {
                let ty = n["type"] as? String ?? ""
                let attrs = n["attrs"] as? [String: Any] ?? [:]
                // URL 口径与 Web cover_in_node 单
                // 口径对齐（AUD-A-01）：image 的
                // URL 过 core safeImageUrl 白名单、不
                // 过视为无命中继续下探；imgText-
                // Card/imageTextRow 只取 fileId
                // （Web 无 URL 路，此前同支回退
                // 会派生 Web 不派生的封面）。
                switch ty {
                case "image":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty { return (f, nil) }
                    let u = safeImageUrl(url:
                        (attrs["url"] as? String)
                            ?? (attrs["src"] as? String)
                            ?? "")
                    if !u.isEmpty { return (nil, u) }
                case "imgTextCard", "imageTextRow":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty { return (f, nil) }
                case "gallery":
                    let items = attrs["items"]
                        as? [[String: Any]] ?? []
                    for it in items {
                        if let f = it["fileId"] as? String,
                           !f.isEmpty { return (f, nil) }
                        let u = safeImageUrl(url:
                            it["url"] as? String ?? "")
                        if !u.isEmpty { return (nil, u) }
                    }
                case "attachment":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty {
                        if attrs["image"] as? Bool ?? false {
                            return (f, nil)
                        }
                        // 清单判图（二轮小差 10）：
                        // 经「添加附件」选入的照片
                        // image 标志为假——名 = 清单
                        // 名优先、节点名兜底（Web
                        // cover_in_node 同序），判图
                        // 走 attIsImage（清单 MIME 优
                        // 先、名扩展兜底）才认封面。
                        let name = names[f]
                            ?? (attrs["name"] as? String)
                            ?? ""
                        if attIsImage(
                            name: name, mimeType: types[f]) {
                            return (f, nil)
                        }
                    }
                default:
                    break
                }
                if let kids = n["children"] as? [[String: Any]],
                   let hit = probe(kids) {
                    return hit
                }
            }
            return nil
        }
        return probe(nodes) ?? (nil, nil)
    }

    private func cover(names: [String: String],
                       types: [String: String])
        -> (String?, String?) {
        Self.coverPair(nodes: blocks.map { $0.node },
                       names: names, types: types)
    }

    func hasCover(names: [String: String],
                  types: [String: String]) -> Bool {
        let c = cover(names: names, types: types)
        return c.0 != nil || c.1 != nil
    }

    /// 归组日期：createdAt 优先（Web 口径），解析失败回退
    /// updatedAt——按更新时间归组会让老备忘一编辑就跳组。
    var bucketDate: Date {
        Clock.parseISO(createdAt) ?? updatedDate
    }

    /// 全部段落块各自的首个文本段（Web summarize 的
    /// 取材口径：遍历全部 paragraph、各取首个子节点
    /// 文本、trim 非空才计入）。此前只取首块——首段
    /// 为空/纯标签时摘要与标签整体丢失（线 3 审计）。
    var paraFirstTexts: [String] {
        var out: [String] = []
        for b in blocks where b.type == "paragraph" {
            let kids = b.node["children"] as? [[String: Any]]
                ?? []
            // 取材口径（Web summarize_uncached 逐
            // 字）：只看首个子节点的 text——缺失即
            // 空、该段不计；不向后找有 text 的子节
            // 点、不下钻 link 子节点（二轮小差 7
            // 取材细差，此前两点均与 Web 分叉）。
            let text = kids.first?["text"] as? String ?? ""
            let trimmed = text.trimmingCharacters(
                in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { out.append(trimmed) }
        }
        return out
    }

    var firstParaText: String {
        paraFirstTexts.first ?? ""
    }

    /// 段落行内纯文本（标签扫描取材面）：全部段落
    /// 块各自的行内文本子节点 text 顺序拼接。run
    /// 分段是标记切分的存储形态、非内容边界——
    /// 斜杠选区加 #（insertRun 独立成 run）、加标
    /// 切分、跨端/导入文档都可令一段正文落为多
    /// run（如「#」与标签文分属两 run、标签中途
    /// 被 run 边界截断）；只取首子会令整段单标
    /// 签在分段形态下漏检、甚或把截断值当标签
    /// 呈出（fix_hashtag_fullchain_20261204 宿
    /// 主实跑证：分段三形态全红、单 run 形态全
    /// 过）。内容真值是拼接串，故标签扫描取材
    /// 于此；与 paraFirstTexts 分工——摘要取材
    /// 仍首子（Web summarize 口径、预览文本逐
    /// 字同构，不因本面改动）。link 子节点不下
    /// 钻（与首子口径的无下钻规则同向，仅在本
    /// 段自有文本 run 内拼接）。
    var paraPlainTexts: [String] {
        var out: [String] = []
        for b in blocks where b.type == "paragraph" {
            let kids = b.node["children"] as? [[String: Any]]
                ?? []
            let text = kids.compactMap {
                $0["text"] as? String
            }.joined()
            let trimmed = text.trimmingCharacters(
                in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { out.append(trimmed) }
        }
        return out
    }

    /// 标签派生（Web scan_tags 同形）：取材 =
    /// paraPlainTexts（段落行内纯文本全量，对 run
    /// 分段不敏感）；扫描单源在 core tag_spans，
    /// 返回形/去重/上限在适配层（见下）。
    var tags: [String] {
        // 扫描单源在 core tag_spans（Phase 3 A2），经
        // FFI tagSpansUtf16Json 取 UTF-16 区间；返回
        // 形（剥 #）/去重保序/上限 3 在本适配层保留
        // （Web scan_tags 同形、卡面胶囊呈现口径不变）。
        let joined = paraPlainTexts.joined(separator: " ")
        guard let data = tagSpansUtf16Json(text: joined)
                .data(using: .utf8),
              let spans = try? JSONDecoder().decode(
                [[Int]].self, from: data)
        else { return [] }
        let ns = joined as NSString
        var out: [String] = []
        for span in spans where span.count == 2 {
            let raw = ns.substring(with: NSRange(
                location: span[0],
                length: span[1] - span[0]))
            let tag = String(raw.dropFirst())
            if !tag.isEmpty, !out.contains(tag) {
                out.append(tag)
            }
            if out.count >= 3 { break }
        }
        return out
    }

    /// Web summarize：全部段落首子文本空格拼接 →
    /// core strip_markdown_preview 单源剥除（Phase 3
    /// A2：strip 全链 + 标签剥除 + 标量截断，围栏占
    /// 位词传 slash.code_block 本地化词）；段落全空
    /// 直接回退文案，剥后为空回退首个标签名再回退文
    /// 案（回退分工与旧实现逐字一致）。
    func summary(isImage: Bool) -> String {
        if paraFirstTexts.isEmpty {
            return Lang.t("list.no_more_text")
        }
        let joined = paraFirstTexts.joined(separator: " ")
        let stripped = stripMarkdownPreview(
            text: joined,
            fenceLabel: Lang.t("slash.code_block"),
            maxLen: UInt64(isImage ? 60 : 80))
        if stripped.isEmpty {
            return tags.first ?? Lang.t("list.no_more_text")
        }
        return stripped
    }

    /// Web time_ago 四分支：今天→时刻（经 Fmt.timeOfDay，
    /// 12/24 时制与上午/下午词随 app 内语言）、昨天→
    /// 「昨天」（group.yesterday）、同年→M/D、跨年→Y/M/D。
    var ago: String {
        let d = updatedDate
        let cal = Calendar.current
        if cal.isDateInToday(d) {
            return Fmt.timeOfDay(d)
        }
        if cal.isDateInYesterday(d) {
            return Lang.t("group.yesterday")
        }
        let f = DateFormatter()
        f.locale = Fmt.locale
        if cal.component(.year, from: d)
            == cal.component(.year, from: Date()) {
            f.dateFormat = "M/d"
        } else {
            f.dateFormat = "yyyy/M/d"
        }
        return f.string(from: d)
    }

    /// 图文卡判定（Web has_image）：顶层含图类块或
    /// 图片附件即图文卡，再 ∪ 封面可派生（cover 递
    /// 归命中，含清单判图的附件与嵌套图块）——样式
    /// 门与封面派生同源（二轮小差 10）。
    func hasImageShape(names: [String: String],
                       types: [String: String])
        -> Bool {
        for b in blocks {
            switch b.type {
            case "image", "gallery", "imgTextCard",
                 "imageTextRow":
                return true
            case "attachment":
                let attrs = b.node["attrs"] as? [String: Any]
                if attrs?["image"] as? Bool == true {
                    return true
                }
                // 单文件形：清单名优先、节点名兜底
                // 取名，判图走 attIsImage（清单
                // MIME 优先，与 cover 探针同序）。
                if let f = attrs?["fileId"] as? String,
                   !f.isEmpty {
                    let name = names[f]
                        ?? (attrs?["name"] as? String) ?? ""
                    if attIsImage(
                        name: name, mimeType: types[f]) {
                        return true
                    }
                }
                // items 形（导入文档的聚合附件）：
                // 任一项判图即命中（名 = 清单名优
                // 先、项名兜底；无 fid 项只按名判）。
                let items = attrs?["items"]
                    as? [[String: Any]] ?? []
                for it in items {
                    let fid = it["fileId"] as? String
                    let name = (fid.flatMap { names[$0] })
                        ?? (it["name"] as? String)
                        ?? (it["fileName"] as? String) ?? ""
                    if attIsImage(
                        name: name,
                        mimeType: fid.flatMap { types[$0] }) {
                        return true
                    }
                }
                if !items.isEmpty,
                   let n = attrs?["name"] as? String,
                   attIsImage(name: n, mimeType: nil) {
                    return true
                }
            default:
                break
            }
        }
        return hasCover(names: names, types: types)
    }
}


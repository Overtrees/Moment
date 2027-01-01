// MomentEditorModelCards.swift：EditorModel 作用域拆分（卡片解析与列表并合面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    // ── 卡片解析链（E19，Web cards.rs 口径） ──────
    /// 从任意文本提第一个 http(s) URL；无 scheme 时整段
    /// 须是裸域名形态才补 https://（逐项移植 Web
    /// extract_card_url 的字符集与校验口径）。
    /// 分享后缀终止（fix_qq_card_url_extract，
    /// 2026-12-31 真机定因）：QQ 分享文案无空格粘连
    /// 「…u?__=xxx@QQ音乐」时，旧字符集 @ 与 CJK
    /// 双放行把 @QQ音乐 吞进 url，Worker 对污染链
    /// 连接失败。@ 只在 authority（scheme 后首个
    /// /?# 之前，userinfo 位）合法续扫；进入
    /// path/query 后遇 @ 且其后至空白段含 CJK
    /// （分享署名形）即终止——/@user 一类合法
    /// @ 路径（无 CJK）不误截。Web 同判据。
    static func extractCardURL(_ candidate: String)
        -> String? {
        let lower = candidate.lowercased()
        if let r = lower.range(of: "http://")
            ?? lower.range(of: "https://") {
            var idx = r.lowerBound
            var end = candidate.endIndex
            // authority 终点 = scheme 后首个 /?#；
            // 此后 @ 不再是 userinfo 分隔。
            let authorityEnd = candidate[r.upperBound...]
                .firstIndex(where: { "/?#".contains($0) })
                ?? candidate.endIndex
            let extra = Set<Character>("-@:%._+~#=?&/()")
            while idx < candidate.endIndex {
                let ch = candidate[idx]
                let scalar = ch.unicodeScalars.first?.value
                    ?? 0
                let ok = ch.isLetter || ch.isNumber
                    || extra.contains(ch)
                    || (0x4e00...0x9fa5).contains(scalar)
                if !ok { end = idx; break }
                if ch == "@", idx >= authorityEnd {
                    // 分享署名形：@ 后至空白含 CJK
                    // 即在此终止，署名不入 url。
                    var j = candidate.index(after: idx)
                    var hasCJK = false
                    while j < candidate.endIndex,
                          !candidate[j].isWhitespace {
                        let s = candidate[j]
                            .unicodeScalars.first?.value
                            ?? 0
                        if (0x4e00...0x9fa5).contains(s) {
                            hasCJK = true
                            break
                        }
                        j = candidate.index(after: j)
                    }
                    if hasCJK { end = idx; break }
                }
                idx = candidate.index(after: idx)
                end = idx
            }
            let url = String(candidate[r.lowerBound..<end])
            return URL(string: url) != nil ? url : nil
        }
        let t = candidate.trimmingCharacters(
            in: .whitespaces)
        if t.isEmpty
            || t.contains(where: { $0.isWhitespace }) {
            return nil
        }
        let host = t.split(whereSeparator: {
            "/?#".contains($0)
        }).first.map(String.init) ?? t
        let parts = host.components(separatedBy: ".")
        guard parts.count >= 2,
              let tld = parts.last, tld.count >= 2,
              tld.allSatisfy({ $0.isLetter }),
              let name = parts.dropLast().last,
              !name.isEmpty,
              host.allSatisfy({ $0.isLetter || $0.isNumber
                  || $0 == "-" || $0 == "." }) else {
            return nil
        }
        let url = "https://" + t
        return URL(string: url) != nil ? url : nil
    }


    /// 音乐平台标（Diag 用；认 CardPlatform 定型
    /// 注册表 host 后缀判定，旧 qq.com 子串误判
    /// 退役——任意 qq.com 链接不再冒充 QQ 音乐）。
    static func musicPlatformTag(_ url: String) -> String {
        CardPlatform.musicTag(forURL: url)
    }

    /// 链接元数据（Web fetchLinkMeta：GET Worker /meta）。
    /// 失败分因打点（传输错 / HTTP 非 2xx / 响应非
    /// JSON 对象三因分立），不再静默回 nil——旧形态
    /// 令「端点死 / 拉失败 / 拉到不合形」在 Diag 里
    /// 不可分辨（fix_music_card_hydrate）。
    func fetchLinkMeta(_ url: String) async
        -> [String: Any]? {
        let allowed = CharacterSet.alphanumerics.union(
            CharacterSet(charactersIn: "-._~"))
        let enc = url.addingPercentEncoding(
            withAllowedCharacters: allowed) ?? url
        guard let u = URL(string:
            "https://mynote.overtrees.workers.dev/meta"
            + "?url=\(enc)") else { return nil }
        var req = URLRequest(url: u)
        // 超时对齐原版 fetchLinkMeta 的 20s
        // （AbortController 口径）：QQ 短链活探实测
        // 15.6s 才落定，旧 10s 会把健康端点误判失败
        // （fix_music_card_hydrate 活探账）。
        req.timeoutInterval = 20
        let host = URL(string: url)?.host ?? "?"
        let data: Data
        let resp: URLResponse
        do {
            (data, resp) = try await
                URLSession.shared.data(for: req)
        } catch {
            DiagLog.shared.log(.info,
                "CARD meta fetch \(host) -> transport "
                + "error \(error.localizedDescription)")
            return nil
        }
        guard let http = resp as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            DiagLog.shared.log(.info,
                "CARD meta fetch \(host) -> http "
                + "\((resp as? HTTPURLResponse)?.statusCode ?? -1)")
            return nil
        }
        let obj = (try? JSONSerialization.jsonObject(
            with: data)) as? [String: Any]
        if obj == nil {
            DiagLog.shared.log(.info,
                "CARD meta fetch \(host) -> bad json")
        }
        return obj
    }

    /// 解析一张卡：拉 meta → title 非空 ready、否则
    /// error；竞态守卫 = 回写时 url 仍与发起时一致。
    /// 音乐卡全链 MUSIC 打点（发起/平台/状态迁移/耗
    /// 时/竞态放弃），与 CARD 行并行（CARD 为 Web 对
    /// 账口径不动）——旧形态 Diag 搜 MUSIC 零命中、
    /// 音乐路径在日志里不可见（fix_music_card_
    /// hydrate）。
    func startResolveCard(_ block: BlockState) {
        guard let rawURL = block.node["url"] as? String,
              !rawURL.isEmpty else { return }
        // 解析入口归一自愈（fix_qq_card_url_extract）：
        // 存量卡 url 被写坏（分享文案整段入 url、无
        // host；或 @QQ音乐 署名粘连污染）时，发起前
        // 先经 extractCardURL 单点提取，提取到干净
        // 链回写 node 再解析；提取不到直接 error、
        // 不打 Worker（旧形态 host 空打 /meta 回
        // http 400 空转）。合法链（host 在位且提取
        // 逐字相等）零触碰。决策行记分叉点归一。
        var url = rawURL
        let hostless = URL(string: rawURL)?.host == nil
        let extracted = Self.extractCardURL(rawURL)
        let polluted = extracted.map {
            $0 != rawURL
                && rawURL.hasPrefix($0 + "@")
        } ?? false
        if hostless || polluted {
            guard let clean = extracted,
                  URL(string: clean)?.host != nil else {
                var n = block.node
                n["status"] = "error"
                block.node = n
                block.nodeVersion += 1
                scheduleSave()
                DiagLog.shared.log(.info,
                    "CARD url normalize \(block.id) "
                    + "failed hostless="
                    + "\(hostless ? 1 : 0) -> error "
                    + "src=editor-card")
                return
            }
            if clean != rawURL {
                var n = block.node
                n["url"] = clean
                block.node = n
                block.nodeVersion += 1
                scheduleSave()
                DiagLog.shared.log(.info,
                    "CARD url normalize \(block.id) "
                    + "hostless=\(hostless ? 1 : 0) "
                    + "polluted=\(polluted ? 1 : 0) "
                    + "src=editor-card")
            }
            url = clean
        }
        let isMusic = block.type == "musicCard"
        let fromStatus = block.node["status"] as? String
            ?? ""
        let platform = Self.musicPlatformTag(url)
        let t0 = CFAbsoluteTimeGetCurrent()
        if isMusic {
            DiagLog.shared.log(.info,
                "MUSIC resolve start \(block.id) "
                + "platform=\(platform) from=\(fromStatus) src=editor-card")
        }
        Task { @MainActor in
            var meta = await self.fetchLinkMeta(url)
            // 作者补抓：Worker 出口撞小红书登录墙
            // 副题恒空，设备出口直抓笔记页补作者
            // （CardAuthorFallback，失败留空）。
            if CardAuthorFallback.needsAuthor(
                url: url, meta: meta),
               let author = await CardAuthorFallback
                   .fetchXHSAuthor(url) {
                meta?["subtitle"] = author
                DiagLog.shared.log(.info,
                    "CARD author-fallback \(block.id) "
                    + "ok src=editor-card")
            }
            // B站直连：Worker 出口 WAF 412 回占位/
            // 缺格时设备出口调 view API 只补缺格
            // （CardAuthorFallback，失败留空）。
            if CardAuthorFallback.needsBili(
                url: url, meta: meta),
               let bili = await CardAuthorFallback
                   .fetchBiliMeta(url) {
                if meta == nil { meta = [:] }
                let curTitle =
                    meta?["title"] as? String ?? ""
                if curTitle.isEmpty
                    || CardPlatform
                        .isPlaceholderTitle(curTitle) {
                    meta?["title"] = bili["title"]
                }
                if (meta?["subtitle"] as? String
                    ?? "").isEmpty {
                    meta?["subtitle"] = bili["subtitle"]
                }
                if (meta?["cover"] as? String
                    ?? "").isEmpty {
                    meta?["cover"] = bili["cover"]
                }
                DiagLog.shared.log(.info,
                    "CARD bili-fallback \(block.id) "
                    + "ok src=editor-card")
            }
            guard (block.node["url"] as? String) == url
            else {
                if isMusic {
                    DiagLog.shared.log(.info,
                        "MUSIC resolve \(block.id) abort "
                        + "reason=url-changed src=editor-card")
                }
                return
            }
            var n = block.node
            // 占位标题（注册表全表并集：QQ音乐分享/
            // 微博正文/微信公众号文章/微信文章
            // (需验证)/微博/Apple Music/B站视频
            // BV 前缀等）不是真元信息：恒判解析失
            // 败走重试面，不认封面在位（Apple 占位
            // 可带 og 封面），不再假 ready 永挂。
            // 落定认 CardPlatform.resolveOutcome：
            // hydrate/重试失败恒不清既有 meta——
            // 既有题可用保 ready、既有 meta 在位
            // 保 meta 判 error，无既有才清。
            let existingMeta = block.node["meta"]
                as? [String: Any]
            let outcome = CardPlatform.resolveOutcome(
                newTitle: meta?["title"] as? String,
                existingTitle: existingMeta?["title"]
                    as? String,
                hasExistingMeta: existingMeta != nil)
            switch outcome {
            case .readyNew:
                if let meta {
                    // 开放合并：新字段透传、空值不
                    // 覆盖既有同键（新拉缺封面不抹
                    // 旧封面）。
                    var merged = CardPlatform.mergedMeta(
                        existing: existingMeta,
                        new: meta)
                    // 副题只认作者/歌手昵称：平台名
                    // 与来源重复，拿不到就空（[436]
                    // 裁定，platformSubs 派生自注册
                    // 表 sourceNames；合并后清，既有
                    // 平台名副题同清）。
                    let platformSubs =
                        CardPlatform.platformSubtitles
                    let sub = merged["subtitle"]
                        as? String ?? ""
                    let src = merged["source"]
                        as? String ?? ""
                    if platformSubs.contains(sub)
                        || sub == src {
                        merged["subtitle"] = ""
                    }
                    n["meta"] = merged
                }
                n["status"] = "ready"
            case .keepExisting:
                n["status"] = "ready"
            case .errorKeepExisting:
                n["status"] = "error"
            case .errorClear:
                n["meta"] = NSNull()
                n["status"] = "error"
            }
            block.node = n
            block.nodeVersion += 1
            self.scheduleSave()
            DiagLog.shared.log(.info,
                "CARD resolve \(block.id) -> "
                + (n["status"] as? String ?? ""))
            if isMusic {
                let ms = Int((CFAbsoluteTimeGetCurrent()
                    - t0) * 1000)
                let newStatus = n["status"] as? String
                    ?? ""
                let title = (n["meta"]
                    as? [String: Any])?["title"] as? String
                    ?? ""
                DiagLog.shared.log(.info,
                    "MUSIC resolve \(block.id) "
                    + "platform=\(platform) "
                    + "\(fromStatus)->\(newStatus) "
                    + "ms=\(ms) title=\(title) src=editor-card")
            }
        }
    }

    /// 音乐输入胶囊提交（回车或粘出 URL 时）：提出 URL
    /// 才动作——节点转 loading 走公共解析；解析后光标
    /// 落卡下（下方非文本块则补空段）。
    func submitMusicInput(_ block: BlockState,
                          rawText: String) {
        guard block.type == "musicCard",
              (block.node["status"] as? String) == "input",
              let url = Self.extractCardURL(rawText)
        else { return }
        pushHistory()
        var n = block.node
        n["url"] = url
        n["meta"] = NSNull()
        n["status"] = "loading"
        block.node = n
        block.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "CARD music input resolve \(block.id) <- \(url)")
        startResolveCard(block)
        // 落点：卡下方现成文本块直接用，否则补空段。
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            if i + 1 < blocks.count,
               blocks[i + 1].isText {
                focusBlockId = blocks[i + 1].id
            } else {
                let p = trailingParagraph(after: block)
                focusBlockId = p.id
            }
            focusCaretEnd = false
        }
    }

    /// 粘贴成卡（Web op_paste_card 口径）：当前块留
    /// before 段，卡插其后（音乐域名 → musicCard、其余
    /// → link-card，status=loading 走公共解析），余文与
    /// after 段各成一段落，焦点按 Web 序落位。
    func pasteCard(block: BlockState, url: String,
                   remain: String,
                   beforeRuns: [[String: Any]],
                   afterRuns: [[String: Any]],
                   recordHistory: Bool = true) {
        guard let i = blocks.firstIndex(
            where: { $0 === block }) else { return }
        // 跨段成卡（线X C2 项6）：协调器已在收敛
        // 前恰压一次历史，本面抑制内层记录、全
        // 程恰一步。
        if recordHistory { pushHistory() }
        block.runs = beforeRuns
        block.text = beforeRuns.compactMap {
            $0["text"] as? String
        }.joined()
        block.nodeVersion += 1
        // 卡型认定型注册表 host 后缀判定（旧
        // musicHosts 子串表退役）：c6.y.qq.com/
        // spotify.app.link 恒 musicCard，子串
        // 伪装域恒 link-card。
        let card = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": CardPlatform.cardType(forURL: url),
            "url": url, "status": "loading",
        ])
        var at = i + 1
        blocks.insert(card, at: at)
        at += 1
        var focus: (String, Bool)?  // (id, 落末尾?)
        let remainT = remain.trimmingCharacters(
            in: .whitespaces)
        if !remainT.isEmpty {
            let p = BlockState(node: [
                "id": "b-" + UUID().uuidString
                    .prefix(8).lowercased(),
                "type": "paragraph",
                "children": [["text": remainT]],
            ])
            p.runs = [["text": remainT]]
            p.text = remainT
            blocks.insert(p, at: at)
            at += 1
            focus = (p.id, true)
        }
        let afterText = afterRuns.compactMap {
            $0["text"] as? String
        }.joined()
        if !afterText.isEmpty {
            let p = BlockState(node: [
                "id": "b-" + UUID().uuidString
                    .prefix(8).lowercased(),
                "type": "paragraph",
                "children": BlockState.childrenFrom(
                    runs: afterRuns),
            ])
            p.runs = afterRuns
            p.text = afterText
            blocks.insert(p, at: at)
            at += 1
            if focus == nil { focus = (p.id, false) }
        }
        if focus == nil {
            let cardIdx = i + 1
            if cardIdx + 1 < blocks.count,
               blocks[cardIdx + 1].isText {
                focus = (blocks[cardIdx + 1].id, false)
            } else {
                let p = trailingParagraph(after: card)
                focus = (p.id, false)
            }
        }
        if let f = focus {
            focusBlockId = f.0
            focusCaretEnd = f.1
        }
        scheduleSave()
        startResolveCard(card)
    }

    /// 成卡判定单点（线X C2 项6 抽取）：整段是
    /// 裸 URL、或内嵌媒体 URL 时回 (url, 余文)；
    /// 其余 nil（放行原生粘贴）。单块分流
    /// handlePaste 与跨段分流（协调器收敛前先
    /// 判成卡、非卡回落原生跨段替换）共用本
    /// 点，判定口径零分叉。
    func pasteCardTarget(block: BlockState,
                         text: String)
        -> (url: String, remain: String)? {
        // 块型守卫（M-02）：codeBlock 内粘贴恒留字
        // 面、不走成卡判定——Web 代码块全路（打字
        // 换行/多行粘贴/斜杠）皆字面口径，成卡会改
        // 写块 children 并在块后插卡、毁代码内容。
        // 返回 nil 后上层走 super.paste 原生插入，
        // shouldChange 的 codeBlock 支放行块内换行。
        if pasteStaysLiteral(block) { return nil }
        let trimmed = text.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return nil }
        // 整段裸 URL（无空白、scheme 开头、含域名点）。
        if !trimmed.contains(where: { $0.isWhitespace }),
           trimmed.hasPrefix("http://")
            || trimmed.hasPrefix("https://"),
           let url = Self.extractCardURL(trimmed),
           url == trimmed {
            return (url, "")
        }
        // 内嵌分享 URL：登记平台全族（音乐/抖
        // 音/微信/微博/bilibili 长短链/小红书）
        // 提 URL 成卡、余文成段；未登记链接内
        // 嵌恒留字面。判定认注册表 host 后缀，
        // 不认子串。
        if let url = Self.extractCardURL(trimmed),
           CardPlatform.isShareCardURL(url) {
            let remain = trimmed.replacingOccurrences(
                of: url, with: "")
            return (url, remain)
        }
        return nil
    }

    /// 粘贴分流（Web paste 口径）：成卡判定命中
    /// 即成卡并消费粘贴；其余放行原生粘贴。
    /// before/after 由调用方按当前选区切好。
    func handlePaste(block: BlockState, text: String,
                     beforeRuns: [[String: Any]],
                     afterRuns: [[String: Any]]) -> Bool {
        guard let target = pasteCardTarget(
            block: block, text: text)
        else { return false }
        pasteCard(block: block, url: target.url,
                  remain: target.remain,
                  beforeRuns: beforeRuns,
                  afterRuns: afterRuns)
        return true
    }

    /// 列表项段首退格（Web 口径）：空项删项；首项转段落
    /// 移到列表前；其余并入上一项、光标落接合处。
    func mergeListItemBackward(list: BlockState,
                               item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        let li = blocks.firstIndex(where: { $0 === list })
        if idx == 0, let li {
            // 删除边界（2026-12-23 用户裁定）：
            // 列表紧邻上块为图卡等结构原子时首
            // 项段首退格恒停首项首，不跳卡落上
            // 段、不选中卡（顶层段同口径）。
            if li > 0 {
                let prev = blocks[li - 1]
                let prevIsList = prev.isList
                    && !prev.itemStates.isEmpty
                if prev.isStructuralAtomic
                    && !prevIsList {
                    focusBlockId = item.id
                    focusCaretEnd = false
                    pendingCaretOffset = 0
                    DiagLog.shared.log(.info,
                        "EDIT merge backspace "
                        + "card-boundary prev=\(prev.id) "
                        + "cur=\(item.id) "
                        + "empty=\(item.text.isEmpty ? 1 : 0) "
                        + "kept src=editor-merge")
                    return
                }
            }
            // T-14/T-15：首项退格按 prev_sibling 分类
            // （Web op_merge 口径），不再一律提出成段。
            if item.text.isEmpty {
                // 空首项：删项、光标向前跳过原子块落
                // 最近文本块末尾；无目标且列表只剩此
                // 项时整表转空段；再无路则无动作。
                if let target = nearestTextBlock(before: li) {
                    pushHistory()
                    list.itemStates.remove(at: 0)
                    if list.itemStates.isEmpty {
                        blocks.remove(at: li)
                    } else {
                        // 首项摘除、存续首项原号不
                        // 变 → start +1（F-05）。
                        shiftListStart(list, by: 1)
                    }
                    focusBlockId = target.id
                    focusCaretEnd = true
                } else if list.itemStates.count == 1 {
                    pushHistory()
                    let p = BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "paragraph",
                        "children": [["text": ""]],
                    ])
                    blocks[li] = p
                    focusBlockId = p.id
                    focusCaretEnd = true
                    scheduleSave()
                    DiagLog.shared.log(.info,
                        "EDIT merge list-item \(item.id) "
                        + "case=whole-list" + " src=editor-merge")
                    presentRun(anchorId: p.id,
                               reason: "merge-back")
                    return
                } else {
                    // 空首项被困格（2026-12-22）：无
                    // 前文本块而表内尚有他项，删项落
                    // 下一项块首，不再无动作。
                    pushHistory()
                    list.itemStates.remove(at: 0)
                    shiftListStart(list, by: 1)
                    let target = list.itemStates[0]
                    focusBlockId = target.id
                    focusCaretEnd = false
                    pendingCaretOffset = 0
                }
            } else if li > 0, blocks[li - 1].isText,
                      !blocks[li - 1].isStructuralAtomic {
                // 非空首项 + 前为文本块：并入前块末
                // 尾，光标落接合处。结构守卫成员（代码
                // 块）除外——分类单点 isStructuralAtomic，
                // 落下方原子支只选中不并入。
                let prev = blocks[li - 1]
                pushHistory()
                let junction = prev.text.count
                prev.runs = prev.runs + item.runs
                prev.text = prev.text + item.text
                prev.nodeVersion += 1
                list.itemStates.remove(at: 0)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li)
                } else {
                    shiftListStart(list, by: 1)
                }
                focusBlockId = prev.id
                focusCaretEnd = false
                pendingCaretOffset = junction
            } else {
                // 无前块：不删不提、无动作（Web 无
                // prev 同口径）。
                return
            }
            list.nodeVersion += 1
            scheduleSave()
            let mergeCase = item.text.isEmpty
                ? "first-empty" : "first-merge"
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) "
                + "case=\(mergeCase)" + " src=editor-merge")
            presentRun(anchorId: focusBlockId ?? item.id,
                       reason: "merge-back")
            return
        }
        pushHistory()
        if item.text.isEmpty {
            list.itemStates.remove(at: idx)
            if list.itemStates.isEmpty {
                let p = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "paragraph",
                    "children": [["text": ""]],
                ])
                if let li = blocks.firstIndex(
                    where: { $0 === list }) {
                    blocks[li] = p
                }
                focusBlockId = p.id
                focusCaretEnd = true
            } else {
                let target = list.itemStates[
                    min(idx, list.itemStates.count - 1)]
                focusBlockId = target.id
                focusCaretEnd = true
            }
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) case=empty" + " src=editor-merge")
        } else if idx == 0 {
            // li 缺失的兜底旧路（理论不达）：提出成段。
            list.itemStates.remove(at: idx)
            let p = BlockState(node: [
                "id": item.id,
                "type": "paragraph",
                "children": [["text": item.text]],
            ])
            p.runs = item.runs
            p.text = item.text
            if let li = blocks.firstIndex(
                where: { $0 === list }) {
                blocks.insert(p, at: li)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li + 1)
                } else {
                    shiftListStart(list, by: 1)
                }
            }
            focusBlockId = p.id
            focusCaretEnd = true
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) "
                + "case=promote" + " src=editor-merge")
        } else {
            let prev = list.itemStates[idx - 1]
            let junction = prev.text.count
            prev.runs = prev.runs + item.runs
            prev.text = prev.text + item.text
            prev.nodeVersion += 1
            list.itemStates.remove(at: idx)
            focusBlockId = prev.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) case=merge" + " src=editor-merge")
        }
        list.nodeVersion += 1
        scheduleSave()
        presentRun(anchorId: focusBlockId ?? item.id,
                   reason: "merge-back")
    }

    /// 列表项块末前向删除（B-05，mergeListItem-
    /// Backward 镜像）：非末项在表内处理（空项删
    /// 项落下一项块首、非空并入下一项）；末项按列
    /// 表的下一顶层块分类（文本并入项内、列表取
    /// 其首项、原子块选中、无后块无动作）；空末
    /// 项删项后向后跳过原子块落最近文本块块首，
    /// 无目标且表只剩此项时整表转空段。
    func mergeListItemForward(list: BlockState,
                              item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        let li = blocks.firstIndex(where: { $0 === list })
        if idx < list.itemStates.count - 1 {
            // 表内支（退格项内支镜像）。
            pushHistory()
            if item.text.isEmpty {
                list.itemStates.remove(at: idx)
                let target = list.itemStates[idx]
                focusBlockId = target.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                DiagLog.shared.log(.info,
                    "EDIT merge list-item fwd "
                    + "\(item.id) case=empty" + " src=editor-merge")
            } else {
                let next = list.itemStates[idx + 1]
                let junction = item.text.count
                item.runs = item.runs + next.runs
                item.text = item.text + next.text
                item.nodeVersion += 1
                list.itemStates.remove(at: idx + 1)
                focusBlockId = item.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge list-item fwd "
                    + "\(item.id) case=merge" + " src=editor-merge")
            }
            list.nodeVersion += 1
            scheduleSave()
            presentRun(anchorId: item.id,
                       reason: "merge-fwd")
            return
        }
        // 末项支：须列表在顶层才有「下一块」可考；
        // 嵌套表末项无顶层后继、无动作（退格首项
        // li 缺失兜底同级口径）。
        guard let li else { return }
        if item.text.isEmpty {
            // 空末项（退格空首项镜像）：删项、向后
            // 跳过原子块落最近文本块块首；无目标且
            // 表只剩此项时整表转空段；再无路无动作。
            var diagCase: String?
            if let target = nearestTextBlock(
                after: li) {
                pushHistory()
                list.itemStates.remove(at: idx)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li)
                } else {
                    list.nodeVersion += 1
                }
                focusBlockId = target.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                diagCase = "last-empty"
            } else if list.itemStates.count == 1 {
                pushHistory()
                let p = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "paragraph",
                    "children": [["text": ""]],
                ])
                blocks[li] = p
                focusBlockId = p.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                diagCase = "whole-list"
            }
            if diagCase == nil,
               list.itemStates.count > 1 {
                // 空末项被困格镜像：删项落上一项末。
                pushHistory()
                list.itemStates.remove(at: idx)
                list.nodeVersion += 1
                let target = list.itemStates[
                    list.itemStates.count - 1]
                focusBlockId = target.id
                focusCaretEnd = true
                diagCase = "last-empty-prev"
            }
            guard let diagCase else { return }
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=\(diagCase)" + " src=editor-merge")
            presentRun(anchorId: focusBlockId ?? item.id,
                       reason: "merge-fwd")
            return
        }
        guard li < blocks.count - 1 else { return }
        let next = blocks[li + 1]
        if next.isText && !next.isStructuralAtomic {
            pushHistory()
            let junction = item.text.count
            item.runs = item.runs + next.runs
            item.text = item.text + next.text
            item.nodeVersion += 1
            blocks.remove(at: li + 1)
            focusBlockId = item.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=last-merge" + " src=editor-merge")
        } else if next.isList,
                  let first = next.itemStates.first {
            pushHistory()
            let junction = item.text.count
            item.runs = item.runs + first.runs
            item.text = item.text + first.text
            item.nodeVersion += 1
            next.itemStates.remove(at: 0)
            if next.itemStates.isEmpty {
                blocks.remove(at: li + 1)
            } else {
                shiftListStart(next, by: 1)
            }
            next.nodeVersion += 1
            focusBlockId = item.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=last-list" + " src=editor-merge")
        } else {
            // 原子后继（F-08 镜像）：只带入选中态。
            selectedBlockId = next.id
            DiagLog.shared.log(.info,
                "EDIT merge fwd before atomic "
                + "\(next.id) selected (kept)" + " src=editor-merge")
            return
        }
        list.nodeVersion += 1
        scheduleSave()
        presentRun(anchorId: item.id, reason: "merge-fwd")
    }

    /// 蓝框面半径派生（单点，313 真机红后自
    /// BlockRow 迁入）：呈现挂父级行壳外 overlay、
    /// 自检回读 editRadius 同认本派生。面即行盒
    /// 型认呈现面令牌（图文 cardS、音乐认面型
    /// 半径令牌）；面在子视图两型按呈现分支同判
    /// 据（image 有媒体图本体 cardS、无媒体空占
    /// 位 cardL，gallery 格网 cardS）。
    func cardEditFaceRadius(
        _ block: BlockState) -> CGFloat {
        switch block.type {
        case "imgTextCard", "imageTextRow",
             "gallery":
            return Radius.cardS
        case "image":
            return (block.fileId != nil
                || block.imageURL != nil)
                ? Radius.cardS : Radius.cardL
        case "musicCard", "link-card",
             "attachment":
            switch block.cardFace.radiusToken {
            case .pill: return Radius.pill
            case .cardL: return Radius.cardL
            case .attachmentFile:
                return Radius.attachmentFile(
                    wide: columnsActive)
            }
        default:
            return Radius.cardL
        }
    }
}

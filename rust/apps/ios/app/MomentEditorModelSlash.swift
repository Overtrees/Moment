// MomentEditorModelSlash.swift：EditorModel 作用域拆分（斜杠命令执行面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    /// runs 按字符区间删除（token 剥离），同步 text。
    private func removeRunRange(_ b: BlockState, start: Int,
                                len: Int) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let rEnd = pos + rl
            if rEnd <= start || pos >= start + len {
                out.append(r)
            } else {
                let cutL = max(0, start - pos)
                let cutR = min(rl, start + len - pos)
                let kept = String(t.prefix(cutL))
                    + String(t.dropFirst(cutR))
                if !kept.isEmpty {
                    var nr = r
                    nr["text"] = kept
                    out.append(nr)
                }
            }
            pos = rEnd
        }
        b.runs = out
        var cs = Array(b.text)
        let lo = max(0, min(start, cs.count))
        let hi = max(lo, min(start + len, cs.count))
        cs.removeSubrange(lo..<hi)
        b.text = String(cs)
        b.nodeVersion += 1
    }

    /// runs 区间打标记（必要时在边界切分 run）。
    private func markRunRange(_ b: BlockState, start: Int,
                              len: Int, key: String,
                              value: Any = true) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let segS = max(pos, start)
            let segE = min(pos + rl, start + len)
            if segS >= segE {
                out.append(r)
                pos += rl
                continue
            }
            let l = segS - pos
            let rr = segE - pos
            if l > 0 {
                var a = r
                a["text"] = String(t.prefix(l))
                out.append(a)
            }
            var mid = r
            mid["text"] = String(t.dropFirst(l)
                .prefix(rr - l))
            mid[key] = value
            out.append(mid)
            if rr < rl {
                var c = r
                c["text"] = String(t.dropFirst(rr))
                out.append(c)
            }
            pos += rl
        }
        b.runs = out
        b.nodeVersion += 1
    }

    /// runs 指定字符偏移插入一个 run，同步 text。
    private func insertRun(_ b: BlockState, at: Int,
                           run: [String: Any]) {
        let insText = run["text"] as? String ?? ""
        var out: [[String: Any]] = []
        var pos = 0
        var done = false
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            if !done && at >= pos && at <= pos + rl {
                let l = at - pos
                if l > 0 {
                    var a = r
                    a["text"] = String(t.prefix(l))
                    out.append(a)
                }
                out.append(run)
                if l < rl {
                    var c = r
                    c["text"] = String(t.dropFirst(l))
                    out.append(c)
                }
                done = true
            } else {
                out.append(r)
            }
            pos += rl
        }
        if !done { out.append(run) }
        b.runs = out
        var cs = Array(b.text)
        cs.insert(contentsOf: Array(insText),
                  at: max(0, min(at, cs.count)))
        b.text = String(cs)
        b.nodeVersion += 1
    }

    /// token 剥离后的选区修正（Web applyInline 偏移
    /// 口径）。参数化（F-13）：即时剥离（applyInline-
    /// Slash 传 slash* 快照）与提交延迟剥离（apply-
    /// Link 传 link* 快照）共用同一换算，两路落点同。
    private func adjustedSel(_ s0: Int, _ l0: Int,
                             tokenStart ts: Int,
                             tokenLen tl: Int) -> (Int, Int) {
        var s = s0
        var l = l0
        let te = ts + tl
        if s >= te {
            s -= tl
        } else if s + l > ts {
            let overlap = min(s + l, te) - max(s, ts)
            l = max(0, l - overlap)
            if s > ts { s = ts }
        }
        return (s, l)
    }

    /// 选区首尾空白外置（Web 口径）：全空白选区不收缩。
    private func trimmedSel(_ b: BlockState, _ s: Int,
                            _ l: Int) -> (Int, Int) {
        let cs = Array(b.text)
        guard l > 0, s >= 0, s + l <= cs.count
        else { return (s, l) }
        var lead = 0
        while lead < l && cs[s + lead].isWhitespace {
            lead += 1
        }
        var trail = 0
        while trail < l - lead
            && cs[s + l - 1 - trail].isWhitespace {
            trail += 1
        }
        if lead + trail >= l { return (s, l) }
        return (s + lead, l - lead - trail)
    }

    /// runs 按行切分（行内标记随行保留）：以 run
    /// 文本内的 \n 为界、标记键随片段复制；行集
    /// 尾随空行按 Rust lines() 口径摘一（全文以
    /// \n 结尾时末行空段不计）。
    private func runsSplitByLine(_ runs: [[String: Any]])
        -> [[[String: Any]]] {
        var lines: [[[String: Any]]] = [[]]
        var fullText = ""
        for r in runs {
            let t = r["text"] as? String ?? ""
            fullText += t
            if t.isEmpty { continue }
            let parts = t.components(separatedBy: "\n")
            for (k, p) in parts.enumerated() {
                if k > 0 { lines.append([]) }
                if !p.isEmpty {
                    var nr = r
                    nr["text"] = p
                    lines[lines.count - 1].append(nr)
                }
            }
        }
        if fullText.hasSuffix("\n"), lines.count > 1,
           lines[lines.count - 1].isEmpty {
            lines.removeLast()
        }
        return lines
    }

    /// MD 源段内容行走查结果（forge 换项的输入
    /// 单点）：内容行集（runs + 源任务勾选态，
    /// 与解析树呈现先序同序）与换项保真元数据
    /// ——callout 头行原文（源首块为 Callout
    /// 时，样式/自定义标题/折叠符的唯一载体）、
    /// 代码围栏开行原文（源首块为 Code 时，语
    /// 言标记的唯一载体）、首个有序列表起始号
    /// （源首块为有序 List 时）。forge 消费三者
    /// 使同项重选逐字幂等。
    struct MdStrip {
        var lines: [(runs: [[String: Any]],
                      checked: Bool?)] = []
        var calloutHeader: String? = nil
        var codeFence: String? = nil
        var listStart: Int? = nil
    }

    /// MD 源段纯内容行（M-05/F-07）：md_parse_json
    /// 全树递归走查（Heading/Para segs、Code/Math
    /// 逐行、List 摊平带勾选、Quote/Callout 递归、
    /// Divider 字面行）；混合块不丢尾/嵌套。树含
    /// Table/Footnotes/未知回 nil 走源 runs 原路
    /// （保内容优先）；非 MD 段回 nil。
    private func stripMdContent(_ b: BlockState)
        -> MdStrip? {
        // 回 nil 原因记行（决策可读：forge 走源
        // runs 原路的断点不再静默）。
        func bail(_ reason: String) -> MdStrip? {
            DiagLog.shared.log(.trace,
                "EDIT md forge strip nil \(b.id) "
                + "reason=\(reason)")
            return nil
        }
        guard b.type == "paragraph" else {
            return bail("notParagraph")
        }
        guard mdKind(for: b) != "none" else {
            return bail("notMd")
        }
        let json = mdParseJson(text: b.text)
        let parsed = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        guard !parsed.isEmpty else {
            return bail("parseEmpty")
        }
        // 单 Para 树（纯行内语法段）回 nil 走源
        // runs 原路：其「骨架」只是行内定界符本
        // 身、活在文本里，转 runs 反丢预览保真
        // （与旧形态逐字一致，非走查面）。
        if parsed.count == 1,
           let d = parsed.first as? [String: Any],
           d.keys.first == "Para" {
            return bail("singlePara")
        }
        var strip = MdStrip()
        var walkFail = "unsupportedNode"
        func plainLines(_ s: String)
            -> [[[String: Any]]] {
            var ls = s.components(separatedBy: "\n")
                .map { $0.isEmpty
                    ? [[String: Any]]()
                    : [["text": $0]] }
            if s.hasSuffix("\n"), ls.count > 1 {
                ls.removeLast()
            }
            return ls
        }
        func walkList(_ v: [String: Any]) -> Bool {
            for itemAny in v["items"] as? [Any]
                ?? [] {
                let item = itemAny as? [String: Any]
                    ?? [:]
                strip.lines.append((
                    MdRender.runs(
                        item["segs"] as? [Any] ?? []),
                    item["checked"] as? Bool))
                for sub in item["sub"] as? [Any]
                    ?? [] {
                    if !walk(sub) { return false }
                }
            }
            return true
        }
        func walk(_ node: Any) -> Bool {
            if let s = node as? String {
                // 单元变体仅 Divider。
                if s == "Divider" {
                    strip.lines.append((
                        [["text": "---"]], nil))
                    return true
                }
                walkFail = "unknownUnit:\(s)"
                return false
            }
            guard let d = node as? [String: Any],
                  let k = d.keys.first,
                  let v = d[k] as? [String: Any]
            else {
                walkFail = "malformedNode"
                return false
            }
            switch k {
            case "Heading", "Para":
                strip.lines.append((
                    MdRender.runs(
                        v["segs"] as? [Any] ?? []),
                    nil))
            case "Code":
                for lr in plainLines(
                    v["code"] as? String ?? "") {
                    strip.lines.append((lr, nil))
                }
            case "Math":
                for lr in plainLines(
                    v["tex"] as? String ?? "") {
                    strip.lines.append((lr, nil))
                }
            case "List":
                return walkList(v)
            case "Quote", "Callout":
                for sub in v["blocks"] as? [Any]
                    ?? [] {
                    if !walk(sub) { return false }
                }
            default:
                // Table / Footnotes / 未知：整段
                // 回 nil 走源 runs 原路。
                walkFail = "unsupportedNode:\(k)"
                return false
            }
            return true
        }
        for n in parsed {
            if !walk(n) { return bail(walkFail) }
        }
        // 换项保真元数据（仅源首块决定，与树首
        // 块同位）：callout 头行与代码围栏开行取
        // 源文本首行原文（树内 style/title 已归
        // 一、原文才是逐字真值）；有序起始号取
        // 树 start。
        if let first = parsed.first
            as? [String: Any],
           let k = first.keys.first,
           let v = first[k] as? [String: Any] {
            let firstLine = b.text.components(
                separatedBy: "\n").first ?? ""
            let t = firstLine.trimmingCharacters(
                in: .whitespaces)
            switch k {
            case "Callout":
                if t.hasPrefix("> [!") {
                    strip.calloutHeader = t
                }
            case "Code":
                if t.hasPrefix("```")
                    || t.hasPrefix("~~~") {
                    strip.codeFence = t
                }
            case "List":
                if (v["ordered"] as? Bool) == true {
                    strip.listStart = v["start"]
                        as? Int
                }
            default:
                break
            }
        }
        return strip
    }

    /// 列表项升格：把列表项提出为独立段落（原列表按
    /// 前/后项拆成两段，尾段有序编号续接），返回升格
    /// 后的段落状态，供块型命令按顶层口径继续转换。
    private func promoteListItem(list: BlockState,
                                 item: BlockState)
        -> BlockState {
        guard let li = blocks.firstIndex(
                where: { $0 === list }),
              let ii = list.itemStates.firstIndex(
                where: { $0 === item })
        else { return item }
        let before = Array(list.itemStates[..<ii])
        let after = Array(list.itemStates[(ii + 1)...])
        let promoted = BlockState(node: [
            "id": item.id,
            "type": "paragraph",
            "children": BlockState.childrenFrom(
                runs: item.runs),
        ])
        promoted.runs = item.runs
        promoted.text = item.text
        blocks.remove(at: li)
        var insertAt = li
        if !before.isEmpty {
            list.itemStates = before
            list.nodeVersion += 1
            blocks.insert(list, at: insertAt)
            insertAt += 1
        }
        blocks.insert(promoted, at: insertAt)
        insertAt += 1
        if !after.isEmpty {
            var n = list.node
            n["id"] = "b-" + UUID().uuidString
                .prefix(8).lowercased()
            n["children"] = [[String: Any]]()
            if list.type == "numbered-list" {
                var attrs = n["attrs"] as? [String: Any]
                    ?? [:]
                // 起始号走 listStart 单点（A-5）：未
                // 钳值不再写回落盘。
                attrs["start"] = listStart(of: list)
                    + before.count + 1
                n["attrs"] = attrs
            }
            let tail = BlockState(node: n)
            tail.itemStates = after
            blocks.insert(tail, at: insertAt)
        }
        return promoted
    }

    /// 行内斜杠命令：剥 token 后按修正选区包裹；
    /// 无选区插入种子文并选中（打字替换种子）。
    /// 载体统一字面标记（轮4）：bold/italic/code/
    /// strikethrough 与 highlight/formula/hashtag
    /// 同路落源码定界符（规格 sourcePrefix/Suffix
    /// 单源），内文样式由 InlineDerive 派生单点
    /// 恒涂——种子替换后标记仍在、样式同拍重涂。
    /// 旧普通段 runs 标记路退役：种子替换靠
    /// typingAttributes 继承，bold/italic/code
    /// 字体 traits 丢失而 strike 独存（Revyl 复
    /// 测），机制不统一。link 转链接表单。
    private func applyInlineSlash(_ act: String,
                                  on b: BlockState) {
        if act == "link" {
            // F-13 延迟剥离（根治取消丢字）：打开表
            // 单只记账——token 不剥、选区记剥前原坐
            // 标；提交（applyLink）时才剥除并以同一
            // 换算映射选区。取消/Esc 只清会话字段，
            // 原文一字不动（Web openSlashLink 保留
            // 会话、submit 才剥 token 同口径）。
            linkSelStart = slashSelStart
            linkSelLen = slashSelLen
            linkTokenStart = slashTokenStart
            linkTokenLen = slashTokenLen
            linkFormBlockId = b.id
            return
        }
        removeRunRange(b, start: slashTokenStart,
                       len: slashTokenLen)
        var (s, l) = adjustedSel(slashSelStart,
                                 slashSelLen,
                                 tokenStart: slashTokenStart,
                                 tokenLen: slashTokenLen)
        (s, l) = trimmedSel(b, s, l)
        let spec = SlashCmds.spec(act)
        if l > 0 {
            pendingSelectionLength = 0
            if act == "hashtag" {
                // 标签（2026-12-04 裁定恢复）：'#'
                // 字面文本只加前缀，不入 runs 标记。
                let mark = SlashCmds.spec(act)?
                    .sourcePrefix ?? "#"
                insertRun(b, at: s, run: ["text": mark])
                pendingCaretOffset = s + l + mark.count
            } else {
                let pre = spec?.sourcePrefix ?? ""
                let suf = spec?.sourceSuffix ?? ""
                insertRun(b, at: s + l, run: ["text": suf])
                insertRun(b, at: s, run: ["text": pre])
                pendingCaretOffset = s + l + pre.count
            }
        } else {
            let at = slashTokenStart
            // 种子选中（①）：caret=种子起点、selectionLength=种子长，经
            // 既有投递面落活选区（hashtag 选 # 后、字面选标记内）。
            if act == "hashtag" {
                // 无选区 '#'+种子文纯文本；不走通例
                // 标记 run（hashtag 非标记型）。
                let mark = spec?.sourcePrefix ?? "#"
                let seed = Lang.t(spec?.seedKey ?? "")
                insertRun(b, at: at,
                          run: ["text": mark + seed])
                pendingCaretOffset = at + mark.count
                pendingSelectionLength = seed.count
            } else {
                // 种子走语言包键；公式恒 x（$x$ 过数学门控即渲染）。
                let pre = spec?.sourcePrefix ?? ""
                let suf = spec?.sourceSuffix ?? ""
                let seed = act == "formula"
                    ? "x" : Lang.t(spec?.seedKey ?? "")
                insertRun(b, at: at,
                          run: ["text": pre + seed + suf])
                pendingCaretOffset = at + pre.count
                pendingSelectionLength = seed.count
            }
            DiagLog.shared.log(.info,
                "EDIT slash inline seed selected "
                + "act=\(act) len=\(pendingSelectionLength) "
                + "src=1 \(b.id)")
        }
        focusBlockId = b.id
        focusCaretEnd = false
    }

    /// 斜杠命令执行·token 入口（入口①打 /，Web
    /// 分流口径）：触发块可在顶层或列表项内（块
    /// 型命令先升格）；执行本体收口 executeSlash
    /// （三入口单点，17:12 增补）。
    func applySlash(_ act: String) {
        guard let bid = slashBlockId else { return }
        var found: BlockState?
        var parentList: BlockState?
        if let b = blocks.first(where: { $0.id == bid }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == bid }) {
                    found = it
                    parentList = l
                    break
                }
            }
        }
        guard let target = found
        else {
            DiagLog.shared.log(.warn,
                "EDIT slash target missing "
                + "\(slashBlockId ?? "?")")
            invalidateSlashSession(
                reason: "targetMissing")
            return
        }
        executeSlash(act, target: target,
                     parentList: parentList, via: "token")
    }


    /// 斜杠执行体（三入口单点）：行内命令就地
    /// 标记；MD 语法项走 forge 双态路；图片/画
    /// 廊等卡片项落占位块 + 尾随空段。入口差异
    /// 只在快照预置（token/选区/浏览），本体不
    /// 分叉。
    func executeSlash(_ act: String,
                              target: BlockState,
                              parentList: BlockState?,
                              via: String) {
        // 未知 act 首判否决（根治破坏性静默
        // no-op）：旧形态先关会话、记最近、压
        // 历史、剥 token、排落盘，switch default
        // 才 break——原文被删且无从稽。现任何副
        // 作用之前否决：不剥 token、不压历史、
        // 不落盘、会话保留可重选，Diag 记否决行。
        guard Self.slashKnownActs.contains(act)
        else {
            DiagLog.shared.log(.warn,
                "EDIT slash veto unknown act=\(act) "
                + "via=\(via) \(target.id)")
            return
        }
        // link 例外：表单在斜杠面板内原地替换列表，
        // 会话保留到表单收口；最近使用也改到提交成功
        // 时记录（Web 口径）。F-13：开表单不压历史、
        // 不落盘——历史在提交时由 applyLink 压栈，
        // 取消路径零副作用（原文不丢字、无幽灵撤销
        // 步）。
        if act != "link" {
            invalidateSlashSession(
                reason: "execute")
            SlashCmds.recordRecent(act)
            pushHistory()
        }
        DiagLog.shared.log(.info,
            "EDIT md apply \(act) via=\(via)")
        if Self.slashInlineActs.contains(act) {
            applyInlineSlash(act, on: target)
            if act != "link" { scheduleSave() }
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        removeRunRange(target, start: slashTokenStart,
                       len: slashTokenLen)
        // 列表项 × 列表命令 = 整表换型（F-04 审计
        // 建议、用户 2026-12-09 裁定按建议处理；Web
        // convert_list_whole 早路同构）：只改父表
        // type 并清 start，项集/序/runs 全保留，不
        // 升格拆表；落点回触发项 token 起点（Web
        // D-11 同位）。
        if let list = parentList,
           act == "bulletList" || act == "numberList" {
            var n = list.node
            n["type"] = act == "bulletList"
                ? "bulleted-list" : "numbered-list"
            if var attrs = n["attrs"] as? [String: Any] {
                attrs.removeValue(forKey: "start")
                n["attrs"] = attrs.isEmpty ? nil : attrs
            }
            list.node = n
            list.nodeVersion += 1
            focusBlockId = target.id
            focusCaretEnd = false
            pendingCaretOffset = min(slashTokenStart,
                                     target.text.count)
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT list convert whole \(act) "
                + "\(target.id) "
                + "items=\(list.itemStates.count)")
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        var b = target
        if let list = parentList {
            b = promoteListItem(list: list, item: target)
        }
        // MD 语法项（双态 forge 路，fix_editor_md_
        // dual_state）：骨架构造单点 forgeMd——块
        // 归一 paragraph + 骨架文本、落焦入编辑
        // 态；旧类型转换路（convert 闭包 + 各转
        // 换臂）整替退役。paragraph 项 = 脱骨架
        // 回普通段（同路）。项集单源 mdForgeActs
        // （选区多段套用的分流判据同读本集）。
        if Self.mdForgeActs.contains(act) {
            // divider 选即渲染只属 token/浏览入
            // 口（Web op_convert 特例）；选区入口
            // （via=sel）与多段同走 forge 编辑态
            // （Web op_md_apply_span 口径）。
            forgeMd(act, on: b,
                    dividerImmediate: via != "sel")
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(b.id)")
            return
        }
        switch act {
        case "image", "gallery":
            if act == "image" {
                b.node = ["id": b.id, "type": "image",
                          "attrs": [String: Any]()]
            } else {
                b.node = ["id": b.id, "type": "gallery",
                          "attrs": ["items":
                            [[String: Any]]()] as [String: Any]]
            }
            b.nodeVersion += 1
            // 尾随已有空段则直接落焦，不重复插（Web
            // next-empty 口径）。
            if let i = blocks.firstIndex(
                where: { $0 === b }),
               i + 1 < blocks.count,
               blocks[i + 1].type == "paragraph",
               blocks[i + 1].text.isEmpty {
                focusBlockId = blocks[i + 1].id
            } else {
                let p = trailingParagraph(after: b)
                focusBlockId = p.id
            }
            focusCaretEnd = false
        case "imgTextCard", "imageTextRow":
            // 占位文案落数据（原版口径），尾随空段承接
            // 焦点（原子卡本身无文本面可落）。文案走
            // 语言包键（fix_seed_placeholder_i18n，
            // 双端同改）：写入时按当前语言解析、落盘
            // 仍为纯文本（与标题回退 editor.untitled
            // 落盘同式），存量文档已落盘字面量是用户
            // 内容、不迁移不改写。
            let ph = Lang.t(
                SlashCmds.spec(act)?.seedKey ?? "")
            b.node = ["id": b.id, "type": act, "text": ph]
            b.text = ph
            b.nodeVersion += 1
            let p = trailingParagraph(after: b)
            focusBlockId = p.id
            focusCaretEnd = false
        case "musicCard":
            b.node = ["id": b.id, "type": "musicCard",
                      "status": "input", "url": ""]
            b.nodeVersion += 1
            _ = trailingParagraph(after: b)
            // 焦点落输入胶囊本身（Web 口径）。
            focusMusicId = b.id
        default:
            break
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT slash \(act) \(b.id)")
    }

    /// MD 骨架构造单点（设计 §5.3 forge）：源块
    /// 内容行按项骨架包裹 → 块归一 paragraph →
    /// 落焦入编辑态。三入口（token/选区/浏览）
    /// 与编辑态内换项共用本点：源为 MD 段先剥
    /// 旧骨架（stripMdContent 全树走查，换项不
    /// 叠前缀、往返逐字不变、勾选随行集同源携
    /// 带）；typed 块摘语义取纯文本行（todo 首
    /// 行继承勾选）；列表项已由执行体升格。骨
    /// 架只在此整串构造（§5.4 构造原子性），
    /// 落点恒在骨架前缀之后。
    func forgeMd(_ act: String,
                         on b: BlockState,
                         dividerImmediate: Bool = true) {
        // 非 forge 集直调否决：switch default 是
        // paragraph 脱骨架臂，未知 act 误入即吞
        // 骨架——与执行体首判同口径记行 no-op。
        guard Self.mdForgeActs.contains(act) else {
            DiagLog.shared.log(.warn,
                "EDIT slash veto forge act=\(act) "
                + "\(b.id)")
            return
        }
        // 内容行集：(runs, 源任务勾选态) + 换项
        // 保真元数据（callout 头/围栏/起始号）。
        var lines: [(runs: [[String: Any]],
                      checked: Bool?)] = []
        var strip: MdStrip? = nil
        if b.type == "paragraph",
           let s = stripMdContent(b) {
            strip = s
            lines = s.lines
        } else if b.type == "todo" {
            for (i, lr) in runsSplitByLine(b.runs)
                .enumerated() {
                lines.append((lr, i == 0
                    ? b.checked : nil))
            }
        } else {
            for lr in runsSplitByLine(b.runs) {
                lines.append((lr, nil))
            }
        }
        if lines.isEmpty { lines.append(([], nil)) }
        // 落点基准：token 起点（剥后坐标）在源
        // 文本中的行/列（选区入口 = 选区起点、
        // 浏览入口 = 选区末，同字段同口径）。
        let srcText = b.text
        let tokOff = min(slashTokenStart,
                         srcText.count)
        let preSrc = String(srcText.prefix(tokOff))
        let tokLine = preSrc.filter { $0 == "\n" }
            .count
        let tokCol = preSrc.split(
            separator: "\n",
            omittingEmptySubsequences: false)
            .last?.count ?? 0
        // 骨架化行集：(行 runs, 骨架前缀长)。
        var forged: [(runs: [[String: Any]],
                      pre: Int)] = []
        func wrap(_ prefix: String,
                  _ lr: [[String: Any]]) {
            forged.append((
                prefix.isEmpty ? lr
                    : [["text": prefix]] + lr,
                prefix.count))
        }
        // 骨架模板单源（波次 2 斜杠双轨收口）：
        // 前缀/围栏/恒定形读 core 规格行，本层只留
        // 形态语义（保勾选/保头/保围栏原文/起始号）。
        var tableSeedSel = 0
        let spec = SlashCmds.spec(act)
        let specPrefix = spec?.sourcePrefix ?? ""
        switch act {
        case "heading1", "heading2", "heading3":
            for (i, l) in lines.enumerated() {
                wrap(i == 0 ? specPrefix : "", l.runs)
            }
        case "quote":
            for l in lines { wrap(specPrefix, l.runs) }
        case "callout":
            let cont = SlashCmds.spec("quote")?
                .sourcePrefix ?? "> "
            if let header = strip?.calloutHeader {
                // 源即 callout：头行原文整行保留
                // （样式/标题/折叠符逐字幂等），
                // 正文行自次行起逐行续行前缀。
                forged.append(([["text": header]],
                               header.count))
                for l in lines { wrap(cont, l.runs) }
            } else {
                for (i, l) in lines.enumerated() {
                    wrap(i == 0 ? specPrefix : cont,
                         l.runs)
                }
            }
        case "todo":
            let checkedPrefix = specPrefix
                .replacingOccurrences(
                    of: "[ ]", with: "[x]")
            for l in lines {
                wrap(l.checked == true
                    ? checkedPrefix : specPrefix, l.runs)
            }
        case "bulletList":
            for l in lines { wrap(specPrefix, l.runs) }
        case "numberList":
            // 源为有序列表时起始号保真（同项重
            // 选不 renumber），余从 1 起。编号形
            // 由规格 {n} 模板派生。
            let start = strip?.listStart ?? 1
            for (i, l) in lines.enumerated() {
                wrap(specPrefix.replacingOccurrences(
                    of: "{n}", with: "\(start + i)"),
                    l.runs)
            }
        case "codeBlock", "mathBlock":
            // 源为代码块时围栏开行原文保留（语
            // 言标记不丢），闭行取开行围栏符列
            // （```lang → ```、~~~ → ~~~）；规格
            // 围栏为无原文保留时的规范形。
            let open = act == "codeBlock"
                ? (strip?.codeFence ?? specPrefix)
                : specPrefix
            let close = act == "codeBlock"
                ? String(open.prefix(while: {
                    $0 == "`" || $0 == "~"
                })) : (spec?.sourceSuffix ?? specPrefix)
            forged.append(([["text": open]],
                           open.count))
            for l in lines { wrap("", l.runs) }
            forged.append(([["text": close]],
                           close.count))
        case "table":
            // 表格骨架（2026-12-09 补项）：源已是
            // 表格走源行原路幂等；空正文双列种子
            // 表头（粗体过门控）+ 分隔行 + 空数据
            // 行，首列种子选中打字替换；有正文首
            // 行表头、余行数据行（与 core
            // slash_table_source 同形，竖线转义）。
            if mdKind(for: b) == "table" {
                for l in lines { wrap("", l.runs) }
            } else {
                let seed1 = Lang.t(spec?.seedKey ?? "")
                let seed2 = Lang.t("editor.table_col2")
                let bodyLines = lines.map { l in
                    l.runs.compactMap {
                        $0["text"] as? String
                    }.joined()
                }
                let esc = { (t: String) in
                    t.replacingOccurrences(
                        of: "|", with: "\\|")
                }
                if bodyLines.allSatisfy({
                    $0.trimmingCharacters(
                        in: .whitespaces).isEmpty
                }) {
                    forged = [
                        ([["text":
                            "| **\(seed1)** | **\(seed2)** |"]], 4),
                        ([["text": "| --- | --- |"]], 0),
                        ([["text": "|  |  |"]], 0),
                    ]
                    tableSeedSel = seed1.count
                } else {
                    let head = esc(bodyLines[0]
                        .trimmingCharacters(
                            in: .whitespaces))
                    forged = [
                        ([["text":
                            "| **\(head)** | **\(seed2)** |"]], 4),
                        ([["text": "| --- | --- |"]], 0),
                    ]
                    let rest = Array(bodyLines.dropFirst())
                    if rest.isEmpty {
                        forged.append(
                            ([["text": "|  |  |"]], 0))
                    } else {
                        for l in rest {
                            forged.append(([["text":
                                "| \(esc(l.trimmingCharacters(in: .whitespaces))) |  |"]], 0))
                        }
                    }
                }
            }
        case "divider":
            forged = [([["text": specPrefix]],
                       specPrefix.count)]
        default:
            // paragraph：脱骨架回普通段（内容行
            // 原样、无前缀）。
            for l in lines { wrap("", l.runs) }
        }
        // 行 runs 以 \n 连接成块 runs（joined-
        // LineRuns 同式）。
        var out: [[String: Any]] = []
        for (i, f) in forged.enumerated() {
            if i > 0 { out.append(["text": "\n"]) }
            out += f.runs
        }
        b.node = ["id": b.id, "type": "paragraph",
                  "children": BlockState
                    .childrenFrom(runs: out)]
        b.runs = out
        b.text = out.compactMap {
            $0["text"] as? String
        }.joined()
        b.checked = false
        b.nodeVersion += 1
        // 落点：骨架行（围栏项 +1 行）的内容起
        // 点 + 行内列（钳到该行内容长）。
        let caretLine = act == "codeBlock"
            || act == "mathBlock"
            ? min(tokLine + 1, forged.count - 1)
            : min(tokLine, forged.count - 1)
        var caret = 0
        var acc = 0
        for (i, f) in forged.enumerated() {
            let lineLen = f.runs.compactMap {
                $0["text"] as? String
            }.joined().count
            if i == caretLine {
                caret = acc + f.pre + min(
                    tokCol, lineLen - f.pre)
            }
            acc += lineLen + 1
        }
        if act == "divider", dividerImmediate {
            // 分隔线选即渲染（Web ops.rs divider
            // 特例）：落 --- 源码形态但不进编辑
            // 态（清 editing、焦点不落本块 → 派
            // 生 preview），尾随空段承接光标
            // （已有空段复用，dividerTrail 单
            // 点）；去向记行。
            if editingBlockId == b.id {
                editingBlockId = nil
            }
            let trail = dividerTrail(after: b)
            focusBlockId = trail.block.id
            focusCaretEnd = false
            pendingCaretOffset = 0
            DiagLog.shared.log(.info,
                "EDIT md forge divider \(b.id) "
                + "immediate-render "
                + "trail=\(trail.block.id) "
                + "reused=\(trail.reused ? 1 : 0)")
            return
        }
        noteFocusSessionBegan(b.id)
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset = caret
        if tableSeedSel > 0 {
            pendingSelectionLength = tableSeedSel
            DiagLog.shared.log(.info,
                "EDIT slash table seed selected "
                + "len=\(tableSeedSel) \(b.id)")
        }
        DiagLog.shared.log(.info,
            "EDIT md forge \(act) \(b.id) "
            + "kind=\(mdKind(for: b))")
    }

    /// 链接表单提交（Web applyLink 口径）：有选区按区
    /// 间挂链；无选区在 token 处插入字面 MD 链接（文本
    /// 取规格 seed_key 语言包键，URL 括号先转义）。
    @discardableResult
    func applyLink(url: String) -> Bool {
        guard let bid = linkFormBlockId else { return false }
        var found: BlockState?
        if let b = blocks.first(where: { $0.id == bid }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == bid }) {
                    found = it
                    break
                }
            }
        }
        guard let b = found
        else { linkFormBlockId = nil; return false }
        let trimmed = url.trimmingCharacters(
            in: .whitespaces)
        // 校验面（SL-16 随 B-04 批对齐）：Web
        // submit_slash_link 以 URL 解析 + 协议白
        // 名单（http:/https:）判；旧原生仅前缀判，
        // 「http://」空串、内含空白等不可解析形也
        // 放行（判定面更宽）。改解析口径：可解析、
        // scheme 为 http/https、host 非空才过。
        guard let parsed = URL(string: trimmed),
              let scheme = parsed.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = parsed.host, !host.isEmpty
        else {
            // 校验否决记行（红线第 9 条决策点覆
            // 盖，audit_md_menu_census_20261205
            // 补）：表单错误行是呈现面、Diag 此
            // 前无行、否决去向不可稽。
            DiagLog.shared.log(.warn,
                "EDIT md link invalid \(bid)")
            return false
        }
        linkFormBlockId = nil
        invalidateSlashSession(reason: "linkSubmit")
        SlashCmds.recordRecent("link")
        pushHistory()
        // F-13 提交时剥 token：打开时只记账未剥，
        // 此刻剥除，再以打开同式换算（adjustedSel
        // + trimmedSel，序列与旧即时剥离逐字同）把
        // 快照选区映射到剥后坐标。无选区插入点
        // linkTokenStart 在剥后坐标系同位，不变。
        // 校验不过的提交在上方已 return，token 与
        // 正文俱在、不丢字。
        removeRunRange(b, start: linkTokenStart,
                       len: linkTokenLen)
        var (ls, ll) = adjustedSel(linkSelStart,
                                   linkSelLen,
                                   tokenStart: linkTokenStart,
                                   tokenLen: linkTokenLen)
        (ls, ll) = trimmedSel(b, ls, ll)
        linkSelStart = ls
        linkSelLen = ll
        if linkSelLen > 0 {
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "_link",
                         value: trimmed)
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "underline")
            pendingCaretOffset = linkSelStart + linkSelLen
            pendingSelectionLength = 0
        } else {
            let esc = trimmed
                .replacingOccurrences(of: "(", with: "%28")
                .replacingOccurrences(of: ")", with: "%29")
            // 链接文走语言包键、落盘纯文本；种子选中（①）：选 [] 内文。
            let seed = Lang.t(SlashCmds.spec("link")?.seedKey ?? "")
            let literal = "[\(seed)](\(esc))"
            insertRun(b, at: linkTokenStart,
                      run: ["text": literal])
            pendingCaretOffset = linkTokenStart + 1
            pendingSelectionLength = seed.count
            DiagLog.shared.log(.info, "EDIT slash inline seed selected act=link len=\(seed.count) \(b.id)")
        }
        focusBlockId = b.id
        focusCaretEnd = false
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT md link apply \(b.id) "
            + "sel=\(linkSelLen)")
        return true
    }

    /// 标题/Callout 回车（Web 口径）：不拆文本，整段保
    /// 留、其后插空段落并落焦。
    func headingEnter(_ block: BlockState) {
        pushHistory()
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            blocks.insert(p, at: i + 1)
        } else {
            blocks.append(p)
        }
        focusBlockId = p.id
        focusCaretEnd = false
        scheduleSave()
        presentRun(anchorId: block.id,
                   reason: "heading-enter")
    }

}

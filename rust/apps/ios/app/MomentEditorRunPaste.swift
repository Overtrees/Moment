// ── 游程协调器粘贴面（自 MomentEditorRun-
// Coordinator.swift 按作用拆出，SZ216 体量
// 锁）+ 剪贴板原子身份/未聚焦物化（I5 登记
// 线：ClipboardInlines 编解码与 EditorModel
// 粘贴 splice/打开物化同册，粘贴面单点）──

import Foundation
import UIKit

extension RunCoordinator {
    // ── 粘贴面 ─────────────────────────────────

    /// 粘贴图片成块（块协调器同点）：锚 = 光标
    /// 段（列表游程锚宿主列表块）。跨段选区在
    /// 场时先收敛为接合点再走既有单块成块路
    /// （线X C2 项6：旧形无视选区、选中文本残
    /// 留）；收敛经 insertPastedImage 的 prepare
    /// 钩在附件入店成功、历史恰压一次之后执
    /// 行，入店失败零改动。
    func handlePasteImage(data: Data) -> Bool {
        guard let ed = editor else { return false }
        let anchor = listHost
            ?? runMap.locate(
                tvRef?.selectedRange.location ?? 0)?.block
            ?? members.first
        guard let anchor else { return false }
        if let tv = tvRef,
           runMap.segmentIndices(
               intersecting: tv.selectedRange).count > 1 {
            let range = tv.selectedRange
            ed.insertPastedImage(
                block: anchor, data: data,
                prepare: { [weak self] in
                    _ = self?.collapseSpanToJunction(
                        tv: tv, range: range)
                })
            presentFromModel(reason: "span-paste")
            return true
        }
        ed.insertPastedImage(block: anchor, data: data)
        return true
    }

    /// 粘贴文本分流（块协调器同口径）：当前段切
    /// before/after 交 EditorModel 判成卡（仅顶
    /// 层游程；列表游程不入成卡分流、放行原生
    /// 粘贴走 shouldChange 的 insertLines 支）。
    func handlePaste(text: String, tv: UITextView)
        -> Bool {
        guard listHost == nil, let ed = editor
        else { return false }
        // 跨段选区（线X C2 项6）：成卡判定先行
        // ——非卡回落原生粘贴，shouldChange 的
        // replaceRunSpan 支恰一步历史整段替换；
        // 成卡则历史恰压一次后收敛为接合点，
        // 再走既有单块成卡路（内层 pushHistory
        // 抑制）。旧形以首段段界钳制选区尾、尾
        // 段选中文本残留成重复文。
        let range = tv.selectedRange
        if runMap.segmentIndices(
               intersecting: range).count > 1 {
            guard let caret = runMap.locate(
                      range.location),
                  let target = ed.pasteCardTarget(
                      block: caret.block, text: text)
            else { return false }
            ed.pushHistory()
            guard let j = collapseSpanToJunction(
                      tv: tv, range: range)
            else { return false }
            ed.pasteCard(
                block: j.block, url: target.url,
                remain: target.remain,
                beforeRuns: j.beforeRuns,
                afterRuns: j.afterRuns,
                recordHistory: false)
            presentFromModel(reason: "span-paste")
            return true
        }
        guard let caret = runMap.locate(
                tv.selectedRange.location),
              let seg = runMap.segment(
                forBlockId: caret.block.id)
        else { return false }
        let block = caret.block
        let base = Marks.baseFont(for: block)
        let suppress = block.type == "todo" && block.checked
        let segAttr = tv.textStorage.attributedSubstring(
            from: seg.range)
        let selLocal = NSRange(
            location: caret.local,
            length: max(0, min(tv.selectedRange.length,
                seg.range.length - caret.local)))
        let beforeAttr = segAttr.attributedSubstring(
            from: NSRange(location: 0,
                          length: selLocal.location))
        let afterStart = selLocal.location + selLocal.length
        let afterAttr = segAttr.attributedSubstring(
            from: NSRange(location: afterStart,
                length: segAttr.length - afterStart))
        return ed.handlePaste(
            block: block, text: text,
            beforeRuns: Marks.runs(
                from: beforeAttr, base: base,
                suppressStrikethrough: suppress),
            afterRuns: Marks.runs(
                from: afterAttr, base: base,
                suppressStrikethrough: suppress))
    }

    /// 复制选区 runs 提取（I5）：逐段按段基准字
    /// 体回读（跨段选区标题粗体不误入 bold），
    /// 段间单 \n 文本 run（与原生跨段复制纯文本
    /// 口径 D-1 同账，粘回单段成段内换行）。
    func copyRuns(
        _ attr: NSAttributedString,
        range: NSRange) -> [[String: Any]]? {
        let idx = runMap.segmentIndices(
            intersecting: range)
        guard !idx.isEmpty else { return nil }
        var out: [[String: Any]] = []
        for (n, i) in idx.enumerated() {
            let seg = runMap.segments[i]
            let s = max(range.location,
                        seg.range.location)
            let e = min(
                range.location + range.length,
                seg.range.location
                    + seg.range.length)
            guard e > s else { continue }
            if n > 0, !out.isEmpty {
                out.append(["text": "\n"])
            }
            let piece = attr.attributedSubstring(
                from: NSRange(
                    location: s - range.location,
                    length: e - s))
            out += Marks.runs(
                from: piece,
                base: Marks.baseFont(
                    for: seg.block),
                suppressStrikethrough:
                    seg.block.type == "todo"
                    && seg.block.checked)
        }
        return out
    }

    /// 结构化粘贴（I5）：光标段切 before/after
    /// 交模型 splice；列表游程项内同承接（成卡
    /// 分流的顶层限制不适用身份恢复）。
    func handlePasteInlines(
        children: [[String: Any]],
        tv: UITextView) -> Bool {
        guard let ed = editor else { return false }
        // 跨段选区（线X C2 项6）：结构化单点
        // replaceRunSpanRuns 整段替换；旧形以首
        // 段段界钳制选区尾、尾段选中文本残留。
        let range = tv.selectedRange
        if runMap.segmentIndices(
               intersecting: range).count > 1 {
            return replaceRunSpanRuns(
                tv: tv, range: range,
                children: children)
        }
        guard let caret = runMap.locate(
                tv.selectedRange.location),
              let seg = runMap.segment(
                forBlockId: caret.block.id)
        else { return false }
        let block = caret.block
        let base = Marks.baseFont(for: block)
        let suppress = block.type == "todo"
            && block.checked
        let segAttr = tv.textStorage
            .attributedSubstring(from: seg.range)
        let selLocal = NSRange(
            location: caret.local,
            length: max(0, min(
                tv.selectedRange.length,
                seg.range.length - caret.local)))
        let beforeAttr = segAttr
            .attributedSubstring(from: NSRange(
                location: 0,
                length: selLocal.location))
        let afterStart = selLocal.location
            + selLocal.length
        let afterAttr = segAttr
            .attributedSubstring(from: NSRange(
                location: afterStart,
                length: segAttr.length
                    - afterStart))
        return ed.insertPastedInlines(
            block: block,
            beforeRuns: Marks.runs(
                from: beforeAttr, base: base,
                suppressStrikethrough: suppress),
            afterRuns: Marks.runs(
                from: afterAttr, base: base,
                suppressStrikethrough: suppress),
            children: children)
    }
}

enum ClipboardInlines {
    /// 私有 pasteboard 类型（UTI）：他 App 不识
    /// 别、只读同 item 的 public.utf8-plain-text
    /// 展开面，跨 App 粘贴不损毁不带占位字。
    static let uti = "com.canopies.moment.inlines"
    /// Web 同 schema 的 MIME 名（双端载荷互通账：
    /// v/kind/plain/inlines 四键逐字同形）。
    static let mime =
        "application/x-moment-inlines+json"
    static let maxBytes = 1_000_000
    static let maxInlines = 512
    static let maxNodes = 2048
    static let maxPlain = 200_000

    /// 载荷纯文本面：文本节点取 text、link 递归
    /// children、原子取 atomBodyText（divider 装
    /// 饰字/媒体说明同账）——与复制展开面、Web
    /// 提取面、Rust sanitize 面四处同口径，粘贴
    /// 校验以本面与载荷 plain/剪贴板 plain 三方
    /// 对账，不一致即拒结构化回落纯文本（防陈旧
    /// 或伪造载荷与可见文本分叉）。
    static func plainText(
        _ inlines: [[String: Any]]) -> String {
        inlines.map { n in
            if n["type"] as? String == "link" {
                return plainText(
                    n["children"]
                        as? [[String: Any]] ?? [])
            }
            if n["type"] != nil {
                return BlockState.atomBodyText(n)
            }
            return n["text"] as? String ?? ""
        }.joined()
    }

    /// 选区 runs → 载荷（children 形与落盘同
    /// 源：childrenFrom 还原原子原节点/link/标
    /// 记）。无原子回 nil，调用方走系统原生复制
    /// （富文本面不变）。
    static func payload(
        runs: [[String: Any]])
        -> (data: Data, plain: String, atoms: Int)? {
        let atoms = runs.filter {
            $0["_atom"] != nil
        }.count
        guard atoms > 0 else { return nil }
        let inlines = BlockState.childrenFrom(
            runs: runs)
        let plain = plainText(inlines)
        let obj: [String: Any] = [
            "v": 1, "kind": "moment-inlines",
            "plain": plain, "inlines": inlines,
        ]
        guard let data = try? JSONSerialization
            .data(withJSONObject: obj),
            data.count <= maxBytes else { return nil }
        return (data, plain, atoms)
    }

    /// HTML 载体（跨端 B，2026-12-22 双向实证
    /// 成立）：载荷 base64 入 data-moment-inlines
    /// 属性、正文可见展开面，与 Web clipHtml-
    /// Carrier 同形——Safari/Universal Clipboard
    /// 只透传 public.html，私有 UTI 不跨端。
    /// 回 Data 而非 String：setItems 的
    /// public.html 值传 String 时系统只登记
    /// 纯文本面、html 类型被丢弃（2026-12-22
    /// 真机日志实证复制后 types 无
    /// public.html，iOS→Web 载体从未写出、
    /// 粘贴变普通文本）。
    /// href 冗余载体（215 真机：复制 types
    /// 含 public.html、Safari 粘贴 carrier=0，
    /// 净化剥 data-*）：a[href] 为保留面，
    /// base64url 入 fragment 双写，超长只留
    /// 属性面防截断。
    static let clipHrefPrefix = "https://moment.invalid/clip#"
    static func htmlCarrier(
        data: Data, plain: String) -> Data {
        let b64 = data.base64EncodedString()
        let esc = plain
            .replacingOccurrences(
                of: "&", with: "&amp;")
            .replacingOccurrences(
                of: "<", with: "&lt;")
            .replacingOccurrences(
                of: ">", with: "&gt;")
            .replacingOccurrences(
                of: "\n", with: "<br>")
        let span = "<span data-moment-inlines=\""
            + b64 + "\">" + esc + "</span>"
        guard b64.count <= 60_000 else {
            return Data(span.utf8)
        }
        let url = b64.replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        return Data(("<a href=\"" + clipHrefPrefix
            + url + "\">" + span + "</a>").utf8)
    }

    /// 读 HTML 载体载荷字节（Web 复制经 Safari/
    /// Universal Clipboard 到达时私有 UTI 缺席，
    /// public.html 属性载体为唯一结构化面）。
    static func carrierData() -> Data? {
        guard let html = UIPasteboard.general
            .data(forPasteboardType: "public.html"),
            let s = String(data: html,
                           encoding: .utf8)
        else { return nil }
        for attr in ["data-moment-inlines=\"",
                     "data-moment-blocks=\""] {
            guard let r = s.range(of: attr)
            else { continue }
            let rest = s[r.upperBound...]
            guard let end = rest.firstIndex(
                of: "\"") else { continue }
            if let d = Data(base64Encoded:
                String(rest[..<end])) {
                return d
            }
        }
        // href fragment 面（base64url 无填充）。
        if let r = s.range(of: clipHrefPrefix) {
            let frag = s[r.upperBound...].prefix(while: {
                $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" })
            var b64 = String(frag).replacingOccurrences(of: "-", with: "+")
                .replacingOccurrences(of: "_", with: "/")
            while b64.count % 4 != 0 { b64 += "=" }
            if let d = Data(base64Encoded: b64) {
                return d
            }
        }
        return nil
    }

    /// 写剪贴板三面：私有载荷 + HTML 载体 +
    /// 展开纯文本同 item（setItems 整替旧内容，
    /// 防旧载荷与新纯文本错配）。回原子数，
    /// nil = 未写。
    @discardableResult
    static func write(
        runs: [[String: Any]]) -> Int? {
        guard let p = payload(runs: runs)
        else { return nil }
        UIPasteboard.general.setItems([[
            uti: p.data,
            "public.html": htmlCarrier(
                data: p.data, plain: p.plain),
            "public.utf8-plain-text": p.plain,
        ]])
        DiagLog.shared.log(.info,
            "EDIT clip copy structured atoms="
            + "\(p.atoms) plainLen=\(p.plain.count)"
            + " bytes=\(p.data.count) types=["
            + UIPasteboard.general.types
                .joined(separator: ",")
            + "] src=editor-copy")
        return p.atoms
    }

    /// 块级/卡块型黑名单：载荷只承载行内列，表
    /// 格恒块级、卡块冻结——此类 typed 节点入载
    /// 荷即整载拒绝回落纯文本（保真不损毁，不把
    /// 块级结构压进行内）。未知 typed 型走不透明
    /// 原子保真（任务32 同口径，未来原子型身份
    /// 不丢）。
    static let blockOnlyTypes: Set<String> = [
        "paragraph", "table", "musicCard",
        "link-card", "imgTextCard", "embedCard",
        "attachment", "video", "audio",
        "list-item",
    ]

    /// 载荷解码校验：schema/界限/型别/plain 三
    /// 方对账全过才回 children（实例 id 全续号：
    /// 同篇粘贴复制原子不得与原原子同 id，否则
    /// childrenFrom 同身份预合并会把相邻两枚并
    /// 成一枚丢一枚）。任一不过回 nil，调用方回
    /// 落剪贴板纯文本，决策记 Diag 可读断点。
    static func decode(
        _ data: Data,
        clipboardPlain: String?)
        -> [[String: Any]]? {
        func reject(_ why: String)
            -> [[String: Any]]? {
            DiagLog.shared.log(.info,
                "EDIT clip paste reject why=\(why)"
                + " bytes=\(data.count) src=editor-paste")
            return nil
        }
        guard data.count <= maxBytes else {
            return reject("oversize")
        }
        guard let obj = try? JSONSerialization
            .jsonObject(with: data)
            as? [String: Any],
            (obj["v"] as? Int) == 1,
            (obj["kind"] as? String)
                == "moment-inlines",
            let plain = obj["plain"] as? String,
            plain.count <= maxPlain,
            let inlines = obj["inlines"]
                as? [[String: Any]],
            !inlines.isEmpty,
            inlines.count <= maxInlines
        else { return reject("schema") }
        var nodes = 0
        func valid(_ n: [String: Any],
                   depth: Int) -> Bool {
            nodes += 1
            guard nodes <= maxNodes, depth <= 6
            else { return false }
            if let t = n["type"] as? String {
                if blockOnlyTypes.contains(t)
                    && depth == 0 {
                    return false
                }
                // list-item 只许作列表原子子节点。
                if t == "list-item", depth == 0 {
                    return false
                }
            } else if n["text"] as? String == nil {
                return false
            }
            for c in n["children"]
                as? [[String: Any]] ?? [] {
                if !valid(c, depth: depth + 1) {
                    return false
                }
            }
            return true
        }
        guard inlines.allSatisfy({
            valid($0, depth: 0)
        }) else { return reject("nodes") }
        guard plainText(inlines) == plain else {
            return reject("plain-mismatch")
        }
        if let clipboardPlain,
           clipboardPlain != plain {
            return reject("clipboard-mismatch")
        }
        func renew(_ n: [String: Any])
            -> [String: Any] {
            var out = n
            if out["id"] != nil {
                out["id"] = "a-" + UUID()
                    .uuidString.prefix(8)
                    .lowercased()
            }
            if let kids = out["children"]
                as? [[String: Any]] {
                out["children"] = kids.map(renew)
            }
            return out
        }
        return inlines.map(renew)
    }

    /// 读剪贴板结构化载荷（私有 UTI 在场才判，
    /// 无载荷回 nil 走既有纯文本/图片分流）。
    /// 跨端通道实证转储（2026-12-22 用户裁定
    /// 先实证后载荷 v2）：每次粘贴记剪贴板
    /// 类型全表 + HTML 载体 data-moment-inlines
    /// 在场否——Safari Web 复制→App 粘贴、
    /// Universal Clipboard 跨设备粘贴各一趟
    /// 真机日志即判 HTML 通道透传成立否。
    static func dumpPasteboardTypes() {
        let pb = UIPasteboard.general
        let types = pb.types.joined(separator: ",")
        var carrier = 0
        if let html = pb.data(
            forPasteboardType: "public.html"),
           let s = String(data: html,
                          encoding: .utf8),
           s.contains("data-moment-inlines")
            || s.contains(clipHrefPrefix) {
            carrier = 1
        }
        DiagLog.shared.log(.info,
            "EDIT clip paste types=[\(types)]"
            + " htmlCarrier=\(carrier)"
            + " privateUTI="
            + "\(pb.types.contains(uti) ? 1 : 0)"
            + " src=editor-paste")
    }

    static func readPasteboard()
        -> [[String: Any]]? {
        dumpPasteboardTypes()
        let pb = UIPasteboard.general
        guard let data = pb.data(
            forPasteboardType: uti)
            ?? carrierData()
        else { return nil }
        return decode(data,
                      clipboardPlain: pb.string)
    }

    // ── 全篇块载荷 v2：同 UTI 载块节点列
    // + plain 同 item，粘贴 splice 恢复身份。

    static let maxBlocks = 512

    @discardableResult
    static func writeBlocks(
        nodes: [[String: Any]],
        plain: String) -> Bool {
        let obj: [String: Any] = [
            "v": 2, "kind": "moment-blocks",
            "plain": plain, "blocks": nodes,
        ]
        guard let data = try? JSONSerialization
            .data(withJSONObject: obj),
            data.count <= maxBytes else {
            return false
        }
        UIPasteboard.general.setItems([[
            uti: data,
            "public.html": htmlCarrier(
                data: data, plain: plain),
            "public.utf8-plain-text": plain,
        ]])
        DiagLog.shared.log(.info,
            "EDIT clip copy blocks=\(nodes.count)"
            + " plainLen=\(plain.count)"
            + " bytes=\(data.count) types=["
            + UIPasteboard.general.types
                .joined(separator: ",")
            + "] src=editor-copy")
        return true
    }

    /// v2 解码校验：schema/界限/plain 对账全
    /// 过才回块节点（全部 id 续号，防与源篇/
    /// 同篇既有块同身份）；任一不过回 nil 回
    /// 落既有分流。
    static func decodeBlocks(
        _ data: Data,
        clipboardPlain: String?)
        -> [[String: Any]]? {
        func reject(_ why: String)
            -> [[String: Any]]? {
            DiagLog.shared.log(.info,
                "EDIT clip paste blocks reject"
                + " why=\(why) bytes=\(data.count)"
                + " src=editor-paste")
            return nil
        }
        guard data.count <= maxBytes else {
            return reject("oversize")
        }
        guard let obj = try? JSONSerialization
            .jsonObject(with: data)
            as? [String: Any],
            (obj["v"] as? Int) == 2,
            (obj["kind"] as? String)
                == "moment-blocks",
            let plain = obj["plain"] as? String,
            plain.count <= maxPlain,
            let nodes = obj["blocks"]
                as? [[String: Any]],
            !nodes.isEmpty,
            nodes.count <= maxBlocks,
            nodes.allSatisfy({
                $0["type"] as? String != nil
            })
        else { return reject("schema") }
        var count = 0
        func walk(_ v: Any, depth: Int) -> Bool {
            count += 1
            guard count <= maxNodes * 4,
                  depth <= 10 else { return false }
            if let d = v as? [String: Any] {
                return d.values.allSatisfy {
                    walk($0, depth: depth + 1)
                }
            }
            if let a = v as? [Any] {
                return a.allSatisfy {
                    walk($0, depth: depth + 1)
                }
            }
            return true
        }
        guard walk(nodes, depth: 0) else {
            return reject("nodes")
        }
        if let clipboardPlain,
           clipboardPlain != plain {
            return reject("clipboard-mismatch")
        }
        func renew(_ v: Any) -> Any {
            if var d = v as? [String: Any] {
                if d["id"] != nil {
                    d["id"] = "b-" + UUID()
                        .uuidString.prefix(8)
                        .lowercased()
                }
                for k in d.keys {
                    d[k] = renew(d[k]!)
                }
                return d
            }
            if let a = v as? [Any] {
                return a.map(renew)
            }
            return v
        }
        return nodes.map {
            renew($0) as! [String: Any]
        }
    }

    static func readPasteboardBlocks()
        -> [[String: Any]]? {
        let pb = UIPasteboard.general
        guard let data = pb.data(
            forPasteboardType: uti)
            ?? carrierData()
        else { return nil }
        return decodeBlocks(
            data, clipboardPlain: pb.string)
    }
}

extension EditorModel {
    /// 结构化粘贴落模型：before+载荷 runs+after
    /// splice（选区已由协调器切分、含选区替换语
    /// 义），原子身份随 _atom 恢复。代码块恒字
    /// 面回 false 回落纯文本粘贴（与 handlePaste
    /// 成卡守卫同口径）；splice 后段含原子即物化
    /// 字面 MD（载荷/宿主既有字面标记同承接，只
    /// 读面不留 **），落点按物化映射换算。撤销
    /// 压一步（结构 op 同口径）。
    func insertPastedInlines(
        block b: BlockState,
        beforeRuns: [[String: Any]],
        afterRuns: [[String: Any]],
        children: [[String: Any]]) -> Bool {
        guard !pasteStaysLiteral(b) else {
            DiagLog.shared.log(.info,
                "EDIT clip paste literal-host "
                + "\(b.id) type=\(b.type)")
            return false
        }
        let payloadRuns = BlockState.runsFrom(
            children: children)
        let atoms = payloadRuns.filter {
            $0["_atom"] != nil
        }.count
        guard atoms > 0 else { return false }
        pushHistory()
        let caret = applyPastedInlinesSplice(
            block: b, beforeRuns: beforeRuns,
            payloadRuns: payloadRuns,
            afterRuns: afterRuns)
        noteFocusSessionBegan(b.id)
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset = caret
        pendingSelectionLength = 0
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT clip paste structured \(b.id)"
            + " atoms=\(atoms) caret=\(caret)")
        return true
    }

    /// 结构化 splice 核（单段 insertPasted-
    /// Inlines 与跨段 replaceRunSpanRuns 共
    /// 用）：before+载荷+after 入块 runs/text、
    /// 物化映射换算落点、node 原地换 children
    /// （attrs 与未建模键全保）。不记历史、不
    /// 定焦点——两面由调用方按其路径承接（单
    /// 段面 pushHistory+pending 投递、跨段面
    /// pushHistory+段删除+focusJunction）。回
    /// 载荷末接合处字符偏移。
    func applyPastedInlinesSplice(
        block b: BlockState,
        beforeRuns: [[String: Any]],
        payloadRuns: [[String: Any]],
        afterRuns: [[String: Any]]) -> Int {
        b.runs = beforeRuns + payloadRuns
            + afterRuns
        b.text = b.runs.compactMap {
            $0["text"] as? String
        }.joined()
        var caret = beforeRuns.reduce(0) {
            $0 + ($1["text"] as? String ?? "")
                .count
        } + payloadRuns.reduce(0) {
            $0 + ($1["text"] as? String ?? "")
                .count
        }
        if let map = materializeMixSegment(b) {
            caret = mapMixOffset(map, caret)
        }
        var node = b.node
        node["children"] = BlockState
            .childrenFrom(runs: b.runs)
        b.node = node
        b.nodeVersion += 1
        return caret
    }

    /// 未聚焦存量打开物化（登记②根治）：含原子
    /// 段字面 MD 此前只在聚焦交接（handoff/
    /// mdcommit/transfer）承接，导入/存量未聚焦
    /// 只读面恒字面。打开单点（EditorModel.init，
    /// 尾随段物化前）批量承接顶层 paragraph/
    /// todo 与列表项含原子段，物化本体仍单点
    /// materializeMixSegment。有界：段数/字符双
    /// 预算，超限段不物化、留提交边界懒物化承
    /// 接（Diag 记 deferred 账，不静默）；廉价预
    /// 筛（原子在场 + 字面标记/骨架行迹象）使无
    /// 字面段零扫描。语义等价归一不设撤销步
    /// （与尾随段物化/提交边界 undo=fold 同口
    /// 径）；有改动才 scheduleSave，落盘走既有
    /// writeBlocked 闸。
    func materializeImportedSegmentsOnOpen() {
        let maxSegments = 200
        let maxChars = 200_000
        var segments: [BlockState] = []
        for b in blocks {
            if b.type == "paragraph"
                || b.type == "todo" {
                segments.append(b)
            } else if b.isList {
                segments += b.itemStates
            }
        }
        var scanned = 0
        var changed = 0
        var chars = 0
        var deferred = 0
        for b in segments {
            guard segmentHasInlineAtom(b),
                  Self.hasLiteralMdTrace(b.text)
            else { continue }
            if scanned >= maxSegments
                || chars + b.text.count
                    > maxChars {
                deferred += 1
                continue
            }
            scanned += 1
            chars += b.text.count
            if materializeMixSegment(b) != nil {
                changed += 1
            }
        }
        if changed > 0 {
            scheduleSave()
        }
        if scanned > 0 || deferred > 0 {
            DiagLog.shared.log(.info,
                "EDIT mix open materialize"
                + " scanned=\(scanned)"
                + " changed=\(changed)"
                + " chars=\(chars)"
                + " deferred=\(deferred)"
                + " cap=\(maxSegments)/\(maxChars) src=editor-md")
        }
    }

    /// 字面 MD 痕迹预筛：行内定界符或行首骨架前
    /// 缀任一在场才值得物化扫描。宁宽勿漏（漏筛
    /// = 未聚焦字面残留复发），误筛只多一趟物化
    /// 扫描回 nil 零改动。
    static func hasLiteralMdTrace(
        _ text: String) -> Bool {
        if text.contains("**")
            || text.contains("~~")
            || text.contains("==")
            || text.contains("`")
            || text.contains("$")
            || text.contains("*")
            || text.contains("_") {
            return true
        }
        for line in text.split(
            separator: "\n",
            omittingEmptySubsequences: false) {
            let t = line.drop(while: {
                $0 == " " || $0 == "\t"
            })
            if t.hasPrefix("#")
                || t.hasPrefix(">")
                || t.hasPrefix("- ")
                || t.hasPrefix("+ ")
                || t.hasPrefix("---")
                || t.hasPrefix("```")
                || t.hasPrefix("~~~") {
                return true
            }
            var digits = 0
            for ch in t {
                if ch.isNumber { digits += 1 }
                else { break }
            }
            if digits > 0,
               t.dropFirst(digits)
                .hasPrefix(". ") {
                return true
            }
        }
        return false
    }
}

// ── 全选全篇族（自 Nav 拆入本文件，体量锁）──
extension EditorModel {

    // ── 全选全篇（线 N，2026-12-22）──────────
    // 根因：游程/单块/列表各为独立 UITextView，
    // 原生 selectAll 作用域 = 焦点宿主，混合块
    // （表格/公式/代码/列表/分隔断游程）只选局
    // 部，与 Web 线 E/M 同病（D-3 内部取舍非用
    // 户裁定）。机制整替：全篇选区为模型级虚拟
    // 选区态 docSelectAll——行面高亮全篇、复制/
    // 剪切/删除/覆打/粘贴文本全经本族单点消费，
    // 不动各宿主文本存储、不触发段同步，离开清
    // 态零副作用。源码态（codeBlock/MD 源码段）
    // 渐进：首按限本块、再按扩全篇（Web 口径，
    // 判定在 EditorTextView.selectAll）。

    /// 全篇纯文本序列化（文档序逐块）：文本块
    /// 展开文本、列表逐项一行、真分隔块记 ---、
    /// 原子/卡块展开文本（空则不占行）。
    func docSelectAllText() -> String {
        var parts: [String] = []
        for b in blocks {
            if b.isList {
                parts += b.itemStates.map {
                    $0.expandedText
                }
            } else if b.type == "divider" {
                parts.append("---")
            } else if b.isText
                        || !b.expandedText.isEmpty {
                parts.append(b.expandedText)
            }
        }
        return parts.joined(separator: "\n")
    }

    /// 全篇选区单轨呈现（207 真机双色缺陷根
    /// 治）：原生选区只保留范围事实供系统菜单，
    /// 其深蓝绘制与段落手柄经 tint 清除隐藏，
    /// 全篇只认行面统一高亮一轨；清态恢复继承。
    func syncDocSelectAllPaint() {
        // 系统选区单一真源：全篇态各宿主原生
        // 全选（系统样式绘制、焦点宿主手柄可
        // 拖），清态非焦点宿主选区塌缩。
        for box in tvRegistry.values {
            guard let tv = box.tv else { continue }
            tv.tintColor = nil
            if docSelectAll {
                tv.selectedRange = NSRange(
                    location: 0,
                    length: tv.textStorage.length)
            } else if !tv.isFirstResponder {
                tv.selectedRange = NSRange(
                    location: min(
                        tv.selectedRange.location,
                        tv.textStorage.length),
                    length: 0)
            }
        }
        // MD 预览承载同轨（方案 A）：骨架块
        // 承载全篇态可选+全长系统选区，清态
        // 恢复基态；卡/图/公式/分隔无承载不绘。
        mdCarrierRegistry = mdCarrierRegistry.filter {
            $0.value.tv != nil
        }
        for box in mdCarrierRegistry.values {
            box.tv?.applyDocSelectAll(docSelectAll)
        }
    }

    /// 全篇态粘贴文本单点（编辑宿主与 MD
    /// 承载菜单共用）：剪贴板有文本即整篇
    /// 替换并回 true；无文本回 false 由调用
    /// 方走各自后续分流（图片成块等）。
    @discardableResult
    func pasteDocSelectAllText() -> Bool {
        guard docSelectAll,
              let s = UIPasteboard.general.string,
              !s.isEmpty else { return false }
        deleteDocSelectAll(
            replacement: s.replacingOccurrences(
                of: BlockState.atomPlaceholder,
                with: ""))
        return true
    }

    func beginDocSelectAll(
        from blockId: String?,
        anchor: UIView? = nil
    ) {
        docSelectAll = true
        syncDocSelectAllPaint()
        selectedBlockId = nil
        DiagLog.shared.log(.info,
            "EDIT sel select-all doc blocks="
            + "\(blocks.count) from="
            + "\(blockId ?? "none")"
            + " src=editor-selection")
        // 菜单呈现认系统单一真源（用户 17:46
        // 裁定删自研呈现轨）：全选后系统编辑
        // 菜单由系统选区面呈现，不显式 showMenu。
    }

    /// 原生选区收起即撤全篇高亮（207 残留
    /// 缺陷）：点按他处/菜单消退使宿主选区塌
    /// 缩为光标时虚拟态同步清，不留浅蓝残留。
    func noteNativeSelection(length: Int) {
        if docSelectAll, length == 0 {
            clearDocSelectAll(
                reason: "selection-collapse")
        }
    }

    func clearDocSelectAll(reason: String) {
        guard docSelectAll else { return }
        docSelectAll = false
        syncDocSelectAllPaint()
        DiagLog.shared.log(.info,
            "EDIT sel select-all clear reason="
            + "\(reason) src=editor-selection")
    }

    /// 全篇复制：v2 块载荷（块节点列）+ 纯文
    /// 本展开面双写同 item——粘回本 App 块
    /// splice 恢复块型/原子身份，他 App 读
    /// plain。载荷超限回落纯文本。
    @discardableResult
    func copyDocSelectAll() -> Bool {
        guard docSelectAll else { return false }
        let text = docSelectAllText()
        let nodes = blocks.map { $0.flushedNode() }
        if !ClipboardInlines.writeBlocks(
            nodes: nodes, plain: text) {
            UIPasteboard.general.string = text
        }
        DiagLog.shared.log(.info,
            "EDIT sel select-all copy len="
            + "\(text.count) blocks=\(nodes.count)"
            + " src=editor-selection")
        return true
    }

    /// 全篇删除（剪切/退格/覆打/粘贴文本共用
    /// 单点）：pushHistory 一步可撤销；文本块与
    /// 列表整删、结构原子（图片/卡/真分隔等）
    /// 存活（Web 删除口径），文首补一空段（或
    /// replacement 段）承接光标。返回新落焦块。
    @discardableResult
    func deleteDocSelectAll(
        replacement: String = ""
    ) -> BlockState? {
        guard docSelectAll else { return nil }
        pushHistory()
        let kept = blocks.filter {
            !$0.isText && !$0.isList
        }
        let head = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": replacement]],
        ])
        blocks = [head] + kept
        docSelectAll = false
        syncDocSelectAllPaint()
        selectedBlockId = nil
        editingBlockId = head.id
        focusBlockId = head.id
        focusCaretEnd = !replacement.isEmpty
        pendingCaretOffset = replacement.count
        pendingSelectionLength = 0
        scheduleSave()
        presentRun(anchorId: head.id,
                   reason: "select-all-delete")
        DiagLog.shared.log(.info,
            "EDIT sel select-all delete kept="
            + "\(kept.count) repl="
            + "\(replacement.count)"
            + " src=editor-selection")
        return head
    }
}

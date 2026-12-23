// MomentEditorModelHistorySlash.swift：EditorModel 斜杠令牌整块撤销边界（线 BM 自 MomentEditorModelHistory.swift 按功能拆分，单文件体量锁）
import Foundation

extension EditorModel {
    /// 斜杠令牌整块边界记录（线 BM，2026-12-20
    /// 裁定：斜杠插入一次撤销整块退）：返回点认
    /// 令牌剥离态（当前文档临时剥令牌快照、剥后
    /// 还原 runs/text/版本零副作用），令牌逐字键
    /// 入的中间返回点（载荷与剥离态仅差令牌插入
    /// 段）整组弹出——一次撤销回令牌前态，不回
    /// 「/」令牌态、不逐字退。基线随剥离态推进
    /// （漏斗以同键去重、不双步，与 pushHistory
    /// 同口径）。
    func pushHistoryForSlashToken(
        target: BlockState) {
        let start = slashTokenStart
        let len = slashTokenLen
        guard len > 0 else {
            pushHistory()
            return
        }
        let savedRuns = target.runs
        let savedText = target.text
        let savedVersion = target.nodeVersion
        removeRunRange(target, start: start, len: len)
        let pre = snapshot()
        target.runs = savedRuns
        target.text = savedText
        target.nodeVersion = savedVersion
        let preKey = snapshotKey(pre)
        let preText = Self.payloadTextUnits(pre)[
            target.id] ?? ""
        history.baseline = pre
        history.baselineKey = preKey
        history.baselineFeedCovered = false
        let r = history.recordOpBoundaryCollapsing(
            payload: pre, key: preKey,
            sel: UndoSel(blockId: target.id,
                         location: start,
                         length: 0)
        ) { entry in
            Self.slashTokenGrowth(
                entry, targetId: target.id,
                start: start, preText: preText,
                preKey: preKey,
                keyOf: { self.snapshotKey($0) })
        }
        DiagLog.shared.log(.info,
            "EDIT undo slash whole-block "
            + "r=\(r == .pushed ? "push" : "dedup") "
            + "depth=\(history.undoDepth) "
            + "src=editor-history")
        syncHistoryFlags()
    }

    /// 令牌生长态判据：载荷目标块文本 = 剥离态
    /// 文本在令牌起点插入一段令牌（首字 /、无空
    /// 白换行），且剥去该段后全载荷与剥离态同
    /// 键——仅差令牌的中间态才整组弹出，他文差
    /// 异（令牌期改了别处）不误并。
    private static func slashTokenGrowth(
        _ entry: [String: Any],
        targetId: String, start: Int,
        preText: String, preKey: String,
        keyOf: ([String: Any]) -> String) -> Bool {
        let eText = payloadTextUnits(entry)[
            targetId] ?? ""
        let e = Array(eText)
        let p = Array(preText)
        guard start <= p.count, e.count > p.count
        else { return false }
        let midLen = e.count - p.count
        guard start + midLen <= e.count,
              Array(e[..<start]) == Array(p[..<start]),
              Array(e[(start + midLen)...])
                == Array(p[start...])
        else { return false }
        let mid = e[start..<(start + midLen)]
        guard mid.first == "/",
              !mid.contains(where: {
                  $0.isWhitespace || $0.isNewline
              })
        else { return false }
        guard let stripped = stripTokenRange(
            entry, targetId: targetId,
            start: start, len: midLen)
        else { return false }
        return keyOf(stripped) == preKey
    }

    /// 载荷快照令牌段剥离（字典手术）：递归找
    /// 目标节点，按字符偏移切其文本子项（原子子
    /// 项按平文长计数、令牌段不与原子重叠，重叠
    /// 即回 nil 不误剥）。
    private static func stripTokenRange(
        _ payload: [String: Any],
        targetId: String, start: Int,
        len: Int) -> [String: Any]? {
        var out = payload
        guard var doc = out["doc"]
            as? [[String: Any]] else { return nil }
        var done = false
        func cutNode(
            _ node: inout [String: Any]) -> Bool {
            if (node["id"] as? String) == targetId {
                guard var kids = node["children"]
                    as? [[String: Any]]
                else { return false }
                var pos = 0
                var newKids: [[String: Any]] = []
                for kid in kids {
                    // 平文口径与 payloadTextUnits 同
                    // 账：原子占 1 格占位、link 取内
                    // 层文本（令牌偏移同面）。
                    let plain: String
                    if let t = kid["text"] as? String {
                        plain = t
                    } else if kid["type"] as? String
                        == "link" {
                        plain = (kid["children"]
                            as? [[String: Any]] ?? [])
                            .compactMap {
                                $0["text"] as? String
                            }.joined()
                    } else if kid["id"] != nil {
                        plain = BlockState
                            .atomPlaceholder
                    } else {
                        plain = ""
                    }
                    let rl = plain.count
                    let end = pos + rl
                    if end <= start
                        || pos >= start + len {
                        newKids.append(kid)
                    } else if kid["type"] as? String
                        == "link" {
                        // 令牌落 link 内层：同口径切
                        // 内层文本子项。
                        var nk = kid
                        var inner: [[String: Any]] = []
                        var ipos = pos
                        for ik in kid["children"]
                            as? [[String: Any]] ?? [] {
                            let it = ik["text"]
                                as? String ?? ""
                            let il = it.count
                            let iend = ipos + il
                            if iend <= start
                                || ipos >= start + len {
                                inner.append(ik)
                            } else {
                                let cutL = max(
                                    0, start - ipos)
                                let cutR = min(
                                    il,
                                    start + len - ipos)
                                let kept = String(
                                    it.prefix(cutL))
                                    + String(
                                        it.dropFirst(cutR))
                                if !kept.isEmpty {
                                    var nik = ik
                                    nik["text"] = kept
                                    inner.append(nik)
                                }
                            }
                            ipos = iend
                        }
                        nk["children"] = inner
                        newKids.append(nk)
                    } else {
                        guard kid["text"] is String,
                              kid["type"] == nil
                        else { return false }
                        let t = plain
                        let cutL = max(0, start - pos)
                        let cutR = min(
                            rl, start + len - pos)
                        let kept = String(
                            t.prefix(cutL))
                            + String(t.dropFirst(cutR))
                        if !kept.isEmpty {
                            var nk = kid
                            nk["text"] = kept
                            newKids.append(nk)
                        }
                    }
                    pos = end
                }
                node["children"] = newKids
                return true
            }
            if var kids = node["children"]
                as? [[String: Any]] {
                for i in kids.indices {
                    if cutNode(&kids[i]) {
                        node["children"] = kids
                        return true
                    }
                }
            }
            return false
        }
        for i in doc.indices {
            if cutNode(&doc[i]) {
                done = true
                break
            }
        }
        guard done else { return nil }
        out["doc"] = doc
        return out
    }
}

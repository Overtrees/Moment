// MomentEditorModelMixMap.swift：混排物化偏移
// 映射面（线X项2）。物化回结构化映射（偏移表
// + 组跨度表）：点映射正文首感知（偏移 ≤ 正文
// 首落原子前、其后落原子后），区间映射与组相
// 交扩张保整原子——旧单值右吸附使组内选区起
// 点塌零长、正文首光标不连续。
import Foundation

extension EditorModel {
    /// 物化映射：offsets 为旧偏移→新偏移表
    /// （长 oldLen+1），groups 为升格组跨度
    /// （旧起/旧止/正文首旧偏移/原子新位）。
    struct MixMap {
        struct Group {
            var oldStart: Int
            var oldEnd: Int
            var bodyStart: Int
            var newPos: Int
        }
        var offsets: [Int]
        var groups: [Group]
        var oldLen: Int { offsets.count - 1 }
    }

    /// 点映射（正文首感知）：组内偏移 ≤ 正文
    /// 首落原子前、> 正文首落原子后；组外查
    /// 偏移表。组止界（== oldEnd）属下一格，
    /// 查表得原子后位，不吞界。
    func mapMixOffset(_ map: MixMap,
                      _ x: Int) -> Int {
        let cx = max(0, min(x, map.oldLen))
        for g in map.groups
        where cx >= g.oldStart && cx < g.oldEnd {
            return cx <= g.bodyStart
                ? g.newPos : g.newPos + 1
        }
        return map.offsets[cx]
    }

    /// 区间映射：两端点映射后，与任一组相交
    /// 的区间扩张至整原子（保原子身份、选区
    /// 不塌零长）；组外区间与整覆盖区间扩张
    /// 为空操作（负对照不变）。零长区间退化
    /// 为点映射。扩张记 trace（计数可稽）。
    func mapMixRange(_ map: MixMap, start: Int,
                     len: Int)
        -> (start: Int, len: Int) {
        let s = max(0, min(start, map.oldLen))
        let e = max(s, min(start + len,
                           map.oldLen))
        guard e > s else {
            return (mapMixOffset(map, s), 0)
        }
        var ns = mapMixOffset(map, s)
        var ne = mapMixOffset(map, e)
        var expanded = 0
        for g in map.groups
        where g.oldStart < e && s < g.oldEnd {
            if g.newPos < ns {
                ns = g.newPos
                expanded += 1
            }
            if g.newPos + 1 > ne {
                ne = g.newPos + 1
                expanded += 1
            }
        }
        if expanded > 0 {
            DiagLog.shared.log(.trace,
                "EDIT mix range expand "
                + "\(s)+\(e - s)->\(ns)+\(ne - ns) "
                + "groups=\(map.groups.count) "
                + "expand=\(expanded)")
        }
        return (ns, max(0, ne - ns))
    }

    /// 骨架正文首旧偏移（promoteSkeletonAtom
    /// 落点正文首感知共用）：按骨架型跳前缀
    /// （含行首空白）；无正文（divider/空正文）
    /// 回文本长，落点界判据据此归原子后。
    static func skeletonBodyStart(
        text: String, kind: String,
        shortQuote: Bool) -> Int {
        let chars = Array(text)
        var i = 0
        while i < chars.count,
              chars[i] == " " || chars[i] == "\t" {
            i += 1
        }
        if shortQuote || kind == "quote" {
            if i < chars.count, chars[i] == ">" {
                i += 1
            }
            while i < chars.count, chars[i] == " " {
                i += 1
            }
            return i
        }
        switch kind {
        case "callout":
            guard let close = chars
                .firstIndex(of: "]")
            else { return chars.count }
            i = close + 1
            if i < chars.count,
               chars[i] == "+" || chars[i] == "-" {
                i += 1
            }
            while i < chars.count, chars[i] == " " {
                i += 1
            }
            // 头行尾巴空：正文首在续行正文首。
            if i >= chars.count || chars[i] == "\n" {
                var j = i + 1
                while j < chars.count,
                      chars[j] == " "
                        || chars[j] == "\t" {
                    j += 1
                }
                if j < chars.count, chars[j] == ">" {
                    j += 1
                    if j < chars.count,
                       chars[j] == " " {
                        j += 1
                    }
                    return j
                }
                return chars.count
            }
            return i
        case "heading":
            var h = 0
            while h < chars.count, chars[h] == "#" {
                h += 1
            }
            return min(chars.count, h + 1)
        case "list":
            let rest = String(chars[i...])
            if rest.hasPrefix("- [ ] ")
                || rest.hasPrefix("- [x] ")
                || rest.hasPrefix("- [X] ") {
                return i + 6
            }
            if rest.hasPrefix("- ")
                || rest.hasPrefix("+ ") {
                return i + 2
            }
            if let dot = rest.firstIndex(of: "."),
               rest[..<dot].allSatisfy(
                   { $0.isNumber }),
               !rest[..<dot].isEmpty {
                return i + rest[..<dot].count + 2
            }
            return chars.count
        case "code":
            if let nl = chars.firstIndex(of: "\n") {
                return nl + 1
            }
            return chars.count
        default:
            return chars.count
        }
    }
}

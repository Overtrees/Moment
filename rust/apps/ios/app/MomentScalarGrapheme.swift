// MomentScalarGrapheme.swift：标量↔字素簇↔UTF-16
// 折算单点（线 X 项3）。core（Rust）一切源区间以
// Unicode 标量计数（chars() 口径：Math start、
// mark_grammar 跨度、Heading 源区间、toggle flipAt），
// iOS 落点/选区以字素簇计数（Character 口径：
// pendingCaretOffset、runs 改写下标），TextKit 以
// UTF-16 计数（NSRange）。三口径此前在消费面各自
// 直用对方数值（ZWJ 序列/组合符前缀下差 1 起步、
// 物化错位），现全经本点折算：
//  · 标量→簇：落在簇内向下吸附簇首（与
//    charOffset 的 UTF-16 向下吸附同政策，落点
//    恒在簇界、不切簇）；
//  · 簇→标量：簇界精确值（往返恒等只对簇界
//    标量成立，簇内标量往返落簇首标量）；
//  · UTF-16→簇：切代理对/簇内恒向下吸附最近
//    簇界（旧 charOffset 切代理对回退原值、把
//    UTF-16 数冒充簇数，退役）。
// 纯 Foundation、无 UIKit 依赖，宿主 swiftc 直跑
// 测（tests/scalar_grapheme_main.swift）。
import Foundation

enum ScalarGrapheme {
    /// 每簇起始标量偏移表（长度 = 簇数 + 1，
    /// 末位 = 全文标量数）：折算的预计算形态，
    /// 批量消费面（inlineMarkSpans 等）建表后
    /// 逐跨度查表，不逐跨度重扫全文。
    static func scalarStarts(_ text: String)
        -> [Int] {
        var out = [0]
        for ch in text {
            out.append(out.last!
                + ch.unicodeScalars.count)
        }
        return out
    }

    /// 标量偏移 → 簇偏移（预计算表版）：越界钳
    /// 制；簇内标量向下吸附簇首。
    static func graphemeOffset(
        scalarStarts starts: [Int],
        scalarOffset: Int) -> Int {
        let total = starts.last ?? 0
        let s = min(max(scalarOffset, 0), total)
        // starts 单调递增，二分找最后一个 ≤ s 的
        // 簇首（簇数即末下标）。
        var lo = 0
        var hi = starts.count - 1
        while lo < hi {
            let mid = (lo + hi + 1) / 2
            if starts[mid] <= s { lo = mid }
            else { hi = mid - 1 }
        }
        return lo
    }

    /// 标量偏移 → 簇偏移（直扫版，单点消费面
    /// 用；toggle 的标量累积扫描整替于此）。
    static func graphemeOffset(
        text: String, scalarOffset: Int) -> Int {
        graphemeOffset(
            scalarStarts: scalarStarts(text),
            scalarOffset: scalarOffset)
    }

    /// 簇偏移 → 标量偏移：越界钳制，簇界精确。
    static func scalarOffset(
        text: String, graphemeOffset: Int) -> Int {
        let starts = scalarStarts(text)
        let g = min(max(graphemeOffset, 0),
                    starts.count - 1)
        return starts[g]
    }

    /// UTF-16 偏移 → 簇偏移：越界钳制；切代理
    /// 对或落簇内恒向下吸附最近簇界。
    static func graphemeOffset(
        text: String, utf16Offset: Int) -> Int {
        let total = text.utf16.count
        let u = min(max(utf16Offset, 0), total)
        var acc = 0
        var g = 0
        for ch in text {
            let w = String(ch).utf16.count
            if acc + w > u { break }
            acc += w
            g += 1
        }
        return g
    }

    /// 簇偏移 → UTF-16 偏移：越界钳制，簇界
    /// 精确（EditorModel.utf16Offset 的实现体，
    /// 单点不另写第二份前缀求和）。
    static func utf16Offset(
        text: String, graphemeOffset: Int) -> Int {
        let clamped = min(max(graphemeOffset, 0),
                          text.count)
        return text.prefix(clamped).utf16.count
    }

    /// 全文簇界 UTF-16 偏移表（升序，含 0 与
    /// 全长）：hit-test 只迭代簇界的候选集
    /// （旧 hitOffset 逐 UTF-16 偏移迭代、候选
    /// 可落代理对中间，退役）。
    static func utf16Boundaries(_ text: String)
        -> [Int] {
        var out = [0]
        for ch in text {
            out.append(out.last!
                + String(ch).utf16.count)
        }
        return out
    }

    /// 前 n 簇的 UTF-16 长（骨架前缀等「簇计数
    /// 派生、UTF-16 消费」面的收口：计数逻辑按
    /// 簇走、出口按真值折算，不直出簇数）。
    static func utf16Count(
        ofPrefixGraphemes n: Int,
        in chars: [Character]) -> Int {
        let k = min(max(n, 0), chars.count)
        return String(chars[0..<k]).utf16.count
    }
}

// ── ScalarGrapheme 数值断言（线 X 项3）──
// 与 MomentScalarGrapheme.swift 一起在宿主以
// swiftc 独立编译真跑：
//   swiftc MomentScalarGrapheme.swift \
//     tests/scalar_grapheme_main.swift -o /tmp/t
// 锁行为：簇界标量往返恒等、簇内标量/UTF-16
// 向下吸附、越界钳制、ZWJ 前缀下 core 跨度
// （标量）折 UTF-16 落真字位；负对照：旧直用
// 形态（标量数冒充簇数查 u16 表）与真值差
// ≥1 必红——负对照以断言「旧值 ≠ 真值」在位，
// 旧形态回潮时本测先红。

import Foundation

var failures = 0
var total = 0

func check(_ name: String, _ actual: Int,
           _ expected: Int) {
    total += 1
    if actual == expected {
        print("PASS \(name) = \(actual)")
    } else {
        failures += 1
        print("FAIL \(name): got \(actual), "
            + "want \(expected)")
    }
}

func checkTrue(_ name: String, _ cond: Bool) {
    total += 1
    if cond {
        print("PASS \(name)")
    } else {
        failures += 1
        print("FAIL \(name)")
    }
}

// 语料：ZWJ 家庭（1 簇 / 5 标量 / 8 UTF-16）
// + **b** + 组合符 e（e + U+0301 = 1 簇 /
// 2 标量 / 2 UTF-16）+ 星平面 😀（1 簇 /
// 1 标量 / 2 UTF-16）。
let fam = "👨‍👩‍👧"
let text = fam + "**b**" + "e\u{301}" + "😀x"
// 簇列：[fam, *, *, b, *, *, é, 😀, x] 共 9 簇
// 标量簇首：0,5,6,7,8,9,10,12,13（全文 14）
// UTF-16 簇首：0,8,9,10,11,12,13,15,17（全 18）
check("grapheme count", text.count, 9)
check("scalar count", text.unicodeScalars.count, 14)
check("utf16 count", text.utf16.count, 18)

// 簇界标量 → 簇 → 标量往返恒等（全簇界扫）。
let starts = ScalarGrapheme.scalarStarts(text)
for (g, s) in starts.enumerated() {
    check("boundary s->g \(s)",
          ScalarGrapheme.graphemeOffset(
              text: text, scalarOffset: s), g)
    check("boundary g->s \(g)",
          ScalarGrapheme.scalarOffset(
              text: text, graphemeOffset: g), s)
    check("roundtrip \(s)",
          ScalarGrapheme.scalarOffset(
              text: text,
              graphemeOffset: ScalarGrapheme
                  .graphemeOffset(text: text,
                                  scalarOffset: s)),
          s)
}

// 簇内标量向下吸附簇首：家庭内标量 1..4 → 0；
// é 内标量 11 → 6。
for s in 1...4 {
    check("zwj interior \(s)",
          ScalarGrapheme.graphemeOffset(
              text: text, scalarOffset: s), 0)
}
check("combining interior",
      ScalarGrapheme.graphemeOffset(
          text: text, scalarOffset: 11), 6)

// UTF-16 → 簇向下吸附：切 😀 代理对（16）→ 7；
// 家庭内（3）→ 0；簇界（10）→ 3；é 内（14）→ 6。
check("utf16 surrogate split",
      ScalarGrapheme.graphemeOffset(
          text: text, utf16Offset: 16), 7)
check("utf16 zwj interior",
      ScalarGrapheme.graphemeOffset(
          text: text, utf16Offset: 3), 0)
check("utf16 boundary",
      ScalarGrapheme.graphemeOffset(
          text: text, utf16Offset: 10), 3)
check("utf16 combining interior",
      ScalarGrapheme.graphemeOffset(
          text: text, utf16Offset: 14), 6)

// 越界钳制（负数/超长双向）。
check("clamp scalar neg",
      ScalarGrapheme.graphemeOffset(
          text: text, scalarOffset: -3), 0)
check("clamp scalar over",
      ScalarGrapheme.graphemeOffset(
          text: text, scalarOffset: 999), 9)
check("clamp grapheme over",
      ScalarGrapheme.scalarOffset(
          text: text, graphemeOffset: 999), 14)
check("clamp utf16 over",
      ScalarGrapheme.graphemeOffset(
          text: text, utf16Offset: 999), 9)

// core 跨度折算实景：**b** 的 core 标量跨度
// full=[5,10) inner=[7,8)。经单点折簇再查
// u16 表 → inner UTF-16 = [10,11)（b 真字位）。
let bounds = ScalarGrapheme.utf16Boundaries(text)
let innerLo = ScalarGrapheme.graphemeOffset(
    scalarStarts: starts, scalarOffset: 7)
let innerHi = ScalarGrapheme.graphemeOffset(
    scalarStarts: starts, scalarOffset: 8)
check("span inner grapheme lo", innerLo, 3)
check("span inner utf16 lo", bounds[innerLo], 10)
check("span inner utf16 hi", bounds[innerHi], 11)
let ns = text as NSString
checkTrue("span inner char is b",
          ns.substring(with: NSRange(
              location: bounds[innerLo],
              length: bounds[innerHi]
                  - bounds[innerLo])) == "b")
// 负对照：旧直用（标量数冒充簇数查 u16 表、
// 越界钳制）得 inner=[13,15)（é+😀 位），与
// 真值 [10,11) 差 3——旧形态必红的判别面。
let oldLo = bounds[min(7, text.count)]
let oldHi = bounds[min(8, text.count)]
checkTrue("negative old direct-use differs",
          oldLo != bounds[innerLo]
              && oldHi != bounds[innerHi])

// utf16Boundaries：簇界全集升序、含首尾。
check("boundaries count", bounds.count, 10)
checkTrue("boundaries sorted",
          zip(bounds, bounds.dropFirst())
              .allSatisfy { $0 < $1 })

// 前缀 UTF-16 真值：前 1 簇（家庭）= 8 而非
// 簇数 1（骨架前缀直出簇数的负对照面）。
check("prefix utf16 fam",
      ScalarGrapheme.utf16Count(
          ofPrefixGraphemes: 1,
          in: Array(text)), 8)
checkTrue("negative prefix grapheme-count differs",
          ScalarGrapheme.utf16Count(
              ofPrefixGraphemes: 1,
              in: Array(text)) != 1)

// BMP 文本恒等（无多标量簇时三口径同值，
// 行为等价底线）。
let bmp = "标题 **b** 尾"
for s in 0...bmp.unicodeScalars.count {
    check("bmp identity \(s)",
          ScalarGrapheme.graphemeOffset(
              text: bmp, scalarOffset: s), s)
}

if failures == 0 {
    print("SCALARGRAPHEME_PASS \(total)")
} else {
    print("SCALARGRAPHEME_FAIL \(failures)/\(total)")
    exit(1)
}

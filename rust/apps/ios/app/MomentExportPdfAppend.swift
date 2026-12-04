// ── PDF 文本层增量叠加（fix_pdf_supplement_
// visual 主路）：把补录的不可见文本层以 PDF
// 增量更新追加到 createPDF 原件尾部，基页内
// 容流逐字节不动——0.9.108 装机桥验视觉回退
// （整页重建光栅化微变压临界片段过 OCR 阈
// 值）的根治件。补录子系统本体（量测/比对/
// 回落重建）在 MomentExportPdfTextLayer.swift，
// 本文件只含字节级纯核心（宿主可实跑夹具）：
// 解析经典 xref 结构、构造增量段、自验变换。
// 只依赖 Swift 标准库（输入类型 PdfFragile-
// Segment 与坐标映射 PdfTextLayerCore 来自
// 补录子系统的纯核心段，同模块共编）。
// 2026-12-04 续（fix_pdf_append_realdevice）：
// 0.9.109 装机桥验浅色连跑 3 次确定性 path=
// rebuild——增量主路在真机从未接合而旧记行只
// 记 path 结果、不记被拒守卫（红线第 9 条决
// 策记行缺口）。本轮：每道守卫具名拒因（trans-
// formDiagnosed 回 reason 码、宿主记 Diag）；
// 补录字体 /BaseFont 改用系统真实字体名（见
// transform 内注：自造名在消费方字体解析面无
// 落点、文本层抽取不可达）。

// ── PURE-CORE-BEGIN ──
// 纯核心：只依赖 Swift 标准库（宿主 swiftc 可
// 编译实跑，[222] 夹具 harness 抽段验证；输
// 入类型与 pdfLineRect 借同模块的补录纯核心
// 段 PdfTextLayerCore，抽段时两段拼接共编）。
/// 增量叠加一行补录（PDF 页坐标：左下原点、基
/// 线定位；文本只走 BMP——含超 BMP 字符的行集
/// 整体回 nil 走回落路）。
struct PdfAppendRun {
    var text: String
    var x: Double
    var baselineY: Double
    var fontSize: Double
}

/// PDF 增量叠加纯核心（fix_pdf_supplement_visual
/// 主路）：把不可见文本层以 PDF 增量更新追加到
/// 原件尾部——原件字节构成输出的严格前缀，基页
/// 内容流与全部原始对象逐字节不动，视觉光栅化
/// 与原件走同一路径；增量段只含五件新对象（内
/// 容流 / ToUnicode / FontDescriptor / CIDFont /
/// Type0 字体）与页面对象（必要时含资源对象）
/// 的修订版：/Contents 改为「原流 + 新流」、
/// /Resources 增 /MNSUPP 字体名，新流以 Tr 3
/// 在量得位置补绘缺失行。适用面 = 经典 xref
/// 表、单修订、单页、无加密（Quartz createPDF
/// 输出形态）；任一不合回 nil，宿主回落整页重
/// 建路。变换后以同一解析器自验（前缀恒等 +
/// /Contents 引用序）才回数据。只依赖标准库。
/// 字体身份（2026-12-04 改判）：/BaseFont 与
/// FontDescriptor /FontName 用系统真实字体名
/// PingFangSC-Regular——非嵌入 CID 字体靠名
/// 称在消费方解析，自造名（旧 /MomentSupp）
/// 在 CoreGraphics/PDFKit 字体解析面无落点、
/// 按该字体绘制的文本不入抽取；资源键仍为
/// /MNSUPP（文档内名、与字体身份无关）。
enum PdfAppendCore {
    /// 量测段 → 叠加行：坐标走 pdfLineRect 同
    /// 映射；基线 = 行底 + 0.22em 近似 descent
    /// （不可见文本，基线只影响选区贴合、不入
    /// 抽取与视觉）；字号随纵向缩放与行高同口径。
    static func runs(
        segments: [PdfFragileSegment],
        docW: Double, docH: Double,
        pageW: Double, pageH: Double)
        -> [PdfAppendRun] {
        let sy = docH > 0 ? pageH / docH : 1
        var out: [PdfAppendRun] = []
        for seg in segments {
            let size = seg.fontSize * sy
            for line in seg.lines {
                if line.text.isEmpty { continue }
                let r = PdfTextLayerCore.pdfLineRect(
                    line, docW: docW, docH: docH,
                    pageW: pageW, pageH: pageH)
                out.append(PdfAppendRun(
                    text: line.text, x: r.x,
                    baselineY: r.y + size * 0.22,
                    fontSize: size))
            }
        }
        return out
    }

    /// 夹具/自验读面：单页文档 /Contents 的对
    /// 象号序列（链式解析增量修订；失败回 nil）。
    static func pageContents(
        _ bytes: [UInt8]) -> [Int]? {
        var dummy: String? = nil
        guard let st = parseStructure(
                bytes, chain: true, reject: &dummy),
              let info = pageChain(
                bytes, st, reject: &dummy) else {
            return nil
        }
        return info.contents
    }

    /// 夹具/自验读面：该 PDF 里 /MNSUPP 在 /Font
    /// 子字典中注册到的字体对象号（未注册/解析
    /// 失败回 nil）。
    static func supplementFont(
        _ bytes: [UInt8]) -> Int? {
        var dummy: String? = nil
        guard let st = parseStructure(
                bytes, chain: true, reject: &dummy),
              let info = pageChain(
                bytes, st, reject: &dummy) else {
            return nil
        }
        return info.suppFont
    }

    /// 增量叠加变换：原件 + 补录行 → 叠加后字
    /// 节；结构不合任一守卫回 nil。
    static func transform(
        original: [UInt8], runs: [PdfAppendRun])
        -> [UInt8]? {
        transformDiagnosed(
            original: original, runs: runs).data
    }

    /// 带拒因的变换入口（fix_pdf_append_real-
    /// device）：被拒时 reason 回被拒守卫的具
    /// 名码（structure.* = 结构解析面、chain.*
    /// = 页链面、其余为变换本体守卫），宿主据
    /// 此记 Diag 决策行——真机一次导出即读出
    /// 断点，不再只有 path 结果无原因（红线第
    /// 9 条）。成功时 reason 为 nil。
    static func transformDiagnosed(
        original: [UInt8], runs: [PdfAppendRun])
        -> (data: [UInt8]?, reason: String?) {
        let eff = runs.filter { !$0.text.isEmpty }
        guard !eff.isEmpty else {
            return (nil, "runs-empty")
        }
        var used = Set<UInt32>()
        for run in eff {
            for sc in run.text.unicodeScalars {
                guard sc.value <= 0xFFFF else {
                    return (nil, "non-bmp")
                }
                used.insert(sc.value)
            }
        }
        var reason: String? = nil
        guard let st = parseStructure(
                original, chain: false,
                reject: &reason),
              let info = pageChain(
                original, st, reject: &reason)
        else { return (nil, reason ?? "structure") }
        let streamObj = st.size
        let toUniObj = st.size + 1
        let descObj = st.size + 2
        let cidObj = st.size + 3
        let fontObj = st.size + 4
        // 新内容流：逐行 Tr 3 不可见文本（页空间
        // 与原流同一坐标系，Tm 逐行绝对定位）。
        var ops = ""
        for run in eff {
            ops += "BT /MNSUPP \(fmtNum(run.fontSize)) Tf"
                + " 3 Tr 1 0 0 1 \(fmtNum(run.x))"
                + " \(fmtNum(run.baselineY)) Tm <"
                + hexEncode(run.text) + "> Tj ET\n"
        }
        let cmap = buildCMap(used.sorted())
        func objText(_ num: Int, _ gen: Int,
                     _ body: [UInt8]) -> [UInt8] {
            bytes("\(num) \(gen) obj\n") + body
                + bytes("\nendobj\n")
        }
        func streamObjText(_ num: Int,
                       _ payload: [UInt8]) -> [UInt8] {
            objText(num, 0,
                bytes("<< /Length \(payload.count) >>"
                    + "\nstream\n") + payload
                    + bytes("\nendstream"))
        }
        // 修订版组装：页面对象必修订（/Contents
        // 追加新流引用）；字体名按 /Font 子字典
        // 落点修订其所在对象（与页同体则并笔；
        // 资源内无 /Font 时在资源字典内新建）。
        var bodies: [Int: (gen: Int, body: [UInt8])] = [:]
        var patchesByObj:
            [Int: [(Range<Int>, [UInt8])]] = [:]
        func addPatch(
            _ num: Int, _ gen: Int, _ body: [UInt8],
            _ patch: (Range<Int>, [UInt8])) {
            if bodies[num] == nil {
                bodies[num] = (gen, body)
            }
            patchesByObj[num, default: []].append(patch)
        }
        switch info.contentsSpan.kind {
        case .ref(let n, let g):
            addPatch(info.pageNum, info.pageGen,
                info.pageBody,
                (info.contentsSpan.range,
                 bytes("[\(n) \(g) R \(streamObj) 0 R]")))
        case .array:
            let pos = info.contentsSpan.range
                .upperBound - 1
            addPatch(info.pageNum, info.pageGen,
                info.pageBody,
                (pos..<pos, bytes(" \(streamObj) 0 R")))
        default:
            return (nil, "patch.contents-kind")
        }
        let fontPos = info.fontDict.lowerBound + 2
        if info.fontCreate {
            addPatch(info.fontNum, info.fontGen,
                info.fontBody,
                (fontPos..<fontPos, bytes(
                    " /Font << /MNSUPP \(fontObj) 0 R >>")))
        } else {
            addPatch(info.fontNum, info.fontGen,
                info.fontBody,
                (fontPos..<fontPos, bytes(
                    " /MNSUPP \(fontObj) 0 R")))
        }
        var out = original
        var emitted: [Int: (off: Int, gen: Int)] = [:]
        func emit(_ num: Int, _ gen: Int,
                  _ objBytes: [UInt8]) {
            emitted[num] = (out.count, gen)
            out += objBytes
        }
        for num in bodies.keys.sorted() {
            let (gen, body) = bodies[num]!
            let patched = applyPatches(
                body, patchesByObj[num] ?? [])
            emit(num, gen, objText(num, gen, patched))
        }
        emit(streamObj, 0, streamObjText(
            streamObj, bytes(ops)))
        emit(toUniObj, 0, streamObjText(toUniObj, cmap))
        emit(descObj, 0, objText(descObj, 0, bytes(
            "<< /Type /FontDescriptor /FontName"
            + " /PingFangSC-Regular /Flags 4"
            + " /FontBBox"
            + " [0 -220 1000 920] /Ascent 880"
            + " /Descent -220 /CapHeight 700"
            + " /StemV 80 >>")))
        emit(cidObj, 0, objText(cidObj, 0, bytes(
            "<< /Type /Font /Subtype /CIDFontType2"
            + " /BaseFont /PingFangSC-Regular"
            + " /CIDSystemInfo"
            + " << /Registry (Adobe) /Ordering"
            + " (Identity) /Supplement 0 >>"
            + " /FontDescriptor \(descObj) 0 R"
            + " /DW 1000 /CIDToGIDMap /Identity >>")))
        emit(fontObj, 0, objText(fontObj, 0, bytes(
            "<< /Type /Font /Subtype /Type0"
            + " /BaseFont /PingFangSC-Regular"
            + " /Encoding"
            + " /Identity-H /DescendantFonts"
            + " [\(cidObj) 0 R] /ToUnicode"
            + " \(toUniObj) 0 R >>")))
        // 增量 xref + trailer（/Prev 指回原件段）。
        let xrefPos = out.count
        var xref = "xref\n"
        let nums = emitted.keys.sorted()
        var idx = 0
        while idx < nums.count {
            var j = idx
            while j + 1 < nums.count
                    && nums[j + 1] == nums[j] + 1 {
                j += 1
            }
            xref += "\(nums[idx]) \(j - idx + 1)\n"
            for k in idx...j {
                let e = emitted[nums[k]]!
                xref += "\(padNum(e.off, 10))"
                    + " \(padNum(e.gen, 5)) n \n"
            }
            idx = j + 1
        }
        out += bytes(xref)
        out += bytes(
            "trailer\n<< /Size \(st.size + 5)"
            + " /Root \(st.rootNum) \(st.rootGen) R"
            + " /Prev \(st.startxref) >>\nstartxref\n"
            + "\(xrefPos)\n%%EOF\n")
        // 自验：前缀恒等 + 链式重解析内容引用序。
        var reason2: String? = nil
        guard out.count > original.count,
              Array(out[0..<original.count]) == original,
              let st2 = parseStructure(
                out, chain: true, reject: &reason2),
              let info2 = pageChain(
                out, st2, reject: &reason2),
              info2.contents == info.contents + [streamObj],
              info2.suppFont == fontObj
        else { return (nil, "selfverify") }
        return (out, nil)
    }

    // ── 字节/记号层小工具 ──

    private static func bytes(
        _ s: String) -> [UInt8] {
        [UInt8](s.utf8)
    }

    private static func isWSByte(_ c: UInt8) -> Bool {
        c == 0 || c == 9 || c == 10 || c == 12
            || c == 13 || c == 32
    }

    private static func isDelim(_ c: UInt8) -> Bool {
        if isWSByte(c) { return true }
        switch c {
        case 0x28, 0x29, 0x3C, 0x3E, 0x5B, 0x5D,
             0x7B, 0x7D, 0x2F, 0x25:
            return true
        default:
            return false
        }
    }

    private static func skipWS(
        _ b: [UInt8], _ start: Int) -> Int {
        var i = start
        while i < b.count {
            let c = b[i]
            if isWSByte(c) { i += 1; continue }
            if c == 0x25 {
                while i < b.count && b[i] != 0x0A
                        && b[i] != 0x0D {
                    i += 1
                }
                continue
            }
            break
        }
        return i
    }

    private static func intAt(
        _ b: [UInt8], _ start: Int) -> (Int, Int)? {
        var i = start
        var neg = false
        if i < b.count && (b[i] == 0x2D || b[i] == 0x2B) {
            neg = b[i] == 0x2D
            i += 1
        }
        var val = 0
        var digits = 0
        while i < b.count && b[i] >= 0x30
                && b[i] <= 0x39 {
            val = val * 10 + Int(b[i] - 0x30)
            digits += 1
            i += 1
            if digits > 15 { return nil }
        }
        guard digits > 0 else { return nil }
        return (neg ? -val : val, i)
    }

    private static func find(
        _ b: [UInt8], _ needle: [UInt8], from: Int)
        -> Int? {
        guard !needle.isEmpty,
              b.count >= needle.count else {
            return nil
        }
        var i = max(from, 0)
        let last = b.count - needle.count
        while i <= last {
            if b[i] == needle[0] {
                var ok = true
                for k in 1..<needle.count
                where b[i + k] != needle[k] {
                    ok = false
                    break
                }
                if ok { return i }
            }
            i += 1
        }
        return nil
    }

    private static func lastFind(
        _ b: [UInt8], _ needle: [UInt8]) -> Int? {
        guard !needle.isEmpty,
              b.count >= needle.count else {
            return nil
        }
        var i = b.count - needle.count
        while i >= 0 {
            if b[i] == needle[0] {
                var ok = true
                for k in 1..<needle.count
                where b[i + k] != needle[k] {
                    ok = false
                    break
                }
                if ok { return i }
            }
            i -= 1
        }
        return nil
    }

    private static func matches(
        _ b: [UInt8], _ i: Int, _ s: String) -> Bool {
        let n = bytes(s)
        guard i + n.count <= b.count else {
            return false
        }
        for k in 0..<n.count where b[i + k] != n[k] {
            return false
        }
        return true
    }

    // ── PDF 值扫描（字典/数组/引用/名字/串） ──

    private struct ValSpan {
        var kind: Kind
        var range: Range<Int>
        enum Kind: Equatable {
            case ref(Int, Int)
            case dict
            case array
            case num
            case other
        }
    }

    private static func scanNameRange(
        _ b: [UInt8], _ i: Int) -> (Range<Int>, Int)? {
        guard i < b.count, b[i] == 0x2F else {
            return nil
        }
        var j = i + 1
        while j < b.count && !isDelim(b[j]) {
            j += 1
        }
        return (i + 1..<j, j)
    }

    private static func scanValue(
        _ b: [UInt8], _ start: Int) -> (ValSpan, Int)? {
        let i = skipWS(b, start)
        guard i < b.count else { return nil }
        let c = b[i]
        if c == 0x3C, i + 1 < b.count, b[i + 1] == 0x3C {
            var j = i + 2
            while true {
                j = skipWS(b, j)
                if j + 1 < b.count && b[j] == 0x3E
                    && b[j + 1] == 0x3E {
                    return (ValSpan(kind: .dict,
                        range: i..<j + 2), j + 2)
                }
                guard j < b.count, b[j] == 0x2F,
                      let (_, nj) = scanNameRange(b, j),
                      let (_, vEnd) = scanValue(b, nj)
                else { return nil }
                j = vEnd
            }
        }
        if c == 0x3C {
            var j = i + 1
            while j < b.count && b[j] != 0x3E {
                j += 1
            }
            guard j < b.count else { return nil }
            return (ValSpan(kind: .other,
                range: i..<j + 1), j + 1)
        }
        if c == 0x5B {
            var j = i + 1
            while true {
                j = skipWS(b, j)
                if j < b.count && b[j] == 0x5D {
                    return (ValSpan(kind: .array,
                        range: i..<j + 1), j + 1)
                }
                guard let (_, vEnd) = scanValue(b, j)
                else { return nil }
                j = vEnd
            }
        }
        if c == 0x28 {
            var j = i + 1
            var depth = 1
            while j < b.count && depth > 0 {
                if b[j] == 0x5C {
                    j += 2
                    continue
                }
                if b[j] == 0x28 { depth += 1 }
                else if b[j] == 0x29 { depth -= 1 }
                j += 1
            }
            guard depth == 0 else { return nil }
            return (ValSpan(kind: .other,
                range: i..<j), j)
        }
        if c == 0x2F {
            guard let (_, nj) = scanNameRange(b, i)
            else { return nil }
            return (ValSpan(kind: .other,
                range: i..<nj), nj)
        }
        if let (v1, j1) = intAt(b, i) {
            let j = skipWS(b, j1)
            if let (v2, j2) = intAt(b, j) {
                let k = skipWS(b, j2)
                if k < b.count && b[k] == 0x52 {
                    return (ValSpan(
                        kind: .ref(v1, v2),
                        range: i..<k + 1), k + 1)
                }
            }
            return (ValSpan(kind: .num,
                range: i..<j1), j1)
        }
        var j = i
        while j < b.count && !isDelim(b[j]) {
            j += 1
        }
        guard j > i else { return nil }
        return (ValSpan(kind: .other, range: i..<j), j)
    }

    private static func dictLookup(
        _ b: [UInt8], _ dict: Range<Int>,
        _ key: String) -> ValSpan? {
        let keyBytes = bytes(key)
        var j = dict.lowerBound + 2
        while j < dict.upperBound {
            j = skipWS(b, j)
            if j + 1 < b.count && b[j] == 0x3E
                && b[j + 1] == 0x3E {
                return nil
            }
            guard j < b.count, b[j] == 0x2F,
                  let (nameRange, nj) = scanNameRange(b, j),
                  let (val, vEnd) = scanValue(b, nj)
            else { return nil }
            if Array(b[nameRange]) == keyBytes {
                return val
            }
            j = vEnd
        }
        return nil
    }

    private static func arrayRefs(
        _ b: [UInt8], _ range: Range<Int>)
        -> [(Int, Int)] {
        var out: [(Int, Int)] = []
        var j = range.lowerBound + 1
        while j < range.upperBound {
            j = skipWS(b, j)
            if j < b.count && b[j] == 0x5D { break }
            guard let (val, vEnd) = scanValue(b, j)
            else { break }
            if case .ref(let n, let g) = val.kind {
                out.append((n, g))
            }
            j = vEnd
        }
        return out
    }

    // ── 结构解析（xref 表 + trailer + 对象体） ──

    private struct Structure {
        var entries: [Int: (off: Int, gen: Int)]
        var rootNum: Int
        var rootGen: Int
        var size: Int
        var startxref: Int
    }

    /// chain=false：原件须为单修订（有 /Prev 即
    /// 不合）；chain=true：沿 /Prev 合并各修订段
    /// xref（新段优先），供叠加后自验重解析。
    /// reject 回填被拒守卫具名码（fix_pdf_append_
    /// realdevice 决策记行面；只读面传哑元弃置）。
    private static func parseStructure(
        _ b: [UInt8], chain: Bool,
        reject: inout String?) -> Structure? {
        guard let sxPos = lastFind(b, bytes("startxref")),
              let (sxVal, _) = intAt(
                b, skipWS(b, sxPos + 9)),
              sxVal >= 0, sxVal < b.count else {
            reject = "structure.no-startxref"
            return nil
        }
        var merged: [Int: (off: Int, gen: Int)] = [:]
        var root: (num: Int, gen: Int)? = nil
        var size = 0
        var offset = sxVal
        var hops = 0
        while true {
            hops += 1
            guard hops <= 8 else {
                reject = "structure.xref-parse"
                return nil
            }
            guard matches(b, offset, "xref") else {
                // startxref 落点不是 xref 表关键字
                // ——xref 流形态（/Type /XRef 对象）
                // 的签名，经典表解析在此断点。
                reject = "structure.xref-not-table"
                return nil
            }
            var i = offset + 4
            var trailerDict: Range<Int>? = nil
            while trailerDict == nil {
                i = skipWS(b, i)
                if matches(b, i, "trailer") {
                    guard let (tv, _) = scanValue(b, i + 7),
                          tv.kind == .dict else {
                        reject = "structure.trailer-parse"
                        return nil
                    }
                    trailerDict = tv.range
                    break
                }
                guard let (first, i1) = intAt(b, i),
                      let (count, i2) = intAt(
                        b, skipWS(b, i1)),
                      count >= 0, count < 100000 else {
                    reject = "structure.xref-parse"
                    return nil
                }
                i = i2
                for k in 0..<count {
                    guard let (off, j1) = intAt(
                            b, skipWS(b, i)),
                          let (gen, j2) = intAt(
                            b, skipWS(b, j1)) else {
                        reject = "structure.xref-parse"
                        return nil
                    }
                    let li = skipWS(b, j2)
                    guard li < b.count,
                          b[li] == 0x6E || b[li] == 0x66
                    else {
                        reject = "structure.xref-parse"
                        return nil
                    }
                    if b[li] == 0x6E
                        && merged[first + k] == nil {
                        merged[first + k] = (off, gen)
                    }
                    i = li + 1
                }
            }
            guard let td = trailerDict else {
                reject = "structure.trailer-parse"
                return nil
            }
            if dictLookup(b, td, "Encrypt") != nil {
                reject = "structure.encrypt"
                return nil
            }
            if root == nil {
                guard let rv = dictLookup(b, td, "Root"),
                      case .ref(let rn, let rg) = rv.kind,
                      let sv = dictLookup(b, td, "Size"),
                      let (sz, _) = intAt(
                        b, sv.range.lowerBound) else {
                    reject = "structure.no-root"
                    return nil
                }
                root = (rn, rg)
                size = sz
            }
            if let pv = dictLookup(b, td, "Prev") {
                guard chain else {
                    reject = "structure.prev-present"
                    return nil
                }
                guard let (p, _) = intAt(
                        b, pv.range.lowerBound),
                      p >= 0, p < b.count else {
                    reject = "structure.xref-parse"
                    return nil
                }
                offset = p
                continue
            }
            break
        }
        guard let r = root else {
            reject = "structure.no-root"
            return nil
        }
        return Structure(entries: merged,
            rootNum: r.num, rootGen: r.gen,
            size: size, startxref: sxVal)
    }

    /// 对象体（字典对象专用：体 = 首个 endobj
    /// 前的字节、尾空白裁除）+ 头内声明 gen。
    private static func objectBody(
        _ b: [UInt8], _ st: Structure, _ num: Int)
        -> (body: [UInt8], gen: Int)? {
        guard let e = st.entries[num] else {
            return nil
        }
        guard let (n1, i1) = intAt(b, e.off), n1 == num,
              let (g1, i2) = intAt(b, skipWS(b, i1))
        else { return nil }
        let oi = skipWS(b, i2)
        guard matches(b, oi, "obj") else { return nil }
        let bodyStart = oi + 3
        guard let endPos = find(
                b, bytes("endobj"), from: bodyStart)
        else { return nil }
        var body = Array(b[bodyStart..<endPos])
        while let last = body.last, isWSByte(last) {
            body.removeLast()
        }
        return (body, g1)
    }

    private struct PageInfo {
        var pageNum: Int
        var pageGen: Int
        var pageBody: [UInt8]
        var contents: [Int]
        var contentsSpan: ValSpan
        // /Font 子字典落点：所在对象体与字典跨
        // 度（体内坐标）。fontCreate = 资源内无
        // /Font 条目，fontDict 指资源字典本身、
        // 须在其中新建 /Font 条目。
        var fontBody: [UInt8]
        var fontNum: Int
        var fontGen: Int
        var fontDict: Range<Int>
        var fontCreate: Bool
        // 自验读面：/MNSUPP 已注册到的字体对象
        // 号（未注册回 nil）。
        var suppFont: Int?
    }

    /// /MNSUPP 在字体字典中注册到的对象号。
    private static func suppFontIn(
        _ body: [UInt8], _ fontDict: Range<Int>)
        -> Int? {
        guard let v = dictLookup(body, fontDict, "MNSUPP"),
              case .ref(let n, _) = v.kind else {
            return nil
        }
        return n
    }

    /// Root → Pages → 单 Kid 页 → /Contents 与
    /// /Resources → /Font 子字典落点（资源页内
    /// 优先、父节点继承兜底；资源/字体字典形态
    /// 各分直接字典与对象引用两路）。reject 回
    /// 填被拒守卫具名码（chain.* 面）。
    private static func pageChain(
        _ b: [UInt8], _ st: Structure,
        reject: inout String?) -> PageInfo? {
        guard let (rootBody, _) = objectBody(
                b, st, st.rootNum),
              let (rootVal, _) = scanValue(rootBody, 0),
              rootVal.kind == .dict,
              let pagesVal = dictLookup(
                rootBody, rootVal.range, "Pages"),
              case .ref(let pagesNum, _) = pagesVal.kind
        else {
            reject = "chain.root"
            return nil
        }
        guard let (pagesBody, pagesGen) = objectBody(
                b, st, pagesNum),
              let (pagesVal, _) = scanValue(pagesBody, 0),
              pagesVal.kind == .dict,
              let kidsVal = dictLookup(
                pagesBody, pagesVal.range, "Kids"),
              kidsVal.kind == .array else {
            reject = "chain.pages"
            return nil
        }
        let kids = arrayRefs(pagesBody, kidsVal.range)
        guard kids.count == 1 else {
            reject = "chain.kids-count"
            return nil
        }
        let pageNum = kids[0].0
        guard let (pageBody, pageGen) = objectBody(
                b, st, pageNum),
              let (pageVal, _) = scanValue(pageBody, 0),
              pageVal.kind == .dict,
              let contentsVal = dictLookup(
                pageBody, pageVal.range, "Contents")
        else {
            reject = "chain.page"
            return nil
        }
        let contents: [Int]
        switch contentsVal.kind {
        case .ref(let n, _):
            contents = [n]
        case .array:
            contents = arrayRefs(
                pageBody, contentsVal.range).map { $0.0 }
        default:
            reject = "chain.contents-kind"
            return nil
        }
        guard !contents.isEmpty else {
            reject = "chain.contents-empty"
            return nil
        }
        // 资源字典候选（首个命中为准）：(所在体,
        // 字典跨度, 对象号, gen)。
        var resCand: (body: [UInt8], dict: Range<Int>,
                      num: Int, gen: Int)? = nil
        for (body, dict, num, gen) in [
            (pageBody, pageVal.range, pageNum, pageGen),
            (pagesBody, pagesVal.range, pagesNum, pagesGen),
        ] {
            guard let rv = dictLookup(body, dict, "Resources")
            else { continue }
            switch rv.kind {
            case .dict:
                resCand = (body, rv.range, num, gen)
            case .ref(let rn, _):
                guard let (rb, rg) = objectBody(b, st, rn),
                      let (rbv, _) = scanValue(rb, 0),
                      rbv.kind == .dict else {
                    reject = "chain.resources-body"
                    return nil
                }
                resCand = (rb, rbv.range, rn, rg)
            default:
                reject = "chain.resources-kind"
                return nil
            }
            break
        }
        guard let cand = resCand else {
            reject = "chain.resources-missing"
            return nil
        }
        func makeInfo(
            fontBody: [UInt8], fontNum: Int,
            fontGen: Int, fontDict: Range<Int>,
            fontCreate: Bool) -> PageInfo {
            PageInfo(
                pageNum: pageNum, pageGen: pageGen,
                pageBody: pageBody, contents: contents,
                contentsSpan: contentsVal,
                fontBody: fontBody, fontNum: fontNum,
                fontGen: fontGen, fontDict: fontDict,
                fontCreate: fontCreate,
                suppFont: fontCreate
                    ? nil
                    : suppFontIn(fontBody, fontDict))
        }
        guard let fv = dictLookup(
            cand.body, cand.dict, "Font") else {
            // 资源内无 /Font：落点 = 资源字典本身。
            return makeInfo(
                fontBody: cand.body, fontNum: cand.num,
                fontGen: cand.gen, fontDict: cand.dict,
                fontCreate: true)
        }
        switch fv.kind {
        case .dict:
            return makeInfo(
                fontBody: cand.body, fontNum: cand.num,
                fontGen: cand.gen, fontDict: fv.range,
                fontCreate: false)
        case .ref(let fn, _):
            guard let (fb, fg) = objectBody(b, st, fn),
                  let (fbv, _) = scanValue(fb, 0),
                  fbv.kind == .dict else {
                reject = "chain.font-body"
                return nil
            }
            return makeInfo(
                fontBody: fb, fontNum: fn, fontGen: fg,
                fontDict: fbv.range, fontCreate: false)
        default:
            reject = "chain.font-kind"
            return nil
        }
    }

    private static func applyPatches(
        _ body: [UInt8],
        _ patches: [(Range<Int>, [UInt8])]) -> [UInt8] {
        var out = body
        for (range, repl) in patches.sorted(
            by: { $0.0.lowerBound > $1.0.lowerBound }) {
            out.replaceSubrange(range, with: repl)
        }
        return out
    }

    // ── 数值/编码 ──

    /// PDF 数值：三位小数去尾零。
    private static func fmtNum(_ v: Double) -> String {
        if v == 0 { return "0" }
        let neg = v < 0
        let scaled = Int((abs(v) * 1000.0).rounded())
        if scaled == 0 { return "0" }
        let ip = scaled / 1000
        let fp = scaled % 1000
        var out = (neg ? "-" : "") + String(ip)
        if fp != 0 {
            var fs = String(fp)
            while fs.count < 3 { fs = "0" + fs }
            while fs.hasSuffix("0") { fs.removeLast() }
            out += "." + fs
        }
        return out
    }

    private static func hex4(_ v: UInt32) -> String {
        let d: [Character] = ["0", "1", "2", "3", "4",
            "5", "6", "7", "8", "9", "A", "B", "C",
            "D", "E", "F"]
        var s = ""
        s.append(d[Int((v >> 12) & 0xF)])
        s.append(d[Int((v >> 8) & 0xF)])
        s.append(d[Int((v >> 4) & 0xF)])
        s.append(d[Int(v & 0xF)])
        return s
    }

    private static func hexEncode(_ s: String) -> String {
        var out = ""
        for sc in s.unicodeScalars {
            out += hex4(sc.value)
        }
        return out
    }

    private static func padNum(
        _ v: Int, _ width: Int) -> String {
        var s = String(v)
        while s.count < width { s = "0" + s }
        return s
    }

    /// ToUnicode CMap：Identity 口径 bfchar
    /// （CID = 码位、映射回自身），百条分块。
    private static func buildCMap(
        _ scalars: [UInt32]) -> [UInt8] {
        var s = "/CIDInit /ProcSet findresource begin\n"
            + "12 dict begin\nbegincmap\n"
            + "/CIDSystemInfo << /Registry (Adobe)"
            + " /Ordering (UCS) /Supplement 0 >> def\n"
            + "/CMapName /Adobe-Identity-UCS def\n"
            + "/CMapType 2 def\n1 begincodespace\n"
            + "<0000> <FFFF>\nendcodespace\n"
        var idx = 0
        while idx < scalars.count {
            let chunk = scalars[
                idx..<min(idx + 100, scalars.count)]
            s += "\(chunk.count) beginbfchar\n"
            for v in chunk {
                s += "<\(hex4(v))> <\(hex4(v))>\n"
            }
            s += "endbfchar\n"
            idx += 100
        }
        s += "endcmap\nCMapName currentdict /CMap"
            + " defineresource pop\nend\nend\n"
        return bytes(s)
    }
}
// ── PURE-CORE-END ──

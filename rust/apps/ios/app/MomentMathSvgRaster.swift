// 公式 SVG 原生栅格面（refactor_math_jsc_svg
// §3.3）：MathJax SVG 子集（§0.4 方言普查为
// 界：svg/defs/g/path/use/rect/line/text 元
// 素、路径命令 M L H V Q T Z、变换 translate/
// scale）→ CGPath 原生绘制 + <text> 段
// CoreText 兜底。与图片漏斗的 SVG 光栅件零关
// 系、零共享（其形态不在本线范围，§0.5 #16）。
// 子集外构造（三次曲线/弧/未注册 use/未知
// fill）一律回 nil——store 映射 reason=
// raster 的诚实失败，不静默渲错。
import CoreText
import Foundation
import UIKit

enum MathSvgRaster {

    /// 栅格化（在 store 的 math.render 队列上
    /// 调用）：color = currentColor 的喂色
    /// （trait 解析后的正文色，E12）；scale =
    /// 设备倍率。成图点尺寸 = (m.width, m.height)。
    static func rasterize(_ m: MathSvg,
                          color: UIColor,
                          scale: CGFloat) -> UIImage? {
        guard m.width > 0, m.height > 0,
              let data = m.svg.data(using: .utf8),
              let root = SvgTree.parse(data),
              root.name == "svg",
              let vb = viewBox(root),
              vb.w > 0, vb.h > 0
        else { return nil }
        var defs: [String: SvgNode] = [:]
        collectDefs(root, into: &defs)
        let kx = m.width / vb.w
        let ky = m.height / vb.h
        let base = Mat(a: kx, b: 0, c: 0, d: ky,
                       e: -vb.x * kx, f: -vb.y * ky)
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = scale
        fmt.opaque = false
        let size = CGSize(width: m.width,
                          height: m.height)
        let renderer = UIGraphicsImageRenderer(
            size: size, format: fmt)
        var failed = false
        let img = renderer.image { rc in
            let ctx = rc.cgContext
            var st = PenState(
                fill: SvgPaint.color(color),
                stroke: nil, strokeWidth: 1)
            if !draw(root, mat: base, state: &st,
                     defs: defs, ctx: ctx,
                     textColor: color) {
                failed = true
            }
        }
        return failed ? nil : img
    }

    // MARK: - SVG 树（XMLParser SAX 建树）

    private static func viewBox(_ root: SvgNode)
        -> (x: CGFloat, y: CGFloat,
            w: CGFloat, h: CGFloat)? {
        guard let s = root.attrs["viewBox"] else {
            return nil
        }
        let parts = s.split(whereSeparator: {
            $0 == " " || $0 == ","
        }).compactMap { Double($0) }
        guard parts.count == 4 else { return nil }
        return (CGFloat(parts[0]), CGFloat(parts[1]),
                CGFloat(parts[2]), CGFloat(parts[3]))
    }

    private static func collectDefs(
        _ node: SvgNode,
        into defs: inout [String: SvgNode]) {
        if node.name == "defs" {
            for c in node.children {
                if let id = c.attrs["id"] {
                    defs[id] = c
                }
            }
        }
        for c in node.children {
            collectDefs(c, into: &defs)
        }
    }

    // MARK: - 绘制状态（fill/stroke 继承链）

    private struct PenState {
        var fill: CGColor?
        var stroke: CGColor?
        var strokeWidth: CGFloat
    }

    private static func applyAttrs(
        _ node: SvgNode, to st: inout PenState,
        textColor: UIColor) -> Bool {
        if let f = node.attrs["fill"] {
            if f.trimmingCharacters(
                in: .whitespaces) == "none" {
                st.fill = nil
            } else {
                guard let p = SvgPaint.parse(
                    f, current: textColor) else {
                    return false
                }
                st.fill = p
            }
        }
        if let s = node.attrs["stroke"] {
            if s.trimmingCharacters(
                in: .whitespaces) == "none" {
                st.stroke = nil
            } else {
                guard let p = SvgPaint.parse(
                    s, current: textColor) else {
                    return false
                }
                st.stroke = p
            }
        }
        if let w = node.attrs["stroke-width"],
           let d = Double(w) {
            st.strokeWidth = CGFloat(d)
        }
        return true
    }

    private static func draw(
        _ node: SvgNode, mat: Mat,
        state: inout PenState,
        defs: [String: SvgNode],
        ctx: CGContext,
        textColor: UIColor) -> Bool {
        var st = state
        guard applyAttrs(node, to: &st,
                         textColor: textColor)
        else { return false }
        var m = mat
        if let t = node.attrs["transform"] {
            guard let local = Mat.parseTransform(t)
            else { return false }
            m = mat * local
        }
        switch node.name {
        case "svg", "g":
            for c in node.children {
                if !draw(c, mat: m, state: &st,
                         defs: defs, ctx: ctx,
                         textColor: textColor) {
                    return false
                }
            }
            return true
        case "defs", "title":
            return true
        case "path":
            guard let d = node.attrs["d"],
                  let path = SvgPath.build(d)
            else { return false }
            return paint(path, mat: m, state: st,
                         ctx: ctx)
        case "use":
            let href = node.attrs["href"]
                ?? node.attrs["xlink:href"] ?? ""
            guard href.hasPrefix("#"),
                  let def = defs[
                    String(href.dropFirst())],
                  def.name == "path",
                  let d = def.attrs["d"],
                  let path = SvgPath.build(d)
            else { return false }
            var um = m
            let ux = Double(node.attrs["x"] ?? "") ?? 0
            let uy = Double(node.attrs["y"] ?? "") ?? 0
            if ux != 0 || uy != 0 {
                um = m * Mat(a: 1, b: 0, c: 0, d: 1,
                             e: CGFloat(ux),
                             f: CGFloat(uy))
            }
            return paint(path, mat: um, state: st,
                         ctx: ctx)
        case "rect":
            let x = CGFloat(Double(
                node.attrs["x"] ?? "") ?? 0)
            let y = CGFloat(Double(
                node.attrs["y"] ?? "") ?? 0)
            let w = CGFloat(Double(
                node.attrs["width"] ?? "") ?? 0)
            let h = CGFloat(Double(
                node.attrs["height"] ?? "") ?? 0)
            guard w > 0, h > 0 else { return true }
            let path = CGMutablePath()
            path.addRect(CGRect(x: x, y: y,
                                width: w, height: h))
            return paint(path, mat: m, state: st,
                         ctx: ctx)
        case "line":
            let path = CGMutablePath()
            path.move(to: CGPoint(
                x: CGFloat(Double(
                    node.attrs["x1"] ?? "") ?? 0),
                y: CGFloat(Double(
                    node.attrs["y1"] ?? "") ?? 0)))
            path.addLine(to: CGPoint(
                x: CGFloat(Double(
                    node.attrs["x2"] ?? "") ?? 0),
                y: CGFloat(Double(
                    node.attrs["y2"] ?? "") ?? 0)))
            return paint(path, mat: m, state: st,
                         ctx: ctx)
        case "text":
            return drawText(node, mat: m, state: st,
                            ctx: ctx)
        default:
            // 子集外元素：有子则按组续走（容
            // MathJax 的 data-* 包装层），叶子
            // 未知元素渲空不可接受 → 失败。
            if node.children.isEmpty { return false }
            for c in node.children {
                if !draw(c, mat: m, state: &st,
                         defs: defs, ctx: ctx,
                         textColor: textColor) {
                    return false
                }
            }
            return true
        }
    }

    private static func paint(
        _ path: CGPath, mat: Mat, state: PenState,
        ctx: CGContext) -> Bool {
        var affine = mat.affine
        guard let transformed = path.copy(
            using: &affine) else { return false }
        if let fill = state.fill {
            ctx.addPath(transformed)
            ctx.setFillColor(fill)
            ctx.fillPath()
        }
        if let stroke = state.stroke,
           state.strokeWidth > 0 {
            ctx.addPath(transformed)
            ctx.setStrokeColor(stroke)
            ctx.setLineWidth(
                state.strokeWidth * mat.uniformScale)
            ctx.strokePath()
        }
        return true
    }

    /// <text> 段 CoreText 兜底（§0.4 硬需
    /// 求）：MathJax 对文本段出系统字体形（非
    /// 路径），字形由系统 serif 出（CJK 经字
    /// 体级联落 PingFang，与现行文本段同理）。
    /// 元素自带 scale(1,-1) 抵根组翻转——合成
    /// 变换后按 y-up 约定以 CTLine 绘制（基线
    /// 在元素 (x, y)、本地字号经变换缩放）。
    private static func drawText(
        _ node: SvgNode, mat: Mat, state: PenState,
        ctx: CGContext) -> Bool {
        let str = node.text
            .trimmingCharacters(in: .whitespaces)
        guard !str.isEmpty else { return true }
        let fontSize = CGFloat(Double(
            node.attrs["font-size"]?
                .replacingOccurrences(
                    of: "px", with: "") ?? "")
            ?? 1000)
        let desc0 = UIFontDescriptor
            .preferredFontDescriptor(
                withTextStyle: .body)
        var desc = desc0.withDesign(.serif) ?? desc0
        let variant = node.attrs["data-variant"]
            ?? ""
        var traits: UIFontDescriptor.SymbolicTraits
            = []
        if variant.contains("bold") {
            traits.insert(.traitBold)
        }
        if variant.contains("italic") {
            traits.insert(.traitItalic)
        }
        if !traits.isEmpty,
           let d2 = desc.withSymbolicTraits(traits) {
            desc = d2
        }
        let font = UIFont(descriptor: desc,
                          size: fontSize)
        let color = state.fill ?? UIColor.black
            .cgColor
        let attr = NSAttributedString(
            string: str,
            attributes: [
                .font: font,
                .foregroundColor:
                    UIColor(cgColor: color),
            ])
        let line = CTLineCreateWithAttributedString(
            attr)
        let x = CGFloat(Double(
            node.attrs["x"] ?? "") ?? 0)
        let y = CGFloat(Double(
            node.attrs["y"] ?? "") ?? 0)
        ctx.saveGState()
        ctx.concatenate(mat.affine)
        ctx.scaleBy(x: 1, y: -1)
        ctx.textPosition = CGPoint(x: x, y: -y)
        ctx.setFillColor(color)
        CTLineDraw(line, ctx)
        ctx.restoreGState()
        return true
    }
}

/// SVG paint 值：currentColor → 喂入正文色；
/// red 与 #hex 按字面；"none" 由 applyAttrs
/// 特判置 nil（不经本解析）；子集外色值回
/// nil = 整体栅格失败（诚实失败面）。
enum SvgPaint {
    static func color(_ u: UIColor) -> CGColor {
        u.cgColor
    }

    static func parse(_ raw: String,
                      current: UIColor) -> CGColor? {
        let s = raw.trimmingCharacters(
            in: .whitespaces)
        if s == "currentColor" {
            return current.cgColor
        }
        if s == "red" {
            return UIColor(red: 1, green: 0,
                           blue: 0, alpha: 1).cgColor
        }
        if s.hasPrefix("#") {
            let hex = String(s.dropFirst())
            var v: UInt64 = 0
            guard Scanner(string: hex)
                .scanHexInt64(&v) else {
                return nil
            }
            if hex.count == 6 {
                return UIColor(
                    red: CGFloat((v >> 16) & 0xFF)
                        / 255,
                    green: CGFloat((v >> 8) & 0xFF)
                        / 255,
                    blue: CGFloat(v & 0xFF) / 255,
                    alpha: 1).cgColor
            }
            if hex.count == 3 {
                let r = (v >> 8) & 0xF
                let g = (v >> 4) & 0xF
                let b = v & 0xF
                return UIColor(
                    red: CGFloat(r * 17) / 255,
                    green: CGFloat(g * 17) / 255,
                    blue: CGFloat(b * 17) / 255,
                    alpha: 1).cgColor
            }
            return nil
        }
        return nil
    }
}

/// 仿射矩阵（SVG 列向量约定，x' = ax + cy +
/// e，y' = bx + dy + f；与 CGAffineTransform
/// 分量同构）。合成 = 父 * 子（子先作用于点）。
struct Mat {
    var a: CGFloat, b: CGFloat, c: CGFloat
    var d: CGFloat, e: CGFloat, f: CGFloat

    var affine: CGAffineTransform {
        CGAffineTransform(a: a, b: b, c: c,
                          d: d, tx: e, ty: f)
    }

    /// 均匀缩放估计（描边宽换算）：行列式开
    /// 方（翻转不改变绝对值）。
    var uniformScale: CGFloat {
        sqrt(abs(a * d - b * c))
    }

    static func * (l: Mat, r: Mat) -> Mat {
        Mat(a: l.a * r.a + l.c * r.b,
            b: l.b * r.a + l.d * r.b,
            c: l.a * r.c + l.c * r.d,
            d: l.b * r.c + l.d * r.d,
            e: l.a * r.e + l.c * r.f + l.e,
            f: l.b * r.e + l.d * r.f + l.f)
    }

    /// transform 属性解析（translate/scale/
    /// matrix/rotate，空白/逗号分隔）。
    static func parseTransform(_ s: String)
        -> Mat? {
        var result = Mat(a: 1, b: 0, c: 0,
                         d: 1, e: 0, f: 0)
        var rest = Substring(s)
        while let open = rest.firstIndex(of: "(") {
            let name = rest[..<open]
                .trimmingCharacters(
                    in: .whitespaces)
            guard let close = rest[open...]
                .firstIndex(of: ")") else {
                return nil
            }
            let args = rest[rest.index(
                after: open)..<close]
                .split(whereSeparator: {
                    $0 == " " || $0 == ","
                        || $0 == "\t" || $0 == "\n"
                }).compactMap { Double($0) }
            let m: Mat
            switch name {
            case "translate":
                guard args.count >= 1 else {
                    return nil
                }
                m = Mat(a: 1, b: 0, c: 0, d: 1,
                        e: CGFloat(args[0]),
                        f: CGFloat(args.count > 1
                            ? args[1] : 0))
            case "scale":
                guard args.count >= 1 else {
                    return nil
                }
                let sx = CGFloat(args[0])
                let sy = CGFloat(args.count > 1
                    ? args[1] : args[0])
                m = Mat(a: sx, b: 0, c: 0, d: sy,
                        e: 0, f: 0)
            case "matrix":
                guard args.count == 6 else {
                    return nil
                }
                m = Mat(a: CGFloat(args[0]),
                        b: CGFloat(args[1]),
                        c: CGFloat(args[2]),
                        d: CGFloat(args[3]),
                        e: CGFloat(args[4]),
                        f: CGFloat(args[5]))
            case "rotate":
                guard args.count >= 1 else {
                    return nil
                }
                let rad = CGFloat(args[0])
                    * .pi / 180
                let rot = Mat(a: cos(rad),
                              b: sin(rad),
                              c: -sin(rad),
                              d: cos(rad),
                              e: 0, f: 0)
                if args.count >= 3 {
                    let cx = CGFloat(args[1])
                    let cy = CGFloat(args[2])
                    m = Mat(a: 1, b: 0, c: 0, d: 1,
                            e: cx, f: cy) * rot
                        * Mat(a: 1, b: 0, c: 0,
                              d: 1, e: -cx, f: -cy)
                } else {
                    m = rot
                }
            default:
                return nil
            }
            result = result * m
            rest = rest[rest.index(after: close)...]
        }
        return result
    }
}

/// SVG 路径数据子集解析（M L H V Q T Z 及小
/// 写相对形）：三次曲线/弧命令回 nil（子集
/// 外，§0.4 普查为界）。
enum SvgPath {
    static func build(_ d: String) -> CGPath? {
        let chars = Array(d)
        var tokens: [Token] = []
        var i = 0
        enum Token {
            case cmd(Character)
            case num(CGFloat)
        }
        while i < chars.count {
            let c = chars[i]
            if c == " " || c == "," || c == "\t"
                || c == "\n" || c == "\r" {
                i += 1
                continue
            }
            if c.isLetter {
                tokens.append(.cmd(c))
                i += 1
                continue
            }
            // 数字：[+-]? digits [. digits] [eE..]
            var j = i
            var s = ""
            if j < chars.count,
               chars[j] == "-" || chars[j] == "+" {
                s.append(chars[j])
                j += 1
            }
            var seenDot = false
            var seenDigit = false
            while j < chars.count {
                let cc = chars[j]
                if cc.isNumber {
                    s.append(cc)
                    seenDigit = true
                    j += 1
                } else if cc == ".", !seenDot {
                    s.append(cc)
                    seenDot = true
                    j += 1
                } else {
                    break
                }
            }
            if j < chars.count,
               chars[j] == "e" || chars[j] == "E" {
                var k = j + 1
                var exp = "e"
                if k < chars.count,
                   chars[k] == "-" || chars[k] == "+" {
                    exp.append(chars[k])
                    k += 1
                }
                var expDigits = ""
                while k < chars.count,
                      chars[k].isNumber {
                    expDigits.append(chars[k])
                    k += 1
                }
                if !expDigits.isEmpty {
                    s += exp + expDigits
                    j = k
                }
            }
            guard seenDigit, let v = Double(s)
            else { return nil }
            tokens.append(.num(CGFloat(v)))
            i = j
        }

        let path = CGMutablePath()
        var idx = 0
        var cur = CGPoint.zero
        var subStart = CGPoint.zero
        var lastCtrl: CGPoint?
        var lastCmd: Character = " "
        func nextNum() -> CGFloat? {
            guard idx < tokens.count,
                  case .num(let v) = tokens[idx]
            else { return nil }
            idx += 1
            return v
        }
        func hasNum() -> Bool {
            guard idx < tokens.count,
                  case .num = tokens[idx] else {
                return false
            }
            return true
        }
        while idx < tokens.count {
            guard case .cmd(let raw) = tokens[idx]
            else { return nil }
            idx += 1
            let upper = Character(
                raw.uppercased())
            let rel = raw.isLowercase
            guard "MLHVQTZ".contains(upper) else {
                return nil // C/S/A 子集外
            }
            var cmd = upper
            var first = true
            repeat {
                switch cmd {
                case "M":
                    guard let x = nextNum(),
                          let y = nextNum() else {
                        return nil
                    }
                    var p = CGPoint(x: x, y: y)
                    if rel {
                        p = CGPoint(
                            x: cur.x + p.x,
                            y: cur.y + p.y)
                    }
                    if first {
                        path.move(to: p)
                        subStart = p
                    } else {
                        path.addLine(to: p)
                    }
                    cur = p
                    lastCtrl = nil
                    // M 后续坐标对 = 隐式 L。
                    cmd = "L"
                case "L":
                    guard let x = nextNum(),
                          let y = nextNum() else {
                        return nil
                    }
                    var p = CGPoint(x: x, y: y)
                    if rel {
                        p = CGPoint(
                            x: cur.x + p.x,
                            y: cur.y + p.y)
                    }
                    path.addLine(to: p)
                    cur = p
                    lastCtrl = nil
                case "H":
                    guard let x = nextNum() else {
                        return nil
                    }
                    let nx = rel ? cur.x + x : x
                    let p = CGPoint(x: nx, y: cur.y)
                    path.addLine(to: p)
                    cur = p
                    lastCtrl = nil
                case "V":
                    guard let y = nextNum() else {
                        return nil
                    }
                    let ny = rel ? cur.y + y : y
                    let p = CGPoint(x: cur.x, y: ny)
                    path.addLine(to: p)
                    cur = p
                    lastCtrl = nil
                case "Q":
                    guard let x1 = nextNum(),
                          let y1 = nextNum(),
                          let x = nextNum(),
                          let y = nextNum() else {
                        return nil
                    }
                    var cp = CGPoint(x: x1, y: y1)
                    var p = CGPoint(x: x, y: y)
                    if rel {
                        cp = CGPoint(
                            x: cur.x + cp.x,
                            y: cur.y + cp.y)
                        p = CGPoint(
                            x: cur.x + p.x,
                            y: cur.y + p.y)
                    }
                    path.addQuadCurve(to: p,
                                      control: cp)
                    lastCtrl = cp
                    cur = p
                case "T":
                    guard let x = nextNum(),
                          let y = nextNum() else {
                        return nil
                    }
                    var p = CGPoint(x: x, y: y)
                    if rel {
                        p = CGPoint(
                            x: cur.x + p.x,
                            y: cur.y + p.y)
                    }
                    let cp: CGPoint
                    if lastCmd == "Q" || lastCmd == "T",
                       let lc = lastCtrl {
                        cp = CGPoint(
                            x: 2 * cur.x - lc.x,
                            y: 2 * cur.y - lc.y)
                    } else {
                        cp = cur
                    }
                    path.addQuadCurve(to: p,
                                      control: cp)
                    lastCtrl = cp
                    cur = p
                case "Z":
                    path.closeSubpath()
                    cur = subStart
                    lastCtrl = nil
                default:
                    return nil
                }
                if cmd != "M" { lastCmd = cmd }
                else if !first { lastCmd = "L" }
                else { lastCmd = "M" }
                first = false
            } while hasNum() && cmd != "Z"
        }
        return path
    }
}

/// SVG 树节点（XMLParser 建树；text 收字符
/// 内容供 <text> 段）。
final class SvgNode {
    var name: String
    var attrs: [String: String] = [:]
    var children: [SvgNode] = []
    var text: String = ""
    init(_ name: String) { self.name = name }
}

final class SvgTree: NSObject, XMLParserDelegate {
    private var stack: [SvgNode] = []
    private var root: SvgNode?
    private var failed = false

    static func parse(_ data: Data) -> SvgNode? {
        let tree = SvgTree()
        let parser = XMLParser(data: data)
        parser.delegate = tree
        parser.shouldProcessNamespaces = false
        parser.shouldReportNamespacePrefixes = false
        guard parser.parse(), !tree.failed else {
            return nil
        }
        return tree.root
    }

    func parser(_ parser: XMLParser,
                didStartElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?,
                attributes: [String: String]) {
        let node = SvgNode(elementName)
        node.attrs = attributes
        if let parent = stack.last {
            parent.children.append(node)
        } else {
            root = node
        }
        stack.append(node)
    }

    func parser(_ parser: XMLParser,
                foundCharacters string: String) {
        stack.last?.text += string
    }

    func parser(_ parser: XMLParser,
                didEndElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?) {
        stack.removeLast()
    }

    func parser(_ parser: XMLParser,
                parseErrorOccurred parseError: Error) {
        failed = true
    }
}

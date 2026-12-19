// 公式 JSC 渲染面（refactor_math_jsc_svg §3.3）：
// JavaScriptCore 内 MathJax 3.2.2（TeX 输入
// 定制包表（逐包判别账见 impl_ipa_size_slim_
// 20261219.md）+ SVG 输出 fontCache=local +
// liteAdaptor，生产配置与语料验证配置逐项同
// 值，§3.0 硬约束）同步 tex → SVG——旧快照链
// 整类退役后的成像第一段：无视图、无承载、无
// 绘制等待，输出为确定性字节（资产胶水内已剥
// MJX 计数前缀）。上下文懒建于 store 的
// math.render 串行队列、终身禁锢该队列（JSC
// 对象非线程安全，§3.5）；资产 = assets/
// mathjax/mathjax-svg.js（打包脚本 rust/apps/
// ios/tools/build_mathjax_bundle.mjs 产出，
// VERSION 钉 3.2.2 + sha256 对账）。
import Foundation
import JavaScriptCore

/// convert 产物：SVG 串 + 点度量（E10：SVG
/// 的 ex 度量以字号/2 换算为点，与 §0.4 验证
/// 换算同式；descent = -vertical-align）。
struct MathSvg {
    var svg: String
    var width: CGFloat
    var height: CGFloat
    var descent: CGFloat
}

/// 渲染失败分面（store 映射 Diag reason）：
/// mjx = 排版错误（JS 抛错或 merror 后检）；
/// jscInit = 上下文/资产初始化失败（引擎置
/// 死、后续作业同面收口）。
enum MathRenderError: Error {
    case mjx
    case jscInit
}

final class MathJaxEngine {
    static let expectedVersion = "3.2.2"

    private var context: JSContext?
    private var convertFn: JSValue?
    private var lastException: String?
    private var dead = false

    /// 同步转换（只在 math.render 队列上调用，
    /// store 适配面单点调度）：入链归一化（裸
    /// & 转义，§3.1.1）→ JSC convert → 度量换
    /// 算。失败回 MathRenderError 分面。
    func convert(tex: String, display: Bool,
                 fontSize: CGFloat)
        -> Result<MathSvg, MathRenderError> {
        if dead { return .failure(.jscInit) }
        if context == nil {
            if case .failure(let e) = bootstrap() {
                return .failure(e)
            }
        }
        guard let fn = convertFn else {
            return .failure(.jscInit)
        }
        let norm = MathTexNormalize.normalize(tex)
        lastException = nil
        let res = fn.call(withArguments: [
            norm, display,
            Double(fontSize), Double(fontSize / 2),
        ])
        if lastException != nil {
            return .failure(.mjx)
        }
        guard let json = res?.toString(),
              let data = json.data(using: .utf8),
              let obj = try? JSONSerialization
                .jsonObject(with: data),
              let dict = obj as? [String: Any],
              let svg = dict["svg"] as? String,
              let wEx = (dict["wEx"] as? NSNumber)?
                .doubleValue,
              let hEx = (dict["hEx"] as? NSNumber)?
                .doubleValue
        else { return .failure(.mjx) }
        // merror 后检（E4 双检出的第二路）：格
        // 式错误已由资产 formatError 抛错，此
        // 路兜住绕过 formatError 的错误形态。
        if (dict["mjxError"] as? Bool) == true {
            return .failure(.mjx)
        }
        let ex = fontSize / 2
        let w = CGFloat(wEx) * ex
        let h = CGFloat(hEx) * ex
        let va = (dict["vaEx"] as? NSNumber)?
            .doubleValue ?? 0
        let descent = min(max(CGFloat(-va) * ex, 0), h)
        return .success(MathSvg(
            svg: svg, width: w, height: h,
            descent: descent))
    }

    /// 上下文懒建（首个作业付，§3.5）：资产读
    /// 取 + 求值 + 版本断言 + convert 函数在
    /// 位；任一环失败置死标记、全作业以
    /// jscInit 收口（红码呈现与旧 ffi 失败同
    /// 形）+ 记行判读。
    private func bootstrap()
        -> Result<Void, MathRenderError> {
        // 资产入包为 raw DEFLATE（包体瘦身：
        // 1.82MB 明文 → 约 0.62MB；仓内真源仍
        // 明文 js、构建期压缩，VERSION sha 对
        // 明文）。NSData .zlib 解的即 raw
        // DEFLATE（RFC1951，无 gzip 容器）。
        guard let url = Bundle.main.url(
                forResource: "mathjax-svg.js",
                withExtension: "deflate",
                subdirectory: "mathjax"),
              let packed = try? Data(
                contentsOf: url),
              let ctx = JSContext()
        else {
            dead = true
            DiagLog.shared.log(.error,
                "MATH jsc init failed reason=asset src=md-math")
            return .failure(.jscInit)
        }
        guard let raw = try? (packed as NSData)
                .decompressed(using: .zlib),
              let src = String(
                data: raw as Data, encoding: .utf8)
        else {
            dead = true
            DiagLog.shared.log(.error,
                "MATH jsc init failed reason=inflate src=md-math")
            return .failure(.jscInit)
        }
        ctx.exceptionHandler = { [weak self] _, exc in
            self?.lastException = exc?.toString()
        }
        lastException = nil
        ctx.evaluateScript(src)
        let ver = ctx.objectForKeyedSubscript(
            "__momentMathVersion")?.toString()
        let fn = ctx.objectForKeyedSubscript(
            "momentMathConvert")
        guard lastException == nil,
              ver == Self.expectedVersion,
              let fn, !fn.isUndefined, !fn.isNull
        else {
            dead = true
            DiagLog.shared.log(.error,
                "MATH jsc init failed reason=version "
                + "ver=\(ver ?? "nil") src=md-math")
            return .failure(.jscInit)
        }
        context = ctx
        convertFn = fn
        DiagLog.shared.log(.info,
            "MATH jsc init version="
            + "\(Self.expectedVersion)")
        return .success(())
    }
}

/// 裸 `&` 入链归一化（§3.1.1 定案，纯函数）：
/// MathJax 对环境外裸 & 报 Misplaced &，而
/// core 旧口径宽容渲为字面符——convert 前单
/// 点转义恢复等价（E6）。规则：① 已转义 \&
/// 不动；② \text{}/\mbox{} 参数内 & 不动；
/// ③ 对齐环境内 & 不动（环境集见 alignEnvs，
/// \begin/\end 栈判定、嵌套取最内层）；④ 其
/// 余裸 & → \&。转义只增反斜杠、其余字节不
/// 变；函数幂等（归一化后 tex 再过本函数恒
/// 等），store 以归一化后 tex 为缓存键真源。
enum MathTexNormalize {
    static let alignEnvs: Set<String> = [
        "array", "matrix", "pmatrix", "bmatrix",
        "Bmatrix", "vmatrix", "Vmatrix",
        "smallmatrix", "align", "aligned",
        "alignat", "alignedat", "split", "tabular",
    ]

    static func normalize(_ tex: String) -> String {
        let ch = Array(tex)
        var out: [Character] = []
        out.reserveCapacity(ch.count + 4)
        var envs: [String] = []
        // \text/\mbox 参数跨度：进入后按花括号
        // 深度计，归零退出；跨度内 & 原样。
        var textDepth = 0
        var i = 0
        func peek(_ off: Int) -> Character? {
            let j = i + off
            return j < ch.count ? ch[j] : nil
        }
        // 读命令名（i 指向反斜杠后首字符）：回
        // (名, 名末下标)；单字符命令名为空串。
        func readName() -> (String, Int) {
            var j = i
            var name = ""
            while j < ch.count, ch[j].isLetter {
                name.append(ch[j])
                j += 1
            }
            return (name, j)
        }
        // 读 {…} 组（i 指向 '{')：回 (内容, 组
        // 后下标)；不配平回 nil。
        func readGroup() -> (String, Int)? {
            guard peek(0) == "{" else { return nil }
            var j = i + 1
            var depth = 1
            var body = ""
            while j < ch.count {
                let c = ch[j]
                if c == "\\", j + 1 < ch.count {
                    body.append(c)
                    body.append(ch[j + 1])
                    j += 2
                    continue
                }
                if c == "{" { depth += 1 }
                if c == "}" {
                    depth -= 1
                    if depth == 0 {
                        return (body, j + 1)
                    }
                }
                body.append(c)
                j += 1
            }
            return nil
        }
        while i < ch.count {
            let c = ch[i]
            if textDepth > 0 {
                // 文本跨度内：只跟花括号深度与转
                // 义，& 与命令一律原样。
                if c == "\\", let n = peek(1) {
                    out.append(c)
                    out.append(n)
                    i += 2
                    continue
                }
                if c == "{" { textDepth += 1 }
                if c == "}" { textDepth -= 1 }
                out.append(c)
                i += 1
                continue
            }
            if c == "\\" {
                guard let n = peek(1) else {
                    out.append(c)
                    i += 1
                    continue
                }
                if !n.isLetter {
                    // 单字符命令（含 \&）：原样。
                    out.append(c)
                    out.append(n)
                    i += 2
                    continue
                }
                i += 1 // 吃反斜杠，i 落命令名首
                let (name, nameEnd) = readName()
                out.append("\\")
                out.append(contentsOf: name)
                i = nameEnd
                if name == "begin" || name == "end" {
                    if let (body, after) = readGroup() {
                        out.append("{")
                        out.append(contentsOf: body)
                        out.append("}")
                        let env = body
                            .trimmingCharacters(
                                in: .whitespaces)
                            .replacingOccurrences(
                                of: "*", with: "")
                        if name == "begin" {
                            envs.append(env)
                        } else if let idx = envs
                            .lastIndex(of: env) {
                            envs.removeSubrange(
                                idx..<envs.count)
                        }
                        i = after
                    }
                    continue
                }
                if name == "text" || name == "mbox" {
                    // 参数跨度入口：跳过空白后见
                    // '{' 即进入（'{' 本体在跨度计
                    // 深内消费）。
                    var j = i
                    while j < ch.count,
                          ch[j] == " " || ch[j] == "\t" {
                        j += 1
                    }
                    if j < ch.count, ch[j] == "{" {
                        out.append(contentsOf:
                            ch[i..<j])
                        out.append("{")
                        textDepth = 1
                        i = j + 1
                    }
                    continue
                }
                continue
            }
            if c == "&" {
                if let inner = envs.last,
                   alignEnvs.contains(inner) {
                    out.append(c)
                } else {
                    out.append("\\")
                    out.append("&")
                }
                i += 1
                continue
            }
            out.append(c)
            i += 1
        }
        return String(out)
    }
}

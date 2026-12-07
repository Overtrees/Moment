// MomentEditorModelMd.swift：EditorModel 作用域拆分（MD 预览解析面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    // ── MD 预览（E16 接线；解析走 core 同一解析器） ──
    /// 段落的 MD 分类（FFI md_classify；仅 paragraph
    /// 入判据，结果按文本缓存）。
    func mdKind(for block: BlockState) -> String {
        guard block.type == "paragraph" else { return "none" }
        if block.mdCacheText == block.text {
            return block.mdCacheKind
        }
        let kind = mdClassify(text: block.text)
        // 文本已变：先经失效单点作废旧解析树（清树与
        // 复位 done 同点，fix_md_cache_stale），再回
        // 填新文本与分类。漏复位 done 时，其后 mdBlocks
        // 会以「文本已对齐 + done 为真」命中空树。
        block.invalidateMdCache()
        block.mdCacheText = block.text
        block.mdCacheKind = kind
        return kind
    }

    /// 段落的 MD 解析树（FFI md_parse_json；元素为单键
    /// dict 或单元变体字符串如 "Divider"）。
    func mdBlocks(for block: BlockState) -> [Any] {
        if block.mdCacheText == block.text,
           block.mdCacheDone {
            return block.mdCacheBlocks
        }
        let json = mdParseJson(text: block.text)
        let arr = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        block.mdCacheText = block.text
        block.mdCacheBlocks = arr
        block.mdCacheDone = true
        // 解析实发记行（fix_math_render_chain）：
        // 只在真解析（缓存未命中）时记——块种类
        // 与公式段清单入账，预览呈现异常时据此
        // 分清「解析没出 Math 段」与「出了段但呈
        // 现链断」。缓存命中不记（呈现侧另有
        // branch/math 面判读）。
        var kinds: [String] = []
        var maths: [String] = []
        Self.mdParseSummary(arr, kinds: &kinds,
                            maths: &maths)
        DiagLog.shared.log(.trace,
            "MD parse \(block.id) n=\(arr.count) "
            + "kinds=\(kinds.joined(separator: ",")) "
            + "math=[\(maths.joined(separator: ","))]")
        return arr
    }

    /// 解析树摘要收集（MD parse 记行与行面 math
    /// 判读共用）：顶层块种类 + 全树 Math 段
    /// （tex 截 40 字、:i 行内 / :d 块级）。
    static func mdParseSummary(
        _ nodes: [Any], kinds: inout [String],
        maths: inout [String]) {
        for n in nodes {
            if let s = n as? String {
                kinds.append(s)
            } else if let d = n as? [String: Any],
                      let k = d.keys.first {
                kinds.append(k)
            }
            mdCollectMath(n, maths: &maths)
        }
    }

    private static func mdCollectMath(
        _ node: Any, maths: inout [String]) {
        if let d = node as? [String: Any] {
            if let mv = d["Math"] as? [String: Any],
               let tex = mv["tex"] as? String {
                // display 判别：行内段（InlineSeg）
                // 恒带 display 键；顶层块级 Math
                // （MdBlock::Math）无此键、语义恒
                // 块级——缺键即按块级计。
                let disp = (mv["display"] as? Bool)
                    ?? true
                maths.append(
                    String(tex.prefix(40))
                    + (disp ? ":d" : ":i"))
            }
            for v in d.values {
                mdCollectMath(v, maths: &maths)
            }
        } else if let a = node as? [Any] {
            for v in a { mdCollectMath(v, maths: &maths) }
        }
    }

    /// 行面 math 判读（fix_math_render_chain，
    /// editor.blockRow 的 math 状态源）：解析树
    /// 内每个公式段的呈现态——行内与块级均走
    /// MathImageStore 的 peek（无副作用、不触
    /// 发渲染请求：unrequested = 预览从未请求
    /// 过、pending = 已请求未落定、ready/
    /// failed = 终态）。块级支改判沿革
    /// （refactor_math_jsc_svg E16）：块级随
    /// 行内同换入 store（display 维度、字号恒
    /// 16 与块级呈现面同值）后，旧「块级恒记
    /// display」退役、改读 peek 三态。无公式
    /// 段回 "-"。判读面与呈现面分开：读态不
    /// 改态，场景/桥据此分清断点在哪一环。
    func mdMathSurfaceState(for block: BlockState)
        -> String {
        var maths: [(tex: String, display: Bool)] = []
        Self.mdCollectMathPairs(mdBlocks(for: block),
                                into: &maths)
        if maths.isEmpty { return "-" }
        let size = Marks.dynFont(size: 16).pointSize
        return maths.map { m in
            let st: String
            if m.display {
                switch MathImageStore.shared.peek(
                    tex: m.tex, fontSize: 16,
                    display: true) {
                case .ready: st = "ready"
                case .failed: st = "failed"
                case .pending: st = "pending"
                case nil: st = "unrequested"
                }
            } else {
                switch MathImageStore.shared.peek(
                    tex: m.tex, fontSize: size) {
                case .ready: st = "ready"
                case .failed: st = "failed"
                case .pending: st = "pending"
                case nil: st = "unrequested"
                }
            }
            return "\(m.tex)=\(st)"
        }.joined(separator: ",")
    }

    /// 行面 display 判读（fix_math_display_
    /// link，editor.blockRow 的 display 状态
    /// 源）：活承载实际入串的附件合计（MdDis-
    /// playRegistry，只由承载从其活 UITextView
    /// 同步）——与 math 键（store 态）成对区分
    /// 「图已生成」与「图已入串上屏」：math=
    /// ready 而 display=-/attach:0 = 呈现环
    /// 断。无活承载（编辑态/未挂载/纯块级公式
    /// 块）回 "-"。
    func mdDisplaySurfaceState(for block: BlockState)
        -> String {
        guard mdKind(for: block) != "none" else {
            return "-"
        }
        if let n = MdDisplayRegistry.shared
            .attachTotal(blockId: block.id) {
            return "attach:\(n)"
        }
        return "-"
    }

    /// 行面 video 判读（diag_gaps_fill，
    /// editor.blockRow 的 video 状态源）：视频
    /// 块活承载的呈现态（VideoPresentRegistry，
    /// 只由 VideoBlockView 登记/注销、读时从活
    /// holder 派生 poster/ready/playing/
    /// buffering/failed/nosource）。非视频块与
    /// 无活承载（未挂载）回 "-"，与 math/
    /// display 键同口径；与 VIDEO prepare/
    /// present 记行成对区分「备源成」与「呈
    /// 现达」。
    func videoSurfaceState(for block: BlockState)
        -> String {
        guard block.type == "video" else {
            return "-"
        }
        return VideoPresentRegistry.shared.state(
            blockId: block.id) ?? "-"
    }

    private static func mdCollectMathPairs(
        _ node: Any,
        into out: inout [(tex: String, display: Bool)]) {
        if let d = node as? [String: Any] {
            if let mv = d["Math"] as? [String: Any],
               let tex = mv["tex"] as? String {
                // display 缺键 = 顶层块级（见
                // mdCollectMath 同注）。
                out.append((tex: tex,
                            display: (mv["display"]
                                as? Bool) ?? true))
            }
            for v in d.values {
                mdCollectMathPairs(v, into: &out)
            }
        } else if let a = node as? [Any] {
            for v in a { mdCollectMathPairs(v, into: &out) }
        }
    }

    // ── MD 双态模型（fix_editor_md_dual_state，
    // 设计 §5.2 状态机：态由 (type, text, 会话)
    // 派生、不落盘不设新字段） ──

    /// 双态判据单点（§5.5）：段落 ∧ MD 分类非
    /// none ∧ 在编辑会话中（editing/focus 命中）
    /// = 编辑态。回车臂（两协调器）、骨架弱化
    /// 呈现、场景断言只调本点，不另写第二份。
    func isMdEditing(_ block: BlockState) -> Bool {
        block.type == "paragraph"
            && mdKind(for: block) != "none"
            && (editingBlockId == block.id
                || focusBlockId == block.id)
    }

    /// 渲染态判据（与 BlockRow.mdBranch 的
    /// preview 支同式）：段落 ∧ 分类非 none ∧
    /// 不在编辑会话。
    func isMdPreview(_ block: BlockState) -> Bool {
        block.type == "paragraph"
            && mdKind(for: block) != "none"
            && editingBlockId != block.id
            && focusBlockId != block.id
    }

    /// 编辑态回车 = 提交生效（§5.5 + 主线裁决
    /// ②辞焦）：只做派生事——记行、辞焦、尾随
    /// 空段物化；不回写、不修复用户文本（骨架
    /// 保护靠派生，§5.4）。辞焦经响应链 resign
    /// 走既有 didEndEditing 收口链（EDIT md
    /// leave + 物化同点）；无活承载时（驱动/模
    /// 型路直调）同点收敛兜底，防会话悬空。
    func commitMdEdit(_ block: BlockState) {
        DiagLog.shared.log(.info,
            "EDIT md commit \(block.id) "
            + "kind=\(mdKind(for: block))")
        // 聚焦请求收口走撤销单点（FR191）：提
        // 交 = 会话收口、与 done 同形——三元组
        // 清账 + 记行经 revokePendingFocus-
        // Request，不在此自清 focusBlockId 一
        // 元（0.9.122 合流门定罪：残留
        // pendingCaretOffset 会在下个仅置
        // focusBlockId 的请求（split/merge
        // 路）投递时优先夺位、光标落错偏移，
        // 且随后 didEndEditing 的目标限定撤销
        // 会因 focusBlockId 已空而早退、三元
        // 组永不清账）。
        revokePendingFocusRequest(via: "mdcommit")
        UIApplication.shared.sendAction(
            #selector(UIResponder
                .resignFirstResponder),
            to: nil, from: nil, for: nil)
        if editingBlockId == block.id {
            editingBlockId = nil
            materializeMdTrails()
        }
        scheduleSave()
    }

    /// MD 编辑态回车路由结果（F10 分歧消除，
    /// audit_md_menu_census_20261205 F10、用户
    /// 2026-12-05 22:22 批准，双端统一 Web AL
    /// 裁决）：commit = 提交转渲染态；newline =
    /// 原生续行（放行插入、留在编辑态）；next-
    /// Item = 列表续项（插入换行 + 下一项骨
    /// 架）；dropItem = 列表空项删行后提交。
    enum MdEnterRoute {
        case commit
        case newline
        case nextItem(prefix: String)
        case dropItem
    }

    /// 光标所在行全文（两协调器共用单点）：
    /// before 末行 + after 首行。
    static func mdCaretLine(before: String,
                            after: String) -> String {
        let head = before.components(
            separatedBy: "\n").last ?? ""
        let tail = after.components(
            separatedBy: "\n").first ?? ""
        return head + tail
    }

    /// 列表项行解析（Web mdItemOf 逐式镜像，
    /// 双端同规）：任务项 → 次项恒未勾选；子
    /// 弹恒「- 」；有序序号自增、定界恒「.」。
    /// 标记后至多一个空白归骨架、余为正文。
    /// 不合项形（续行等）回 nil。
    static func mdListItem(
        of line: String)
        -> (nextPrefix: String, body: String)? {
        let cs = Array(line)
        var i = 0
        while i < cs.count,
              cs[i] == " " || cs[i] == "\t" { i += 1 }
        let rest = Array(cs[i...])
        func body(_ r: [Character]) -> String {
            var b = r
            if b.first == " " || b.first == "\t" {
                b = Array(b.dropFirst())
            }
            return String(b)
        }
        if rest.count >= 5, rest[0] == "-",
           rest[1] == " ", rest[2] == "[",
           rest[4] == "]",
           rest[3] == " " || rest[3] == "x"
            || rest[3] == "X" {
            return ("- [ ] ",
                    body(Array(rest[5...])))
        }
        if rest.first == "-" {
            return ("- ", body(Array(rest[1...])))
        }
        var d = 0
        while d < rest.count, rest[d].isNumber {
            d += 1
        }
        if d > 0, d < rest.count, rest[d] == ".",
           let n = Int(String(rest[0..<d])) {
            return ("\(n + 1). ",
                    body(Array(rest[(d + 1)...])))
        }
        return nil
    }

    /// 回车分界单点（F10）：执行收口在
    /// mdEnterPerform、两协调器 MD 臂只调执
    /// 行单点（块面/游程面同位同式）；Shift
    /// 软换行在两协调器先行臂、不入本点
    /// （Web shiftKey 先行同序）。决策记行
    /// 恒发（四路可读：kind 区分代码空行提
    /// 交与代码续行）。
    func mdEnterRoute(for block: BlockState,
                      caretLine: String)
        -> MdEnterRoute {
        let kind = mdKind(for: block)
        let route: MdEnterRoute
        let name: String
        switch kind {
        case "code":
            // 代码：空行（去空白后为空）回车 =
            // 提交；非空行回车 = 原生续行。
            if caretLine.trimmingCharacters(
                in: .whitespaces).isEmpty {
                route = .commit
                name = "commit"
            } else {
                route = .newline
                name = "newline"
            }
        case "list":
            // 列表：非空项续项、空项删行提交；
            // 非项行（续行）原生续行。
            if let item = Self.mdListItem(
                of: caretLine) {
                if item.body.trimmingCharacters(
                    in: .whitespaces).isEmpty {
                    route = .dropItem
                    name = "drop-item"
                } else {
                    route = .nextItem(
                        prefix: item.nextPrefix)
                    name = "next-item"
                }
            } else {
                route = .newline
                name = "newline"
            }
        default:
            route = .commit
            name = "commit"
        }
        DiagLog.shared.log(.info,
            "EDIT md route \(block.id) "
            + "kind=\(kind) -> \(name)")
        return route
    }

    /// 回车执行单点（F10）：路由三路（提交/
    /// 续项/空项删行提交）在模型侧执行；续行
    /// 路不执行、回 true——原生插入须经协调
    /// 器本面记账放行（两面记账形不同：游程
    /// 面待同步账、单块面仅检查点），故执行
    /// 不下沉到无记账的共用路。回 false = 回
    /// 车已被消费、协调器须拦下。
    func mdEnterPerform(_ block: BlockState,
                        caretLine: String,
                        caretChar: Int) -> Bool {
        switch mdEnterRoute(for: block,
                            caretLine: caretLine) {
        case .commit:
            commitMdEdit(block)
            return false
        case .newline:
            return true
        case .nextItem(let prefix):
            mdEnterNextItem(block,
                caretChar: caretChar, prefix: prefix)
            return false
        case .dropItem:
            mdEnterDropItemAndCommit(block,
                caretChar: caretChar)
            return false
        }
    }

    /// 渲染态块下方落点（§5.6）：焦点移到紧随
    /// 块行首（文本块/列表首项）；紧随为原子块
    /// 等无文本面时在其前落一新空段承接。MD
    /// 块本身保持渲染态、不入编辑；落焦经现行
    /// focus 认领链弹键盘。
    func focusBelowMd(_ block: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0 === block }) else {
            // 身份守卫落空亦记行（桥景增补件，
            // audit_md_menu_census_20261205）：
            // 决策点不静默——捕获实例与活表不
            // 同一时 below 路在此留可读断点。
            DiagLog.shared.log(.info,
                "EDIT md below \(block.id) "
                + "-> stale-instance")
            return
        }
        var created = false
        let target: BlockState
        if i + 1 < blocks.count {
            let next = blocks[i + 1]
            if next.isList {
                target = next.itemStates.first ?? next
            } else if next.isText
                        || next.type == "paragraph" {
                target = next
            } else {
                target = trailingParagraph(after: block)
                created = true
            }
        } else {
            target = trailingParagraph(after: block)
            created = true
        }
        DiagLog.shared.log(.info,
            "EDIT md below \(block.id) -> "
            + "\(target.id)\(created ? " new" : "")")
        focusBlockId = target.id
        focusCaretEnd = false
        pendingCaretOffset = 0
        if created { scheduleSave() }
    }

    /// 渲染态待办勾选（主线裁决③：勾选钮保持
    /// 可点）：呈现是源文本的派生，翻第 ordinal
    /// 个任务标记（[ ] ↔ [x]，解析树先序 = 源
    /// 文本行序）即翻面——不设第二状态。序号由
    /// 呈现面按解析树先序派生（MdBlockView 的
    /// taskBase 传递）；翻转只动标记字符一位，
    /// runs 随同位改写、行内标记零扰动。
    func toggleMdTaskItem(_ block: BlockState,
                          ordinal: Int) {
        guard block.type == "paragraph" else { return }
        let chars = Array(block.text)
        var seen = -1
        var flipAt: Int? = nil
        var pos = 0
        // 围栏状态（与 core 解析同界，audit_md_
        // menu_census_20261205 根治）：``` / ~~~
        // 围栏与 $$ 数学区内的任务形行不是任务
        // 项（解析树不产 checked），旧行扫描不设
        // 防、照单全收——围栏内一行伪任务即令其
        // 后全部序号错位、勾选翻到围栏内的字符
        // 上（或真任务 miss）。现逐行维护围栏态
        // （开/闭判定镜像 core fence_start 与块级
        // $$ 口径），区内行不入扫描。
        var fence: (ch: Character, n: Int)? = nil
        var inMath = false
        // 块边界态（core interrupts_paragraph 同
        // 界）：有序项仅「1.」可打断段落续行，
        // N>1 须在块边界（块首/空行/结构行后）
        // 才成项——段落续行里的「2. [ ]」是正文
        // 文本、解析不产勾选，扫描同界不计。
        var blockBoundary = true
        for line in block.text.components(
            separatedBy: "\n") {
            let inner = Self.quoteStripped(line)
            let t = inner.text.trimmingCharacters(
                in: .whitespaces)
            if let f = fence {
                let only = !t.isEmpty
                    && t.allSatisfy { $0 == f.ch }
                if only && t.count >= f.n {
                    fence = nil
                }
                blockBoundary = true
                pos += line.count + 1
                continue
            }
            if inMath {
                if t == "$$" { inMath = false }
                blockBoundary = true
                pos += line.count + 1
                continue
            }
            if t.hasPrefix("```") || t.hasPrefix("~~~") {
                let ch = t.first ?? "`"
                let n = t.prefix(
                    while: { $0 == ch }).count
                // 单行自闭合（```x``` 同行开闭）
                // 不入围栏态。
                let rest = t.dropFirst(n)
                if !rest.contains(
                    String(repeating: ch, count: n)) {
                    fence = (ch, n)
                }
                blockBoundary = true
                pos += line.count + 1
                continue
            }
            if t.hasPrefix("$$") {
                // $$x$$ 单行自闭合不入区；$$ 起行
                // 入数学区、$$ 独占行出区。
                if !(t.hasSuffix("$$") && t.count > 2) {
                    inMath = true
                }
                blockBoundary = true
                pos += line.count + 1
                continue
            }
            if let off = Self.taskMarkerOffset(
                line,
                orderedAtBoundary: blockBoundary) {
                seen += 1
                if seen == ordinal {
                    flipAt = pos + off
                    break
                }
            }
            blockBoundary = Self.isBlockBoundaryLine(
                line)
            pos += line.count + 1
        }
        guard let at = flipAt, at < chars.count
        else {
            DiagLog.shared.log(.warn,
                "EDIT md task toggle \(block.id) "
                + "ord=\(ordinal) miss")
            return
        }
        pushHistory()
        var cs = chars
        cs[at] = cs[at] == " " ? "x" : " "
        block.text = String(cs)
        // runs 同位改写（标记字符必在某 run 内；
        // 跨 run 边界时该字符自属一 run 的首/尾
        // 位，按累积偏移定位同一字符）。
        var acc = 0
        for ri in block.runs.indices {
            let t = block.runs[ri]["text"] as? String
                ?? ""
            if at < acc + t.count {
                var rc = Array(t)
                rc[at - acc] = cs[at]
                block.runs[ri]["text"] = String(rc)
                break
            }
            acc += t.count
        }
        block.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT md task toggle \(block.id) "
            + "ord=\(ordinal) "
            + "done=\(cs[at] == "x" ? 1 : 0)")
    }

    /// 引用前缀剥离（扫描共用）：逐层剥「空格*
    /// + > + 可选一空格」，返回余文与已消费字
    /// 符数。与 core 的 quote 递归解析同构（引
    /// 用内行以剥后形态再判围栏/列表）。
    private static func quoteStripped(
        _ line: String) -> (text: String, used: Int) {
        let cs = Array(line)
        var i = 0
        var stripped = false
        while true {
            var j = i
            while j < cs.count, cs[j] == " " { j += 1 }
            guard j < cs.count, cs[j] == ">"
            else { break }
            j += 1
            if j < cs.count, cs[j] == " " { j += 1 }
            i = j
            stripped = true
        }
        if !stripped { return (line, 0) }
        return (String(cs[i...]), i)
    }

    /// 任务行标记字符的字符偏移（行内）；非任
    /// 务行回 nil。判定镜像 core list_marker +
    /// task_split（audit_md_menu_census_
    /// 20261205 根治——旧形态只认「- 」子弹、
    /// 缩进无上限、且不验标记后空格，与解析分
    /// 叉五路：*/+ 子弹与有序项的呈现勾选点之
    /// 恒 miss、≥4 缩进的代码行与「- [ ]x」伪
    /// 任务被误计错位）：引用前缀之后，缩进
    /// ≤3 空格，子弹（-/*/+) 或有序（数字 +
    /// ./)）后接空格/制表符，内容以「[ ] /
    /// [x] / [X] + 空格」起首或整项恰为标记
    /// 本身；回值为括号内勾选字符的偏移。
    private static func taskMarkerOffset(
        _ line: String,
        orderedAtBoundary: Bool) -> Int? {
        let inner = quoteStripped(line)
        let cs = Array(inner.text)
        var i = 0
        while i < cs.count, cs[i] == " " { i += 1 }
        guard i <= 3 else { return nil }
        var content = -1
        if i < cs.count,
           cs[i] == "-" || cs[i] == "*"
            || cs[i] == "+" {
            if i + 1 < cs.count,
               cs[i + 1] == " " || cs[i + 1] == "\t" {
                content = i + 2
            }
        } else {
            var d = i
            while d < cs.count, cs[d].isNumber {
                d += 1
            }
            if d > i, d - i <= 9,
               d + 1 < cs.count,
               cs[d] == "." || cs[d] == ")",
               cs[d + 1] == " " || cs[d + 1] == "\t" {
                // 有序项成项门（core 同界）：数
                // 值 1 恒可、N>1 须在块边界。
                let num = Int(String(cs[i..<d])) ?? 0
                if num == 1 || orderedAtBoundary {
                    content = d + 2
                }
            }
        }
        guard content >= 0 else { return nil }
        let rest = Array(cs[content...])
        for pat in ["[ ] ", "[x] ", "[X] "] {
            if rest.starts(with: Array(pat)) {
                return inner.used + content + 1
            }
        }
        if rest.count == 3,
           rest == Array("[ ]") || rest == Array("[x]")
            || rest == Array("[X]") {
            return inner.used + content + 1
        }
        return nil
    }

    /// 本行之后是否为块边界（有序 N>1 项的成
    /// 项门喂值）：空行、标题行、分隔线行、任
    /// 何列表标记行（项与非项同）、引用行之后
    /// 恒为边界；纯文本续行不是。与 core 的块
    /// 收集口径近似对齐（扫描侧近似、错向恒
    /// 落 miss 不落误翻）。
    private static func isBlockBoundaryLine(
        _ line: String) -> Bool {
        let inner = quoteStripped(line)
        let t = inner.text.trimmingCharacters(
            in: .whitespaces)
        if t.isEmpty { return true }
        if inner.used > 0 { return true }
        if t.hasPrefix("#") { return true }
        if t.count >= 3,
           t.allSatisfy({ $0 == "-" || $0 == "*"
               || $0 == "_" }),
           Set(t).count == 1 {
            return true
        }
        // 列表标记行（与 taskMarkerOffset 同形
        // 的标记判定、不验任务标记）。
        let cs = Array(inner.text)
        var i = 0
        while i < cs.count, cs[i] == " " { i += 1 }
        if i > 3 { return false }
        if i < cs.count,
           cs[i] == "-" || cs[i] == "*"
            || cs[i] == "+",
           i + 1 < cs.count,
           cs[i + 1] == " " || cs[i + 1] == "\t" {
            return true
        }
        var d = i
        while d < cs.count, cs[d].isNumber { d += 1 }
        if d > i, d + 1 < cs.count,
           cs[d] == "." || cs[d] == ")",
           cs[d + 1] == " " || cs[d + 1] == "\t" {
            return true
        }
        return false
    }

    /// 点按预览回源码（Web 口径）：光标恒落源码末尾。
    func beginMdEdit(_ block: BlockState) {
        // 预览→编辑迁移记行（fix_math_render_
        // chain）：与 EDIT md leave / branch 行
        // 成链——点按预览回源码的唯一具名入口，
        // 在此记行即全覆盖（含行面驱动同体）。
        DiagLog.shared.log(.info,
            "EDIT md enter \(block.id)")
        noteFocusSessionBegan(block.id)
        focusBlockId = block.id
        focusCaretEnd = true
    }

    /// 渲染态点公式回编辑态·源区间精确口径
    /// （§5.9② + 公式源区间线 2026-12-05）：解
    /// 析树 Math 段自带 start（相对块全文的字符
    /// 偏移、含开定界符），点按面以区间直入——
    /// 光标落 start + openLen（定界符之后、TeX
    /// 首字位）。落点赋值单点：扫描口径（下）与
    /// 区间口径共用本入口，同 tex 重复出现时区
    /// 间口径命中被点段本身、无首命中歧义。
    func beginMdEdit(_ block: BlockState,
                     mathStart: Int, openLen: Int,
                     tex: String) {
        DiagLog.shared.log(.info,
            "EDIT md enter \(block.id) "
            + "math@\(mathStart)+\(openLen) "
            + "tex=\(String(tex.prefix(24)))")
        noteFocusSessionBegan(block.id)
        focusBlockId = block.id
        focusCaretEnd = false
        pendingCaretOffset = mathStart + openLen
    }

    /// 渲染态点公式图回编辑态（§5.9②）：光标
    /// 落该公式 TeX 区间内（开定界符之后、TeX
    /// 首字位）。源区间由源文本定界符扫描派生
    /// （块级 MdBlock::Math 无段区间面，tex 即
    /// 匹配键；同名公式取首个命中）；命中后经
    /// 区间入口落点，未命中回落 beginMdEdit
    /// 末尾口径。
    func beginMdEdit(_ block: BlockState,
                     mathTex tex: String) {
        if let span = Self.mathSourceSpan(
            tex: tex, in: block.text) {
            beginMdEdit(block, mathStart: span.start,
                        openLen: span.openLen, tex: tex)
            return
        }
        beginMdEdit(block)
    }

    /// 公式源区间扫描：$$…$$ 优先、$…$ 次之，
    /// 返回开定界符的字符起点与长度（字符口
    /// 径，与 pendingCaretOffset 同口径）。
    static func mathSourceSpan(
        tex: String, in text: String)
        -> (start: Int, openLen: Int)? {
        guard !tex.isEmpty else { return nil }
        let chars = Array(text)
        for delim in ["$$", "$"] {
            let pat = Array(delim + tex + delim)
            guard pat.count <= chars.count
            else { continue }
            var i = 0
            while i + pat.count <= chars.count {
                if Array(chars[i..<(i + pat.count)])
                    == pat {
                    return (i, delim.count)
                }
                i += 1
            }
        }
        return nil
    }

    /// 编辑态骨架弱化区间（§5.3 骨架 + 17:07
    /// 增补「骨架符号弱化呈现」）：按行派生骨
    /// 架前缀的 UTF16 区间——标题 # 前缀、引
    /// 用 > 前缀（标注首行含 [!…] 标记整段）、
    /// 列表标记（- / - [ ] / 数字.）、围栏行与
    /// $$ 行整行。纯文本派生、无状态：用户删
    /// 改骨架字符后区间随文本重算（派生保护
    /// §5.4 同源）；呈现面（reloadContent）只
    /// 写属性（前景色 + 字号），Marks.runs 回
    /// 读不消费此二面、数据零侵入。
    static func mdSkeletonRanges(_ text: String)
        -> [NSRange] {
        var out: [NSRange] = []
        var offset = 0
        for line in text.components(
            separatedBy: "\n") {
            let len = (line as NSString).length
            if let n = Self.skeletonPrefixLen(line) {
                if n > 0 {
                    out.append(NSRange(
                        location: offset, length: n))
                }
            }
            offset += len + 1
        }
        return out
    }

    /// 单行骨架前缀长（UTF16）：整行骨架（围
    /// 栏/$$）回整行长；无骨架回 nil。
    private static func skeletonPrefixLen(
        _ line: String) -> Int? {
        let ns = line as NSString
        if line.hasPrefix("```")
            || line == "$$" {
            return ns.length
        }
        // 分隔线整行即骨架（audit_md_menu_
        // census_20261205 补）：--- / *** /
        // ___（≥3 同符独占行）此前无弱化、与
        // 其余骨架形态分叉（Web .md-skel 含分
        // 隔线同口径）。
        let trimmed = line.trimmingCharacters(
            in: .whitespaces)
        if trimmed.count >= 3,
           let c0 = trimmed.first,
           c0 == "-" || c0 == "*" || c0 == "_",
           trimmed.allSatisfy({ $0 == c0 }) {
            return ns.length
        }
        let cs = Array(line)
        var i = 0
        // 标题：#{1,6} + 空格
        if cs.first == "#" {
            var h = 0
            while h < cs.count, cs[h] == "#" { h += 1 }
            if h <= 6, h < cs.count, cs[h] == " " {
                return h + 1
            }
            return nil
        }
        // 引用/标注：> 前缀（嵌套逐层同剥）；
        // 标注首行 [!…] 整段标记入骨架（仅首
        // 层判，标注恒在最外层）。
        if cs.first == ">" {
            var p = 1
            if p < cs.count, cs[p] == " " { p += 1 }
            if p + 1 < cs.count, cs[p] == "[",
               cs[p + 1] == "!" {
                var j = p + 2
                while j < cs.count, cs[j] != "]" {
                    j += 1
                }
                if j < cs.count {
                    var e = j + 1
                    if e < cs.count, cs[e] == " " {
                        e += 1
                    }
                    return e
                }
            }
            while p < cs.count, cs[p] == ">" {
                p += 1
                if p < cs.count, cs[p] == " " {
                    p += 1
                }
            }
            return p
        }
        // 列表标记（可缩进）：- [ ] / - [x] /
        // - / 数字.
        var s = 0
        while s < cs.count, cs[s] == " " { s += 1 }
        if s + 1 < cs.count, cs[s] == "-",
           cs[s + 1] == " " {
            if s + 5 < cs.count, cs[s + 2] == "[",
               cs[s + 4] == "]",
               cs[s + 5] == " " {
                return s + 6
            }
            return s + 2
        }
        var d = s
        while d < cs.count, cs[d].isNumber { d += 1 }
        if d > s, d + 1 < cs.count, cs[d] == ".",
           cs[d + 1] == " " {
            return d + 2
        }
        return nil
    }

    /// 块级预览段判据（Web trail_judges 口径）。
    private func isBlockPreviewPara(_ b: BlockState)
        -> Bool {
        b.type == "paragraph" && mdKind(for: b) != "none"
            && mdIsBlockPreview(text: b.text)
    }

    /// 尾随空段物化（Web materialize_trails 口径）：块级
    /// 预览段（列表段除外）之后接文末/原子块/列表段/另
    /// 一预览段时，补一真实空段落（会落盘）；编辑中块
    /// 跳过、失焦时再补。重复调用幂等。
    func materializeMdTrails() {
        var inserted = 0
        var i = 0
        while i < blocks.count {
            let b = blocks[i]
            if isBlockPreviewPara(b),
               mdKind(for: b) != "list",
               editingBlockId != b.id {
                var need = false
                if i + 1 >= blocks.count {
                    need = true
                } else {
                    let next = blocks[i + 1]
                    need = BlockKind.trailAfterAtomic
                        .contains(next.type)
                        || next.isList
                        || mdKind(for: next) == "list"
                        || isBlockPreviewPara(next)
                }
                if need {
                    blocks.insert(BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "paragraph",
                        "children": [["text": ""]],
                    ]), at: i + 1)
                    inserted += 1
                    i += 2
                    continue
                }
            }
            i += 1
        }
        if inserted > 0 {
            scheduleSave()
            // 物化是真实改文档（会落盘）：补一行可稽
            // （audit_full_20261129 A-6）——同类物化
            // （空篇种子/落锚）皆有 Diag 行，独此路旧
            // 形态无行，空段去向无从对账。
            DiagLog.shared.log(.info,
                "EDIT md trails materialized +\(inserted)")
        }
    }

    /// 双栏开关（Web toggle_twopane 口径）：翻转模式、
    /// 写用户级默认、按当前分界把 layout 重写为带新
    /// mode 的名单落库（切 flow 也写锚）。
    func toggleTwoPane() {
        pushHistory()
        let b = columnBoundaryIndex
        twoPaneIndependent.toggle()
        UserDefaults.standard.set(
            twoPaneIndependent,
            forKey: "editorIndependentScroll")
        let ids = blocks.map { $0.id }
        let bb = min(b, ids.count)
        layout = ["version": 1,
                  "mode": twoPaneIndependent
                      ? "independent" : "flow",
                  "left": Array(ids[..<bb]),
                  "right": Array(ids[bb...])]
        scheduleSave()
        DiagLog.shared.log(.trace,
            "EDIT twoPane toggled -> "
            + (twoPaneIndependent ? "independent" : "flow"))
    }

}

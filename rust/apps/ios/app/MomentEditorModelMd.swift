// MomentEditorModelMd.swift：EditorModel 作用域拆分（MD 预览解析面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    // ── MD 预览（E16 接线；解析走 core 同一解析器） ──
    /// 段落 MD 分类：FFI 经有效分类单点 effectiveMdKind
    /// （Hashtag 文件，含标签段改判 rich 失焦转预览）；
    /// 仅 paragraph 入判据，缓存即有效分类。
    func mdKind(for block: BlockState) -> String {
        guard block.type == "paragraph" else { return "none" }
        if block.mdCacheText == block.text { return block.mdCacheKind }
        let kind = Self.effectiveMdKind(
            ffiKind: mdClassify(text: block.text),
            text: block.text, blockId: block.id).kind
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
        mdSessionState(for: block) == .editing
            && mdKind(for: block) != "none"
    }

    /// 渲染态判据（与 BlockRow.mdBranch 的
    /// preview 支同式）：段落 ∧ 分类非 none ∧
    /// 不在编辑会话。
    func isMdPreview(_ block: BlockState) -> Bool {
        mdSessionState(for: block) == .preview
    }

    /// 粘贴留字面判定单点：代码块与 MD 源码编
    /// 辑态粘贴恒整段字面入本块（Web mdsrc/
    /// codeBlock 同口径）——不拆块、不成卡。
    /// 消费面：insertLines 多行支（ModelBlocks
    /// 集内已接）；成卡分流 handlePaste
    /// （ModelCards 集外）须以本点替其 code-
    /// Block 直判（接线见回报），否则 MD 编辑
    /// 态粘 URL 仍被成卡改写源码。
    func pasteStaysLiteral(_ block: BlockState)
        -> Bool {
        if block.type == "codeBlock"
            || isMdEditing(block) {
            return true
        }
        // 空骨架形补面：刚 forge 的空代码围栏
        // （```\n\n```）/空标题/短引用被分类层
        // 空内容 guard（core C-23 等）判 none，
        // isMdEditing 恒假——多行粘贴落 insert-
        // Lines 拆块支，首行留骨架内、余行拆出
        // 成独立块（模拟器实测）。骨架形（每非
        // 空行皆带骨架前缀）∧ 编辑会话即字面：
        // 粘贴内容是往骨架里填正文、非新段落。
        // 不放宽 isMdEditing 本体（回车/预览分
        // 型面不随粘贴面漂移）。
        return block.type == "paragraph"
            && mdSessionState(for: block) == .editing
            && Self.mdSkeletonShaped(block.text)
    }

    /// 骨架形判定：非空行逐行带骨架前缀
    /// （mdSkeletonRanges 同源 skeletonPrefix-
    /// Len）且至少一行——空围栏/空标题/空列表
    /// 项/短引用等 forge 待填形态；正文行混入
    /// 即非骨架形（分类面接管）。
    static func mdSkeletonShaped(_ text: String)
        -> Bool {
        let lines = text.components(
            separatedBy: "\n").filter {
                !$0.trimmingCharacters(
                    in: .whitespaces).isEmpty
            }
        return !lines.isEmpty && lines.allSatisfy {
            skeletonPrefixLen($0) != nil
        }
    }

    /// 活选区长读面（字符口径，MD 回车删选区
    /// 用）：两协调器回车臂只传 caretChar（选
    /// 区起点）、选区长不入参数链——选区真值在
    /// 活 textView，经注册表 tvForBlock 就地
    /// 读（currentSel 同式：游程面先经 RunMap
    /// 段界钳制、块面直读，UTF-16 折字符）。
    /// 校验选区起点与 caretChar 同位才认账：
    /// 跨段选区回车已在游程面 replaceRunSpan
    /// 先删收敛、驱动直调无活视图、陈旧选区
    /// 三形起点皆不同位，回 0 走折叠光标旧路，
    /// 不误删。
    func mdLiveSelectionLength(
        for block: BlockState, caretChar: Int) -> Int {
        guard let tv = tvForBlock(block.id)
        else { return 0 }
        let r = tv.selectedRange
        guard r.length > 0 else { return 0 }
        var locU = r.location
        var endU = r.location + r.length
        if let rc = tv.delegate as? RunCoordinator,
           let seg = rc.runMap.segment(
               forBlockId: block.id) {
            locU = max(0, r.location
                - seg.range.location)
            endU = max(locU, min(
                r.location + r.length,
                seg.range.location + seg.range.length)
                - seg.range.location)
        }
        let loc = Self.charOffset(
            text: block.text, utf16Offset: locU)
        guard loc == caretChar else { return 0 }
        let end = Self.charOffset(
            text: block.text, utf16Offset: endU)
        return max(0, end - loc)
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
            endEditingToPreview(block.id)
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
        case tableRow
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
    /// 交与代码续行；via/shift/sel/why 入账
    /// 对齐 Web md链回车行——via/shift 由调
    /// 用方经 mdEnterPerform 参数链传入，集
    /// 外两协调器未接线时 via=model、shift=0，
    /// 接线点见回报；why = 行空因：代码行空/
    /// 非空、列表项正文空/非空/非项行、余
    /// kind 整块提交）。
    func mdEnterRoute(for block: BlockState,
                      caretLine: String,
                      via: String = "model",
                      shift: Bool = false,
                      selCharLength: Int = 0)
        -> MdEnterRoute {
        let kind = mdKind(for: block)
        let route: MdEnterRoute
        let name: String
        let why: String
        switch kind {
        case "code", "formula":
            // 代码/公式（2026-12-08 公式改判双端
            // 同规）：空行回车 = 提交转渲染；
            // 非空行回车 = 原生续行。
            if caretLine.trimmingCharacters(
                in: .whitespaces).isEmpty {
                route = .commit
                name = "commit"
                why = "code-line-empty"
            } else {
                route = .newline
                name = "newline"
                why = "code-line-nonempty"
            }
        case "table":
            // 表格回车（与 Web 同规）：表头/分隔行
            // 落首数据行、数据行下加新行（不劈行
            // 破表）；空行/空单元格行提交转渲染。
            let t = caretLine.trimmingCharacters(
                in: .whitespaces)
            let emptyCells = t.hasPrefix("|")
                && t.hasSuffix("|")
                && t.dropFirst().dropLast()
                    .allSatisfy { $0 == "|" || $0 == " " }
            if t.isEmpty || emptyCells {
                route = .dropItem
                name = "drop-item"
                why = "table-row-empty"
            } else {
                route = .tableRow
                name = "table-row"
                why = "table-row-nonempty"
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
                    why = "item-body-empty"
                } else {
                    route = .nextItem(
                        prefix: item.nextPrefix)
                    name = "next-item"
                    why = "item-body-nonempty"
                }
            } else {
                route = .newline
                name = "newline"
                why = "non-item-line"
            }
        default:
            route = .commit
            name = "commit"
            why = "kind-commit"
        }
        DiagLog.shared.log(.info,
            "EDIT md route \(block.id) "
            + "kind=\(kind) -> \(name) "
            + "via=\(via) shift=\(shift ? 1 : 0) "
            + "sel=\(selCharLength) why=\(why)")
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
                        caretChar: Int,
                        via: String = "model",
                        shift: Bool = false) -> Bool {
        // 选区长经活选区读面折算（两协调器只传
        // caretChar、集内闭环，见 mdLiveSelec-
        // tionLength）：续项路先删选区再插骨架；
        // 续行路回 true 后原生插入自删选区；提
        // 交/删空项路选区不删（sel 入 route 行
        // 留账，语义待裁定不擅改）。
        let sel = mdLiveSelectionLength(
            for: block, caretChar: caretChar)
        switch mdEnterRoute(for: block,
                            caretLine: caretLine,
                            via: via, shift: shift,
                            selCharLength: sel) {
        case .commit:
            commitMdEdit(block)
            return false
        case .newline:
            return true
        case .nextItem(let prefix):
            mdEnterNextItem(block,
                caretChar: caretChar, prefix: prefix,
                selCharLength: sel)
            return false
        case .dropItem:
            mdEnterDropItemAndCommit(block,
                caretChar: caretChar)
            return false
        case .tableRow:
            mdEnterTableRow(block,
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
    /// taskBase 传递）。纯文本翻转走 core 单源
    /// md_toggle_task 经 FFI（A5 下沉，本地行扫
    /// 描副本已删；围栏/序号/勾选
    /// 字符口径以 core 解析原语为准）；本层只做
    /// 平台适配：pushHistory、runs 同位改写、
    /// nodeVersion、落盘与 Diag。flipAt 为标量
    /// 偏移，runs 改写前折算为字素簇下标（标记
    /// 字符为 ASCII 且两侧为括号，恒落在簇界）。
    func toggleMdTaskItem(_ block: BlockState,
                          ordinal: Int) {
        guard block.type == "paragraph" else { return }
        guard ordinal >= 0,
              ordinal <= Int(UInt32.max),
              let json = mdToggleTaskJson(
                text: block.text,
                ordinal: UInt32(ordinal)),
              let obj = (try? JSONSerialization
                .jsonObject(with: Data(json.utf8)))
                as? [String: Any],
              let newText = obj["text"] as? String,
              let flipAt = obj["flipAt"] as? Int,
              let done = obj["done"] as? Bool
        else {
            DiagLog.shared.log(.warn,
                "EDIT md task toggle \(block.id) "
                + "ord=\(ordinal) miss")
            return
        }
        pushHistory()
        let oldChars = Array(block.text)
        var scalarAcc = 0
        var at: Int? = nil
        for (i, ch) in oldChars.enumerated() {
            if scalarAcc == flipAt {
                at = i
                break
            }
            scalarAcc += ch.unicodeScalars.count
        }
        block.text = newText
        // runs 同位改写（标记字符必在某 run 内；
        // 跨 run 边界时该字符自属一 run 的首/尾
        // 位，按累积偏移定位同一字符）。
        if let at, at < oldChars.count {
            let flipped = Array(newText)[at]
            var acc = 0
            for ri in block.runs.indices {
                let t = block.runs[ri]["text"]
                    as? String ?? ""
                if at < acc + t.count {
                    var rc = Array(t)
                    rc[at - acc] = flipped
                    block.runs[ri]["text"] =
                        String(rc)
                    break
                }
                acc += t.count
            }
        }
        block.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT md task toggle \(block.id) "
            + "ord=\(ordinal) "
            + "done=\(done ? 1 : 0)")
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

    /// 行内标记跨度（定界符 + 内文，UTF16）：
    /// 骨架弱化与 InlineDerive 内文涂装共读
    /// 本扫描单点，不另立第二份文法。
    struct InlineMarkSpan: Equatable {
        var kind: String; var full: NSRange
        var inner: NSRange
    }

    /// 全文行内标记跨度：逐行扫描，围栏/$$ 块
    /// 内跳过；成对（长者优先）且内容非空、
    /// 首尾非空白才成对，散星不成标记。
    static func inlineMarkSpans(_ text: String)
        -> [InlineMarkSpan] {
        var out: [InlineMarkSpan] = []
        var offset = 0; var inFence = false
        var mathBlockOpen = false
        for line in text.components(separatedBy: "\n") {
            let len = (line as NSString).length
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```")
                || trimmed.hasPrefix("~~~") {
                inFence.toggle()
            } else if trimmed == "$$" {
                mathBlockOpen.toggle()
            } else if !inFence && !mathBlockOpen {
                out += Self.inlineMarkSpans(line, lineOffset: offset)
            }
            offset += len + 1
        }
        return out
    }

    static func inlineMarkSpans(
        _ line: String, lineOffset: Int
    ) -> [InlineMarkSpan] {
        let delims: [(String, String)] = [
            ("**", "bold"), ("~~", "strikethrough"),
            ("==", "highlight"), ("*", "italic"),
            ("`", "code"), ("$", "formula"),
        ]
        let cs = Array(line)
        func utf16Len(_ r: Range<Int>) -> Int {
            (String(cs[r]) as NSString).length
        }
        var out: [InlineMarkSpan] = []
        var i = 0
        while i < cs.count {
            var matched = false
            for (d, kind) in delims {
                let dc = Array(d)
                guard i + dc.count <= cs.count,
                      Array(cs[i..<(i + dc.count)])
                        == dc
                else { continue }
                if d == "$", i + 1 < cs.count,
                   cs[i + 1] == "$" { continue }
                // 闭合：内容不含定界符首字
                // （looks_like_markdown 同规）。
                var j = i + dc.count
                var close: Int? = nil
                while j + dc.count <= cs.count {
                    if Array(cs[j..<(j + dc.count)])
                        == dc {
                        if j > i + dc.count,
                           !cs[i + dc.count].isWhitespace,
                           !cs[j - 1].isWhitespace {
                            close = j
                        }
                        break
                    }
                    if cs[j] == dc[0] { break }
                    j += 1
                }
                guard let c = close else { continue }
                let fl = lineOffset + utf16Len(0..<i)
                let il = lineOffset + utf16Len(0..<(i + dc.count))
                let ie = lineOffset + utf16Len(0..<c)
                let fe = lineOffset + utf16Len(0..<(c + dc.count))
                out.append(InlineMarkSpan(kind: kind,
                    full: NSRange(location: fl, length: fe - fl),
                    inner: NSRange(location: il, length: ie - il)))
                i = c + dc.count
                matched = true
                break
            }
            if !matched { i += 1 }
        }
        return out
    }

    /// 标题源区间（解析树真值，UTF16）：多行混合段 classify 只给
    /// rich、整段 kind 无法定位标题行，编辑涂装按 core Heading
    /// 源区间逐行放大正文、弱化骨架（Web heading_spans 同源）。
    /// full 扩至行首（含引用 > 前缀），skeleton=前缀+闭合尾。
    struct MdHeadingSpan {
        var level: Int; var full: NSRange
        var body: NSRange; var skeleton: [NSRange]
    }
    static func mdHeadingSpans(_ text: String) -> [MdHeadingSpan] {
        guard text.contains("#") || text.contains("===")
            || text.contains("---") else { return [] }
        guard let arr = (try? JSONSerialization.jsonObject(
            with: Data(mdParseJson(text: text).utf8))) as? [Any]
        else { return [] }
        let chars = Array(text); var u16 = [0]
        for c in chars { u16.append(u16.last! + String(c).utf16.count) }
        func range(_ a: Int, _ b: Int) -> NSRange {
            let lo = max(0, min(a, chars.count))
            let hi = max(lo, min(b, chars.count))
            return NSRange(location: u16[lo], length: u16[hi] - u16[lo])
        }
        func noNewline(_ a: Int, _ b: Int) -> [NSRange] {
            var out: [NSRange] = []; var i = a
            while i < b {
                if chars[i] == "\n" { i += 1; continue }
                var j = i
                while j < b, chars[j] != "\n" { j += 1 }
                out.append(range(i, j)); i = j
            }
            return out
        }
        var out: [MdHeadingSpan] = []
        func walk(_ node: Any) {
            if let d = node as? [String: Any] {
                if let h = d["Heading"] as? [String: Any],
                   let level = h["level"] as? Int,
                   let start = h["start"] as? Int,
                   let end = h["end"] as? Int,
                   let bs = h["body_start"] as? Int,
                   let be = h["body_end"] as? Int {
                    var ls = min(start, chars.count)
                    while ls > 0, chars[ls - 1] != "\n" { ls -= 1 }
                    out.append(MdHeadingSpan(level: level,
                        full: range(ls, end), body: range(bs, be),
                        skeleton: noNewline(ls, bs) + noNewline(be, end)))
                    return
                }
                for v in d.values { walk(v) }
            } else if let a = node as? [Any] {
                for v in a { walk(v) }
            }
        }
        walk(arr)
        return out.sorted { $0.body.location < $1.body.location }
    }

    /// 编辑态骨架弱化区间：行首骨架前缀 +
    /// 行内标记定界符（inlineMarkSpans 单点
    /// 派生 full 减 inner，与内文涂装同文法）。
    /// 纯文本派生、随文本重算；呈现只写属性，
    /// Marks.runs 回读不消费、数据零侵入。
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
        for span in inlineMarkSpans(text) {
            out.append(NSRange(
                location: span.full.location,
                length: span.inner.location
                    - span.full.location))
            let innerEnd = span.inner.location
                + span.inner.length
            out.append(NSRange(
                location: innerEnd,
                length: span.full.location
                    + span.full.length - innerEnd))
        }
        // 标题骨架区（引用内 #/setext 下划线，解析树源区间）；
        // 位置序归一 + 重叠合并（repaint 对账、防双涂 0.85²）。
        for h in mdHeadingSpans(text) { out += h.skeleton }
        var merged: [NSRange] = []
        for r in out.sorted(by: { $0.location < $1.location })
        where r.length > 0 {
            if let last = merged.last,
               r.location <= last.location + last.length {
                let end = max(last.location + last.length,
                              r.location + r.length)
                merged[merged.count - 1] = NSRange(
                    location: last.location, length: end - last.location)
            } else { merged.append(r) }
        }
        return merged
    }

    /// 单行骨架前缀长（UTF16）：整行骨架（围
    /// 栏/$$）回整行长；无骨架回 nil。正文样
    /// 式区间派生（InlineDerive.mdBodyPaints）
    /// 同读本点、不另写第二份前缀规则。
    static func skeletonPrefixLen(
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
    /// 非 private：交接面已拆 MomentEditorModelMdHandoff.swift 跨文件消费。
    func isBlockPreviewPara(_ b: BlockState)
        -> Bool {
        b.type == "paragraph" && mdKind(for: b) != "none"
            && mdIsBlockPreview(text: b.text)
    }

}

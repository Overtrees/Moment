// ── 正文行内标签蓝字（HT236 改判，用户 2026-12-05）──
// 编辑页正文区 `#`+标签蓝文本、无胶囊底/边/内距；
// 卡面保留胶囊形与正文面分流（本文件只供正文面）。
// 涂装只写显示层属性：.momentHashtag 标记 + 全段
// 前景标签蓝（与卡面 chip 字色同源）。胶囊片段绘
// 制与 `#` 字形抑制整段退役零残留：正文面片段回
// 归系统默认与游程段面饰片段（RunDecor-
// Fragment 直继系统片段类）。
//
// 成形时机（轮4统一）：字面派生恒涂、不分编辑
// 态——建串与 repaint（键入同拍）皆成形，与
// == 高亮底同口径。旧 F-2「编辑中抑制、提交
// 点成形」退役：斜杠 #种子 打字替换 #ZZ 后
// 渲染恒黑（Revyl 复测两轮），提交点（失焦/
// 转移/组字提交）对账保留作兜底、常态已蓝。
// 失焦形态（fix3 复测根治）：含标签段落经有
// 效分类单点（EditorModel.effectiveMdKind）
// 改判 rich、失焦转双态预览静态呈现，预览涂
// 装同读本文件 HashtagTagPaint 单点（MdRen-
// der.attributed）——编辑面恒蓝与预览面蓝字
// 同源，段不再滞留可编辑面渲染黑字。
//
// 数据面零侵入：涂装是显示层属性（自定义键
// .momentHashtag + 前景覆写），Marks.runs(from:)
// 不读此二者（逐键已核），正文 text/runs/落盘
// 与无涂装时逐字一致；存储文本 `#文字` 逐字
// 不动、编辑态回显字面不变。

import Foundation
import UIKit

extension NSAttributedString.Key {
    /// 行内标签段的显示层标记键：只供涂装对账与
    /// 桥景回读，任何回读/落盘路径不得消费。
    static let momentHashtag = NSAttributedString.Key(
        "momentHashtag")
}

/// 标签扫描单点（Phase 3 A2）：文法单源在 core
/// md::tag_spans，经 FFI tagSpansUtf16Json 取
/// UTF-16 区间转 NSRange；手写扫描退役。段含 `#`
/// 本体、任意位置、无前置边界要求（core 口径）。
/// 解码失败回空集（涂装降级、正文零触）。
enum HashtagScan {
    static func ranges(in text: String) -> [NSRange] {
        if text.isEmpty { return [] }
        guard let data = tagSpansUtf16Json(text: text)
                .data(using: .utf8),
              let spans = try? JSONDecoder().decode(
                [[Int]].self, from: data)
        else { return [] }
        return spans.compactMap { span in
            span.count == 2
                ? NSRange(location: span[0],
                          length: span[1] - span[0])
                : nil
        }
    }
}

/// 涂装 pass（显示层单点）：建串面（reloadContent
/// 的可变副本）与刷新面（在席 textStorage）共用
/// 本体。涂前先清旧标记段并恢复其前景为基准色
/// （带删除线的段不恢复——完成态待办的整串灰字
/// 由 applyDoneStyle 后置覆写、不归本面管）。
/// 资格守卫：段首带 attachment（公式图位）/link
/// （链接段）/等宽字体（行内代码）/删除线（完成
/// 态）的段不涂——标签只落普通正文段。
enum HashtagTagPaint {

    static func markedRanges(
        in attr: NSAttributedString) -> [NSRange] {
        markedRanges(in: attr, range: NSRange(
            location: 0, length: attr.length))
    }

    /// 范围版标记枚举（fix_run_decor_todo_
    /// hashtag）：热路径（每键 didChange 重涂）
    /// 只许在目标段范围内枚举——旧形态 refresh
    /// (range:) 内部仍走全存储枚举（markedRanges
    /// (in:) 全长），游程越长每键成本越高（块时
    /// 代同码以单块为域、游程化后域放大为整游
    /// 程，成本随域放大）。标记恒不跨段（# 扫描
    /// 以段文本为域、分隔符非标签字），范围枚举
    /// 与全长枚举在段域上逐值等价。
    static func markedRanges(
        in attr: NSAttributedString,
        range: NSRange) -> [NSRange] {
        let scope = NSIntersectionRange(
            range, NSRange(location: 0,
                           length: attr.length))
        guard scope.length > 0 else { return [] }
        var out: [NSRange] = []
        attr.enumerateAttribute(
            .momentHashtag, in: scope
        ) { v, r, _ in
            if v != nil { out.append(r) }
        }
        return out
    }

    private static func eligible(
        _ attr: NSAttributedString, at loc: Int) -> Bool {
        let a = attr.attributes(
            at: loc, effectiveRange: nil)
        if a[.attachment] != nil { return false }
        if a[.link] != nil { return false }
        if a[.strikethroughStyle] != nil { return false }
        if let f = a[.font] as? UIFont,
           f.fontDescriptor.symbolicTraits
            .contains(.traitMonoSpace) {
            return false
        }
        return true
    }

    /// chip 底涂/清（任务39 融合：标签改玻璃
    /// chip 底 fill-accent-10，圆角 999 属性
    /// 串无通道、底色兑现）：已有异值背景
    /// （高亮等）不覆写；清旧仅清值 ==
    /// mdFaceTagBgUI 的段。
    private static func paintChip(
        _ attr: NSMutableAttributedString,
        range r: NSRange) {
        let cur = attr.attribute(
            .backgroundColor, at: r.location,
            effectiveRange: nil) as? UIColor
        if cur == nil {
            attr.addAttribute(
                .backgroundColor,
                value: T.mdFaceTagBgUI, range: r)
        }
    }
    private static func clearChip(
        _ attr: NSMutableAttributedString,
        range r: NSRange) {
        let cur = attr.attribute(
            .backgroundColor, at: r.location,
            effectiveRange: nil) as? UIColor
        if cur?.isEqual(T.mdFaceTagBgUI) == true {
            attr.removeAttribute(.backgroundColor,
                                 range: r)
        }
    }

    /// 全量涂装（清旧 → 按现行文本重扫）：返回实
    /// 涂段数。建串面与刷新面同体，段集恒由文本
    /// 当前真值派生（准确性：标记范围与字面严格
    /// 对应，不留陈旧段）。
    @discardableResult
    static func apply(
        to attr: NSMutableAttributedString,
        baseColor: UIColor) -> Int {
        for r in markedRanges(in: attr) {
            attr.removeAttribute(.momentHashtag,
                                 range: r)
            let a = attr.attributes(
                at: r.location, effectiveRange: nil)
            if a[.strikethroughStyle] == nil {
                attr.addAttribute(.foregroundColor,
                                  value: baseColor,
                                  range: r)
            }
            clearChip(attr, range: r)
        }
        var n = 0
        for r in HashtagScan.ranges(in: attr.string)
        where eligible(attr, at: r.location) {
            attr.addAttribute(.momentHashtag,
                              value: true, range: r)
            attr.addAttribute(.foregroundColor,
                              value: T.glassLabelAccentUI,
                              range: r)
            paintChip(attr, range: r)
            n += 1
        }
        return n
    }

    /// 非编辑态刷新（updateUIView 面）：现存段集
    /// 与文本派生段集（含资格过滤）逐值一致则不
    /// 写（返回 nil，防每轮更新白扰布局）；变化
    /// 才整段重涂并返回新段数（供 Diag 记账）。
    static func refresh(
        storage: NSTextStorage,
        baseColor: UIColor) -> Int? {
        let want = HashtagScan.ranges(in: storage.string)
            .filter { eligible(storage, at: $0.location) }
        if markedRanges(in: storage) == want {
            return nil
        }
        storage.beginEditing()
        let n = apply(to: storage, baseColor: baseColor)
        storage.endEditing()
        return n
    }

    /// 范围版派生刷新（文本层原生化重构的派生主
    /// 路径，InlineDerive.repaint 调用）：只对
    /// range 覆盖的段落范围按当前文本重扫派生——
    /// 现存标记段与派生段集逐值一致则不写（返回
    /// nil）；变化才在该范围内清旧涂新并返回新
    /// 段数。属性层写（文本零触），与全量 refresh
    /// 同口径收敛到同一派生真值；range 与既有标
    /// 记段相交时自动扩到段界，防半段残留。
    static func refresh(
        storage: NSTextStorage, range: NSRange,
        baseColor: UIColor) -> Int? {
        guard storage.length > 0 else { return nil }
        var scope = NSIntersectionRange(
            range, NSRange(location: 0,
                           length: storage.length))
        guard scope.length > 0 || range.length == 0
        else { return nil }
        if scope.length == 0 {
            scope = NSRange(
                location: min(range.location,
                              storage.length), length: 0)
        }
        // 扩界：与 scope 相交的既有标记段整段纳入
        // （范围枚举：与 scope 相交的标记必在 scope
        // 内有交段、枚举按交集回段——标记不跨段
        // 边界，与旧全长枚举逐值等价）。
        for r in markedRanges(in: storage, range: scope) {
            scope = NSUnionRange(scope, r)
        }
        let sub = (storage.string as NSString)
            .substring(with: scope)
        let want = HashtagScan.ranges(in: sub)
            .map { NSRange(
                location: $0.location + scope.location,
                length: $0.length) }
            .filter {
                eligible(storage, at: $0.location)
            }
        let have = markedRanges(in: storage, range: scope)
        if have == want { return nil }
        storage.beginEditing()
        for r in have {
            storage.removeAttribute(.momentHashtag,
                                    range: r)
            let a = storage.attributes(
                at: r.location, effectiveRange: nil)
            if a[.strikethroughStyle] == nil {
                storage.addAttribute(.foregroundColor,
                    value: baseColor, range: r)
            }
            clearChip(storage, range: r)
        }
        for r in want {
            storage.addAttribute(.momentHashtag,
                                 value: true, range: r)
            storage.addAttribute(.foregroundColor,
                value: T.glassLabelAccentUI, range: r)
            paintChip(storage, range: r)
        }
        storage.endEditing()
        return want.count
    }
}

extension EditorModel {
    /// 有效 MD 分类单点（hashtag 失焦转预览根
    /// 治，Revyl fix3 复测）：FFI 分类为 none 的
    /// 段落若含 hashtag 段（HashtagScan 文法单
    /// 点），改判 rich——标签是行内语法族成员
    /// （与 **/==/` 同列），失焦须同入双态预
    /// 览、预览面经 MdRender.attributed 读
    /// HashtagTagPaint 单点涂蓝。旧形态分类恒
    /// none：段滞留游程可编辑面（层级 TextArea
    /// '#ZZ\n'）、渲染后黑字，与其余行内项失焦
    /// 变静态文字分叉。FFI 非 none（标题/列表/
    /// 代码围栏内 #标签等）恒保留原分类、不改
    /// 判；导出面直读 FFI 分类（MomentExport-
    /// Blocks）不经本点、口径不变。消费面：
    /// mdKind（缓存回填有效分类、blockId 在位
    /// 时改判记 preview-kind，同块一次防分类热
    /// 路径刷账；行在而 branch 不转 preview =
    /// 行重评断）与 InlineDerive.mdKindString
    /// （只读面、blockId=nil 不记行）共读本点，
    /// 分类真值不分叉。返回 (有效分类, 标签段
    /// 数)。
    static func effectiveMdKind(
        ffiKind: String, text: String,
        blockId: String? = nil
    ) -> (kind: String, tags: Int) {
        guard ffiKind == "none" else {
            return (ffiKind, 0)
        }
        let tags = HashtagScan.ranges(in: text).count
        guard tags > 0 else { return ("none", 0) }
        if let blockId {
            DiagLog.shared.logOnce(
                "hashtag-preview-kind-\(blockId)",
                .info,
                "EDIT hashtag preview-kind "
                + "\(blockId) n=\(tags)")
        }
        return ("rich", tags)
    }
}

// ── 行内点按命中账单源（fix_ios_inline_tap_
// panel，用户 2026-12-14 裁定：同行混排原子
// 块含标题/标签/粗体等，点击预览态统一编辑
// 框面板）──
// 定因（真机日志 2026-12-14_15-21，14:24-
// 14:26 数十次 atom tap miss）：旧命中账只认
// Marks.atomKey 原子面，标记 run（粗体/高亮/
// 斜体/链接等）与标签字面段不在账内——点之
// miss 后落焦移光标（caret=17/18 等标记偏移
// 即证），无面板入口。审计线 B「编辑面标记
// run 无死区」与日志冲突：落焦不等于进编辑
// 面板，标记面是面板死区。
// 整替：命中账认模型 runs 单源（不认涂装属
// 性，骨架字面 **文字** 无标记键恒不入账、
// 块级进源码口径不变）：原子 run、标记 run、
// 纯文本 run 内标签段三族同账，面帧仍认
// selectionRects 实际帧、热区随面收敛。
struct InlineTapFace {
    var block: BlockState
    /// 原子型或标记型（bold/highlight/hashtag/
    /// link/italic/code/strikethrough/underline/
    /// sup/sub/wiki）。
    var type: String
    var isAtom: Bool
    /// 存储串 UTF-16 区间（面帧换算）。
    var storageRange: NSRange
    /// 块内字符区间（标记写回定位）。
    var charStart: Int
    var charLen: Int
    var draft: String
    var atom: [String: Any] = [:]
    var run: [String: Any] = [:]
    var url: String = ""
}

enum InlineTapFaces {
    /// 标记键 → 面型（优先序：链接>代码>高亮>
    /// 粗>斜>删>下划>上下标>wiki；多标记 run
    /// 一面一型，写回保全标记集）。
    static let markKeys: [(String, String)] = [
        ("_link", "link"), ("code", "code"),
        ("highlight", "highlight"),
        ("bold", "bold"), ("italic", "italic"),
        ("strikethrough", "strikethrough"),
        ("underline", "underline"),
        ("sup", "sup"), ("sub", "sub"),
        ("wiki", "wiki"),
    ]

    static func markType(
        of run: [String: Any]) -> String? {
        for (k, t) in markKeys {
            if k == "_link" {
                if let u = run[k] as? String,
                   !u.isEmpty { return t }
            } else if run[k] as? Bool == true {
                return t
            }
        }
        return nil
    }

    /// 逐块枚举命中面：base = 块在存储串的
    /// UTF-16 起点（游程段 range.location，
    /// 单块面 0）。
    static func faces(
        blocks: [(BlockState, Int)]
    ) -> [InlineTapFace] {
        var out: [InlineTapFace] = []
        for (b, base) in blocks {
            var charPos = 0
            var utf16Pos = base
            for r in b.runs {
                let t = r["text"] as? String ?? ""
                let cl = t.count
                let ul = (t as NSString).length
                defer {
                    charPos += cl
                    utf16Pos += ul
                }
                if cl == 0 { continue }
                if let a = r["_atom"]
                    as? [String: Any] {
                    if BlockState.isInlineAtom(a),
                       let ty = BlockKind
                        .canonicalAtomType(a) {
                        out.append(InlineTapFace(
                            block: b, type: ty,
                            isAtom: true,
                            storageRange: NSRange(
                                location: utf16Pos,
                                length: ul),
                            charStart: charPos,
                            charLen: cl,
                            draft: BlockState
                                .atomDraftText(a),
                            atom: a, run: r))
                    }
                    continue
                }
                if let mt = markType(of: r) {
                    out.append(InlineTapFace(
                        block: b, type: mt,
                        isAtom: false,
                        storageRange: NSRange(
                            location: utf16Pos,
                            length: ul),
                        charStart: charPos,
                        charLen: cl, draft: t,
                        run: r,
                        url: r["_link"] as? String
                            ?? ""))
                    continue
                }
                // 纯文本 run 内标签段（字面派生，
                // HashtagScan 文法单源）。
                for hr in HashtagScan.ranges(in: t) {
                    let pre = (t as NSString)
                        .substring(to: hr.location)
                    let seg = (t as NSString)
                        .substring(with: hr)
                    out.append(InlineTapFace(
                        block: b, type: "hashtag",
                        isAtom: false,
                        storageRange: NSRange(
                            location: utf16Pos
                                + hr.location,
                            length: hr.length),
                        charStart: charPos
                            + pre.count,
                        charLen: seg.count,
                        draft: seg, run: r))
                }
            }
        }
        return out
    }
}

extension EditorModel {
    /// 标记面子编辑开启（与原子同面板单源
    /// atomEdit 会话）：草稿 = 标记正文，链接
    /// 附 URL 位。
    func openMarkEdit(face: InlineTapFace) {
        capturePanelCaret(blockId: face.block.id,
                          via: "mark-open")
        atomEdit = AtomEditState(
            blockId: face.block.id, atomId: "",
            type: face.type, variant: "",
            draft: face.draft,
            origDraft: face.draft,
            markKind: face.type, url: face.url,
            markStart: face.charStart,
            markLen: face.charLen,
            markRun: face.run)
        DiagLog.shared.log(.info,
            "EDIT mark edit open \(face.block.id) "
            + "type=\(face.type) "
            + "at=\(face.charStart)+\(face.charLen)")
    }

    /// 标记面提交：原区间整替为保标记集的新
    /// run（链接 URL 同写、空 URL 摘链、标签
    /// 去 # 即回纯文本）；草稿空 = 整删区间。
    /// 定位先验原文对账，漂移则弃写记行（不
    /// 盲写错位）。
    func commitMarkEdit(_ st: AtomEditState) {
        var found: BlockState?
        if let b = blocks.first(
            where: { $0.id == st.blockId }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == st.blockId }) {
                    found = it
                    break
                }
            }
        }
        guard let b = found else {
            DiagLog.shared.log(.warn,
                "EDIT mark edit commit miss "
                + "\(st.blockId)")
            closePanel(restore: .snapshot,
                       via: "mark-miss")
            return
        }
        let chars = Array(b.text)
        let lo = st.markStart
        let hi = lo + st.markLen
        guard lo >= 0, hi <= chars.count,
              String(chars[lo..<hi]) == st.origDraft
        else {
            DiagLog.shared.log(.warn,
                "EDIT mark edit commit drift "
                + "\(b.id) type=\(st.markKind) "
                + "at=\(lo)+\(st.markLen)")
            // drift 弃写后落焦回原段（线G）：经关闭单点写意图，防面板辞焦后陈旧 focusBlockId 被认领跳他段。
            closePanel(restore: .landing(
                blockId: b.id,
                offset: min(max(lo, 0), chars.count),
                selLen: 0), via: "mark-drift")
            return
        }
        pushHistory()
        let draft = st.draft
            .replacingOccurrences(of: "\r\n",
                                  with: " ")
            .replacingOccurrences(of: "\n",
                                  with: " ")
        removeRunRange(b, start: lo, len: st.markLen)
        if !draft.isEmpty {
            var nr = st.markRun
            nr.removeValue(forKey: "_atom")
            nr["text"] = draft
            if st.markKind == "link" {
                let u = st.url.trimmingCharacters(
                    in: .whitespaces)
                if u.isEmpty {
                    nr.removeValue(forKey: "_link")
                } else {
                    nr["_link"] = u
                }
            }
            if st.markKind == "hashtag",
               !draft.hasPrefix("#") {
                // 去 # 回纯文本：原 run 本无标记
                // 键，nr 即纯文本 run。
                nr = ["text": draft]
            }
            insertRun(b, at: lo, run: nr)
        }
        closePanel(restore: .landing(
            blockId: b.id, offset: lo + draft.count,
            selLen: 0), via: "mark-save")
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT mark edit commit \(b.id) "
            + "type=\(st.markKind) "
            + "len=\(draft.count)")
        presentRun(anchorId: b.id,
                   reason: "mark-edit")
    }
}
// ── 纯标记 MD 预览段统一面板保源码（线 E 续作，用户
// 2026-12-14 16:03 裁定）：点按以 mark_grammar 跨度
// +渲染 runs 对账派生源码 span 身份，开同一面板；
// 提交按 span 回写字面不物化。普通文进编辑，对账
// 失败回落进源码；wiki 保跳转，脚注草稿=定义文。
struct MdSrcSpan {
    var kind: String
    var fullStart: Int; var fullLen: Int
    var innerStart: Int; var innerLen: Int
    var href: String?; var label: String? }
extension EditorModel {
    /// mark_grammar 跨度折字符口径（full/inner
    /// UTF16 → 字符偏移，与 markStart 同口径）。
    static func mdSrcSpans(
        _ text: String) -> [MdSrcSpan] {
        let chars = Array(text)
        var u16ToChar: [Int: Int] = [0: 0]
        var acc = 0
        for (i, c) in chars.enumerated() {
            acc += String(c).utf16.count
            u16ToChar[acc] = i + 1
        }
        func ch(_ u: Int) -> Int { u16ToChar[u] ?? chars.count }
        return inlineMarkSpans(text).map { s in
            let fs = ch(s.full.location)
            let fe = ch(s.full.location
                + s.full.length)
            let is_ = ch(s.inner.location)
            let ie = ch(s.inner.location
                + s.inner.length)
            return MdSrcSpan(
                kind: s.kind, fullStart: fs,
                fullLen: fe - fs, innerStart: is_,
                innerLen: ie - is_, href: s.href,
                label: s.label)
        }
    }
    /// 预览组字符点按分流：标记面开面板、普通
    /// 文本进编辑、对账失败回落进源码。charIdx
    /// 为组渲染串 UTF16 下标（承载 TextKit 折
    /// 算），attr 供公式附件长对账。
    func handleMdPreviewCharTap(
        _ block: BlockState, segs: [Any],
        charIdx: Int, attr: NSAttributedString) {
        let runs = MdRender.runs(segs)
        // 渲染偏移走 runs：公式附件在串内占 1 格、
        // 未就绪原码占 tex 长，按 attr 实态折算。
        var off = 0
        var target = -1
        var tapInRun = 0
        for (i, r) in runs.enumerated() {
            let t = r["text"] as? String ?? ""
            var len = (t as NSString).length
            if r["mathTex"] != nil, off < attr.length,
               attr.attribute(.attachment, at: off,
                              effectiveRange: nil)
                   != nil {
                len = 1
            }
            if charIdx >= off, charIdx < off + len {
                target = i
                tapInRun = charIdx - off
                break
            }
            off += len
        }
        guard target >= 0 else {
            beginMdEdit(block); return
        }
        if let face = mdPreviewFace(
            block, runs: runs, target: target,
            tapInRun: tapInRun) {
            openMdMarkEdit(block, face: face)
        } else {
            DiagLog.shared.log(.info,
                "EDIT md mark tap fallback "
                + "\(block.id) run=\(target)")
            beginMdEdit(block)
        }
    }
    /// 渲染 runs 顺序对账源码 span：cursor 随
    /// run 推进（普通文找字面、标记认 span 内
    /// 文前缀），被点 run 派生身份；任一环对
    /// 不上回 nil（调用方回落进源码）。
    private func mdPreviewFace(
        _ block: BlockState,
        runs: [[String: Any]], target: Int,
        tapInRun: Int)
        -> (kind: String, span: MdSrcSpan,
            draft: String, url: String)? {
        let chars = Array(block.text)
        let spans = Self.mdSrcSpans(block.text)
        func sub(_ a: Int, _ b: Int) -> String {
            guard a >= 0, b <= chars.count, a <= b
            else { return "" }
            return String(chars[a..<b])
        }
        func findText(_ t: String, from: Int)
            -> Int? {
            let tc = Array(t)
            guard !tc.isEmpty,
                  from + tc.count <= chars.count
            else { return nil }
            var i = max(0, from)
            while i + tc.count <= chars.count {
                if Array(chars[i..<(i + tc.count)])
                    == tc { return i }
                i += 1
            }
            return nil
        }
        var cursor = 0
        for i in 0...target {
            let r = runs[i]
            let t = r["text"] as? String ?? ""
            let isTarget = i == target
            if r["wiki"] as? Bool == true {
                // wiki 保留跳转语义，不入面板账。
                return nil
            }
            var kind: String? = nil
            if r["footRef"] != nil {
                kind = "footnote"
            } else if r["mathTex"] != nil {
                kind = "formula"
            } else {
                kind = InlineTapFaces.markType(of: r)
            }
            guard let kind else {
                // 普通文本 run：字面定位推进；被点
                // 且落标签段内 → 标签身份。
                guard let at = findText(t, from: cursor)
                else { return nil }
                if isTarget {
                    for hr in HashtagScan.ranges(in: t) {
                        if tapInRun >= hr.location,
                           tapInRun < hr.location
                               + hr.length {
                            let pre = (t as NSString)
                                .substring(
                                    to: hr.location)
                            let seg = (t as NSString)
                                .substring(with: hr)
                            let s = at + pre.count
                            return ("hashtag", MdSrcSpan(
                                kind: "hashtag",
                                fullStart: s,
                                fullLen: seg.count,
                                innerStart: s,
                                innerLen: seg.count,
                                href: nil, label: nil),
                                seg, "")
                        }
                    }
                    return nil
                }
                cursor = at + t.count
                continue
            }
            if kind == "underline" || kind == "sup"
                || kind == "sub" {
                // HTML 通道形态、mark_grammar 无跨
                // 度：回落进源码（登记）。
                return nil
            }
            let accept: [String] = kind == "bold"
                ? ["bold", "boldItalic"]
                : kind == "italic"
                    ? ["italic", "boldItalic"]
                    : [kind]
            var best: (MdSrcSpan, Int)? = nil
            for sp in spans where accept.contains(sp.kind)
                && sp.fullStart + sp.fullLen > cursor {
                let inner = sub(sp.innerStart,
                                sp.innerStart
                                    + sp.innerLen)
                var matchPos: Int? = nil
                if kind == "footnote" {
                    let defId = r["footDef"]
                        as? String ?? ""
                    if let lb = sp.label,
                       "fn-" + lb == defId
                           || defId.isEmpty {
                        matchPos = sp.innerStart
                    }
                } else if kind == "link",
                          let href = sp.href,
                          let url = r["_link"]
                              as? String,
                          href != url {
                    continue
                } else if cursor >= sp.innerStart,
                          cursor < sp.innerStart
                              + sp.innerLen,
                          sub(cursor,
                              min(chars.count,
                                  cursor + t.count))
                              == t {
                    // 嵌套外层后段（粗体内斜体后
                    // 的粗体尾段）：cursor 已在内
                    // 文中、字面续接。
                    matchPos = cursor
                } else if sp.fullStart >= cursor,
                          inner.hasPrefix(t) {
                    matchPos = sp.innerStart
                }
                guard let mp = matchPos else {
                    continue
                }
                // 最近且最内层优先（嵌套叶面）。
                let score = (sp.fullStart
                    - cursor) * 100000
                    + sp.innerLen
                if best == nil || score < best!.1 {
                    best = (sp, score); _ = mp }
            }
            guard let (sp, _) = best else {
                return nil
            }
            if isTarget {
                if kind == "formula" {
                    // 公式点按由 onMathTap 承接，
                    // 本路不重复开面板。
                    return nil
                }
                if kind == "footnote" {
                    guard let def = Self.mdFootnoteDef(
                        label: sp.label ?? innerLabel(
                            chars, sp),
                        in: block.text)
                    else { return nil }
                    return (kind, MdSrcSpan(
                        kind: kind,
                        fullStart: sp.fullStart,
                        fullLen: sp.fullLen,
                        innerStart: def.start,
                        innerLen: def.len,
                        href: nil, label: sp.label),
                        def.text, "")
                }
                let inner = sub(sp.innerStart,
                                sp.innerStart
                                    + sp.innerLen)
                return (kind, sp, inner,
                        sp.href ?? (r["_link"]
                            as? String ?? ""))
            }
            cursor = kind == "footnote"
                ? sp.fullStart + sp.fullLen
                : max(cursor, sp.innerStart)
                    + t.count
            if cursor > sp.innerStart + sp.innerLen {
                cursor = sp.fullStart + sp.fullLen
            }
        }
        return nil
    }
    private func innerLabel(
        _ chars: [Character], _ sp: MdSrcSpan)
        -> String {
        String(chars[sp.innerStart..<min(
            chars.count,
            sp.innerStart + sp.innerLen)])
    }
    /// 脚注定义区间：行首 [^label]: 后定义文
    /// （至行尾，trim 首空格）；无定义回 nil。
    static func mdFootnoteDef(
        label: String, in text: String)
        -> (start: Int, len: Int, text: String)? {
        let chars = Array(text)
        let head = Array("[^" + label + "]:")
        var i = 0
        while i + head.count <= chars.count {
            let lineStart = i == 0
                || chars[i - 1] == "\n"
            if lineStart,
               Array(chars[i..<(i + head.count)])
                   == head {
                var s = i + head.count
                while s < chars.count,
                      chars[s] == " " { s += 1 }
                var e = s
                while e < chars.count,
                      chars[e] != "\n" { e += 1 }
                return (s, e - s,
                        String(chars[s..<e]))
            }
            i += 1
        }
        return nil
    }
    /// 预览标记面板开启（同 atomEdit 会话单
    /// 源）：草稿 = span 内文字面（脚注 = 定义
    /// 文），身份记 full 原字面供提交对账。
    func openMdMarkEdit(
        _ block: BlockState,
        face: (kind: String, span: MdSrcSpan,
               draft: String, url: String)) {
        let chars = Array(block.text)
        let sp = face.span
        let origFull = String(chars[
            sp.fullStart..<min(
                chars.count,
                sp.fullStart + sp.fullLen)])
        capturePanelCaret(blockId: block.id,
                          via: "mdmark-open")
        atomEdit = AtomEditState(
            blockId: block.id, atomId: "",
            type: face.kind, variant: "",
            draft: face.draft,
            origDraft: face.draft,
            markKind: face.kind, url: face.url,
            markStart: sp.innerStart,
            markLen: sp.innerLen,
            srcFullStart: sp.fullStart,
            srcFullLen: sp.fullLen,
            srcOrigFull: origFull,
            srcOrigUrl: face.url)
        DiagLog.shared.log(.info,
            "EDIT md mark edit open \(block.id) "
            + "type=\(face.kind) "
            + "span=\(sp.fullStart)+\(sp.fullLen) "
            + "inner=\(sp.innerStart)+\(sp.innerLen)")
    }
    /// 预览标记提交：full 原字面对账防漂移，
    /// 定界符原样拼回（链接 URL 改动才重构
    /// [文](url)、空 URL 摘链保文、标签去 #
    /// 回纯文本、空草稿整删标记、脚注回写定
    /// 义区间/空草稿删引用芯片）。写回走
    /// removeRunRange+insertRun 纯文本 run，
    /// 源码形态不变、不物化；保持预览态不落
    /// 焦。
    func commitMdMarkEdit(_ st: AtomEditState) {
        var found: BlockState?
        if let b = blocks.first(
            where: { $0.id == st.blockId }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == st.blockId }) {
                    found = it
                    break
                }
            }
        }
        guard let b = found else {
            DiagLog.shared.log(.warn,
                "EDIT md mark edit commit miss "
                + "\(st.blockId)")
            closePanel(restore: .none,
                       via: "mdmark-miss")
            return
        }
        let chars = Array(b.text)
        let fs = st.srcFullStart
        let fe = fs + st.srcFullLen
        guard fs >= 0, fe <= chars.count,
              String(chars[fs..<fe]) == st.srcOrigFull
        else {
            DiagLog.shared.log(.warn,
                "EDIT md mark edit commit drift "
                + "\(b.id) type=\(st.markKind) "
                + "span=\(fs)+\(st.srcFullLen)")
            closePanel(restore: .none,
                       via: "mdmark-drift")
            return
        }
        let draft = st.draft
            .replacingOccurrences(of: "\r\n",
                                  with: " ")
            .replacingOccurrences(of: "\n",
                                  with: " ")
            .replacingOccurrences(of: "\r",
                                  with: " ")
        pushHistory()
        if st.markKind == "footnote" {
            if draft.isEmpty {
                removeRunRange(b, start: fs,
                               len: st.srcFullLen)
            } else {
                guard st.markStart >= 0,
                      st.markStart + st.markLen
                          <= chars.count,
                      String(chars[st.markStart..<(
                          st.markStart + st.markLen)])
                          == st.origDraft
                else {
                    DiagLog.shared.log(.warn,
                        "EDIT md mark edit commit "
                        + "drift \(b.id) "
                        + "type=footnote def")
                    closePanel(restore: .none,
                               via: "mdmark-drift")
                    return
                }
                removeRunRange(b, start: st.markStart,
                               len: st.markLen)
                insertRun(b, at: st.markStart,
                          run: ["text": draft])
            }
        } else {
            let innerOff = st.markStart - fs
            let prefix = String(
                Array(st.srcOrigFull)
                    .prefix(max(0, innerOff)))
            let suffix = String(
                Array(st.srcOrigFull).dropFirst(
                    max(0, innerOff + st.markLen)))
            var newFull: String
            if draft.isEmpty {
                newFull = ""
            } else if st.markKind == "hashtag" {
                newFull = draft
            } else if st.markKind == "link" {
                let u = st.url.trimmingCharacters(
                    in: .whitespaces)
                if u.isEmpty {
                    newFull = draft
                } else if u == st.srcOrigUrl {
                    newFull = prefix + draft + suffix
                } else {
                    newFull = "[" + draft + "]("
                        + u + ")"
                }
            } else {
                newFull = prefix + draft + suffix
            }
            removeRunRange(b, start: fs,
                           len: st.srcFullLen)
            if !newFull.isEmpty {
                insertRun(b, at: fs,
                          run: ["text": newFull])
            }
        }
        b.invalidateMdCache()
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT md mark edit commit \(b.id) "
            + "type=\(st.markKind) "
            + "span=\(fs)+\(st.srcFullLen) "
            + "len=\(draft.count) src-preserved")
        // 预览态不落焦（既有口径）：关闭单点只清会话。
        closePanel(restore: .none, via: "mdmark-save")
        presentRun(anchorId: b.id,
                   reason: "md-mark-edit")
    }
}
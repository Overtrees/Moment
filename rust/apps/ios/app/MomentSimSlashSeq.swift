// 真斜杠序列景（SZ216 体量拆分自
// MomentSimAuditMd.swift 迁出，纯搬移零行为
// 变更）：slashSeqLog/planSlashSeq，仅 sim
// 编入，不改产品。audit 逐项行为判读
// helper 与 planFirstLineQuote（自
// MomentSimNext.swift 体量迁入）同居本文件。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    // ── 行为判读行（假覆盖根治）：逐项末步
    // 以行为不变量判 PASS/FAIL，DONE tally
    // 由 checkPrefix 谓词计数恒等。只在对应
    // 前缀景发判读（mix 同体 lift 景不发、
    // 不报假零）；detail 禁含 PASS/FAIL 词
    // 防一线双计。判据只认文本保全/编辑收
    // 口/块保全/原子计数，不锁几何硬编值。
    func auditVerdict(_ name: String, _ ok: Bool,
                      _ detail: String = "") {
        guard checkPrefix == "auditcheck"
        else { return }
        log("auditcheck \(name) "
            + (ok ? "PASS" : "FAIL")
            + (detail.isEmpty ? "" : " " + detail))
    }
    func slashseqVerdict(_ name: String,
                         _ ok: Bool,
                         _ detail: String = "") {
        guard checkPrefix == "slashseqcheck"
        else { return }
        log("slashseqcheck \(name) "
            + (ok ? "PASS" : "FAIL")
            + (detail.isEmpty ? "" : " " + detail))
    }
    /// 块内原子 canonical 型别序（实账口径）。
    func auditAtoms(_ b: BlockState) -> [String] {
        b.runs.compactMap {
            ($0["_atom"] as? [String: Any])
                .flatMap { BlockKind
                    .canonicalAtomType($0) }
        }
    }
    /// 种子块 id 全保全（块数保全相对判据：
    /// 回车可合法增空段，不锁总数绝对值）。
    func auditPreserved(_ ids: [String]) -> Bool {
        ids.allSatisfy { id in
            ed.blocks.contains { $0.id == id }
        }
    }
    /// 全块展开文本（拆段型前/后文跨块保全）。
    func auditJoined() -> String {
        ed.blocks.map(\.expandedText)
            .joined(separator: "\n")
    }
    /// 编辑收口+锚/下行保全（audit 景共判据）。
    func auditClosedPreserved(_ id: String) -> Bool {
        ed.editingBlockId != id
            && auditPreserved(["am-anchor", "am-below"])
    }
    // 以下逐项末步判读集中本文件：AuditMd
    // 文件逼近 1000 行上限，调用点只一行。
    func auditForgeVerdict(_ act: String,
                           content: [String]) {
        let b = target(), flat = b.expandedText
        let pieces = content.filter { $0 != "\n" }
            + (act == "divider" ? [] : ["丙"])
        // divider 无输入：认骨架/原子在位特例。
        // code/math 展开文本为原子体首行且丙
        // 插入体中，认原子型别+丙保全。
        let body = act == "divider"
            ? flat.contains("---")
                || auditAtoms(b).contains("divider")
            : (act == "codeBlock"
                || act == "mathBlock")
                ? auditAtoms(b).contains(act)
                    && flat.contains("丙")
                : pieces.allSatisfy(flat.contains)
        auditVerdict("forge-\(act)",
            body && auditClosedPreserved(b.id),
            "editing=\(ed.editingBlockId ?? "nil")"
            + " blocks=\(ed.blocks.count)")
    }
    func auditInlineVerdict(_ act: String) {
        let b = target()
        // link 特例：目标 URL 在 runs 标记面，
        // 不在展开文本，认 runs 全量描述。
        let body = act == "link"
            ? String(describing: b.runs)
                .contains("example.com/a")
            : b.expandedText.contains(
                act == "formula" ? "x^2+1" : "甲乙")
        auditVerdict("inline-\(act)",
            body && auditClosedPreserved(b.id),
            "editing=\(ed.editingBlockId ?? "nil")"
            + " blocks=\(ed.blocks.count)")
    }
    func auditCardVerdict(_ act: String) {
        let b = target()
        // 媒体型别落目标块+尾随段输入保全。
        auditVerdict("card-\(act)",
            b.type == act
            && auditJoined().contains("媒体下正文甲")
            && auditPreserved(
                ["am-anchor", "am-below"]),
            "type=\(b.type)"
            + " blocks=\(ed.blocks.count)")
    }
    func auditMixPageVerdict() {
        let ids = ["mix-p1", "mix-h", "mix-p2",
            "mix-quote", "mix-p3", "mix-callout",
            "mix-code", "mix-math", "mix-h3",
            "mix-todo1", "mix-table",
            "mix-table-plain", "mix-todo",
            "mix-bullet", "mix-number",
            "mix-divider", "mix-p4", "mix-card"]
        auditVerdict("mix-page",
            auditPreserved(ids),
            "blocks=\(ed.blocks.count)"
            + " seeds=\(ids.count)")
    }
    func auditMixChainVerdict(_ id: String) {
        guard let b = ed.blocks.first(
            where: { $0.id == id }) else {
            auditVerdict("mix-\(id)", false,
                         "missing=1")
            return
        }
        let flat = b.expandedText
        let frag: String = switch id {
        case "mix-code": "let a = 1"
        case "mix-math": "E = mc^2"
        case "mix-table": "甲列"
        case "mix-divider": "---"
        default: "丙"
        }
        auditVerdict("mix-\(id)",
            flat.contains(frag)
            && (id == "mix-divider"
                || flat.contains("丙"))
            && ed.editingBlockId != id
            && auditPreserved(
                ["mix-p1", "mix-card", "mix-p4"]),
            "editing=\(ed.editingBlockId ?? "nil")"
            + " blocks=\(ed.blocks.count)")
    }
    func auditAtomMixVerdict(_ act: String) {
        // 回车拆段后文跨块保全认 joined（263 判定
        // atommix 四型红：只认目标块 flat，后文乙
        // 拆入新块即误红；matrix 同口径已 joined）。
        let b = target(), flat = auditJoined()
        let typed = act == "formula"
            ? "y^2" : "续打丙"
        auditVerdict("atommix-\(act)",
            ["前文甲", "后文乙", typed]
                .allSatisfy(flat.contains)
            && auditClosedPreserved(b.id),
            "atoms="
            + auditAtoms(b).joined(separator: ",")
            + " blocks=\(ed.blocks.count)")
    }
    func auditMatrixVerdict(_ act: String) {
        let b = target(), joined = auditJoined()
        let media = ["image", "gallery",
                     "imageTextRow"]
        // 媒体/divider 特例：续打字不落目标块，
        // 认型别/原子在位；其余认续打字保全。
        // link 特例：展开文本可含 URL 斜杠，
        // 不判斜杠残留（URL 保全归 inline 景）。
        let body: Bool = if media.contains(act) {
            ed.blocks.contains {
                media.contains($0.type)
                    || auditAtoms($0).contains {
                        media.contains($0) }
            }
        } else if act == "divider" {
            joined.contains("---")
                || ed.blocks.contains {
                    auditAtoms($0)
                        .contains("divider") }
        } else {
            joined.contains(
                act == "formula" ? "y^2" : "续丙")
        }
        auditVerdict("matrix-text-x-\(act)",
            body
            && joined.contains("前文甲")
            && joined.contains("后文乙")
            && (act == "link"
                || !joined.contains("/"))
            && auditClosedPreserved(b.id),
            "type=\(b.type)"
            + " blocks=\(ed.blocks.count)")
    }
    func auditMatrixPairVerdict(_ first: String,
                                _ second: String) {
        let b = target(), joined = auditJoined()
        auditVerdict(
            "matrix-\(first)-x-\(second)",
            joined.contains("前文甲")
            && joined.contains("后文乙")
            && !joined.contains("/")
            && auditClosedPreserved(b.id),
            "atoms="
            + auditAtoms(b).joined(separator: ",")
            + " blocks=\(ed.blocks.count)")
    }

    // ── 真斜杠序列（fix/slash-insert-atom-mix）──
    // 已有文本段委托链逐字键入「测试文本/」开面板
    // 选标题、续打甲/选引用、乙/选待办、丙：三原子
    // 同行并存、块数不变、无 / 残留。第二轮同序列
    // 以 marked 组字查询（拼音未上屏）选单，判组字
    // 尾不整行接管、查询不落正文。
    func slashSeqLog(_ tag: String) {
        let b = target()
        let atoms = b.runs.compactMap {
            ($0["_atom"] as? [String: Any])
                .flatMap { BlockKind
                    .canonicalAtomType($0) }
        }
        log("slashseq \(tag) type=\(b.type)"
            + " blocks=\(ed.blocks.count)"
            + " atoms=\(atoms.joined(separator: ","))"
            + " slashOpen=\(ed.slashBlockId ?? "nil")"
            + " query=[\(ed.slashQuery)]"
            + " text=[\(b.text)]")
    }
    func planSlashSeq() {
        for marked in [false, true] {
            let tag = marked ? "marked" : "plain"
            step(0.9) { self.reset() }
            step(1.5) {
                let b = self.target()
                _ = self.ed.tvForBlock(b.id)?
                    .becomeFirstResponder()
            }
            step(0.9) {
                let b = self.target()
                self.type("测试文本", into: b)
                self.slashSeqLog("\(tag) seed-text")
            }
            for (act, after) in [("heading1", "甲"),
                                 ("quote", "乙"),
                                 ("todo", "丙")] {
                step(0.9) {
                    let b = self.target()
                    if b.text.isEmpty {
                        self.type("测试文本", into: b)
                    }
                    self.type("/", into: b)
                    if marked,
                       let tv = self.ed.tvForBlock(b.id) {
                        tv.setMarkedText(
                            "biaoti",
                            selectedRange: NSRange(
                                location: 6, length: 0))
                    }
                    self.slashSeqLog(
                        "\(tag) before-\(act)")
                    self.ed.applySlash(act)
                    self.slashSeqLog(
                        "\(tag) after-\(act)")
                }
                step(0.9) {
                    let b = self.target()
                    self.type(after, into: b)
                    self.slashSeqLog(
                        "\(tag) typed-\(after)")
                }
            }
            step(0.9) {
                let b = self.target()
                self.measure("slashseq \(tag) final", b)
                self.snap("slashseq-\(tag)", "final")
                // 轮末行为判读：三原子同行并存
                // （canonical 型别序 heading/
                // quote/todo，BlockKind 别名表
                // 实账）、块数不变（reset 三块）、
                // 无斜杠残留、种子与续打字保全。
                let atoms = self.auditAtoms(b)
                let flat = b.expandedText
                let ok = atoms
                    == ["heading", "quote", "todo"]
                    && self.ed.blocks.count == 3
                    && !flat.contains("/")
                    && ["测试文本", "甲", "乙", "丙"]
                        .allSatisfy(flat.contains)
                self.slashseqVerdict(
                    "\(tag)-round", ok,
                    "atoms="
                    + atoms.joined(separator: ",")
                    + " blocks=\(self.ed.blocks.count)"
                    + " slash=\(flat.contains("/") ? 1 : 0)")
            }
        }
        // 胶囊首插间距三态：上行预览胶囊 + 空段
        // 首插 callout（编辑态）→ 提交预览 → 二次
        // 进入，逐态量 seg/faceLayer 顶距账。
        step(0.9) {
            self.ed.blocks = [
                self.para("am-anchor",
                          "> [!NOTE] 上行预览胶囊"),
                self.para("am-target", ""),
                self.para("am-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = "am-target"
        }
        step(0.9) {
            let b = self.target()
            self.type("/", into: b)
            self.ed.applySlash("callout")
        }
        step(0.9) {
            let b = self.target()
            self.measure("capsule first-insert", b)
            self.snap("capsule", "first")
        }
        step(0.9) {
            let b = self.target()
            self.ed.commitMdEdit(b)
            self.measure("capsule preview", b)
            self.snap("capsule", "preview")
        }
        step(0.9) {
            let b = self.target()
            self.ed.beginMdEdit(b)
            self.measure("capsule reedit", b)
            self.snap("capsule", "reedit")
        }
        // 种子同行原子逐型点按进子编辑（demo_
        // studio st3/st4 同形载入节点）：面中心
        // 合成点按 handleAtomTap，逐原子断言
        // atomEdit 开启型别（真触摸归真机）。
        step(0.9) {
            self.ed.blocks = [
                BlockState(node: [
                    "id": "st3", "type": "paragraph",
                    "children": [
                        ["text": "早上先摸土，记住 "],
                        ["id": "st3q", "type": "quote",
                         "children": [["text": "见干见湿"]]],
                        ["text": "，别浇透。"],
                    ]]),
                BlockState(node: [
                    "id": "st4", "type": "paragraph",
                    "children": [
                        ["id": "st4c", "type": "callout",
                         "calloutType": "tip",
                         "children": [["text": "新芽怕晒"]]],
                        ["text": "，"],
                        ["id": "st4k", "type": "codeBlock",
                         "children": [["text": "dry?water:wait"]]],
                        ["text": "贴盆边"],
                    ]]),
                self.para("am-below", "下行对照乙"),
            ]
            // 进 st3 编辑态强制 tv 按新块重建，
            // 免前段 capsule 面残留串账。
            self.ed.editingBlockId = "st3"
            self.ed.focusBlockId = "st3"
        }
        step(1.2) {
            var seedOpened: [String] = []
            for bid in ["st3", "st4"] {
                guard let tv = self.ed.tvForBlock(bid)
                else {
                    self.log("seedtap \(bid) tv=nil")
                    self.slashseqVerdict(
                        "seedtap-\(bid)", false,
                        "tv=nil")
                    continue
                }
                var rects: [CGRect] = []
                let full = NSRange(
                    location: 0,
                    length: tv.textStorage.length)
                tv.textStorage.enumerateAttribute(
                    Marks.atomKey, in: full
                ) { value, range, _ in
                    guard value != nil else { return }
                    let glyphs = tv.layoutManager
                        .glyphRange(
                            forCharacterRange: range,
                            actualCharacterRange: nil)
                    var r = tv.layoutManager
                        .boundingRect(
                            forGlyphRange: glyphs,
                            in: tv.textContainer)
                    r.origin.x += tv.textContainerInset.left
                    r.origin.y += tv.textContainerInset.top
                    rects.append(r)
                }
                var opened: [String] = []
                for r in rects {
                    let g = SimTapGesture()
                    g.pt = CGPoint(x: r.midX, y: r.midY)
                    tv.perform(
                        Selector(("handleAtomTap:")),
                        with: g)
                    self.log("seedtap \(bid)"
                        + " face=\(self.fmt(r.minX)),"
                        + "\(self.fmt(r.minY)),"
                        + "\(self.fmt(r.width))x"
                        + "\(self.fmt(r.height))"
                        + " edit="
                        + (self.ed.atomEdit?.type ?? "nil"))
                    opened.append(
                        self.ed.atomEdit?.type ?? "nil")
                    self.ed.atomEdit = nil
                }
                // 种子点按判读：逐面点按开子编辑
                // 型别序与种子原子序逐一对应
                // （st3 quote；st4 callout/
                // codeBlock），面缺失/串面即红。
                seedOpened += opened
            }
            // tvForBlock 两 bid 同返编辑 tv、面
            // 集相同，逐 bid 型别序无判别力；
            // 认两轮合集点开三种子型别。
            self.slashseqVerdict(
                "seedtap-all",
                ["quote", "callout", "codeBlock"]
                    .allSatisfy(seedOpened.contains),
                "opened="
                + seedOpened.joined(separator: ","))
            self.snap("seedtap", "final")
        }
        // 回车第二行光标/抖动量测：普通文本回车
        // 后空段 caretRect 顶/高、首字落入段帧
        // 位移（帧差）。
        step(0.9) { self.reset() }
        step(0.9) {
            let b = self.target()
            _ = self.ed.tvForBlock(b.id)?
                .becomeFirstResponder()
            self.type("第一行文本", into: b)
            self.type("\n", into: b)
        }
        step(0.9) {
            let fid = self.ed.focusBlockId ?? "nil"
            if let tv = self.ed.tvForBlock(fid),
               let pos = tv.selectedTextRange?.start {
                let r = tv.caretRect(for: pos)
                self.log("caret enter focus=\(fid)"
                    + " caretY=\(self.fmt(r.minY))"
                    + " caretH=\(self.fmt(r.height))"
                    + " tvH=\(self.fmt(tv.bounds.height))")
            } else {
                self.log("caret enter tv=nil focus=\(fid)")
            }
            self.snap("caret", "enter")
        }
        step(0.9) {
            if let b = self.ed.blocks.first(
                where: { $0.id == self.ed.focusBlockId }) {
                self.type("第", into: b)
            }
        }
        step(0.9) {
            let fid = self.ed.focusBlockId ?? "nil"
            if let tv = self.ed.tvForBlock(fid),
               let pos = tv.selectedTextRange?.start {
                let r = tv.caretRect(for: pos)
                self.log("caret typed focus=\(fid)"
                    + " caretY=\(self.fmt(r.minY))"
                    + " caretH=\(self.fmt(r.height))"
                    + " tvH=\(self.fmt(tv.bounds.height))")
            }
            self.snap("caret", "typed")
        }
    }
}

extension AuditMdRunner {
    /// 首行引用真序列（2026-12-13 真机）：空段
    /// /选引用落骨架→骨架内打字→/开菜单（不
    /// 卡死、步骤续行即证）→选标题同行混排，
    /// 断言双原子并存且骨架前缀零残留。
    func planFirstLineQuote() {
        // 全块型骨架升格矩阵（用户扩围：块开头
        // 都混不了）：逐型空段 / 落骨架→骨架内
        // 打字→/ 开菜单→异型同行，断言双原子。
        let hosts: [(String, String)] = [
            ("quote", "quote"), ("callout", "callout"),
            ("heading1", "heading"),
            ("heading2", "heading"),
            ("heading3", "heading"), ("todo", "todo"),
            ("bulletList", "bulleted-list"),
            ("numberList", "numbered-list"),
            ("codeBlock", "codeBlock"),
            ("divider", "divider"),
        ]
        for (act, hostType) in hosts {
            let second = hostType == "heading"
                ? "quote" : "heading1"
            let secondType = hostType == "heading"
                ? "quote" : "heading"
            step(0.9) { self.reset() }
            step(1.2) {
                let b = self.target()
                _ = self.ed.tvForBlock(b.id)?
                    .becomeFirstResponder()
                self.type("/", into: b)
                self.ed.applySlash(act)
                self.slashSeqLog(
                    "firstline \(act) skeleton")
            }
            step(0.9) {
                let b = self.target()
                if act == "divider" {
                    self.ed.beginMdEdit(b)
                }
                self.type("甲", into: b)
                self.slashSeqLog(
                    "firstline \(act) typed")
            }
            step(0.9) {
                let b = self.target()
                self.type("/", into: b)
                self.log("firstline \(act) menu open="
                    + (self.ed.slashBlockId ?? "nil"))
            }
            step(0.9) {
                self.ed.applySlash(second)
                self.slashSeqLog(
                    "firstline \(act) promoted")
            }
            step(0.9) {
                let b = self.target()
                self.type("乙", into: b)
                let atoms = b.runs.compactMap {
                    ($0["_atom"] as? [String: Any])
                        .flatMap { BlockKind
                            .canonicalAtomType($0) }
                }
                let pass = atoms
                    == [hostType, secondType]
                self.log("firstline \(act) "
                    + (pass ? "PASS" : "FAIL")
                    + " atoms="
                    + atoms.joined(separator: ",")
                    + " text=[\(b.text)]")
                self.snap("firstline-\(act)", "final")
            }
        }
    }
}

#endif

// ── 组字会话单源（线H F8）──
// marked 末态/冻结高/折行判据/心跳/提交拍
// caret 校正判据只此一账：正文游程、块面、
// 标题、卡内/原子/链接/查找字段同消费，宿
// 主只供量测（caretRect/存储长/选区）与呈现
// 回调，不再各持一份 marked 账或判据副本。
// 系统 alert 内字段（音乐 URL 编辑）为系统
// 承载、无 marked 钩，属系统面边界（DESIGN
// 选区/组字节登记），不在本单源覆盖内。

import Foundation
import SwiftUI
import UIKit

/// D 线系统行为整替总开关（2026-12-30 裁定 §2/§3/§4）：
/// 默认关=现行；开=零写档2+校正试删、删下扩、全选系统。
enum SystemBehaviorGate {
    static let key = "moment.systemBehaviorProto"
    static var on: Bool { UserDefaults.standard.bool(forKey: key) }
    static func set(_ v: Bool) {
        UserDefaults.standard.set(v, forKey: key)
        if !v { ComposeProtoLedger.clear() }
        DiagLog.shared.log(.info, "EDIT system-behavior toggle on=\(v ? 1 : 0) src=bridge-settings")
    }
}
/// 波0 组字零写（§2）：0现行/1全冻/2算术折行；
/// mode 认生效档（系统档开恒2），storedMode 存值。
enum ComposeZeroWriteGate {
    static let key = "moment.composeZeroWriteProto"
    static var storedMode: Int { min(2, max(0, UserDefaults.standard.integer(forKey: key))) }
    static var mode: Int { SystemBehaviorGate.on ? 2 : storedMode }
    static func set(_ v: Int) {
        let m = min(2, max(0, v)); UserDefaults.standard.set(m, forKey: key)
        if m == 0 { ComposeProtoLedger.clear() }
        DiagLog.shared.log(.info,
            "EDIT compose-proto toggle "
            + "proto=\(m) src=bridge-settings")
    }
}
/// 零写判别账本：逐轮 keys/markedMax/
/// lagMax+被拦计数，提交拍汇总
/// compose-proto 后清零；proto=0 零触达。
enum ComposeProtoLedger {
    private(set) static var round = 0
    private static var keys = 0, markedMax = 0, lagMax = 0
    private static var bStrip = 0, bFix = 0, bMeasure = 0, bPublish = 0
    static func clear() {
        keys = 0; markedMax = 0; lagMax = 0
        bStrip = 0; bFix = 0
        bMeasure = 0; bPublish = 0
    }
    static func noteKey(markedLen: Int, lag: Int) {
        guard ComposeZeroWriteGate.mode > 0 else { return }
        keys += 1; markedMax = max(markedMax, markedLen)
        if lag > 0 { lagMax = max(lagMax, lag) }
    }
    static func noteLag(_ lag: Int) {
        if ComposeZeroWriteGate.mode > 0, lag > 0 { lagMax = max(lagMax, lag) }
    }
    static func blocked(_ kind: String) {
        guard ComposeZeroWriteGate.mode > 0 else { return }
        switch kind {
        case "strip": bStrip += 1
        case "fix": bFix += 1
        case "measure": bMeasure += 1
        default: bPublish += 1
        }
    }
    static func noteCommit() {
        guard ComposeZeroWriteGate.mode > 0, keys > 0 else { return }
        round += 1
        DiagLog.shared.log(.info,
            "EDIT compose-proto round=\(round) "
            + "proto=\(ComposeZeroWriteGate.mode) sys=\(SystemBehaviorGate.on ? 1 : 0) "
            + "keys=\(keys) markedMax=\(markedMax) "
            + "lagMax=\(lagMax) "
            + "blocked={strip:\(bStrip),fix:\(bFix),"
            + "measure:\(bMeasure),"
            + "publish:\(bPublish)} "
            + "src=editor-compose")
        clear()
    }
}
struct ComposeSession {
    // marked 末态（提交拍上屏末位派生账）。
    var markedStart = 0
    var markedLen = 0
    var markedStorageLen = 0
    // 量测冻结账：同行恒回冻结高、折行放行。
    var frozenH: CGFloat = -1
    var frozenW: CGFloat = -1
    var caretTop: CGFloat = -1
    var foldPending = false
    var foldMarkedLen = 0
    var folds = 0
    var caretCheckLen = -1
    var lastCaretTop = -1.0
    // 本轮组字系统选区 lag 峰值（决策行账）。
    var maxLag = 0

    mutating func noteMarked(start: Int, len: Int,
                             storageLen: Int) {
        markedStart = start
        markedLen = len
        markedStorageLen = storageLen
    }
    mutating func noteLag(_ lag: Int) {
        if lag > 0 { maxLag = max(maxLag, lag) }
    }
    /// 提交拍消费末态账并归零（双相重断言的
    /// defer 相认捕获值、不再读本账）。
    mutating func takeCommitEnd(
        storageLen: Int) -> Int? {
        defer { markedLen = 0; maxLag = 0 }
        return Self.commitEnd(
            markedStart: markedStart,
            markedLen: markedLen,
            markedStorageLen: markedStorageLen,
            storageLen: storageLen)
    }
    /// 上屏末位派生：提交后存储长减组字外文
    /// 本长 = 上屏长，起点+上屏长。
    static func commitEnd(markedStart: Int,
                          markedLen: Int,
                          markedStorageLen: Int,
                          storageLen: Int) -> Int? {
        let committed = storageLen
            - (markedStorageLen - markedLen)
        guard markedLen > 0, committed >= 0
        else { return nil }
        return markedStart + committed
    }
    /// 组字期 caret 末位判别（286 整替 285：
    /// 284 门认 intent 末位折叠、285 门认实
    /// 际选区折叠，同型漏网——拼音 intent 与
    /// 实际选区都可认末音节区间（len>0），
    /// caret 绘制认选区起点即停音节首/串中
    /// 间，横竖屏超长组字同病。整替判别只
    /// 认意图终点：相对 marked 的 intent 区
    /// 间终点抵 marked 末 = 输入法意图 caret
    /// 在文末，实际选区只要落在 marked 内且
    /// 未折叠抵末（折叠 lag/音节区间同认）
    /// 即校正折叠至 marked 末；意图终点非
    /// 末位（段内选字/点按移位）恒拒、不抢
    /// 选区；选区越 marked 界恒拒。回校正
    /// 目标（文档偏移），nil = 不写。
    static func markedCaretTarget(
        intentLoc: Int, intentLen: Int,
        markedStart: Int, markedLen: Int,
        selLoc: Int, selLen: Int) -> Int? {
        guard markedLen > 0,
              intentLoc >= 0, intentLen >= 0,
              intentLoc + intentLen == markedLen,
              selLen >= 0,
              selLoc >= markedStart,
              selLoc + selLen
                  <= markedStart + markedLen,
              !(selLen == 0
                && selLoc == markedStart + markedLen)
        else { return nil }
        return markedStart + markedLen
    }
    /// lag 签名：折叠选区落在 marked 区间
    /// [start, commitEnd) 即系统滞后、校正至
    /// 上屏末位；区间外认系统（点按他处）。
    static func lagFix(selLoc: Int, selLen: Int,
                       markedStart: Int,
                       commitEnd: Int) -> Bool {
        selLen == 0
            && selLoc >= markedStart
            && selLoc < commitEnd
    }
    /// 提交拍重断言判据：sel 精确落上屏末位
    /// 恒重断言，不认 lag/折行门（281 实证
    /// 显示帧与 sel 数值分叉不可观测、门控
    /// 即漏网）；sel 已移位/非零选区必拒。
    static func reassertDue(selLoc: Int,
                            selLen: Int,
                            commitEnd: Int) -> Bool {
        selLen == 0 && selLoc == commitEnd
    }
    /// 真往返前位：同值赋值非选区变更、系统
    /// 不重算 caret 帧（281 实证）；end→前
    /// 字界→end 同拍制造真变更、终态不变。
    /// 前位避代理对低位；end=0 无前位必拒。
    static func reassertPrev(
        end: Int, lastUnit: UInt16?) -> Int? {
        guard end > 0 else { return nil }
        if let u = lastUnit,
           (0xDC00...0xDFFF).contains(u),
           end >= 2 {
            return end - 2
        }
        return end - 1
    }
    /// caretRect 分类：x>0 正常；x=0 且前字
    /// 在上一行 = 折行 forward 亲和；x=0 且
    /// 前字同行 = 布局退化。只记账不改写。
    static func rectClass(caretX: Double,
                          caretY: Double,
                          prevX: Double,
                          prevY: Double) -> String {
        if caretX > 0 { return "ok" }
        if prevX > 0, caretY > prevY + 1 {
            return "wrap-fwd"
        }
        return "degen"
    }
    /// caretRect 降频：首查恒 due，marked
    /// 增长满 2 字再查（285：6 字窗折行检
    /// 出迟、溢出压盖注意卡实证）。
    static func caretCheckDue(
        markedLen: Int, lastCheckLen: Int) -> Bool {
        lastCheckLen < 0
            || markedLen - lastCheckLen >= 2
            || markedLen < lastCheckLen
    }
    /// 折行增量 needed：冻结/帧高取大+步长。
    static func foldNeeded(frozenH: CGFloat,
                           frameH: CGFloat,
                           step: CGFloat,
                           lines: Int = 1) -> CGFloat {
        max(frozenH, frameH)
            + step * CGFloat(max(1, lines))
    }
    /// 折行看门狗：caret 退化（越冻结帧）或
    /// marked 增长超行容量即放行量测。
    static func foldWatchdog(
        caretTop: Double, markedLen: Int,
        lastFoldLen: Int, capacity: Int) -> Bool {
        caretTop < 0
            || markedLen - lastFoldLen >= capacity
    }
    /// 组字心跳节流：0.3s 内不重臂跟随。
    static func heartbeatDue(
        now: TimeInterval,
        lastEventAt: TimeInterval) -> Bool {
        now - lastEventAt > 0.3
    }
    /// 冻结高判据：折行待量/无冻结值/宽变回
    /// nil 走真量测，同行回冻结高。
    func frozenHeight(width w: CGFloat,
                      boundsW: CGFloat) -> CGFloat? {
        guard !foldPending, frozenH > 0,
              abs(w - boundsW) < 0.5,
              frozenW <= 0 || abs(w - frozenW) < 0.5
        else { return nil }
        return frozenH
    }
}

extension UITextInput {
/// 空段钳制行高净化（286 卡下组字四行重
/// 叠整替）：钳制（maximumLineHeight=10）
/// 只归非聚焦空段呈现，恒不入输入面——卡
/// 下空段建串时未聚焦钳制落存储/分隔符，
/// 落焦后组字 marked 继承钳制样式、超长
/// 组字逐行 10pt 压缩重叠。组字写者点同
/// 拍净化 typing 与 marked 区间段落样式
/// （钳制值识别单点 emptyParagraphLine-
/// Height，倍数回正文节奏 1.75），呈现账
/// 不动、输入账恒正常行高。
private func stripClampStyle(
    _ style: NSParagraphStyle?
) -> NSParagraphStyle? {
    guard let style,
          style.maximumLineHeight > 0,
          style.maximumLineHeight
              <= RunStyle.emptyParagraphLineHeight,
          let m = style.mutableCopy()
              as? NSMutableParagraphStyle
    else { return nil }
    m.maximumLineHeight = 0
    if m.lineHeightMultiple <= 1 {
        m.lineHeightMultiple = 1.75
    }
    return m
}


    /// 组字钳制净化双相（286）：typing 相在
    /// super 前、marked 相在 super 后认区间。
    func stripMarkedClampStyle(
        _ markedText: String?, phase: String) {
        guard let tv = self as? UITextView else {
            return
        }
        // 波0 零写档：两相只记 would-strip
        // 不写存储/typingAttributes。判别
        // 只读现样式认钳制在位（零写）。
        if ComposeZeroWriteGate.mode > 0 {
            var would = false
            if phase == "typing" {
                would = markedText?.isEmpty == false
                    && stripClampStyle(
                        tv.typingAttributes[
                            .paragraphStyle]
                            as? NSParagraphStyle) != nil
            } else if let mr = markedTextRange {
                let s = offset(
                    from: beginningOfDocument,
                    to: mr.start)
                let l = offset(from: mr.start,
                               to: mr.end)
                if l > 0,
                   s + l <= tv.textStorage.length {
                    would = stripClampStyle(
                        tv.textStorage.attribute(
                            .paragraphStyle, at: s,
                            effectiveRange: nil)
                            as? NSParagraphStyle) != nil
                }
            }
            if would {
                ComposeProtoLedger.blocked("strip")
                DiagLog.shared.logOnce(
                    "compose-proto-strip-\(phase)",
                    .info,
                    "EDIT compose clamp-strip "
                    + "would-strip=1 via=\(phase) "
                    + "proto="
                    + "\(ComposeZeroWriteGate.mode) "
                    + "fix=blocked "
                    + "src=editor-compose")
            }
            return
        }
        if phase == "typing" {
            guard let markedText,
                  !markedText.isEmpty,
                  let clean = stripClampStyle(
                      tv.typingAttributes[
                          .paragraphStyle]
                          as? NSParagraphStyle)
            else { return }
            tv.typingAttributes[.paragraphStyle]
                = clean
        } else {
            guard let mr = markedTextRange
            else { return }
            let start = offset(
                from: beginningOfDocument,
                to: mr.start)
            let len = offset(
                from: mr.start, to: mr.end)
            guard len > 0,
                  start + len
                      <= tv.textStorage.length,
                  let clean = stripClampStyle(
                      tv.textStorage.attribute(
                          .paragraphStyle, at: start,
                          effectiveRange: nil)
                          as? NSParagraphStyle)
            else { return }
            tv.textStorage.beginEditing()
            tv.textStorage.addAttribute(
                .paragraphStyle, value: clean,
                range: NSRange(location: start,
                               length: len))
            tv.textStorage.endEditing()
        }
        DiagLog.shared.logOnce(
            "compose-clamp-strip-\(phase)",
            .info,
            "EDIT compose clamp-strip "
            + "via=\(phase) src=editor-run")
    }
    /// 组字期 caret 末位校正单点（285 整替）：
    /// setMarkedText 事务内同拍判别+落定相
    /// 复断言（事务内写选区可被系统 marked
    /// 内部选区盖回，下一拍仍 lag 才再写，
    /// 新组字/移位吞记 drop）。lag 而意图
    /// 终点非末位记 skip 行带 intent 真值
    /// 定责（284 无此行、未触发不可见）。
    func fixMarkedCaretEnd(
        intent: NSRange, markedText: String?,
        src: String) {
        guard let markedText, !markedText.isEmpty
        else { return }
        guard let mr = markedTextRange,
              let sel = selectedTextRange
        else {
            // 异常必记不去重吞（287）：有组字
            // 文本却无 marked/选区区间，校正
            // 写者点恒记 warn 定责。
            DiagLog.shared.log(.warn,
                "EDIT caret marked-entry "
                + "anomaly=1 reason="
                + "\(markedTextRange == nil ? "no-marked-range" : "no-sel") "
                + "intent=\(intent.location)"
                + "+\(intent.length) "
                + "markedTextLen="
                + "\(markedText.utf16.count) "
                + "proto="
                + "\(ComposeZeroWriteGate.mode) "
                + "fix=blocked "
                + "via=\(src) src=editor-compose")
            return
        }
        let start = offset(
            from: beginningOfDocument, to: mr.start)
        let markedLen = offset(
            from: mr.start, to: mr.end)
        let selLoc = offset(
            from: beginningOfDocument, to: sel.start)
        let selLen = offset(from: sel.start,
                            to: sel.end)
        // 入口判别行（287，只记行不改校正）：
        // 286 超长组字 sel 恒 marked 末-1 而
        // fix/skip 零行，intent 真值缺席无法
        // 分判别拒写与事务后系统落定两候选。
        // 入口恒记 intent/marked/sel 真值，
        // logOnce 按 intentDelta/selLag 形分
        // 桶（折叠/区间、marked 十位档）防刷
        // 环；异常形（intent 越界/选区越
        // marked 界）warn 直记不去重。
        let intentDelta = intent.location
            + intent.length - markedLen
        let selLag = start + markedLen
            - (selLoc + selLen)
        let entryText = "EDIT caret marked-entry "
            + "intent=\(intent.location)"
            + "+\(intent.length) "
            + "marked=\(start)+\(markedLen) "
            + "sel=\(selLoc)+\(selLen) "
            + "intentDelta=\(intentDelta) "
            + "selLag=\(selLag) "
            + "proto=\(ComposeZeroWriteGate.mode) "
            + (ComposeZeroWriteGate.mode > 0
                ? "fix=blocked " : "")
            + "via=\(src) src=editor-compose"
        // 零写账本逐键记（四宿主同点）：
        // keys/markedMax/lagMax 认本入口真值。
        ComposeProtoLedger.noteKey(
            markedLen: markedLen, lag: selLag)
        if intentDelta > 0 || selLoc < start
            || selLoc + selLen > start + markedLen {
            DiagLog.shared.log(
                .warn, entryText + " anomaly=1")
        } else {
            DiagLog.shared.logOnce(
                "caret-marked-entry-\(src)"
                + "-i\(max(-99, min(99, intentDelta)))"
                + "+\(intent.length == 0 ? 0 : 1)"
                + "-s\(max(-99, min(99, selLag)))"
                + "+\(selLen == 0 ? 0 : 1)"
                + "-m\(markedLen / 10)",
                .info, entryText)
        }
        guard let target = ComposeSession
            .markedCaretTarget(
                intentLoc: intent.location,
                intentLen: intent.length,
                markedStart: start,
                markedLen: markedLen,
                selLoc: selLoc, selLen: selLen)
        else {
            if selLoc >= start,
               selLoc < start + markedLen {
                DiagLog.shared.logOnce(
                    "caret-marked-skip-"
                    + "\(intent.location)"
                    + "+\(intent.length)"
                    + "-\(markedLen / 10)",
                    .info,
                    "EDIT caret marked-skip "
                    + "intent=\(intent.location)"
                    + "+\(intent.length) "
                    + "marked=\(start)+\(markedLen) "
                    + "sel=\(selLoc)+\(selLen) "
                    + "src=\(src)")
            }
            return
        }
        // 波0 零写档：只记 entry 不写选区
        // （含落定相 defer 复断言同停）。
        if ComposeZeroWriteGate.mode > 0 {
            ComposeProtoLedger.blocked("fix")
            return
        }
        writeMarkedCaretEnd(target)
        DiagLog.shared.logOnce(
            "caret-marked-fix-\(target - selLoc)"
            + "-\(markedLen / 10)",
            .info,
            "EDIT caret marked-fix "
            + "intent=\(intent.location)"
            + "+\(intent.length) "
            + "marked=\(start)+\(markedLen) "
            + "selBefore=\(selLoc) "
            + "lag=\(target - selLoc) "
            + "src=\(src)")
        DispatchQueue.main.async { [weak self] in
            guard let self,
                  let mr = self.markedTextRange,
                  let sel = self.selectedTextRange
            else { return }
            let mEnd = self.offset(
                from: self.beginningOfDocument,
                to: mr.end)
            let now = self.offset(
                from: self.beginningOfDocument,
                to: sel.start)
            let nowLen = self.offset(
                from: sel.start, to: sel.end)
            // 落定相复断言同认区间形选区（286）：
            // 系统盖回音节区间时 nowLen>0 仍校正。
            guard now < mEnd,
                  now + nowLen <= mEnd,
                  now >= target - markedLen,
                  !(nowLen == 0 && now == mEnd)
            else { return }
            self.writeMarkedCaretEnd(mEnd)
            DiagLog.shared.logOnce(
                "caret-marked-fix-defer-\(mEnd - now)",
                .info,
                "EDIT caret marked-fix "
                + "phase=defer selBefore=\(now) "
                + "markedEnd=\(mEnd) src=\(src)")
        }
    }
    private func writeMarkedCaretEnd(_ target: Int) {
        // 组字期零回写/零通知对（292 外查候
        // 选全并入）：全文档 ensureLayout 逐
        // 键强制重排与系统选区落位抢主线
        // 程，selectionWill/DidChange 通知
        // 对使 IME 按音节选区重断言盖回末
        // 位校正；只写选区单值，caret 帧认
        // 系统选区变更重算（提交拍重断言面
        // 保留 ensure+通知对、marked 已清）。
        guard let pos = position(
                from: beginningOfDocument,
                offset: target),
              let range = textRange(
                from: pos, to: pos)
        else { return }
        selectedTextRange = range
    }
    /// 提交拍 caret 真往返重断言单点（正文/
    /// 标题/字段同体，2148c517 机制）：成对
    /// 通知 + end→前字界→end 真选区变更驱
    /// 动系统重算 caret 帧，终态不变。只在
    /// marked 已清时调用。
    func reassertComposeCaret(at end: Int,
                              text: String) {
        guard markedTextRange == nil,
              let pos = position(
                from: beginningOfDocument,
                offset: end),
              let range = textRange(
                from: pos, to: pos)
        else { return }
        let ns = text as NSString
        let lastUnit: UInt16? =
            end > 0 && end <= ns.length
            ? ns.character(at: end - 1) : nil
        // 提交拍先落布局再重断言（283 外查候
        // 选并入）：TextKit 惰性布局未落定时
        // caret 显示帧认旧字形停末字左侧，sel
        // 数值精确与显示帧分叉。ensureLayout
        // 认提交区+layoutIfNeeded 同拍落定。
        if let tv = self as? UITextView,
           let lm = tv.textLayoutManager {
            lm.ensureLayout(for: lm.documentRange)
            tv.layoutIfNeeded()
        }
        inputDelegate?.selectionWillChange(self)
        if let prevOff = ComposeSession
            .reassertPrev(end: end,
                          lastUnit: lastUnit),
           let prevPos = position(
            from: beginningOfDocument,
            offset: prevOff),
           let prevRange = textRange(
            from: prevPos, to: prevPos) {
            selectedTextRange = prevRange
        }
        selectedTextRange = range
        inputDelegate?.selectionDidChange(self)
    }
}

extension UITextField {
    /// 字段面组字状态单点：marked 在途记末
    /// 态账；marked 清除拍按会话判据校正/
    /// 重断言（lag 区间或 sel 精确末位），
    /// sel 已移位记 skip 行定责。回是否在组字。
    @discardableResult
    func noteComposeState(
        _ session: inout ComposeSession,
        src: String) -> Bool {
        if let mr = markedTextRange {
            session.noteMarked(
                start: offset(
                    from: beginningOfDocument,
                    to: mr.start),
                len: offset(from: mr.start,
                            to: mr.end),
                storageLen: (text ?? "").utf16.count)
            return true
        }
        guard session.markedLen > 0 else {
            return false
        }
        ComposeProtoLedger.noteCommit()
        session.frozenH = -1
        let start = session.markedStart
        let markedLen = session.markedLen
        let maxLag = session.maxLag
        let storageLen = (text ?? "").utf16.count
        // D 线校正层试删：系统档提交拍零选区写。
        if SystemBehaviorGate.on {
            _ = session.takeCommitEnd(storageLen: storageLen)
            DiagLog.shared.log(.info, "EDIT caret commit-skip start=\(start) markedLen=\(markedLen) maxLag=\(maxLag) sys=1 reason=system-behavior src=\(src)")
            return false
        }
        guard let end = session.takeCommitEnd(
                storageLen: storageLen),
              end <= storageLen,
              let sel = selectedTextRange
        else {
            DiagLog.shared.log(.info,
                "EDIT caret commit-skip "
                + "start=\(start) "
                + "markedLen=\(markedLen) "
                + "maxLag=\(maxLag) "
                + "reason=no-end src=\(src)")
            return false
        }
        let selLoc = offset(
            from: beginningOfDocument, to: sel.start)
        let selLen = offset(from: sel.start,
                            to: sel.end)
        let lag = ComposeSession.lagFix(
            selLoc: selLoc, selLen: selLen,
            markedStart: start, commitEnd: end)
        guard lag || ComposeSession.reassertDue(
                selLoc: selLoc, selLen: selLen,
                commitEnd: end)
        else {
            DiagLog.shared.log(.info,
                "EDIT caret commit-skip "
                + "sel=\(selLoc) selLen=\(selLen) "
                + "commitEnd=\(end) "
                + "reason=sel-moved src=\(src)")
            return false
        }
        reassertComposeCaret(at: end, text: text ?? "")
        DiagLog.shared.log(.info,
            (lag ? "EDIT caret commit-fix "
                 : "EDIT caret commit-reassert ")
            + "phase=sync selBefore=\(selLoc) "
            + "commitEnd=\(end) "
            + "lag=\(end - selLoc) "
            + "maxLag=\(maxLag) src=\(src)")
        // defer 相：布局落定后二次重断言防盖
        // 回，被新组字/移光标吞记 drop 行。
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let marked = self.markedTextRange != nil
            let now = self.selectedTextRange.map {
                self.offset(
                    from: self.beginningOfDocument,
                    to: $0.start)
            } ?? -1
            let nowLen = self.selectedTextRange.map {
                self.offset(from: $0.start,
                            to: $0.end)
            } ?? -1
            guard !marked, now == end, nowLen == 0
            else {
                DiagLog.shared.log(.info,
                    "EDIT caret commit-reassert-drop "
                    + "commitEnd=\(end) sel=\(now) "
                    + "selLen=\(nowLen) "
                    + "marked=\(marked ? 1 : 0) "
                    + "reason="
                    + "\(marked ? "new-marked" : "sel-moved") "
                    + "src=\(src)")
                return
            }
            self.reassertComposeCaret(
                at: end, text: self.text ?? "")
            DiagLog.shared.log(.info,
                "EDIT caret commit-reassert "
                + "phase=defer commitEnd=\(end) "
                + "src=\(src)")
        }
        return false
    }
}

/// 组字 caret 末位校正承载子类（284）：
/// 字段/草稿面与正文 EditorTextView 同认
/// fixMarkedCaretEnd 单点，setMarkedText
/// 写者点判别 IME 意图、不抢段内选字。
final class ComposeField: UITextField {
    override func setMarkedText(
        _ markedText: String?,
        selectedRange: NSRange) {
        super.setMarkedText(
            markedText, selectedRange: selectedRange)
        fixMarkedCaretEnd(
            intent: selectedRange,
            markedText: markedText,
            src: "editor-field")
    }
}
final class ComposeDraftView: UITextView {
    override func setMarkedText(
        _ markedText: String?,
        selectedRange: NSRange) {
        super.setMarkedText(
            markedText, selectedRange: selectedRange)
        fixMarkedCaretEnd(
            intent: selectedRange,
            markedText: markedText,
            src: "editor-draft")
    }
}

/// 单行字段统一承载（卡内/链接/查找/原子
/// URL）：UITextField + ComposeSession，替
/// SwiftUI TextField 无 marked 钩的分叉。
/// 焦点认外部 Bool 绑定（nil = 系统点按）。
struct ComposeTextField: UIViewRepresentable {
    var text: Binding<String>
    var placeholder: String = ""
    var fontSize: CGFloat = 14
    var mono: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization:
        UITextAutocapitalizationType = .sentences
    var autocorrection: Bool = true
    var returnKey: UIReturnKeyType = .default
    var focus: Binding<Bool>? = nil
    var src: String
    var onSubmit: (() -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    func makeUIView(context: Context) -> UITextField {
        let f = ComposeField()
        f.delegate = context.coordinator
        f.addTarget(context.coordinator,
                    action: #selector(
                        Coordinator.editingChanged(_:)),
                    for: .editingChanged)
        apply(f)
        f.text = text.wrappedValue
        return f
    }
    private func apply(_ f: UITextField) {
        f.font = FontFactory.uiFont(
            size: fontSize, weight: .regular,
            style: .body, mono: mono)
        f.textColor = T.textMainUI
        f.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [
                .foregroundColor: T.textSecondaryUI,
                .font: f.font as Any,
            ])
        f.keyboardType = keyboardType
        f.autocapitalizationType = autocapitalization
        f.autocorrectionType = autocorrection
            ? .default : .no
        f.returnKeyType = returnKey
        f.adjustsFontForContentSizeCategory = true
    }
    func updateUIView(_ f: UITextField,
                      context: Context) {
        context.coordinator.parent = self
        apply(f)
        // 编辑/组字期禁反写（断组字），外部变
        // 更在非编辑态同步（标题面同纪律）。
        if !f.isFirstResponder,
           f.markedTextRange == nil,
           f.text != text.wrappedValue {
            f.text = text.wrappedValue
        }
        if let focus {
            if focus.wrappedValue,
               !f.isFirstResponder {
                DispatchQueue.main.async { [weak f] in
                    guard let f, f.window != nil,
                          focus.wrappedValue
                    else { return }
                    f.becomeFirstResponder()
                }
            } else if !focus.wrappedValue,
                      f.isFirstResponder {
                DispatchQueue.main.async { [weak f] in
                    guard let f,
                          !focus.wrappedValue
                    else { return }
                    f.resignFirstResponder()
                }
            }
        }
    }
    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView f: UITextField,
                      context: Context) -> CGSize? {
        // 零写档组字期恒回冻结高零量测。
        if f.markedTextRange != nil,
           ComposeZeroWriteGate.mode > 0,
           context.coordinator.session.frozenH > 0,
           let w = proposal.width {
            ComposeProtoLedger.blocked("measure")
            return CGSize(width: w, height:
                context.coordinator.session.frozenH)
        }
        let w = proposal.width
            ?? f.sizeThatFits(CGSize(
                width: CGFloat.greatestFiniteMagnitude,
                height: CGFloat
                    .greatestFiniteMagnitude)).width
        let h = f.sizeThatFits(CGSize(
            width: w,
            height: CGFloat
                .greatestFiniteMagnitude)).height
        if f.markedTextRange != nil {
            context.coordinator.session.frozenH = h
        }
        return CGSize(width: w, height: h)
    }
    final class Coordinator: NSObject,
        UITextFieldDelegate {
        var parent: ComposeTextField
        var session = ComposeSession()
        init(parent: ComposeTextField) {
            self.parent = parent
        }
        @objc func editingChanged(_ f: UITextField) {
            _ = f.noteComposeState(
                &session, src: parent.src)
            if parent.text.wrappedValue != (f.text ?? "") {
                parent.text.wrappedValue = f.text ?? ""
            }
        }
        func textFieldDidChangeSelection(
            _ f: UITextField) {
            _ = f.noteComposeState(
                &session, src: parent.src)
        }
        func textFieldDidBeginEditing(
            _ f: UITextField) {
            parent.focus?.wrappedValue = true
        }
        func textFieldDidEndEditing(
            _ f: UITextField) {
            session = ComposeSession()
            parent.focus?.wrappedValue = false
        }
        func textFieldShouldReturn(
            _ f: UITextField) -> Bool {
            parent.onSubmit?()
            return false
        }
    }
}

/// 多行草稿统一承载（原子子编辑）：同会话
/// 账面，替 SwiftUI TextEditor 无 marked 钩。
struct ComposeTextEditor: UIViewRepresentable {
    var text: Binding<String>
    var fontSize: CGFloat = 14
    var mono: Bool = false
    var focus: Binding<Bool>? = nil
    var src: String

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    func makeUIView(context: Context) -> UITextView {
        let tv = ComposeDraftView()
        tv.delegate = context.coordinator
        tv.backgroundColor = .clear
        tv.textContainerInset = UIEdgeInsets(
            top: 0, left: 0, bottom: 0, right: 0)
        tv.textContainer.lineFragmentPadding = 0
        apply(tv)
        tv.text = text.wrappedValue
        return tv
    }
    private func apply(_ tv: UITextView) {
        tv.font = FontFactory.uiFont(
            size: fontSize, weight: .regular,
            style: .body, mono: mono)
        tv.textColor = T.textMainUI
        tv.adjustsFontForContentSizeCategory = true
    }
    func updateUIView(_ tv: UITextView,
                      context: Context) {
        context.coordinator.parent = self
        apply(tv)
        if !tv.isFirstResponder,
           tv.markedTextRange == nil,
           tv.text != text.wrappedValue {
            tv.text = text.wrappedValue
        }
        if let focus {
            if focus.wrappedValue,
               !tv.isFirstResponder {
                DispatchQueue.main.async { [weak tv] in
                    guard let tv, tv.window != nil,
                          focus.wrappedValue
                    else { return }
                    tv.becomeFirstResponder()
                }
            } else if !focus.wrappedValue,
                      tv.isFirstResponder {
                DispatchQueue.main.async { [weak tv] in
                    guard let tv,
                          !focus.wrappedValue
                    else { return }
                    tv.resignFirstResponder()
                }
            }
        }
    }
    final class Coordinator: NSObject,
        UITextViewDelegate {
        var parent: ComposeTextEditor
        var session = ComposeSession()
        init(parent: ComposeTextEditor) {
            self.parent = parent
        }
        func textViewDidBeginEditing(
            _ tv: UITextView) {
            parent.focus?.wrappedValue = true
        }
        func textViewDidEndEditing(
            _ tv: UITextView) {
            session = ComposeSession()
            parent.focus?.wrappedValue = false
        }
        func textViewDidChange(_ tv: UITextView) {
            note(tv)
            if parent.text.wrappedValue != tv.text {
                parent.text.wrappedValue = tv.text
            }
        }
        func textViewDidChangeSelection(
            _ tv: UITextView) { note(tv) }
        private func note(_ tv: UITextView) {
            if let mr = tv.markedTextRange {
                session.noteMarked(
                    start: tv.offset(
                        from: tv.beginningOfDocument,
                        to: mr.start),
                    len: tv.offset(from: mr.start,
                                   to: mr.end),
                    storageLen: tv.textStorage.length)
                return
            }
            guard session.markedLen > 0 else {
                return
            }
            ComposeProtoLedger.noteCommit()
            session.frozenH = -1
            let start = session.markedStart
            // D 线校正层试删同字段面。
            if SystemBehaviorGate.on {
                _ = session.takeCommitEnd(storageLen: tv.textStorage.length)
                DiagLog.shared.log(.info, "EDIT caret commit-skip start=\(start) sys=1 reason=system-behavior src=\(parent.src)")
                return
            }
            let end = session.takeCommitEnd(
                storageLen: tv.textStorage.length)
            let sel = tv.selectedRange
            guard let end,
                  ComposeSession.lagFix(
                    selLoc: sel.location,
                    selLen: sel.length,
                    markedStart: start,
                    commitEnd: end)
                    || ComposeSession.reassertDue(
                        selLoc: sel.location,
                        selLen: sel.length,
                        commitEnd: end)
            else {
                DiagLog.shared.log(.info,
                    "EDIT caret commit-skip "
                    + "sel=\(sel.location) "
                    + "reason=sel-moved "
                    + "src=\(parent.src)")
                return
            }
            tv.reassertComposeCaret(
                at: end, text: tv.text)
            DiagLog.shared.log(.info,
                "EDIT caret commit-reassert "
                + "phase=sync commitEnd=\(end) "
                + "src=\(parent.src)")
        }
    }
}

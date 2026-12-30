// ── 面板焦点恢复单点（线X 项4）──
// 面板（原子/标记/链接表单）开启时记 prePanelCaret
// 快照（锚块+簇偏移+选长）；关闭统一经 closePanel
// 写落点意图：保存以提交落点恢复、取消/未命中以快
// 照恢复。三 commit 与全部取消点只经此点写意图，
// 不再各写 focus/pending（旧形态取消只清会话、焦
// 点辞面板后无落点，tv 失焦不回、光标跳段首）。
import Foundation
import SwiftUI
import UIKit

extension EditorModel {
    /// 面板开启前光标快照（簇口径，与 pending 同域）。
    struct PanelCaretSnapshot {
        var blockId: String
        var offset: Int
        var selLen: Int
    }
    /// 关闭恢复形态：landing=提交落点；snapshot=开启
    /// 前快照（取消/未命中）；none=不落焦（MD 预览
    /// 面板保预览态）。
    enum PanelRestore {
        case landing(blockId: String, offset: Int,
                     selLen: Int)
        case snapshot
        case none
    }
    /// 面板会话单谓词（线E F1 根治）：斜杠/
    /// 原子子编辑/链接表单三会话同源派生，
    /// 挂载、mdBar/findBar 底位排除、跟随签
    /// 名、锚刷新、几何门全认本谓词，消费方
    /// 禁再散写三字段析取——旧挂载条件漏
    /// linkForm，斜杠执行先清斜杠会话再置
    /// linkForm 致链接面板全形态永不挂载。
    var panelSessionActive: Bool {
        slashBlockId != nil || atomEdit != nil
            || linkFormBlockId != nil
    }
    /// 面板锚块单派生（原子>链接>斜杠，呈现
    /// 分派同序）：放置/锚刷新认本值。
    var panelAnchorBlockId: String? {
        atomEdit?.blockId ?? linkFormBlockId
            ?? slashBlockId
    }
    /// 面板型单派生（Diag/高度账分派同源）。
    var panelKind: String {
        atomEdit != nil ? "atom"
            : linkFormBlockId != nil ? "link"
            : slashBlockId != nil ? "slash"
            : "none"
    }
    /// 输入带焦点单谓词（线E F3）：正文/卡
    /// 编辑/面板子编辑入带，标题焦点不入；
    /// 键盘事实与标题焦点由 EditorUI 单源喂
    /// 入。内容顶/坞让位再认 DuoChrome 横屏
    /// 令牌门（editorTopPad(inputBand:) 内
    /// 含），mdBar 同认本谓词排除标题期。
    /// Web 对照账 html.mn-kb-open 同义
    /// （kb∧editing∧!titleEditing）。
    func inputBandActive(kbVisible: Bool,
                         titleFocused: Bool)
        -> Bool {
        kbVisible && !titleFocused
            && (editingBlockId != nil
                || focusBlockId != nil
                || cardEditBlockId != nil
                || panelSessionActive)
    }
    /// 开启点快照捕获单点：活 tv 选区换算簇偏移
    /// （游程经 RunMap locate、块面直换）；tv 不可达
    /// 回退 pending 意图/段首，恒有账不空。
    func capturePanelCaret(blockId: String,
                           via: String) {
        var off = pendingCaretOffset ?? 0
        var len = pendingSelectionLength
        if let tv = tvForBlock(blockId) {
            let sel = tv.selectedRange
            if let rc = tv.runCoordinator,
               let loc = rc.runMap.locate(sel.location),
               loc.block.id == blockId {
                off = Self.charOffset(
                    text: loc.block.text,
                    utf16: loc.local)
                len = Self.charOffset(
                    text: loc.block.text,
                    utf16: loc.local + sel.length) - off
            } else if tv.runCoordinator == nil,
                      let b = blockById(blockId) {
                off = Self.charOffset(text: b.text,
                                      utf16: sel.location)
                len = Self.charOffset(
                    text: b.text,
                    utf16: sel.location + sel.length) - off
            }
        }
        prePanelCaret = PanelCaretSnapshot(
            blockId: blockId, offset: max(0, off),
            selLen: max(0, len))
        DiagLog.shared.log(.info,
            "EDIT panel caret capture \(blockId) "
            + "at=\(max(0, off))+\(max(0, len)) "
            + "via=\(via) src=panel")
    }
    /// UTF16 偏移 → 簇偏移（块文本域钳制）。
    static func charOffset(text: String,
                           utf16: Int) -> Int {
        let u = max(0, min(utf16, text.utf16.count))
        return String(decoding: text.utf16.prefix(u),
                      as: UTF16.self).count
    }
    func blockById(_ id: String) -> BlockState? {
        if let b = blocks.first(where: { $0.id == id }) {
            return b
        }
        for l in blocks where l.isList {
            if let it = l.itemStates.first(
                where: { $0.id == id }) { return it }
        }
        return nil
    }
    /// 面板关闭单点：清会话 + 按恢复形态写落点意图
    /// （focusBlockId/pending 三件同写，present 由
    /// 调用方按提交形态补）。快照缺失/锚块已亡回退
    /// 落点块段首并记行，不静默丢焦。
    func closePanel(restore: PanelRestore,
                    via: String) {
        let wasAtom = atomEdit != nil
        atomEdit = nil
        linkFormBlockId = nil
        var target: (String, Int, Int)? = nil
        var mode = "none"
        switch restore {
        case .landing(let bid, let off, let len):
            target = (bid, off, len); mode = "landing"
        case .snapshot:
            mode = "snapshot"
            if let s = prePanelCaret,
               blockById(s.blockId) != nil {
                target = (s.blockId, s.offset, s.selLen)
            }
        case .none:
            break
        }
        prePanelCaret = nil
        if let (bid, off, len) = target {
            let cap = blockById(bid)?.text.count ?? 0
            focusCaretEnd = false
            pendingCaretOffset = min(max(off, 0), cap)
            pendingSelectionLength = max(0, len)
            // 同拍落焦：面板辞焦后 tv 非第一响应者，
            // deliverFocusCaret 以 isFirstResponder
            // 为门、认领管线在斜杠在位时不达（link-
            // cancel 景实证 fr=0）。先夺焦（didBegin
            // 退役旧意图），再写 focusBlockId 并同
            // 拍 present 投递 pending；夺焦失败时
            // focusBlockId 在位、认领管线有界重试。
            var became = -1
            if let tv = tvForBlock(bid) {
                became = tv.isFirstResponder ? 2
                    : (tv.becomeFirstResponder()
                        ? 1 : 0)
            }
            focusBlockId = bid
            presentRun(anchorId: bid,
                       reason: "panel-close")
            DiagLog.shared.log(.info,
                "EDIT panel focus \(bid) "
                + "became=\(became) src=panel")
            // SwiftUI 焦点辞让竞速兜底：面板移除
            // 动画完成拍可能把刚夺的焦再辞掉
            // （link-cancel 景 fr=0，CI
            // 50151057696：close 同拍 FR 在位、
            // 移除落定后被辞，下一拍重试见 FR
            // 在位而跳过）。延 0.35s 待移除落定
            // 再判；辞焦可能连带清 focusBlockId，
            // 认领条件认 editingBlockId 同块并
            // 回写 focusBlockId。
            if became != 2 {
                // 有界重试链：移除落定与 handoff
                // 重建都可能在夺焦后辞焦（CI
                // 50156369926：+0.35s 时 FR 在位
                // 跳过、handoff 后 FR 丢失）。逐拍
                // 复判至持焦或焦点意图被取代。
                func retry(_ attempt: Int) {
                    let delays: [Double] =
                        [0.35, 0.9, 1.8, 3.5]
                    guard attempt < delays.count
                    else { return }
                    DispatchQueue.main.asyncAfter(
                        deadline: .now()
                            + delays[attempt]) {
                        [weak self] in
                        guard let self,
                              self.focusBlockId == bid
                                || self.editingBlockId
                                    == bid
                                || self.slashBlockId
                                    == bid,
                              let tv = self
                                  .tvForBlock(bid)
                        else { return }
                        // 持焦也续链：辞焦可能晚于
                        // 本拍（CI 50161368926：重试
                        // 拍 FR 在位、链停后被辞）。
                        if !tv.isFirstResponder {
                            self.focusBlockId = bid
                            let ok = tv
                                .becomeFirstResponder()
                            self.presentRun(
                                anchorId: bid,
                                reason: "panel-close-retry")
                            DiagLog.shared.log(.info,
                                "EDIT panel focus \(bid) "
                                + "retry=\(ok ? 1 : 0) "
                                + "n=\(attempt) src=panel")
                        }
                        retry(attempt + 1)
                    }
                }
                retry(0)
            }
        }
        DiagLog.shared.log(.info,
            "EDIT panel close restore=\(mode) "
            + "via=\(via) atom=\(wasAtom ? 1 : 0) "
            + "to=\(target?.0 ?? "-") "
            + "at=\(target?.1 ?? -1)+\(target?.2 ?? 0) "
            + "src=panel")
    }
}

extension EditorModel {
    // SZ216 体量拆分迁入（自 MomentEditorModel 斜杠会话代理、MomentEditorModelSlash 选区助手，纯搬移零行为变更）
    var slashTokenLen: Int {
        get { slashSession.tokenLen }
        set { slashSession.tokenLen = newValue }
    }
    var slashSelStart: Int {
        get { slashSession.selStart }
        set { slashSession.selStart = newValue }
    }
    var slashSelLen: Int {
        get { slashSession.selLen }
        set { slashSession.selLen = newValue }
    }
    /// 浏览模式（入口③）：工具栏钮开面板无 token，
    /// 快照零长 token + 当前选区预置，执行走
    /// applySlash 单点；updateSlash 浏览态对触发块
    /// 跳过重判，焦点离块即失效。
    var slashBrowse: Bool {
        get { slashSession.browse }
        set { slashSession.browse = newValue }
    }
    func adjustedSel(_ s0: Int, _ l0: Int,
                             tokenStart ts: Int,
                             tokenLen tl: Int) -> (Int, Int) {
        var s = s0
        var l = l0
        let te = ts + tl
        if s >= te {
            s -= tl
        } else if s + l > ts {
            let overlap = min(s + l, te) - max(s, ts)
            l = max(0, l - overlap)
            if s > ts { s = ts }
        }
        return (s, l)
    }

    /// 选区首尾空白外置（Web 口径）：全空白选区不收缩。
    func trimmedSel(_ b: BlockState, _ s: Int,
                            _ l: Int) -> (Int, Int) {
        let cs = Array(b.text)
        guard l > 0, s >= 0, s + l <= cs.count
        else { return (s, l) }
        var lead = 0
        while lead < l && cs[s + lead].isWhitespace {
            lead += 1
        }
        var trail = 0
        while trail < l - lead
            && cs[s + l - 1 - trail].isWhitespace {
            trail += 1
        }
        if lead + trail >= l { return (s, l) }
        return (s + lead, l - lead - trail)
    }

}

extension EditorView {
    // SZ216 体量拆分迁入（自 MomentEditorViewPanels 面板帧探针，纯搬移零行为变更）
    var panelFrameProbe: some View {
        GeometryReader { geo in Color.clear
            .onAppear { editor.atomPanelFrame = geo.frame(in: .global) }
            .onChange(of: geo.frame(in: .global)) { editor.atomPanelFrame = $0 } }
    }
    var panelBtnFrameProbe: some View {
        GeometryReader { geo in Color.clear
            .onAppear { editor.atomPanelBtnFrame = geo.frame(in: .global) }
            .onChange(of: geo.frame(in: .global)) { editor.atomPanelBtnFrame = $0 } }
    }
    // 逐钮帧探针（线 S）：保存/取消钮各挂一支，
    // 真点坐标认逐钮实测帧不认行内偏移。
    var panelSaveFrameProbe: some View {
        GeometryReader { geo in Color.clear
            .onAppear { editor.atomPanelSaveFrame = geo.frame(in: .global) }
            .onChange(of: geo.frame(in: .global)) { editor.atomPanelSaveFrame = $0 } }
    }
    var panelCancelFrameProbe: some View {
        GeometryReader { geo in Color.clear
            .onAppear { editor.atomPanelCancelFrame = geo.frame(in: .global) }
            .onChange(of: geo.frame(in: .global)) { editor.atomPanelCancelFrame = $0 } }
    }

}

// ── 面板锚写者/重投影单点（2026-12-30 SZ216拆分：自
// MomentEditorScrollRestore 迁入面板分册，纯搬移零行为变更）──
extension EditorModel {
    /// 面板锚写者单点（线H F11）：窗口系矩形
    /// 入、宿主相对坐标存——斜杠 caret/原子
    /// 面/浏览入口三写者同经本点，旋转/切栏/
    /// 滚动时浮层按活宿主帧同拍重投影，不再
    /// 存窗口旧锚靠 0.05s 延迟刷新补一帧。
    /// 无宿主（景直驱）存窗口系回落并标明。
    func notePanelAnchor(blockId: String,
                         windowRect: CGRect,
                         tv: EditorTextView?) {
        slashAnchorBlockId = blockId
        if let tv {
            let origin = tv.convert(
                tv.bounds.origin, to: nil)
            slashAnchorRelX = windowRect.minX - origin.x
            slashAnchorRelTopY =
                windowRect.minY - origin.y
            slashAnchorRelBottomY =
                windowRect.maxY - origin.y
            slashSession.anchorRelative = true
        } else {
            slashAnchorRelX = windowRect.minX
            slashAnchorRelTopY = windowRect.minY
            slashAnchorRelBottomY = windowRect.maxY
            slashSession.anchorRelative = false
        }
    }
    /// 面板锚横向跟随单点（浏览模式光标横
    /// 移）：只更新相对 X，纵向账不动。
    func notePanelAnchorX(blockId: String,
                          windowX: CGFloat,
                          tv: EditorTextView?) {
        slashAnchorBlockId = blockId
        if let tv {
            slashAnchorRelX = windowX
                - tv.convert(tv.bounds.origin,
                             to: nil).x
            slashSession.anchorRelative = true
        } else {
            slashAnchorRelX = windowX
            slashSession.anchorRelative = false
        }
    }
    /// 面板锚重投影单点：相对坐标按活宿主
    /// 当前窗帧换回窗口系（浮层 .position
    /// 同系）；宿主已拆回 nil 由浮层退块帧。
    func panelAnchorWindowRect() -> CGRect? {
        guard let bid = slashAnchorBlockId
        else { return nil }
        let h = max(0, slashAnchorRelBottomY
                    - slashAnchorRelTopY)
        if slashSession.anchorRelative {
            guard let tv = tvForBlock(bid)
            else { return nil }
            let origin = tv.convert(
                tv.bounds.origin, to: nil)
            return CGRect(
                x: origin.x + slashAnchorRelX,
                y: origin.y + slashAnchorRelTopY,
                width: 0, height: h)
        }
        return CGRect(x: slashAnchorRelX,
                      y: slashAnchorRelTopY,
                      width: 0, height: h)
    }
    /// 旋转/尺寸变后面板锚刷新：相对坐标同
    /// 拍重投影、零延迟——只 bump 几何代次
    /// 迫浮层按新宿主帧重算放置并记决策行。
    func refreshPanelAnchorAfterResize() {
        guard panelSessionActive,
              slashAnchorBlockId != nil
                || panelAnchorBlockId != nil
        else { return }
        geometryEpoch += 1
        let rect = panelAnchorWindowRect()
        DiagLog.shared.log(.info,
            "EDIT panel anchor refresh "
            + "x=\(Int(rect?.minX ?? -1)) "
            + "y=\(Int(rect?.minY ?? -1)) "
            + "rel=\(slashSession.anchorRelative ? 1 : 0) "
            + "src=panel")
    }
}

// ── 块文本 Coordinator（自 MomentEditorText.swift 拆分）──
// BlockTextView 的 extension：嵌套 Coordinator（UITextViewDelegate）整段迁出。
// 行为等价、只移不改。

import Foundation
import SwiftUI
import UIKit

extension BlockTextView {
    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: BlockTextView
        var lastTypeKey = ""
        var lastVersion = -1
        /// 已对齐的字体代次（FontHub.epoch）：-1 =
        /// 未对齐，首轮更新即按现行类别重灌一次
        /// （与建场同档、幂等）。
        var fontEpoch = -1
        /// 持焦期间类别变更的待补重建旗：失焦时由
        /// textViewDidEndEditing 消费（整串重建）。
        var pendingFontRefresh = false
        /// 聚焦请求认领账（fix_inline_math_enter_
        /// vanish）：当前认领请求的块 id 与已试次
        /// 数——请求换块即归零，成功/耗尽同清。
        var focusClaimFor: String?
        var focusClaimAttempts = 0
        /// F-09 二期分段着色状态：当前已涂段
        /// （UTF-16）与涂前段内既有背景的快照
        /// （收段时逐段恢复——Marks 自有背景[行
        /// 内代码/高亮等]不整段剔除，见
        /// refreshXSelHighlight）。
        var xselSegRange: NSRange?
        var xselSegSaved: [(NSRange, UIColor?)] = []
        /// 已做全量布局的文本签名（内容+宽度）：未变
        /// 则跳过 ensureLayout，防滚动期反复全量布局。
        var laidOutSig = ""
        /// 选区行跨度记行签名（fix_editor_
        /// crossline_selection）：非空选区的
        /// (loc,len,行跨度) 签名——只在签名变
        /// 化时记一行、收拢记一行终态，常态打
        /// 字的零长光标移动不入账（判读面见
        /// noteSelSpan）。
        var selSpanSig = ""
        /// 输入延迟量测（量测口径统一批）：变更落
        /// 模型→首个呈现帧的时间戳对聚合，本
        /// Coordinator（每块文本视图一件）持有；
        /// 只记时刻与聚合值、不碰正文（见
        /// MomentInputLatency.swift 文件头）。
        let inputMeter = InputLatencyMeter()
        /// 组字在途旗（fix_hashtag_fullchain_
        /// 20261204）：didChange 见 marked 即置
        /// 位、首个 unmarked didChange 消费并清
        /// 零——组字提交（IME 回车/点选提交）的
        /// 检出单点，供提交拍成形触发判读（见
        /// textViewDidChange 尾段）。
        var wasComposing = false
        init(_ p: BlockTextView) { parent = p }

        deinit { inputMeter.invalidate() }

        func textViewDidBeginEditing(_ tv: UITextView) {
            // 编辑会话真启动的见证行（fix_editor_
            // body_tap_focus 判读面）：claim ok=1
            // 而无本行 = 落焦被吞（0.9.114 病灶断
            // 点形态——此前 begin 无记行、失败不可
            // 直读，红线第 9 条缺口）。
            DiagLog.shared.log(.info,
                "EDIT focus begin "
                + "\(parent.block.id)")
            parent.editor?.editingBlockId = parent.block.id
            // 聚焦意图退役单点（fix_editor_tap_
            // session）：成功路径上 focusBlockId
            // 只在此退役——会话真建立（本回调）
            // 是意图使命的终点；begin 之前意图是
            // 认领重试的唯一凭据（claim 回 true
            // 不证接合、未接合时后续轮靠它重投），
            // claim 回 true 处清账（旧 consume-
            // FocusRequest/已持焦落点支两处）已
            // 删——0.9.115 真机账正是清账后无从
            // 重投、会话静默塌陷。目标限定本块：
            // 意图已移交他块时不误清。
            if parent.editor?.focusBlockId == parent.block.id {
                parent.editor?.focusBlockId = nil
            }
            // 进入文本编辑即散原子块选中态（F-08，
            // Web clearSelect 同口径）。
            parent.editor?.selectedBlockId = nil
            // 焦点事件不记账（refactor_undo_
            // history_core）：旧形态在此压「会话
            // 锚」（撤销回到会话始），锚的产生频
            // 率由焦点抖动决定而非编辑事实，压栈
            // 顺带清重做尾/断合并链——0.9.78 真
            // 机三轮实证的生产侧污染源，整组退
            // 役。会话返回点由首键馈入的变更前快
            // 照给出（noteTextWillChange），撤销
            // 粒度不缺。
        }

        func textViewDidEndEditing(_ tv: UITextView) {
            // 输入延迟量测收口（量测口径统一批）：
            // 失焦即出账当前窗（空窗不出行）。
            inputMeter.flush()
            // 选区拖动锁滚的失焦释放面（fix_
            // editor_selection_drag_arbitration）：
            // 会话结束则选区手势必已终结，残锁在
            // 此收净（与识别器终态/离窗两面互为兜
            // 底，释放单点恒幂等）。
            (tv as? EditorTextView)?
                .releaseSelScrollLock()
            // 聚焦请求收口（fix_focus_request_
            // revoke）：本块失焦即撤销指向本块的
            // 待投递聚焦请求——请求投递成功后的
            // 清账在异步块内，done/辞焦落在其先
            // 时残留请求会在辞焦后更新轮被重新
            // 投递、把本块拉回编辑（0.9.92 判读
            // §1.3）。目标限定：焦点迁移中他块的
            // 新请求不经此面误杀（撤销单点注）。
            parent.editor?.revokePendingFocusRequest(
                target: parent.block.id, via: "endEditing")
            // 字体待补重建（fix_dynamic_type_follow）：
            // 持焦期间类别变更只换了 font/typingAttr-
            // ibutes，失焦后在此整串重建补齐快照字体
            // （此时已非第一响应者、组字必已收口）。
            if pendingFontRefresh {
                pendingFontRefresh = false
                parent.reloadContent(tv)
            }
            if parent.editor?.editingBlockId == parent.block.id {
                // MD 段落的编辑→预览迁移记行
                // （fix_math_render_chain）：Done/
                // 失焦后「完全没有渲染效果」的定
                // 界面——本行与 BlockRow 的 EDIT
                // md branch 行成对，前者在而后者
                // 不至 = 行重评断、本行缺失 = 失
                // 焦链未达。仅 MD 段落记（常态段
                // 落不入账、噪音有界）。
                if parent.editor?.mdKind(
                    for: parent.block) != "none" {
                    DiagLog.shared.log(.info,
                        "EDIT md leave \(parent.block.id)")
                }
                parent.editor?.editingBlockId = nil
                // 失焦转预览时点补尾随空段（Web 口径）。
                parent.editor?.materializeMdTrails()
            }
        }

        /// 撤销检查点馈入（E2/F-10 爆发合并）：普通
        /// 文本放行点在变更落模型前调——快照取本键
        /// 前的模型态、选区取被替换范围（字符口径
        /// 在 EditorModel.noteTextWillChange 内换
        /// 算）。结构支（拆/并/插行）走各自 op 的
        /// pushHistory，不经此面。replacement 随行
        /// 穿入：模型侧据「非空范围被非空文本替
        /// 换」判选区替换断链（纯删除 replacement
        /// 为空、不在此列）。
        private func feedUndoCheckpoint(
            _ tv: UITextView, _ range: NSRange,
            replacement: String) {
            parent.editor?.noteTextWillChange(
                blockId: parent.block.id,
                text: tv.text ?? "", range: range,
                replacement: replacement)
        }

        func textView(_ tv: UITextView,
                      shouldChangeTextIn range: NSRange,
                      replacementText text: String) -> Bool {
            guard let ed = parent.editor,
                  tv.markedTextRange == nil,
                  parent.block.isText
                    || parent.block.type == "list-item"
            else { return true }
            // F-09 一期：跨块选区在位时一切文本变更
            // 经选区替换漏斗（Web keydown 接管的软件
            // 键盘等价面）——回车 = enter 替换，其余
            // （键入/删除/多行插入）= 整段替换；组字
            // 中不达此处（上方 marked 守卫 + 组字开
            // 始收拢双保险），斜杠等块内流程亦不达
            // （选区在位时击键先归替换，Web 同序）。
            if ed.xsel != nil {
                if text == "\n" {
                    ed.replaceXSel(text: "", enter: true)
                } else {
                    ed.replaceXSel(text: text, enter: false)
                }
                return false
            }
            let full = tv.attributedText
                ?? NSAttributedString()
            let loc = min(range.location, full.length)
            let end = min(range.location + range.length,
                          full.length)
            let before = full.attributedSubstring(
                from: NSRange(location: 0, length: loc))
            let after = full.attributedSubstring(
                from: NSRange(location: end,
                              length: full.length - end))
            if text.contains("\n") {
                if text == "\n",
                   ed.slashBlockId == parent.block.id {
                    // 斜杠面板在位时软件键盘回车 = 执行
                    // 选中命令（audit_full_20261129
                    // A-2）：硬件回车经 handleKey 同路
                    // 先行消费，软件回车旧形态直达拆块
                    // 且 slashBlockId 不清、面板悬在旧块
                    // 上——两路口径在此对齐。
                    ed.slashApplySelected()
                    return false
                }
                if parent.block.type == "codeBlock" {
                    // 代码块内换行是正文（E2 检查点：
                    // 普通文本放行前馈入撤销合并）。
                    feedUndoCheckpoint(
                        tv, range, replacement: text)
                    return true
                }
                if text == "\n",
                   (tv as? EditorTextView)?.shiftHeld
                       == true {
                    // Shift+Enter 软换行（Web 口径）：块内
                    // 换行不拆块，放行原生插入（E2 检查
                    // 点同代码块支）。
                    feedUndoCheckpoint(
                        tv, range, replacement: text)
                    return true
                }
                // 回车拆块 / 粘贴多行拆块（E17）：统一走
                // insertLines（列表项在列表内续项）。
                let lines = text
                    .replacingOccurrences(of: "\r\n", with: "\n")
                    .components(separatedBy: "\n")
                if text == "\n" && parent.listParent == nil
                    && (parent.block.type == "heading"
                        || parent.block.type == "callout") {
                    // 标题/Callout 回车不拆文本（Web 口径）：
                    // 整段保留、其后插空段落。
                    ed.headingEnter(parent.block)
                } else if text == "\n"
                    && parent.listParent == nil
                    && (parent.block.type == "todo"
                        || parent.block.type == "quote")
                    && parent.block.text.isEmpty {
                    // T-4：空待办/空引用回车 = 自身转
                    // 段落退出（Web 调优口径，不再产一
                    // 个空同型块）。
                    ed.exitEmptyBlock(parent.block)
                } else if text == "\n"
                    && parent.listParent == nil {
                    ed.splitBlock(parent.block, before: before,
                                  after: after)
                } else if text == "\n",
                          let list = parent.listParent,
                          parent.block.text.isEmpty {
                    // 空项回车 = 退出列表（Web 口径）。
                    ed.exitListItem(list: list,
                                    item: parent.block)
                } else {
                    ed.insertLines(parent.block,
                                   listParent: parent.listParent,
                                   before: before, lines: lines,
                                   after: after)
                }
                return false
            }
            if text.isEmpty && range.location == 0
                && range.length == 0 {
                // 段首退格并块（列表项走列表口径）。
                if let list = parent.listParent {
                    ed.mergeListItemBackward(
                        list: list, item: parent.block)
                } else {
                    ed.mergeBlockBackward(parent.block)
                }
                return false
            }
            if text.isEmpty && range.length == 0
                && range.location > 0
                && range.location
                    == (tv.text as NSString).length
                && ed.slashBlockId == nil {
                // 块末前向删除并块（B-05，与段首退格
                // 对称）：前向删除在块末的空变更即此
                // 形（块内删下一字是 (loc,1) 不入本
                // 支）；斜杠面板在位时不并块（按键面
                // handleKey 同守卫）。
                if let list = parent.listParent {
                    ed.mergeListItemForward(
                        list: list, item: parent.block)
                } else {
                    ed.mergeBlockForward(parent.block)
                }
                return false
            }
            // 普通文本放行（键入/删除/粘贴文本）：E2
            // 检查点——变更落模型前馈入撤销合并。
            feedUndoCheckpoint(
                tv, range, replacement: text)
            return true
        }

        /// 粘贴图片成块（E17）：当前块后插图片块。
        /// 列表项内粘图以父列表块为锚（列表后插图
        /// 片块）并恒消费（audit_full_20261129
        /// A-3）：旧形态列表项两路皆拒又不消费，穿
        /// 透 super.paste 把图片作 NSTextAttachment
        /// 插入文本，附件位 U+FFFC 随 runs 回读落盘
        /// 成不可见脏字符——图没成块、数据被污染。
        func handlePasteImage(data: Data) -> Bool {
            guard let editor = parent.editor else {
                return false
            }
            let anchor = parent.listParent ?? parent.block
            editor.insertPastedImage(block: anchor,
                                     data: data)
            return true
        }

        /// 粘贴分流入口：按当前选区切 before/after 交给
        /// EditorModel 判成卡（仅顶层文本块）。
        func handlePaste(text: String, tv: UITextView)
            -> Bool {
            // F-09 一期：跨块选区在位时粘贴 = 整段
            // 替换（Web paste 同位，先于成卡分流；
            // 锚点为列表项时亦然，Web 任意可编辑宿
            // 主同口径）。
            if let editor = parent.editor,
               editor.xsel != nil {
                editor.replaceXSel(text: text, enter: false)
                return true
            }
            guard parent.listParent == nil,
                  let editor = parent.editor else {
                return false
            }
            let base = Marks.baseFont(for: parent.block)
            let suppress = parent.block.type == "todo"
                && parent.block.checked
            let full = tv.attributedText
                ?? NSAttributedString()
            let sel = tv.selectedRange
            let beforeAttr = full.attributedSubstring(
                from: NSRange(location: 0,
                              length: sel.location))
            let afterStart = sel.location + sel.length
            let afterAttr = full.attributedSubstring(
                from: NSRange(location: afterStart,
                              length: full.length - afterStart))
            return editor.handlePaste(
                block: parent.block, text: text,
                beforeRuns: Marks.runs(
                    from: beforeAttr, base: base,
                    suppressStrikethrough: suppress),
                afterRuns: Marks.runs(
                    from: afterAttr, base: base,
                    suppressStrikethrough: suppress))
        }

        /// 斜杠量测 + 刷新单点：文本变更与纯选区移动
        /// 共用（audit_full_20261129 A-2）。斜杠面板触
        /// 发/过滤跟随文本与选区（块内任意位置 token，
        /// 含列表项；判定在 EditorModel）。横向锚
        /// （J2-F18）：选区末端光标矩形换算到窗口 X，
        /// 随本次更新一并交给 updateSlash。旧形态只有
        /// didChange 刷：打出 /he 后点按同块别处或方
        /// 向键移光标（无文本变更）面板不关、token 区
        /// 间陈旧，其后点面板行/回车按旧区间删字——
        /// didChangeSelection 对在位块同路补刷后，移
        /// 开即关、移回重判，陈旧会话不复存在。
        func refreshSlash(_ tv: UITextView) {
            var caretX: CGFloat? = nil
            var caretLineTop: CGFloat? = nil
            var caretLineBottom: CGFloat? = nil
            if let end = tv.position(
                from: tv.beginningOfDocument,
                offset: tv.selectedRange.location
                    + tv.selectedRange.length) {
                // 同一光标矩形一并给纵向行锚（B-03：
                // 行上下缘窗口 Y，面板定顶吃光标行）。
                let rect = tv.convert(
                    tv.caretRect(for: end), to: nil)
                caretX = rect.minX
                caretLineTop = rect.minY
                caretLineBottom = rect.maxY
            }
            parent.editor?.updateSlash(
                for: parent.block, selUTF16: tv.selectedRange,
                caretX: caretX, caretLineTop: caretLineTop,
                caretLineBottom: caretLineBottom)
        }

        func textViewDidChange(_ tv: UITextView) {
            // 文本变更散目标列会话（Web input 口径）。
            parent.editor?.resetArrowGoal()
            // 组字守卫（F-01，Web 组字期模型冻结口
            // 径）：marked 中间态不入模型——runs/text
            // 不写、不排保存（onChange 即 scheduleSave
            // 的 0.6s 防抖落盘）、不触发斜杠扫描；与
            // 本文件既有三处组字守卫（shouldChange 的
            // 结构拦截、方向键不消费、updateUIView 禁
            // 反写）同口径补齐最后一面。marked 清除
            // 后一拍（提交/取消的 didChange）走下方
            // 全量同步，终态同源无残留（提交瞬间全
            // 量重算 runs 的既有口径不变）。
            if tv.markedTextRange != nil {
                // F-09 一期组字收拢（Web composition-
                // start 同位，挂同一组字判定点、不另
                // 起守卫）：组字开始即收拢跨块选区到
                // 焦点端——组字文本只落焦点端块的原
                // 生面，绝不经 replaceRange（收拢本
                // 体 nil 守卫、逐 marked 更新重复调
                // 无副作用）。
                parent.editor?.collapseXSel()
                // 组字在途置旗（成形触发检出，见尾
                // 段）：逐 marked 更新重复置位无副
                // 作用、提交/取消拍由首个 unmarked
                // didChange 单点消费。
                wasComposing = true
            }
            guard tv.markedTextRange == nil else { return }
            let commitTransition = wasComposing
            wasComposing = false
            // 输入延迟量测记点（量测口径统一批）：
            // 此处 = 变更提交点（组字中间态已在上
            // 方守卫早退、与 Web 非组字输入同语
            // 境），记起点戳，落定由量测件的呈现
            // 帧回调收口。
            inputMeter.noteChange(
                memoId: parent.editor?.item.id ?? "")
            parent.block.runs = Marks.runs(
                from: tv.attributedText,
                base: Marks.baseFont(for: parent.block),
                suppressStrikethrough: parent.block.type
                    == "todo" && parent.block.checked)
            parent.block.text = tv.text
            parent.onChange()
            refreshSlash(tv)
            // 智能前缀尾扫（F-02，Web inputSync 消息
            // 尾 apply_smart_prefix 同位）：文本落模
            // 型后扫全 doc 转首个命中段落；组字期已
            // 在上方守卫早退、不会以拼音中间态命中。
            parent.editor?.applySmartPrefixIfNeeded()
            // 组字提交成形触发（fix_hashtag_
            // fullchain_20261204，IME 面定因见报
            // 告）：IME 回车被组字提交消费、不达
            // shouldChange 的拆块支（其 marked
            // 守卫恒放行），提交后块仍为第一响应
            // 者——既有两成形面（reloadContent
            // 重建 / updateUIView 非编辑态刷新）
            // 皆不覆盖此拍，标签在中文输入下恒
            // 不成形（非 IME 回车拆块则同拍成
            // 形，两路不对称）。本触发补齐该拍：
            // 全量同步后对活 textStorage 做一次
            // 涂装刷新——纯属性写（文本/runs 零
            // 触、Marks.runs 回读不消费此二键、
            // 数据零侵入不变）、段集未变恒空转
            // （refresh 返回 nil、无标签提交零
            // 记行零扰动）；组字取消同路收敛
            // （终态文本无标签即空转）。成形发
            // 生记行 EDIT hashtag commit-form，
            // 与 form/pills 两面成三面判读。
            if commitTransition,
               parent.block.type != "codeBlock" {
                let baseColor = BlockTextView
                    .baseColorUI(for: parent.block)
                if let n = HashtagPillPaint.refresh(
                    storage: tv.textStorage,
                    baseColor: baseColor) {
                    DiagLog.shared.log(.info,
                        "EDIT hashtag commit-form "
                        + "\(parent.block.id) n=\(n)")
                    // 输入属性复位基准（与 reload-
                    // Content 同口径、只在真成形
                    // 时）：防紧随胶囊段后键入继承
                    // 胶囊前景色（显示层残留、runs
                    // 回读不消费前景、本复位只归
                    // 视觉面）；未成形的提交不触输
                    // 入属性（组字上下文零扰动）。
                    tv.typingAttributes = [
                        .font: Marks.baseFont(
                            for: parent.block),
                        .foregroundColor: baseColor,
                    ]
                }
            }
        }

        // F-09 一期失效对账（Web selectionchange 对
        // 账同构，挂既有选区变化回调面）：原生选区
        // 变化即与跨块选区对账——组字先收拢、非空
        // 选区或落点离锚点即清选（判定本体在桥接
        // 层 noteXSelNativeSelection，单点）。二期
        // 活动端跟踪同挂此回调、先行记（与 xsel 在
        // 位无关，推定本体在 EditorTextView.
        // noteXSelSelection）。
        func textViewDidChangeSelection(_ tv: UITextView) {
            (tv as? EditorTextView)?.noteXSelSelection()
            // 选区行跨度记行（fix_editor_
            // crossline_selection）：与 xsel 在
            // 位无关恒记（判读面本体 noteSelSpan；
            // 组字期不记，中间态非选区事实）。
            if tv.markedTextRange == nil {
                noteSelSpan(tv)
            }
            // 纯选区移动同路刷斜杠（A-2）：面板在位块
            // 的 token 区间随光标重判；组字期不刷（与
            // didChange 的组字守卫同口径）。
            if tv.markedTextRange == nil,
               let ed = parent.editor,
               ed.slashBlockId == parent.block.id {
                refreshSlash(tv)
            }
            guard let ed = parent.editor, ed.xsel != nil
            else { return }
            ed.noteXSelNativeSelection(
                blockId: parent.block.id,
                location: tv.selectedRange.location,
                length: tv.selectedRange.length,
                marked: tv.markedTextRange != nil)
        }

        /// 选区行跨度记行（fix_editor_crossline_
        /// selection，红线第 9 条判读面）：原生选
        /// 区此前全程零记行——「选区为何停在行
        /// 界」在设备侧无证可查（0.9.113 装机实
        /// 报只能靠代码推断）。本面把每次非空选
        /// 区的 (loc,len,起止视觉行) 记成 EDIT
        /// sel 行：跨行成立时 lines 跨度 >1 一行
        /// 可读；拖动中跨度签名不变不刷屏、收拢
        /// 记 clear 终态。判读（与 DRAG/SCROLL
        /// 既有行三方对位）：跨度恒 1 且同期有
        /// DRAG pickup = 拾起竞态（选区门已根
        /// 治、复现即门失效）；跨度恒 1、无
        /// DRAG 行而 SCROLL y 推进 = 滚动面吃
        /// 拖（另线定因）；跨度恒 1 且两面皆无
        /// = 文本交互内部（平台面，携行请裁）。
        private func noteSelSpan(_ tv: UITextView) {
            let r = tv.selectedRange
            if r.length == 0 {
                if !selSpanSig.isEmpty {
                    selSpanSig = ""
                    DiagLog.shared.log(.info,
                        "EDIT sel \(parent.block.id) "
                        + "clear")
                }
                return
            }
            guard let lm = tv.textLayoutManager
            else { return }
            let a = Self.lineIndex(
                lm, offset: r.location)
            let b = Self.lineIndex(
                lm, offset: r.location + r.length)
            let sig = "\(r.location):\(r.length)"
                + ":\(a)-\(b)"
            if sig != selSpanSig {
                selSpanSig = sig
                DiagLog.shared.log(.info,
                    "EDIT sel \(parent.block.id) "
                    + "loc=\(r.location) "
                    + "len=\(r.length) "
                    + "lines=\(a)-\(b)")
            }
        }

        /// 偏移 → 视觉行序（1 起，TextKit 2 片段
        /// 顺序枚举、命中即止）：与 EditorModel.
        /// lineBoxes 同量测口径（片段 + 行片段字
        /// 符区间），本面只取行序不取几何，故在
        /// 协调器就地实现、不借模型注册表。
        private static func lineIndex(
            _ lm: NSTextLayoutManager, offset: Int
        ) -> Int {
            lm.ensureLayout(for: lm.documentRange)
            let docStart = lm.documentRange.location
            var idx = 0
            var result = 1
            var found = false
            lm.enumerateTextLayoutFragments(
                from: docStart, options: [.ensuresLayout]
            ) { frag in
                let fs = lm.offset(
                    from: docStart,
                    to: frag.rangeInElement.location)
                for line in frag.textLineFragments {
                    idx += 1
                    let s = fs
                        + line.characterRange.location
                    let e = s
                        + line.characterRange.length
                    if offset >= s && offset <= e {
                        result = idx
                        found = true
                        return false
                    }
                }
                return !found
            }
            return result
        }
    }
}

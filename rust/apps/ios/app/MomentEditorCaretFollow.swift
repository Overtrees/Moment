// 编辑页光标揭示（2026-12-29 用户裁定
// 系统层面整替）：避让记账与滚动执行全
// 认系统——键盘帧事实换算避让单账（顶
// 认页眉坞底、底认键盘顶扣胶囊带），系
// 统可见面即真带。2026-12-31 304 真机
// 恒差整替：避让账不再命令式写 SwiftUI
// 滚动面的 contentInset（SwiftUI 自有账
// 布局拍重置并锚定补偿 offset，恒差
// +108≈顶差额、预言账永不归零），改认
// SwiftUI 声明式 contentMargins
// （scrollContent）单账，adjusted 只读
// 回账；执行不再认 scrollRectToVisible
// （其可见面不认避让 inset、带内目标恒
// 不滚，光标沉键盘下），改认预言落点
// setContentOffset 直写单点，预言与落
// 点同账。310：309 ScrollPosition 锚行
// 整删（219 明文否决身份锚）、回 308
// 手动飞行形态，预言账兼 KVO 同拍恢复
// 守卫目标值（219/232 复活，判据单点
// 在 EditorUI，定责面 offsetjump 保
// 留）。isScrollEnabled=false 文本视图嵌
// 外层 ScrollView 系统不自动揭示光标
// （外查已证），自研只剩认光标矩形一
// 件事：光标行向下扩作 target（点击
// 定位手机下方 1 行、Duo/iPad 大屏
// 2 行，组字态恒 1 行，令牌
// revealBelowLines 单源）
// （marked 全域不入账，见下）。band 账/target 扩张/坐标守
// 卫拒绝/重试耗尽/atLimit 豁免等补丁层
// 全删（清单见 v2.2 账）。2026-12-31
// 用户令偶发上推下拉四条同批根治：
// ①三路触发合并窗+飞行中抑制/单调改
// 向/反向尾随；②键盘避让单账（正文
// 面退出系统键盘安全区、胶囊占位层
// 删，避让差额为唯一账，入账不依赖
// 光标块/手动守卫；304 起差额认
// contentMargins 声明账，见上）；③折行
// 决策认布局落定后终几何单拍落位、
// 预言钳位后比幂等；④手动守卫覆盖 caret 路
// （2026-12-31 整替：组字心跳整删，揭示
// 只认系统事件回调）。
import Foundation
import SwiftUI
import UIKit

extension EditorView {
    /// 揭示行键单点（景直测面）：编辑块不在
    /// 行单元表时回落块 id 本身，行键只作日
    /// 志/重试键。
    static func revealKey(
        rowKey: String?, blockId: String
    ) -> String { rowKey ?? blockId }

    /// 滚动跟随签名（caret 路）：焦点/编辑块 +
    /// 块数 + 总字数（同块内回车拆行字数不变、
    /// 块数变；同块续打字数变）+ 光标事件戳 +
    /// 面板开合。219 去窗位项：caretWinTop/
    /// Bottom 过渡值入签名自激触发（重置拍窗
    /// 位跳变即触发 caret 路按过渡量测上拉）；
    /// 消费方评估——打字由字数/块数覆盖、落
    /// 焦由焦点块覆盖，唯同块纯选区移动（点
    /// 他行/方向键）三者皆不覆盖，故以选区事
    /// 件戳（noteCaretRect 真变化盖戳、非窗
    /// 位值）承接该触发面，滚动自身不盖戳。
    var caretScrollSig: String {
        // O(1)（234 补移植）：旧形每 body 轮全
        // 文 reduce 字数；同块续打跟随触发由
        // caretEventAt 承接，拆/合块由块数承接。
        let panel = editor.panelSessionActive
        return "\(editor.focusBlockId ?? "")|"
            + "\(editor.editingBlockId ?? "")|"
            + "\(editor.blocks.count)|"
            + "\(Int(editor.caretEventAt * 10000))|"
            + "\(panel ? 1 : 0)"
    }

    /// 键盘跟随签名（keyboard 路）：可见位 +
    /// 帧高 + 胶囊呈现位（根治②：胶囊带是
    /// 单账输入，让位须同拍重入账；旧签名
    /// 不含键盘事实致升起后永不重判）。
    var kbFollowSig: String {
        "\(ui.kbVisible ? 1 : 0)|"
            + "\(Int(ui.kbHeight))|"
            + "\(mdBarPresented ? 1 : 0)"
    }

    /// 揭示触发源：caret=落焦/选区/打字/面
    /// 板开合（恒揭示）；keyboard=键盘升起/
    /// 帧变（手动滚动后不抢回）。
    enum CaretRevealReason { case caret, keyboard }

    /// 下方留白行数令牌单源（横竖/单双
    /// 栏同机制、形态差只认此几何量）：
    /// 组字态恒下方 1 行（2026-12-30
    /// 裁定，超长组字光标行下方保一行
    /// 高、输入/组字行始终在可视区即
    /// 可）；点击定位手机（含 Duo 折
    /// 叠）下方 1 行、Duo 展开/iPad 等
    /// 大屏下方 2 行（2026-12-30 19:49
    /// 裁定，修正 12-29 全形态 2 行）。
    /// large 认 DuoChrome.twoPaneForm
    /// 形态单源（.duoPad），禁散布宽高
    /// 谓词。Web 无此令牌（系统
    /// scrollIntoView nearest），无同病。
    static func revealBelowLines(
        composing: Bool, large: Bool
    ) -> CGFloat {
        composing || !large ? 1 : 2
    }

    /// 光标揭示触发单点（单列/flow/双栏同
    /// 一机制，形态差只认几何）：三路触发
    /// （caret 落焦/选区/打字、kb 键
    /// 盘帧变、settle 内容几何落定）同入
    /// 合并账，下一 runloop 以最新几何裁
    /// 决一次（根治①③）——同拍多触发只
    /// 发一次滚动，折行拍等布局落定认终
    /// 几何单拍落位，不先推后补。合并中
    /// 新触发只升级 reason（caret 优先于
    /// keyboard，diag 分账），不另排程。
    func revealCaret(surface: String,
                     scope: Range<Int>?,
                     reason: CaretRevealReason
                        = .caret) {
        if var pending =
            ui.revealPendingByKey[surface] {
            if reason == .caret {
                pending.keyboard = false
            }
            if pending.scope == nil {
                pending.scope = scope
            }
            ui.revealPendingByKey[surface] =
                pending
            // 合并中间拍不记行（310 诊断瘦
            // 身）：裁决终态认 reveal key/
            // scroll 行，coalesce 低价值删。
            return
        }
        ui.revealPendingByKey[surface] = (
            scope: scope,
            keyboard: reason == .keyboard)
        let gen = (ui.revealGenByKey[surface]
            ?? 0) + 1
        ui.revealGenByKey[surface] = gen
        DispatchQueue.main.async { [self] in
            guard ui.revealGenByKey[surface]
                    == gen,
                  let pending = ui
                    .revealPendingByKey
                    .removeValue(forKey: surface)
            else { return }
            performRevealCaret(
                surface: surface,
                scope: pending.scope,
                reason: pending.keyboard
                    ? .keyboard : .caret)
        }
    }

    /// 键盘避让单账（根治②，304 整替）：
    /// 正文面已退出系统键盘安全区、胶囊
    /// 占位层已删，避让差额认 SwiftUI 声
    /// 明式 contentMargins（scrollContent）
    /// 入账——adjusted = 滚动面安全区基底
    /// + 本账差额，系统可见面=真带（页眉
    /// 坞底..键盘顶-胶囊带）。差额认窗安
    /// 全区派生（duoChrome.insets 单源）：
    /// 滚动面帧可越窗（横屏 svWin.minY<0），
    /// 其安全区基底随帧移同量补偿，差额
    /// 公式与面帧无关、四面同账。命令式
    /// 写 contentInset 已整删：SwiftUI 滚
    /// 动面自有账布局拍重置该值并锚定补
    /// 偿 offset（304 恒差 +108≈顶差额、
    /// 负向 -108 档同源），双账相争即上
    /// 推下拉本体。入账不依赖光标块/
    /// scope/手动守卫：标题编辑、双栏非
    /// 焦点栏、手动滚开后键盘帧变，底账
    /// 恒与真带同拍（body 认 kbVisible/
    /// kbHeight/mdBarPresented 重演算）。
    /// 键盘收起差额归零、系统锚定回位。
    /// 窗底安全区现读单源（设备基底，
    /// 键盘不污染）；揭示底账与决策行
    /// base 分责同认此值。
    static var windowSafeBottom: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState
                == .foregroundActive }?
            .keyWindow?.safeAreaInsets.bottom
            ?? 0
    }
    /// 312 根治（新建空笔记键盘起落首行
    /// 光标跳位约 77pt、页眉同拍位移）：
    /// 顶避让退出 contentMargins 声明账
    /// ——scrollContent 顶 margin 是布局
    /// 推挤量，键盘起 0→108 把短内容整
    /// 体下推、offset 钳制补偿不足即跳
    /// 位，落下回位。揭示裁决只认带底一
    /// 式（见 performRevealCaret），布局
    /// 零推挤。底 margin 不推顶
    /// 内容、保留声明账。
    var revealMarginTop: CGFloat { 0 }
    var revealMarginBottom: CGFloat {
        guard ui.kbVisible else { return 0 }
        let capsuleBand = mdBarPresented
            ? duoChrome.mdBarCapsuleH
                + duoChrome.kbCapsuleGap : 0
        // 底基底认 UIWindow 安全区单源：
        // 窗安全区只认设备（主屏指示条
        // 34），键盘升降不改它。不认
        // duoChrome.insets.bottom（根探针
        // 含键盘，305 safeB=374=kbHeight，
        // 相减吃掉键盘高、带底 785）；亦
        // 不认捕获式 deviceSafeBottom：
        // 306 真机 marginBottom=64 反推捕
        // 获值 343——入页/键盘过渡拍
        // kbVisible 尚未翻转时 geo 底账
        // 已含键盘段，捕获即污染且恒驻，
        // 带底 754、点击与组字同压键盘
        // 下。窗事实逐拍现读、无捕获时序。
        // 顶基底无此病（insets.top 不含
        // 键盘）。窗缺失回 0 为安全侧
        // （多推一基底、不压键盘）。
        return max(0, ui.kbHeight + capsuleBand
            - Self.windowSafeBottom)
    }

    /// 揭示裁决（合并后单拍）：避让账认
    /// contentMargins 声明账、adjusted 只
    /// 读回账，再认光标 target=光标行向
    /// 下扩 revealBelowLines 行（组字恒
    /// 1、点击手机 1/大屏 2），带内不
    /// 推、越界底对齐推至留一行，预言落
    /// 点直写一次落位。手动守卫只挡
    /// keyboard 路：键盘帧变不抢回手动滚
    /// 开位，caret 点按/打字恒揭示。
    func performRevealCaret(
        surface: String,
        scope: Range<Int>?,
        reason: CaretRevealReason) {
        guard let sv = ui.scrollViewByKey[surface]?.sv,
              sv.window != nil
        else {
            DiagLog.shared.logOnce(
                "caret-reveal-nosv-\(surface)",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=no-sv "
                + "src=editor-caret")
            return
        }
        // adjusted 只读回账：避让差额已由
        // contentMargins 声明账入系统账，
        // 本拍不写 inset（304 双账整替）。
        let adj = sv.adjustedContentInset
        guard let bid = editor.editingBlockId
                ?? editor.focusBlockId,
              let idx = editor.blocks.firstIndex(
                where: { $0.id == bid })
        else {
            DiagLog.shared.logOnce(
                "caret-reveal-noblock-\(surface)",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=no-block "
                + "src=editor-caret")
            return
        }
        let key = Self.revealKey(
            rowKey: caretRowKey, blockId: bid)
        if let scope, !scope.contains(idx) {
            return
        }
        // 手动守卫只挡 keyboard 路：键盘帧
        // 变不抢回手动滚开位；caret 路是真
        // 点按/打字，恒揭示（用户判据点击
        // 后光标行始终可视）。
        if reason == .keyboard,
           ui.kbVisibleAtUserScrollByKey[surface]
               == true,
           (ui.userScrollAtByKey[surface] ?? 0)
               > editor.caretEventAt,
           (ui.userScrollAtByKey[surface] ?? 0) > 0 {
            DiagLog.shared.logOnce(
                "caret-reveal-skip-\(surface)"
                    + "-\(Int(ui.userScrollAtByKey[surface] ?? 0))",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=userScrolled "
                + "trig="
                + "\(reason == .keyboard ? "kb" : "caret") "
                + "src=editor-caret")
            return
        }
        // 落账门（上推/回拉同门整替）：键盘
        // 在位但避让 adj.bottom 未含键盘账
        // 时整拍 defer——旧形上推无门、回拉
        // 有门，caret 拍按旧 adj 先推一
        // 段、inset 落账锚定再推一段即两段
        // 推拉本体（318 文末新行先下推再上
        // 推同源）。defer 到 kb 拍以落账终
        // 几何一次裁决落位；有界重试，超限
        // 认现账裁决防揭示饿死。
        if ui.kbVisible,
           adj.bottom < max(0, ui.kbHeight
               - Self.windowSafeBottom - 4) {
            let deferCount =
                (ui.revealDeferByKey[surface] ?? 0) + 1
            if deferCount <= 8 {
                ui.revealDeferByKey[surface] =
                    deferCount
                DiagLog.shared.logOnce(
                    "caret-reveal-defer-\(surface)"
                        + "-\(Int(adj.bottom))",
                    .info,
                    "EDIT caret reveal defer "
                    + "surface=\(surface) "
                    + "adjBottom=\(Int(adj.bottom)) "
                    + "kbH=\(Int(ui.kbHeight)) "
                    + "n=\(deferCount) "
                    + "src=editor-caret")
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.05
                ) { [self] in
                    revealCaret(surface: surface,
                                scope: scope,
                                reason: reason)
                }
                return
            }
        }
        ui.revealDeferByKey[surface] = nil
        guard let tv = editor.tvForBlock(bid),
              tv.window != nil,
              let pos = tv.markedTextRange?.end
                ?? tv.position(
                  from: tv.beginningOfDocument,
                  offset: tv.selectedRange.location
                      + tv.selectedRange.length)
        else {
            DiagLog.shared.logOnce(
                "caret-reveal-notv-\(surface)-\(key)",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=no-tv "
                + "key=\(key) src=editor-caret")
            return
        }
        var rect = tv.caretRect(for: pos)
        // 组字末退化矩形认位（marked 末在段
        // 末时 caretRect 高 1，行底认段帧底/
        // 窗底内距）——认光标矩形自研面。
        if tv.markedTextRange != nil,
           rect.height < 16,
           let mr = tv.markedTextRange {
            let markedEnd = tv.offset(
                from: tv.beginningOfDocument,
                to: mr.end)
            if markedEnd
                >= tv.textStorage.length - 1 {
                // 312 根治（310 真机文末超长组
                // 字光标行悬空远离键盘）：旧形
                // 先算 tv 坐标底再 convert
                // from:nil 双重转换，rect.minY
                // 被窗位二次偏移（滚深时 tvWin
                // .minY 大负、rect 虚高 target
                // 顶格、offset 静态顶格非逐折
                // 行推拉）。直用 tv 坐标单账，
                // 与 caretRect/段帧同坐标系。
                rect = CGRect(
                    x: rect.minX,
                    y: tv.bounds.maxY
                        - tv.textContainerInset
                            .bottom - 26,
                    width: max(rect.width, 1),
                    height: 26)
            } else if let rc = tv.delegate
                as? RunCoordinator,
                let seg = rc.runMap.segment(
                    forBlockId: bid),
                markedEnd >= seg.range.location
                    + seg.range.length - 1,
                let segFrame =
                    rc.segmentFrames[bid] {
                let segWin = tv.convert(
                    segFrame, to: nil)
                rect = tv.convert(
                    CGRect(x: rect.minX,
                           y: segWin.maxY - 26,
                           width: max(rect.width, 1),
                           height: 26),
                    from: nil)
            }
        }
        guard rect.height > 0, rect.minY.isFinite
        else { return }
        let svWin = sv.convert(sv.bounds, to: nil)
        let bandTop = editorTopPadNow + 8
        let visH = sv.bounds.height
            - adj.top - adj.bottom
        guard visH > 0 else { return }
        // 行高认行片段实测，不认 caret 钳高：
        // caretRect 高随 typingAttributes 字号
        // 钳 cap（落焦拍字号未落定可为 21），
        // belowNeed 随之短 5、gap 恒差 5
        // （L1 kb-reveal gap54 need59）；下方
        // 1 行语义是下一行行盒，认片段高单源。
        var lineH = max(rect.height, 1)
        // 行高认 TK2 行片段：访问 tv.layoutManager
        // 会把宿主永久降级 TextKit1、textLayout-
        // Manager 变 nil，段帧量测/选区记行/光标
        // 量测全线失能（308 census 四景同根）。
        if tv.textStorage.length > 0,
           let lm = tv.textLayoutManager {
            let off = tv.offset(
                from: tv.beginningOfDocument,
                to: pos)
            let clamped = min(max(off, 0),
                              tv.textStorage.length - 1)
            if let loc = lm.location(
                lm.documentRange.location,
                offsetBy: clamped),
               let frag = lm.textLayoutFragment(
                for: loc) {
                for line in frag.textLineFragments {
                    let s = lm.offset(
                        from: lm.documentRange.location,
                        to: frag.rangeInElement
                            .location)
                        + line.characterRange.location
                    if clamped >= s,
                       clamped <= s
                        + line.characterRange.length,
                       line.typographicBounds.height
                        > lineH {
                        lineH = line
                            .typographicBounds.height
                    }
                }
            }
        }
        // target 分源单账（2026-12-29 291
        // 真机两缺陷同根）：光标行+下方留
        // 白行（revealBelowLines 令牌按
        // 组字态+形态派生），
        // marked 全域矩形
        // 不入 target——整高入账时系统最小
        // 滚动按整高对齐，超长组字光标被推
        // 高、留行过大且 offset 往返震荡
        // （18:26 targetH 87→254、offset
        // 9596↔9704）；marked 首行推出顶为
        // 已裁定接受格。文末下方无行时扩幅
        // 不钳内容界：target 扩一行认底
        // margin 承接留白，落点钳合法域
        // （maxOffset）保幂等不超界震荡。
        var target = tv.convert(rect, to: sv)
        let composing = tv.markedTextRange != nil
        let large = duoChrome.twoPaneForm
            == .duoPad
        let belowNeed = min(
            lineH * Self.revealBelowLines(
                composing: composing,
                large: large),
            max(0, visH - lineH))
        target.size.height = min(
            visH, target.height + belowNeed)
        target.size.width = max(target.width, 1)
        // 312 防御钳：target 顶钳内容界
        // （targetY≤contentH），任一上游矩
        // 形虚高不再顶格 offset；高不钳内
        // 容界（文末扩一行靠底 margin 承
        // 接）。钳制发生记决策行分责（见下
        // targetClamp），正常路径恒 0。
        var targetClamp = 0
        if sv.contentSize.height > 0,
           target.minY > sv.contentSize.height {
            targetClamp = 1
            target.origin.y = sv.contentSize.height
        }
        let caretWin = tv.convert(rect, to: nil)
        // offset 外部写者分责（L1 决策行）：
        // 上拍落点预言与本拍实测偏离 >4、
        // 动画窗已过且非用户手势，即 offset
        // 被本线外写者改写。同行带 adj/
        // contentH 增量与原始 inset/安全区
        // 真值一行分责：adj 增量≈delta 认
        // inset 账变动锚定、contentH 增量
        // ≈delta 认内容增高锚定、两者皆零
        // 认外部 offset 写者（tv 私有揭示/
        // 系统钳位），不抢修。
        if let exp = ui.revealExpectByKey[surface],
           abs(sv.contentOffset.y - exp.offset) > 4,
           CFAbsoluteTimeGetCurrent()
               > (ui.followScrollUntilByKey[surface]
                   ?? 0),
           (ui.userScrollAtByKey[surface] ?? 0)
               <= exp.at {
            DiagLog.shared.logOnce(
                "caret-reveal-jump-\(surface)"
                    + "-\(Int(exp.offset))",
                .info,
                "EDIT caret reveal offsetjump "
                + "key=\(key) surface=\(surface) "
                + "expect=\(Int(exp.offset)) "
                + "offset=\(Int(sv.contentOffset.y)) "
                + "delta="
                + "\(Int(sv.contentOffset.y - exp.offset)) "
                + "dAdjTop=\(Int(adj.top - exp.adjTop)) "
                + "dAdjBottom="
                + "\(Int(adj.bottom - exp.adjBottom)) "
                + "dContentH="
                + "\(Int(sv.contentSize.height - exp.contentH)) "
                + "insetTop="
                + "\(Int(sv.contentInset.top)) "
                + "insetBottom="
                + "\(Int(sv.contentInset.bottom)) "
                + "safeTop="
                + "\(Int(sv.safeAreaInsets.top)) "
                + "safeBottom="
                + "\(Int(sv.safeAreaInsets.bottom)) "
                + "svId="
                + "\(ObjectIdentifier(sv).hashValue % 100000) "
                + "contentH="
                + "\(Int(sv.contentSize.height)) "
                + "src=editor-caret")
        }
        DiagLog.shared.logOnce(
            "caret-reveal-\(surface)-\(key)"
                + "-\(Int(caretWin.maxY / 8))",
            .info,
            "EDIT caret reveal key=\(key) "
            + "surface=\(surface) "
            + "reason="
            + "\(reason == .keyboard ? "kb" : "caret") "
            + "caretBottom=\(Int(caretWin.maxY)) "
            + "kbTop=\(Int(ui.kbTopWinY)) "
            + "gapKB="
            + "\(Int(caretWin.maxY - ui.kbTopWinY)) "
            + "targetClamp=\(targetClamp) "
            + "offset=\(Int(sv.contentOffset.y)) "
            + "src=editor-caret"
            + " svWin=\(Int(svWin.minY))"
            + "..\(Int(svWin.maxY))"
            + " adjTop=\(Int(adj.top))"
            + " adjBottom=\(Int(adj.bottom))"
            + " band=\(Int(bandTop))"
            + "..\(Int(svWin.maxY - adj.bottom))"
            + " targetH=\(Int(target.height))"
            + " targetY=\(Int(target.minY))"
            + " contentH="
            + "\(Int(sv.contentSize.height))"
            + " marginTop=\(Int(revealMarginTop))"
            + " marginBottom="
            + "\(Int(revealMarginBottom))"
            + " base="
            + "\(Int(Self.windowSafeBottom))"
            + " below=\(Int(belowNeed))"
            + " lineH=\(Int(lineH))"
            + " comp=\(composing ? 1 : 0)"
            + " large=\(large ? 1 : 0)")
        // 落点预言一式（2027-01-02 用户裁
        // 定判据：带内不推、越界推至留一
        // 行）：target 底越带底才底对齐上
        // 推至下方留 belowNeed 行，带内认
        // 现位不扰动阅读位置。回拉/带顶/
        // 文末特判三分支整删——同一判据只
        // 一式，文内文末同账；过推留白多
        // 于一行认带内不推。钳位认合法域
        // 保幂等。飞行中认预言落点、静止
        // 认实测 offset，同一公式。
        let maxOffset = max(-adj.top,
            sv.contentSize.height + adj.bottom
                - sv.bounds.height)
        func predictedFrom(_ base: CGFloat)
            -> CGFloat {
            var p = base
            if target.maxY > base
                        + sv.bounds.height
                        - adj.bottom {
                p = target.maxY
                    - sv.bounds.height
                    + adj.bottom
            }
            return min(max(p, -adj.top),
                       maxOffset)
        }
        let now = CFAbsoluteTimeGetCurrent()
        // 飞行裁决（根治①）：系统动画在飞
        // 且非手动拖拽时，以预言落点为虚拟
        // 现位重裁——落点已覆盖 target 抑
        // 制重发（旧形认动画途中 offset 恒
        // 差>0.5 逐触发重启）；同向延伸半
        // 行以上是真折行、改向续推一次；
        // 反向/微差不中途重启，排尾随一拍
        // 飞行落定后以终几何重裁（gen 守
        // 卫防旧尾随误发）。手动拖拽清飞行
        // 账（noteUserScrollGesture 同点）。
        // 实测已同向越过预言落点即飞行账
        // 失效（304：pred 与实测恒差约 130
        // 仍 hold 抑制、光标沉键盘下约 3s）：
        // 动画不可能再落回预言，清账按实测
        // offset 重裁，不认陈旧虚拟现位。
        if let flight =
            ui.revealFlightByKey[surface],
           (sv.contentOffset.y - flight.predicted)
               * flight.dir > 0.5 {
            ui.revealFlightByKey[surface] = nil
            DiagLog.shared.logOnce(
                "caret-reveal-flight-overshoot"
                    + "-\(surface)"
                    + "-\(Int(flight.predicted))",
                .info,
                "EDIT caret reveal flight "
                + "surface=\(surface) "
                + "act=overshoot pred="
                + "\(Int(flight.predicted)) "
                + "offset=\(Int(sv.contentOffset.y)) "
                + "src=editor-caret")
        }
        if let flight =
            ui.revealFlightByKey[surface],
           !sv.isDragging, !sv.isTracking,
           (ui.userScrollAtByKey[surface] ?? 0)
               <= flight.at {
            let virt = predictedFrom(
                flight.predicted)
            let delta = virt - flight.predicted
            if abs(delta) <= 0.5 {
                // 长距离动画窗外仍在推进（304
                // caretBottom1080 kb 拍长动画）：
                // 实测向预言推进即续窗 hold，不
                // 重发重启；窗外且静止未达预言
                // 认动画被外部取消，清账重裁。
                let moved = (sv.contentOffset.y
                    - flight.lastOffset)
                    * flight.dir > 0.5
                if now < flight.until || moved {
                    var f = flight
                    f.lastOffset = sv.contentOffset.y
                    f.until = max(f.until,
                                  now + 0.3)
                    ui.revealFlightByKey[surface] = f
                    // 飞行 hold 重复中间拍不记行
                    // （310 诊断瘦身）：分叉拍
                    // extend/trailing/overshoot
                    // 与落点 scroll 行保留。
                    return
                }
                ui.revealFlightByKey[surface] = nil
            } else if now >= flight.until {
                // 窗外 target 已变：按实测重裁，
                // 不认过期飞行账延伸/尾随。
                ui.revealFlightByKey[surface] = nil
            } else {
                let sameDir = (delta > 0)
                    == (flight.dir > 0)
                if !sameDir
                    || abs(delta) < lineH * 0.5 {
                    let gen = (ui.revealGenByKey[
                        surface] ?? 0) + 1
                    ui.revealGenByKey[surface] = gen
                    DiagLog.shared.logOnce(
                        "caret-reveal-flight-tail"
                            + "-\(surface)"
                            + "-\(Int(virt))",
                        .info,
                        "EDIT caret reveal flight "
                        + "surface=\(surface) "
                        + "act=trailing pred="
                        + "\(Int(flight.predicted)) "
                        + "virt=\(Int(virt)) "
                        + "src=editor-caret")
                    DispatchQueue.main.asyncAfter(
                        deadline: .now()
                            + max(0.02,
                                  flight.until - now)
                    ) { [self] in
                        guard ui.revealGenByKey[
                                surface] == gen
                        else { return }
                        ui.revealFlightByKey[
                            surface] = nil
                        revealCaret(
                            surface: surface,
                            scope: scope,
                            reason: reason)
                    }
                    return
                }
                DiagLog.shared.logOnce(
                    "caret-reveal-flight-ext"
                        + "-\(surface)-\(Int(virt))",
                    .info,
                    "EDIT caret reveal flight "
                    + "surface=\(surface) "
                    + "act=extend pred="
                    + "\(Int(flight.predicted)) "
                    + "virt=\(Int(virt)) "
                    + "src=editor-caret")
            }
        }
        let predicted = predictedFrom(
            sv.contentOffset.y)
        ui.revealExpectByKey[surface] = (
            offset: predicted, at: now,
            contentH: sv.contentSize.height,
            adjTop: adj.top,
            adjBottom: adj.bottom)
        // 幂等门认钳位后预言（根治③）：文
        // 末 target 越内容界时旧形未钳预言
        // 恒差>0.5，逐触发重发被系统钳回
        // 的滚动、动画重启即阶梯抖动；钳
        // 位落点即现 offset 时不发。
        guard abs(predicted - sv.contentOffset.y)
                > 0.5 else {
            ui.revealFlightByKey[surface] = nil
            return
        }
        guard !sv.isDragging, !sv.isTracking
        else { return }
        ui.followScrollUntilByKey[surface] =
            now + ui.kbAnimDuration + 0.25
        ui.revealFlightByKey[surface] = (
            predicted: predicted,
            dir: predicted - sv.contentOffset.y,
            until: now + ui.kbAnimDuration
                + 0.25,
            at: now,
            lastOffset: sv.contentOffset.y)
        // 执行单点（304 整替）：预言即最小
        // 滚动落点、直写 offset 落位，预言
        // 账与执行同账。scrollRectToVisible
        // 可见面不认避让 inset（带内但键
        // 盘下目标恒不滚）整删，不再双账。
        DiagLog.shared.logOnce(
            "caret-reveal-scroll-\(surface)"
                + "-\(Int(predicted))",
            .info,
            "EDIT caret reveal scroll "
            + "surface=\(surface) "
            + "from=\(Int(sv.contentOffset.y)) "
            + "pred=\(Int(predicted)) "
            + "src=editor-caret")
        sv.setContentOffset(
            CGPoint(x: sv.contentOffset.x,
                    y: predicted),
            animated: true)
    }

    /// 内容几何落定补揭示（底距/图卡定高/
    /// 块增删后布局入账重裁决）；键盘不在
    /// 位不触发，手动守卫同界。合并账统
    /// 一排程（根治①③）：与 caret/kb 路
    /// 同窗合并、布局落定后终几何裁决，
    /// 不再自有 settle 合并账双轨。
    func settleRevealCaret(surface: String,
                           scope: Range<Int>?) {
        guard ui.kbVisible else { return }
        revealCaret(surface: surface,
                    scope: scope,
                    reason: .keyboard)
    }
}

extension View {
    /// 避让差额声明账应用单点（304 整
    /// 替）：四滚动面（单列/col0/col1/
    /// flow）同挂，差额认 EditorView
    /// revealMarginTop/Bottom 单源，系统
    /// adjusted 可见面即真带。命令式写
    /// contentInset 回潮即与 SwiftUI 自有
    /// 账双账相争（恒差锚定补偿）。
    func editorRevealMargins(
        top: CGFloat, bottom: CGFloat
    ) -> some View {
        contentMargins(.top, top,
                       for: .scrollContent)
            .contentMargins(.bottom, bottom,
                            for: .scrollContent)
    }
}

extension EditorTextView {
    /// 所在行几何单源（视图坐标）：行归属认
    /// 字符区间含 loc 的行片段（折行界两行同
    /// 含时 nearest midY 只作亲和 tiebreak），
    /// 不认距离选行——315 真机末折行混排
    /// super caret 行归属吸附上一行，nearest
    /// 把错行锁死。中心 = 基线 − (ascender+
    /// descender)/2，基线 = 片段原点 + 容器
    /// 顶内距 + 行 typographic 原点 +
    /// glyphOrigin.y，与 computeSegmentFrames
    /// 首行中心同式；lineRect 为该行
    /// typographic 帧，供 caretRect 判 super
    /// 行归属是否同行。
    func caretLineGeometry(
        for position: UITextPosition,
        near midY: CGFloat,
        font: UIFont
    ) -> (center: CGFloat, lineRect: CGRect,
          range: NSRange)? {
        guard let lm = textLayoutManager else {
            return nil
        }
        let docStart = lm.documentRange.location
        let off = offset(
            from: beginningOfDocument, to: position)
        let len = textStorage.length
        let locOff = off >= len && len > 0
            ? len - 1 : max(0, off)
        guard let loc = lm.location(
            docStart, offsetBy: locOff),
            let frag = lm.textLayoutFragment(for: loc)
        else { return nil }
        let elemStart = lm.offset(
            from: docStart,
            to: frag.rangeInElement.location)
        let local = locOff - elemStart
        var best: (strict: Bool, dist: CGFloat,
                   center: CGFloat, rect: CGRect,
                   range: NSRange)?
        var fallback: (dist: CGFloat,
                       center: CGFloat,
                       rect: CGRect,
                       range: NSRange)?
        for line in frag.textLineFragments {
            let baseline = frag
                .layoutFragmentFrame.origin.y
                + textContainerInset.top
                + line.typographicBounds.origin.y
                + line.glyphOrigin.y
            let center = baseline
                - (font.ascender + font.descender) / 2
            var rect = line.typographicBounds
            rect.origin.x += frag
                .layoutFragmentFrame.origin.x
                + textContainerInset.left
            rect.origin.y += frag
                .layoutFragmentFrame.origin.y
                + textContainerInset.top
            let dist = abs(center - midY)
            let absRange = NSRange(
                location: elemStart
                    + line.characterRange.location,
                length: line.characterRange.length)
            if fallback == nil
                || dist < fallback!.dist {
                fallback = (dist, center, rect,
                            absRange)
            }
            let cr = line.characterRange
            guard local >= cr.location,
                  local <= cr.location + cr.length
            else { continue }
            // 折行界字符同属两行（上行尾界=
            // 下行首）：严格包含（local<尾界）
            // 恒优先于尾界命中，不认 super
            // 距离——换行拍 super 中心滞后旧
            // 行一帧，距离 tiebreak 致 caret
            // 旧行/新行跳闪（318 真机行内组
            // 字自动换行）。距离只在同类内比。
            let strict = local
                < cr.location + cr.length
            if best == nil
                || (strict && !best!.strict)
                || (strict == best!.strict
                    && dist < best!.dist) {
                best = (strict, dist, center, rect,
                        absRange)
            }
        }
        if let best {
            return (best.center, best.rect,
                    best.range)
        }
        guard let fallback else { return nil }
        return (fallback.center, fallback.rect,
                fallback.range)
    }

    /// 同行分片 caret x：选区分片认实际字形
    /// 帧（长按选原子实证同行），super 行归
    /// 属错行时 x 认本点不认 super。前后字
    /// 谁的分片中心距行中心近认谁：前字同
    /// 行认其右界（组字末位邻原子折下行，
    /// 下字左界是下行行首、317 真机绘行
    /// 首），下字同行认其左界（行首 caret
    /// 前字在上行）；多分片取最近者。
    func caretLineX(
        for position: UITextPosition,
        centerY: CGFloat) -> CGFloat? {
        let off = offset(
            from: beginningOfDocument, to: position)
        let len = textStorage.length
        guard len > 0, off >= 0, off <= len
        else { return nil }
        func nearestRect(
            _ loc: Int) -> (rect: CGRect,
                            dist: CGFloat)? {
            guard loc >= 0, loc < len,
                  let p0 = self.position(
                    from: beginningOfDocument,
                    offset: loc),
                  let p1 = self.position(
                    from: beginningOfDocument,
                    offset: loc + 1),
                  let tr = textRange(
                    from: p0, to: p1)
            else { return nil }
            return selectionRects(for: tr)
                .map(\.rect)
                .filter {
                    !$0.isNull && $0.width > 0
                }
                .min(by: {
                    abs($0.midY - centerY)
                        < abs($1.midY - centerY)
                })
                .map {
                    ($0, abs($0.midY - centerY))
                }
        }
        let prev = nearestRect(off - 1)
        let next = nearestRect(off)
        if let prev,
           next == nil || prev.dist <= next!.dist {
            return prev.rect.maxX
        }
        if let next { return next.rect.minX }
        return prev?.rect.maxX
    }
}

// 编辑器 UI 状态族（SZ216 体量拆分 2026-12-23：
// EditorView 破 1000 行上限，嵌套 EditorUI 状态类
// 按功能整段迁出、纯搬移零行为变更；键盘通知单点
// 喂入/面板量测账/底表与菜单呈现态在此，视图本体
// 留 MomentEditorView.swift）。
import Combine
import Foundation
import SwiftUI
import UIKit

extension EditorView {
    final class EditorUI: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        // 模拟器景直读通道（Bridge 注册表在 sim 包为
        // 生产桩，景不得读注册表）：最近创建的
        // EditorUI 弱引用，景读 showMenu/showBgSheet/
        // menuPanelFrame/bgSheetColumns/bgSheetH。
        static weak var simCurrent: EditorUI?
        #endif
        /// 标题字段控制面单源（线E F3 上提）：
        /// 旧由 EditorHeaderView 私有持有，内
        /// 容顶谓词读不到标题焦点、与坞隐藏双
        /// 谓词分叉。现归 EditorUI，页眉经别名
        /// 消费；焦点翻转经 objectWillChange 转
        /// 发本对象，内容/坞/mdBar 同拍重演算，
        /// 不另立第二份焦点布尔。
        let titleControl = TitleFieldControl()
        private var titleControlSub:
            AnyCancellable?
        @Published var showPhotoPicker = false
        /// 链接表单/原子草稿字段焦点（线N自
        /// EditorView @State 迁入状态盒）。
        @Published var linkFieldFocused = false
        @Published var atomDraftFocused = false
        @Published var showFilePicker = false
        @Published var showMenu = false
        /// 页内查找（轻量版，2026-12-26）：临时
        /// 呈现层，不写正文不碰选区。
        @Published var showFind = false
        @Published var findQuery = ""
        @Published var findIndex = 0
        @Published var findTargetKey: String?
        @Published var showExport = false
        /// 锁定门自动验证已试标记（本编辑会话一
        /// 次）：失败后只认门上解锁钮手动重试，
        /// 不循环弹系统提示。切后台重锁后回前台
        /// 由 EditorView 消费后台标记复位再试；
        /// 菜单立即锁定先置位抑制自动验证。
        var lockAutoTried = false
        /// 自动验证排程代次（批一）：落定/淡完
        /// 延迟排程令牌，新排程作废旧待行，防
        /// 双路同排双弹。
        var lockAutoSeq = 0
        /// 锁定门失败红字在位（批二分型：取消静
        /// 默不清此位、失败置位、成功/立即锁定
        /// 清位）。
        @Published var lockGateFailed = false
        /// 无设备密码常驻说明在位（批二）：门出
        /// 现/回前台查 canAuthenticate 刷新。
        @Published var lockGateUnavailable = false
        /// 菜单锁定/移除/导出验证在飞（批二）：
        /// 行禁用+副文转验证中，防重入。菜单锁
        /// 定翻状态延迟至菜单关毕期间同置位，
        /// 冻结菜单快照（行文案/行数不中途翻）。
        @Published var lockVerifying = false
        /// 立即锁定交叉态（过渡批二）：菜单关
        /// 毕翻重锁时置位，门插入认 160ms 淡入
        /// 与正文淡出交叉（入页 identity 不变）；
        /// 交叉落定后复位。
        @Published var lockGateCrossfade = false
        @Published var showBgSheet = false
        /// 背景图选图器呈现（feat_bg_image_option）：
        /// 底表内选/换图直达（门禁豁免面），回程经
        /// storeAttachment 入店后走 EditorModel.
        /// setBgImage 单点生效。
        @Published var showBgImagePicker = false
        /// 背景底表出场态（Web .sheet-wrap.is-closing）：
        /// 关闭先播 220ms 出场（opacity→0 + 下移 20），
        /// 卸载时点才应用待生效颜色（原版 closeWithAnim
        /// 口径）；gen 防快速重入时旧回调误卸载新开的表。
        @Published var bgClosing = false
        var bgGen = 0
        var bgPendingApply = false
        var bgPendingColor: String? = nil
        /// 底安全区（body 的 GeometryReader 喂入，背景
        /// 底表悬浮间距与卡内底距按 Web 口径含 safe）。
        var safeBottom: CGFloat = 0
        /// 键盘可见边沿（编辑页完成胶囊的触发源）：
        /// 单点喂入 = UIKit 键盘通知（keyboardWill
        /// Show/Hide，本类 init 注册、deinit 注销，
        /// 写点收敛于 setKbVisible 一处）。旧喂入
        /// （safeBottom 边沿 sb > 0）已废弃并实证
        /// 为 0.9.56 真机回归根因：safeBottom 是含
        /// 设备安全区的量、静息值 = 主屏指示条高
        /// （Face ID 机型 34）而非 0——键盘升起边
        /// 沿能跨过阈值（展开正常），落下边沿只回
        /// 落到 34、永不跨回 0，本位自首次升起即
        /// 闩锁为真、胶囊永不回缩（点完成/滑动收
        /// 起/失焦各路同病，完成钮只是验出点）。
        /// 量测类消费（safeBottom/kbPad/CREATE 计
        /// 时）不共此病：其数值本身即语义、静息
        /// 34 正是口径。键盘可见性是事实、不是量
        /// 测——只许由平台通知喂入，不许再从任何
        /// 几何量派生（防回潮，F29-2 锁）。
        @Published var kbVisible = false
        /// 键盘真高（同一通知单点喂入：帧转换
        /// 后与窗的重叠高、隐藏归 0，认
        /// KeyboardFrameFact 不认帧高本身）——悬浮
        /// MD 条的停靠单源（0.9.125 根治：122 的
        /// kbPad 安全区派生在真机令浮条落点失
        /// 准，本量只认平台给的键盘帧、不从任
        /// 何几何量派生；kbPad 仍供内容底距的
        /// 量测类消费、与本量分工不混）。
        @Published var kbHeight: CGFloat = 0
        /// 键盘顶窗位（同一通知帧 minY 单点喂入）：
        /// 滚动跟随目标行底以此为真值——viewH 是
        /// 编辑区高（键盘收缩后量），viewH−kbHeight
        /// 双扣键盘、锚位高悬（模拟器量测目标行底
        /// 383 vs 胶囊顶 605）。
        var kbTopWinY: CGFloat = 0
        /// 键盘动画时长（通知自带、非 Published）：
        /// MD 胶囊停靠底距按此动画，与键盘同拍
        /// 落定（体检线3 A1，Menus mdBarLayer
        /// 消费）。缺省 0.25 = 系统键盘常用档。
        var kbAnimDuration: Double = 0.25
        /// 键盘动画曲线（通知自带 rawValue）：
        /// 推滚/停靠与键盘同曲线同拍（备忘录
        /// 自然过渡口径），只认时长不认曲线时
        /// easeOut 与系统曲线相位差即不协调感。
        var kbAnimCurve: Int = 7
        /// 滚动视口窗帧（各滚动面几何回写、非
        /// Published）：scrollTo 分数锚的换算分母
        /// 与原点，不以 viewH 代替。键 = 滚动面
        /// 名（single/flow/col0/col1，体检线3
        /// A3②双栏跟随与单列共用单点换算）。
        var scrollWinByKey: [String: CGRect] = [:]
        /// 滚动跟随 1pt 底标记窗位（按滚动面
        /// 名，标记 onGeometryChange 回写、非
        /// Published 防滚动期重构）。
        var caretMarkerWinYByKey: [String: CGFloat] = [:]
        /// 各滚动面 UIScrollView 弱注册（内容探针
        /// 沿 superview 链认领回写、非 Published）：
        /// 光标跟随按 delta 直调 contentOffset 的
        /// 执行面（fix_ios_kb_caret_visibility，
        /// 替 1pt 标记分数锚钳位——光标下方内容
        /// 高时锚钳 0.95 过滚整页）。
        final class WeakScrollBox {
            weak var sv: UIScrollView?
        }
        var scrollViewByKey: [String: WeakScrollBox] = [:]
        /// 用户手动滚动裁决账（按滚动面分键，2026-12-28 双栏审计：全局单账滚另一栏挡本栏跟随/作废目标、单槽重试切栏丢链，整组账面逐面分键）：最近手动滚动时刻
        /// 与当时键盘是否在位；跟随动画窗内几何
        /// 变化不记手动（followScrollUntil）。
        var userScrollAtByKey: [String: TimeInterval] = [:]
        var kbVisibleAtUserScrollByKey: [String: Bool] = [:]
        var followScrollUntilByKey: [String: TimeInterval] = [:]
        /// reveal 几何就绪重试账（fix_ios_kb_
        /// avoid_tail 场景二）：新建行落焦时光标
        /// 几何（段帧/矩形）可能未就绪，跟随以有
        /// 界重试等就绪再裁决，单飞取消旧账。
        var followRetryWorkByKey: [String: DispatchWorkItem] = [:]
        var followRetryLeftByKey: [String: Int] = [:]
        /// reveal 链账（线 W）：一次推滚+复检链的
        /// 序号与终局事实——logOnce 键带链序号，
        /// 同键二次收敛/钳位终局不被去重吞（真机
        /// 日志复检收敛与否不可判读的根因）；终局
        /// 值供 exhausted 行对账。
        var followChainSeqByKey: [String: Int] = [:]
        var followChainRevealedByKey: [String: Bool] = [:]
        var followChainSettleCheckedByKey: [String: Bool] = [:]
        var followSettleWorkByKey: [String: DispatchWorkItem] = [:]
        var followLastClampShortByKey: [String: CGFloat] = [:]
        var followLastCaretBottomByKey: [String: CGFloat] = [:]
        var followLastKbTopByKey: [String: CGFloat] = [:]
        var followLastTargetByKey: [String: CGFloat] = [:]
        /// 滚动位置单真源（219 根治）：编辑器内
        /// contentOffset 的唯一程序写者是
        /// followCaret（全仓核：编辑面无第二写
        /// 点），其落点即本账目标。SwiftUI
        /// ScrollView 语义位置在组字落定拍把
        /// offset 重置回顶锚（218 真机恒 105）
        /// 与直调 offset 双真源分叉——不采
        /// scrollPosition 身份锚（锚行 id 不变
        /// 时语义位置仍由 SwiftUI 维护、与
        /// delta 精确落点双写同病，且用户滚
        /// 动回写身份会抢跟随）；收敛为探针
        /// layout 拍 + followCaret 入口双点同
        /// 一守卫：键盘在位、无手势、用户未
        /// 在目标落定后手动滚过，而 offset
        /// 上跳逾行为常数（重置签名）即同拍
        /// 恢复目标。合法上方落焦不被永久
        /// 挡：恢复后量测整行在顶线之上走
        /// 过渡门稳定性判别、落定后拉回。
        var followTargetOffsetByKey:
            [String: CGFloat] = [:]
        var followTargetAtByKey: [String: TimeInterval] = [:]
        /// offset 观测账（写者判别）：探针
        /// layout 拍与 follow 入口各记前后值
        /// 与 contentSize，跳变首见面（via）
        /// 区分 layout 拍内重置与拍外重置。
        var followObservedOffsetByKey:
            [String: CGFloat] = [:]
        var followObservedContentHByKey:
            [String: CGFloat] = [:]
        /// 过渡量测样本（稳定性判别账）：整
        /// 行在顶线之上的样本签名与首见时
        /// 刻，持续稳定达窗才认合法上方。
        var followTransientKeyByKey: [String: String] = [:]
        var followTransientSinceByKey: [String: TimeInterval] = [:]

        func noteFollowTarget(_ surface: String,
                              offset: CGFloat) {
            followTargetOffsetByKey[surface] = offset
            followTargetAtByKey[surface] =
                CFAbsoluteTimeGetCurrent()
            followObservedOffsetByKey[surface] =
                offset
        }

        /// offset 重置守卫单点（探针 layout
        /// 拍 via=layout、followCaret 入口
        /// via=follow-entry 共用）：判别行
        /// 带 via/前后 offset/contentSize 前
        /// 后/目标/手势与用户滚动账，src
        /// 恒 editor-caret。返回是否已恢复。
        @discardableResult
        func restoreFollowOffsetIfReset(
            _ surface: String, via: String) -> Bool {
            guard let sv =
                    scrollViewByKey[surface]?.sv,
                  sv.window != nil else { return false }
            let now = sv.contentOffset.y
            let contentH = sv.contentSize.height
            let prev =
                followObservedOffsetByKey[surface]
            let prevContentH =
                followObservedContentHByKey[surface]
            followObservedOffsetByKey[surface] = now
            followObservedContentHByKey[surface] =
                contentH
            let gesture = sv.isDragging
                || sv.isTracking || sv.isDecelerating
            // 跳变判别行：无目标账时也记，写者
            // 判别不依赖守卫是否命中。
            if let prev, prev - now > 120,
               !gesture {
                DiagLog.shared.logOnce(
                    "caret-offset-jump-\(surface)"
                        + "-\(Int(prev))-\(Int(now))"
                        + "-\(followChainSeqByKey[surface] ?? 0)",
                    .info,
                    "EDIT caret offset-jump "
                    + "surface=\(surface) via=\(via) "
                    + "prev=\(Int(prev)) "
                    + "now=\(Int(now)) "
                    + "contentH=\(Int(contentH)) "
                    + "prevContentH="
                    + "\(Int(prevContentH ?? -1)) "
                    + "kb=\(kbVisible ? 1 : 0) "
                    + "chain=\(followChainSeqByKey[surface] ?? 0) "
                    + "src=editor-caret")
            }
            guard kbVisible, !gesture,
                  let target =
                    followTargetOffsetByKey[surface]
            else { return false }
            if (userScrollAtByKey[surface] ?? 0)
                > (followTargetAtByKey[surface] ?? 0),
               (userScrollAtByKey[surface] ?? 0) > 0 {
                // 用户在目标落定后手动滚过：目
                // 标作废、不抢回（手动守卫同界）。
                followTargetOffsetByKey[surface] =
                    nil
                DiagLog.shared.logOnce(
                    "caret-offset-guard-skip-"
                        + "\(surface)-"
                        + "\(Int(userScrollAtByKey[surface] ?? 0))",
                    .info,
                    "EDIT caret offset-guard skip "
                    + "surface=\(surface) via=\(via) "
                    + "reason=userScrolled "
                    + "offset=\(Int(now)) "
                    + "target=\(Int(target)) "
                    + "src=editor-caret")
                return false
            }
            let minY = -sv.adjustedContentInset.top
            let maxY = max(minY,
                contentH
                    + sv.adjustedContentInset.bottom
                    - sv.bounds.height)
            let clamped = min(max(target, minY), maxY)
            guard clamped - now > 120 else {
                return false
            }
            sv.contentOffset = CGPoint(
                x: sv.contentOffset.x, y: clamped)
            followObservedOffsetByKey[surface] =
                clamped
            DiagLog.shared.logOnce(
                "caret-offset-reset-\(surface)"
                    + "-\(Int(now))-\(Int(clamped))"
                    + "-\(followChainSeqByKey[surface] ?? 0)",
                .info,
                "EDIT caret offset-reset "
                + "surface=\(surface) via=\(via) "
                + "offsetBefore=\(Int(now)) "
                + "target=\(Int(clamped)) "
                + "contentH=\(Int(contentH)) "
                + "prevContentH="
                + "\(Int(prevContentH ?? -1)) "
                + "insetTop="
                + "\(Int(sv.adjustedContentInset.top)) "
                + "insetBottom="
                + "\(Int(sv.adjustedContentInset.bottom)) "
                + "boundsH=\(Int(sv.bounds.height)) "
                + "chain=\(followChainSeqByKey[surface] ?? 0) "
                + "src=editor-caret")
            return true
        }
        private var kbTokens: [NSObjectProtocol] = []
        /// offset 重置 KVO 账（232 震荡根治）：
        /// 极端组字每折行 SwiftUI 语义位置把
        /// offset 重置回锚位（真机恒 1384），旧
        /// 守卫在 follow 入口才恢复、重置帧已
        /// 呈现成上推震荡。KVO 在写拍内同拍恢
        /// 复、渲染前收敛；判据全认既有守卫单
        /// 点（kb/手势/用户滚动/120 阈值），恢
        /// 复写触发的二次 KVO 因已达目标自停。
        private var offsetObs: [String: NSKeyValueObservation] = [:]
        func observeScrollOffset(_ surface: String,
                                 _ sv: UIScrollView) {
            offsetObs[surface] = sv.observe(
                \.contentOffset, options: [.new]
            ) { [weak self] _, _ in
                self?.restoreFollowOffsetIfReset(
                    surface, via: "kvo")
            }
        }

        init() {
            #if MOMENT_SIM_SCREENSHOTS
            EditorUI.simCurrent = self
            #endif
            titleControlSub = titleControl
                .objectWillChange
                .sink { [weak self] _ in
                    self?.objectWillChange.send()
                }
            let nc = NotificationCenter.default
            // 三通知同点喂入（体检线3 A1）：旧形态
            // 只听 WillShow/Hide，可见期切输入法/
            // 表情/听写条/旋转致帧高变化而 WillShow
            // 不重发时 kbHeight/kbTopWinY 陈旧、胶
            // 囊间距 ≠1。WillChangeFrame 补齐帧变
            // 化面（首页搜索胶囊同口径）；hide 时
            // ChangeFrame 的 end 帧整帧滑出屏底
            // （minY ≥ 窗高、帧高不归零），须甄别
            // 为不可见，见 noteKbFrame。
            for (name, src) in [
                (UIResponder
                    .keyboardWillShowNotification,
                 "show"),
                (UIResponder
                    .keyboardWillChangeFrameNotification,
                 "change"),
                (UIResponder
                    .keyboardWillHideNotification,
                 "hide"),
            ] {
                kbTokens.append(nc.addObserver(
                    forName: name,
                    object: nil, queue: .main) {
                    [weak self] n in
                    self?.noteKbFrame(n, src: src)
                })
            }
        }

        /// 键盘通知单点收口：帧事实 → 可见位/真
        /// 高/顶窗位/动画时长。帧事实认
        /// KeyboardFrameFact 单点（屏幕系转换+
        /// 窗交叠，官方口径）：真高 = 窗底−帧顶
        /// 重叠高，不认帧高本身（横屏帧高不含
        /// 主屏指示条区、直认短缺约 21pt 令斜
        /// 杠钮沉入键盘，2026-12-28 真机 281）；
        /// 可见判定认重叠 >1：hide 的 Change-
        /// Frame end 帧在屏外重叠 0、判不可见；
        /// WillHide 无帧亦不可见。
        private func noteKbFrame(
            _ n: Notification, src: String) {
            if let d = n.userInfo?[
                UIResponder
                    .keyboardAnimationDurationUserInfoKey]
                as? NSNumber, d.doubleValue > 0 {
                kbAnimDuration = d.doubleValue
            }
            if let c = n.userInfo?[
                UIResponder
                    .keyboardAnimationCurveUserInfoKey]
                as? NSNumber {
                kbAnimCurve = c.intValue
            }
            let fact = KeyboardFrameFact.from(n)
            let visible = src != "hide"
                && (fact?.overlap ?? 0) > 1
            kbTopWinY = visible
                ? (fact?.top ?? 0) : 0
            // kbPad 单源派生（220 根治）：底距恒
            // kbVisible ? kbHeight : 0，与键盘事实
            // 同拍同源——willShow 同拍入账消首推
            // 钳位两步推，hide 同拍归零。旧双写
            // （通知预应用 + 几何去抖覆写去
            // 抖覆写）hide 不对称清零、静息残留
            // 设备安全区 34，几何 onChange 漏发
            // 即残留整键盘高无第二道防线，整替。
            setKbVisible(
                visible,
                height: visible
                    ? (fact?.overlap ?? 0) : 0,
                src: src,
                fact: fact)
        }

        deinit {
            for t in kbTokens {
                NotificationCenter.default
                    .removeObserver(t)
            }
        }

        /// 键盘可见唯一写点：翻转才写并记行——桥
        /// 侧据此行与 donecapsule expand/collapse
        /// 行对读，可判「键盘事实 → 状态位 → 派
        /// 生 → 呈现」断在哪段。
        private func setKbVisible(
            _ visible: Bool,
            height: CGFloat,
            src: String,
            fact: KeyboardFrameFact.Fact?) {
            // 真高随写（可见期换输入法等帧变经
            // ChangeFrame 同步更新、停靠随之移
            // 位）；帧决策行 info 导出可见
            // （frameH 与 overlap 差值即帧高短缺
            // 量，一行可判胶囊间距断在哪段，
            // src=editor-kb 锁 L1 停靠决策），同
            // 值去重防交互收键盘逐帧刷行；可见
            // 位翻转另记既有行（桥侧对读不变）。
            kbHeight = visible ? height : 0
            DiagLog.shared.logOnce(
                "kb-frame-\(src)-\(visible ? 1 : 0)"
                    + "-\(Int(height))",
                .info,
                "EDIT kb frame via=\(src) "
                + "visible=\(visible ? 1 : 0) "
                + "h=\(Int(kbHeight)) "
                + "frameH="
                + "\(Int(fact?.frameHeight ?? -1)) "
                + "winH="
                + "\(Int(fact?.windowHeight ?? -1)) "
                + "top=\(Int(kbTopWinY)) "
                + "src=editor-kb")
            guard kbVisible != visible else { return }
            kbVisible = visible
            if !visible {
                // 收键盘清跟随目标与过渡样本：
                // 下次升起不认上会话陈旧落点。
                followTargetOffsetByKey.removeAll()
                followTransientKeyByKey.removeAll()
            }
            DiagLog.shared.log(.trace,
                "EDIT kb visible=\(visible ? 1 : 0) "
                + "src=notify h=\(Int(height))")
        }

        /// 发起背景底表关闭：只置出场态，实际卸载与
        /// 颜色生效由 EditorView 的 onChange 编排。
        func beginBgClose(apply: Bool, color: String?) {
            if bgClosing { return }
            bgGen += 1
            bgPendingApply = apply
            bgPendingColor = color
            bgClosing = true
        }
        @Published var showAttachChoice = false
        /// 音乐卡「编辑」即时动作（Web 口径：输 URL 重
        /// 解析，无持续编辑态）：EditorView 层 alert 承载。
        @Published var musicEditBlockId: String?
        @Published var musicURLDraft = ""
        @Published var titleDraft = ""
        @Published var linkError = false
        var viewW: CGFloat = 0
        var viewH: CGFloat = 0
        /// 满屏高（键盘收缩前）：viewH 是键盘
        /// 收缩后编辑区高，弹窗限高/横屏判定认
        /// 本量，防输入态 viewH<500 误判横屏
        /// （fix_ios_editor_popup_kb）。
        var fullViewH: CGFloat {
            viewH + (kbVisible ? kbHeight : 0)
        }
        /// 标题编辑会话起点快照（Esc 还原源）。
        @Published var titleBase = ""
        @Published var shareURL: URL?
        /// HTML 分享自备预览（任务25）：与 shareURL
        /// 同批置位、分享面关闭清零。
        var sharePreviewTitle: String?
        var sharePreviewImage: UIImage?
        /// 分享内容卡通道（2026-12-26）：标题+
        /// 预填文案+排版卡图（图片卡+文本双载，
        /// 卡图 nil 回落纯文本），与文件 shareURL
        /// 并列可选，分享面关闭清零。
        @Published var shareCardTitle: String?
        var shareCardText: String?
        var shareCardImage: UIImage?
        @Published var linkDraft = ""
        @Published var backlinks: [MemoItem] = []
        @Published var showAvatarChoice = false
        @Published var showAvatarPicker = false
        /// 宽屏判定（Web 媒体查询口径）：(宽≥768 且 高≥600)
        /// 或 宽≥1100。由 EditorView 的 GeometryReader 喂入。
        @Published var wide = false
        /// 本次 wide 翻转是否动画（syncWide 单
        /// 点写）：同尺寸手动开/关双栏动画插
        /// 值；旋转/窗宽变化驱动的翻转不动画
        /// ——系统旋转已是过渡，再叠 0.3s 淡
        /// 入呈半黑过渡、布局迟落（2026-12-28
        /// 真机）。正文/页眉动画认本账。
        @Published var wideSwitchAnimated = false
        /// 菜单面板整树已建（0.9.48 惰性构建）：隐藏
        /// 态不再每轮 body 重构整树（S2），转场落定
        /// 后预建或首次打开时即时建（见 EditorView）。
        @Published var menuBuilt = false
        /// 键盘底距（220 单源派生）：内容底
        /// padding 避让量恒认键盘事实——可见期
        /// = 键盘帧高、收起恒 0，不再独立存储
        /// （双写残留根治见 noteKbFrame）。消费
        /// 面经 kbHeight/kbVisible 发布同拍重构。
        var kbPad: CGFloat {
            kbVisible ? kbHeight : 0
        }
        /// 斜杠/链接面板内容实测高（面板内 VStack
        /// onGeometryChange 回写，任务22 改内容高口
        /// 径与 menuPanelH 同机制）：帧高 = min(内
        /// 容高， cap)，纵向锚按帧高定顶边；0 = 尚
        /// 未量得，首帧走构成估高。
        @Published var slashPanelH: CGFloat = 0
        /// 原子/链接面板内容实测高（线H 2026-12-15
        /// 按钮溢出根治）：三面板高度账分离——旧
        /// 形态共用 slashPanelH，前一面板（斜杠列
        /// 表/标记面板）陈旧值定新面板帧高，内容
        /// 高于帧高时按钮行溢出底缘。各面板只回
        /// 写自有账，0 = 未量得走构成估高。
        @Published var atomPanelH: CGFloat = 0
        @Published var linkPanelH: CGFloat = 0
        /// 斜杠面板限高（cap）回写（U2 P3 扩展）：
        /// slashLayer 以与渲染同一 maxH 公式在既有
        /// onGeometryChange 量测点同点回写，供
        /// slash_panel 探针三值对读（contentH/
        /// renderedH = slashPanelH 实测回写、cap =
        /// 本值）；探针侧不重算公式，防双轨漂移。
        @Published var slashPanelMaxH: CGFloat = 0
        /// ••• 菜单内容实测高（面板内 VStack 的
        /// onGeometryChange 回写）：面板高 = 内容高
        /// （上限沿旧 cap）——旧实现 ScrollView 在
        /// ZStack 里被同级 Color.clear 撑到 cap、
        /// 内容悬空（截图四，fix_lift_spacing.md）；
        /// 0 = 尚未量得，首帧走构成估高。
        @Published var menuPanelH: CGFloat = 0
        /// 背景底表实测内容高（与 menuPanelH 同机制，
        /// impl_dt_layout_resilience）：0 = 未量得，
        /// 首帧走构成估高；帧高 = min(实测， 视口 − 28），
        /// 超出内滚——矮高 × 大字号组合下底表不再顶出屏外。
        @Published var bgSheetH: CGFloat = 0
        /// 背景底表呈报分支量测通道（fix_bg_sheet_
        /// remove_stale_r2）：BgSheetView 落定点回写
        /// 所呈分支（image/add），非 Published 同
        /// 纪律；自检面据此判派生是否同拍呈现。
        var bgSheetPresentedBranch: String = ""
        var bgSheetColumns: Int = 0
        /// 底表色点/移除钮窗帧量测通道（bg-color-
        /// hold 景真点落点，非 Published 同纪律）。
        var bgDotFrames: [CGRect] = []
        var bgRemoveFrame: CGRect? = nil
        var deviceSafeBottom: CGFloat = 0
        /// 导出面板实测内容高（同 bgSheetH 机制）：
        /// 帧高 = min(实测, 视口 − 67)，超高内滚。
        @Published var exportPanelH: CGFloat = 0
        /// 单文件 MD 体积引导（线 AO）：面板呈现时经 core 估算单源判定。
        @Published var exportMdRecommendBundle = false
        @Published var exportSheetKind = 0 // 导出子面板（线 AS）：0 无、1 MD、2 HTML；形态默认随引导
        @Published var exportMdFormBundle = false
        @Published var exportMdFormUser = false
        @Published var exportOptsStamp = 0
        @Published var exportSheetH: CGFloat = 0 // 子面板内容高（线 BA 贴合 detent）
        /// ••• 菜单面板帧（window 坐标，GeometryReader 回写量测通道）：自检 menuPanel 面 frame 来源（U1）。
        var menuPanelFrame: CGRect? = nil
        /// ••• 钮帧（window 坐标，钮面 Geometry-
        /// Reader 回写，非 @Published 量测通道）：
        /// 自检驱动 editor.moreBtn 面的 frame
        /// 来源——真点坐标认实测帧，不认安全区
        /// 估式（Duo 双屏窗 safeAreaInsets 与
        /// 布局安全区脱钩，估式落空实证 CI
        /// 50030099753）。
        var moreBtnFrame: CGRect? = nil
        /// ••• 钮帧（编辑 ZStack 命名坐标系，
        /// 面板锚单源）：与面板同树同原点，整
        /// 页原点位移时钮与面板同移、间隙恒
        /// 6；旧锚认 window 帧减根探针 insets，
        /// 跨托管树替代原点，整页上移被计两
        /// 次（2026-12-27 真机菜单多移定因）。
        var moreBtnLocalFrame: CGRect? = nil
        /// 菜单背景行/导出返回钮帧（window 坐标，
        /// GeometryReader 回写量测通道）：自检真
        /// 点认实测帧不认面板推算（动画期陈旧
        /// 落错行实证 CI 50037584257/50043618063）。
        var bgRowFrame: CGRect? = nil
        var exportBackFrame: CGRect? = nil
        /// 返回钮帧量测通道（线 S）：采样认实测帧不认布局常数。
        var backBtnFrame: CGRect? = nil
    }
}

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
        /// 量测类消费（safeBottom/CREATE 计
        /// 时）不共此病：其数值本身即语义、静息
        /// 34 正是口径。键盘可见性是事实、不是量
        /// 测——只许由平台通知喂入，不许再从任何
        /// 几何量派生（防回潮，F29-2 锁）。
        @Published var kbVisible = false
        /// 键盘真高（同一通知单点喂入：帧转换
        /// 后与窗的重叠高、隐藏归 0，认
        /// KeyboardFrameFact 不认帧高本身）——悬浮
        /// 判别/查找栏底距单源（286 胶囊停靠认
        /// 系统安全区 inset，本量只认平台给的
        /// 键盘帧、不从任何几何量派生）。
        @Published var kbHeight: CGFloat = 0
        /// 键盘顶窗位（同一通知帧 minY 单点喂入）：
        /// reveal 判别行与 kb 景量测真值。
        var kbTopWinY: CGFloat = 0
        /// 键盘动画时长（通知自带、非 Published）：
        /// reveal 落定复检拍距认此值。缺省
        /// 0.25 = 系统键盘常用档。
        var kbAnimDuration: Double = 0.25
        /// 各滚动面 UIScrollView 弱注册（内容探针
        /// 沿 superview 链认领回写、非 Published）：
        /// revealCaret 预言落点直写执行面
        /// （304 整替，预言与落点同账）。
        final class WeakScrollBox {
            weak var sv: UIScrollView?
        }
        var scrollViewByKey: [String: WeakScrollBox] = [:]
        /// 滚动面 scrollTo 物化通道（287 W13
        /// Lazy 窗口化）：各面 ScrollViewReader
        /// 代理注册（行键 → scrollTo 顶锚），滚
        /// 动恢复锚行未物化时先物化再实测落位；
        /// 面卸载后闭包随注册表覆写、不弱引用
        /// 代理本体（代理为值类型句柄）。
        var scrollToUnitByKey:
            [String: (String) -> Void] = [:]
        /// 用户手动滚动裁决账（按滚动面分键，2026-12-28 双栏审计：全局单账滚另一栏挡本栏跟随/作废目标、单槽重试切栏丢链，整组账面逐面分键）：最近手动滚动时刻
        /// 与当时键盘是否在位；跟随动画窗内几何
        /// 变化不记手动（followScrollUntil）。
        var userScrollAtByKey: [String: TimeInterval] = [:]
        var kbVisibleAtUserScrollByKey: [String: Bool] = [:]
        /// 避让差额认 SwiftUI contentMargins
        /// 声明账（304 整替），无命令式 inset
        /// 账面状态；差额派生认 EditorView
        /// revealMarginTop/Bottom 单源。
        var followScrollUntilByKey: [String: TimeInterval] = [:]
        /// 揭示合并账（按面，2026-12-31 三条
        /// 根治①③）：caret/kb/settle 三路触
        /// 发同入一账，下一 runloop 以最新几
        /// 何裁决一次——同拍多触发只发一次滚
        /// 动，折行拍布局落定后才裁决（内容
        /// 高/contentSize 终值），不再先按旧
        /// 几何推、settle 再补推。reason 合
        /// 并认 caret 优先（手动守卫两路同界
        /// 后仅 diag 分账）；gen 作废尾随排程。
        var revealPendingByKey:
            [String: (scope: Range<Int>?,
                      keyboard: Bool)] = [:]
        var revealGenByKey: [String: Int] = [:]
        /// 揭示落账门 defer 计数（按面）：
        /// 键盘避让 adj 未落账整拍 defer 到
        /// kb 拍终裁，有界重试防 adj 永不达
        /// 阈值时揭示饿死，超限认现账裁决。
        var revealDeferByKey: [String: Int] = [:]
        /// 揭示飞行账（按面）：系统动画在飞
        /// 时的预言落点/方向/截止。飞行中决
        /// 策认预言落点为虚拟 offset 裁决：
        /// 落点已覆盖 target 抑制重发；同向
        /// 延伸≥半行（真折行）才改向续推；
        /// 反向/微差排尾随一拍落定后重裁，
        /// 不中途重启反向动画。手动拖拽清账。
        var revealFlightByKey:
            [String: (predicted: CGFloat,
                      dir: CGFloat,
                      until: TimeInterval,
                      at: TimeInterval,
                      lastOffset: CGFloat)] = [:]
        /// reveal 预言 offset 账（按面分键，
        /// 2026-12-29 290 横屏崩落分责）：本
        /// 线预言落点直写后 offset 应落点+
        /// 时刻+当拍 contentH/adj 真值；下拍
        /// 实测偏离且非用户手势即外部写者
        /// 改写，决策行以 adj/contentH 增量
        /// 分责（inset 账变动/内容增高锚定/
        /// 外部 offset 写者）。
        var revealExpectByKey:
            [String: (offset: CGFloat,
                      at: TimeInterval,
                      contentH: CGFloat,
                      adjTop: CGFloat,
                      adjBottom: CGFloat)] = [:]
        /// offset 同拍恢复守卫（310 复活
        /// 219/232，286 整替误删、309 锚行
        /// 整删后回归）：预言账即 offset 单
        /// 真源目标值，KVO 在外部写者写拍内
        /// 同拍恢复、渲染前收敛，崩落帧不呈
        /// 现（308 真机每折行崩落约 tv 整高
        /// 再长距离飞回即推拉）。219 明文否
        /// 决 scrollPosition 身份锚（锚行不
        /// 变时语义位置仍双写、用户滚动回写
        /// 身份抢跟随），310 锚行禁令恢复
        /// （锁 [481]/[487]）。判据单点
        /// offsetResetVerdict，带 241
        /// 3c60c884 整替三件（232 预写形态
        /// 实证本身是震荡写者：观测账预写目
        /// 标与 reveal 动画中间帧互打、240
        /// 段 34 次 jump/reset）：①合法域钳
        /// 制恒优先——现 offset 越合法域即
        /// 钳回，kb 在位与否/有无预言账同界
        /// （收键盘避让撤除后越界整屏空白，
        /// 手势期除外认用户）；②自身动画窗
        /// 内不恢复目标——中间帧落差逾 120
        /// 认 transient-hold 等落定，飞行
        /// 窗后一拍复检再裁决，窗内大跌同
        /// hold 不 snap；③观测账只认实测
        /// offset，恢复写不预写观测账。目标
        /// 恢复认键盘在位、无手势、未在预言
        /// 后手动滚开、落差逾 120（重置签
        /// 名行为常数）。恢复写触发的二次
        /// KVO 因已达目标自停。手动接管清预
        /// 言账（noteUserScrollGesture 同
        /// 点）、键盘收起清账防陈旧目标跨会
        /// 话抢回（合法域钳制不依赖预言账）。
        var offsetObservedByKey:
            [String: CGFloat] = [:]
        private var offsetObs:
            [String: NSKeyValueObservation] = [:]
        private var offsetObsSvByKey:
            [String: WeakScrollBox] = [:]
        private var offsetRecheckByKey:
            [String: Bool] = [:]
        /// 313 卡死熔断账：守卫写时刻窗（按面）。
        /// 斜杠插入卡片结构变更后预言账未失效，
        /// 系统布局恢复与守卫 restore 互打 1 秒
        /// 30 次占主线程卡死；短窗写频超阈即
        /// 熔断转 hold 并清预言账，组字折行恢复
        /// 间隔约 2.8 秒不触熔断。
        private var offsetWriteTimesByKey:
            [String: [TimeInterval]] = [:]
        static func offsetResetVerdict(
            now: CGFloat, target: CGFloat?,
            kbVisible: Bool, gesture: Bool,
            animating: Bool,
            userScrolledAfterExpect: Bool,
            minY: CGFloat, maxY: CGFloat,
            contentDelta: CGFloat = 0,
            recentWrites: Int = 0
        ) -> String {
            let legal = min(max(now, minY), maxY)
            let clampedTarget = target.map {
                min(max($0, minY), maxY)
            }
            let gap = (clampedTarget ?? now) - now
            if gesture {
                return abs(legal - now) > 0.5
                    || gap > 120
                    ? "hold-gesture" : "none"
            }
            // 241①合法域钳制恒优先：kb/动画/
            // 预言账无关（手势除外，见上）。
            if abs(legal - now) > 0.5 {
                return "clamp-legal"
            }
            // 241②自身动画窗内不恢复目标。
            if animating {
                return gap > 120
                    ? "hold-flight" : "none"
            }
            if !kbVisible {
                return gap > 120 ? "hold-kb" : "none"
            }
            if userScrolledAfterExpect {
                return gap > 120
                    ? "hold-user" : "none"
            }
            guard gap > 120 else { return "none" }
            // 313 结构变更：contentH 与预言账
            // 差超重置签名阈即账已失效（卡片插
            // 入/删块），不 restore 旧目标。
            if abs(contentDelta) > 120 {
                return "hold-structure"
            }
            // 313 熔断：1 秒窗内守卫已写 ≥3
            // 次仍崩落即恢复环，转 hold 清账。
            if recentWrites >= 3 {
                return "hold-circuit"
            }
            return "restore"
        }
        func observeScrollOffset(
            _ surface: String, _ sv: UIScrollView) {
            if offsetObsSvByKey[surface]?.sv === sv,
               offsetObs[surface] != nil { return }
            let box = WeakScrollBox()
            box.sv = sv
            offsetObsSvByKey[surface] = box
            offsetObservedByKey[surface] =
                sv.contentOffset.y
            offsetObs[surface] = sv.observe(
                \.contentOffset, options: [.new]
            ) { [weak self] _, _ in
                self?.restoreOffsetIfReset(
                    surface, via: "kvo")
            }
        }
        @discardableResult
        func restoreOffsetIfReset(
            _ surface: String, via: String) -> Bool {
            guard let sv =
                    scrollViewByKey[surface]?.sv,
                  sv.window != nil
            else { return false }
            let exp = revealExpectByKey[surface]
            let now = sv.contentOffset.y
            let prev = offsetObservedByKey[surface]
            // 241③观测账只认实测 offset。
            offsetObservedByKey[surface] = now
            let adj = sv.adjustedContentInset
            let minY = -adj.top
            let maxY = max(minY,
                sv.contentSize.height + adj.bottom
                    - sv.bounds.height)
            let legal = min(max(now, minY), maxY)
            let clamped = exp.map {
                min(max($0.offset, minY), maxY)
            } ?? legal
            let gesture = sv.isDragging
                || sv.isTracking || sv.isDecelerating
            let userAfter = exp.map {
                (userScrollAtByKey[surface] ?? 0)
                    > $0.at
            } ?? false
            let animating =
                CFAbsoluteTimeGetCurrent()
                    <= (followScrollUntilByKey[surface]
                        ?? 0)
            let nowT = CFAbsoluteTimeGetCurrent()
            let recentWrites = (offsetWriteTimesByKey[
                surface] ?? []).filter {
                nowT - $0 < 1.0
            }.count
            let contentDelta = exp.map {
                sv.contentSize.height - $0.contentH
            } ?? 0
            let verdict = Self.offsetResetVerdict(
                now: now, target: exp?.offset,
                kbVisible: kbVisible,
                gesture: gesture,
                animating: animating,
                userScrolledAfterExpect: userAfter,
                minY: minY, maxY: maxY,
                contentDelta: contentDelta,
                recentWrites: recentWrites)
            if verdict == "none" { return false }
            if verdict != "restore",
               verdict != "clamp-legal" {
                if verdict == "hold-user"
                    || verdict == "hold-structure"
                    || verdict == "hold-circuit" {
                    revealExpectByKey[surface] = nil
                    revealFlightByKey[surface] = nil
                }
                if verdict == "hold-flight",
                   offsetRecheckByKey[surface]
                       != true {
                    offsetRecheckByKey[surface] = true
                    let wait = max(0.02,
                        (followScrollUntilByKey[surface]
                            ?? 0)
                            - CFAbsoluteTimeGetCurrent()
                            + 0.05)
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + wait
                    ) { [weak self] in
                        self?.offsetRecheckByKey[
                            surface] = nil
                        self?.restoreOffsetIfReset(
                            surface,
                            via: "flight-recheck")
                    }
                }
                DiagLog.shared.logOnce(
                    "caret-transient-hold-\(surface)"
                        + "-\(verdict)"
                        + "-\(Int(clamped))",
                    .info,
                    "EDIT caret transient-hold "
                    + "surface=\(surface) via=\(via) "
                    + "reason=\(verdict) "
                    + "offset=\(Int(now)) "
                    + "target=\(Int(clamped)) "
                    + "prev=\(Int(prev ?? -1)) "
                    + "kb=\(kbVisible ? 1 : 0) "
                    + "contentDelta="
                    + "\(Int(contentDelta)) "
                    + "recentWrites=\(recentWrites) "
                    + "src=editor-caret")
                return false
            }
            let writeY = verdict == "clamp-legal"
                ? legal : clamped
            // 241③恢复写不预写观测账：二次
            // KVO 以实测 offset 入账。
            offsetWriteTimesByKey[surface] =
                ((offsetWriteTimesByKey[surface]
                  ?? []).filter {
                    nowT - $0 < 1.0
                } + [nowT])
            sv.contentOffset = CGPoint(
                x: sv.contentOffset.x, y: writeY)
            DiagLog.shared.logOnce(
                "caret-offset-reset-\(surface)"
                    + "-\(verdict)"
                    + "-\(Int(now))-\(Int(writeY))",
                .info,
                "EDIT caret offset-reset "
                + "surface=\(surface) via=\(via) "
                + "reason=\(verdict) "
                + "offsetBefore=\(Int(now)) "
                + "target=\(Int(writeY)) "
                + "prev=\(Int(prev ?? -1)) "
                + "contentH="
                + "\(Int(sv.contentSize.height)) "
                + "expectContentH="
                + "\(Int(exp?.contentH ?? -1)) "
                + "insetTop=\(Int(adj.top)) "
                + "insetBottom=\(Int(adj.bottom)) "
                + "boundsH=\(Int(sv.bounds.height)) "
                + "src=editor-caret")
            return true
        }
        private var kbTokens: [NSObjectProtocol] = []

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
            let fact = KeyboardFrameFact.from(n)
            let visible = src != "hide"
                && (fact?.overlap ?? 0) > 1
            kbTopWinY = visible
                ? (fact?.top ?? 0) : 0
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
                // 键盘收起清预言/飞行账（310
                // 守卫）：陈旧目标不跨会话抢回，
                // 下次升起 kb 路揭示重登记。
                revealExpectByKey = [:]
                revealFlightByKey = [:]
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
        /// 满屏高：viewH 量测面忽略键盘安全区
        /// 恒满屏语义（286），本量即 viewH，
        /// 不再 +kbHeight 双计。
        var fullViewH: CGFloat { viewH }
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

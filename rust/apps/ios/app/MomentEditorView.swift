// 编辑器视图族（上帝文件拆分 B13 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。CardEditSheets + BlockRow +
// EditorView + EditorHeaderView（编辑页主视图面：块行/
// 页眉标题胶囊/落焦与拖拽呈现）整段迁出。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// 卡编辑态的选图/输链接面打包（图库加图多选、图库
/// 换图单选、音乐卡 URL 编辑）：独立 modifier 承载，
/// 避免 EditorView body 修饰链类型检查超时。

struct EditorView: View {
    @ObservedObject var editor: EditorModel
    var onOpenMemo: ((MemoItem) -> Void)? = nil
    /// 返回出口（0.9.50 呈现重构）：由转场宿主注入
    /// （pop 当前承载控制器）；页眉返回钮经
    /// EditorHeaderView.onBack 消费。旧形态靠环境
    /// dismiss 在 NavigationStack 内 pop，呈现改
    /// UIKit push 后改走此确定性出口。
    var onClose: (() -> Void)? = nil
    @StateObject var ui = EditorUI()
    /// 窗口化整关判别臂（294）：默认关=
    /// LazyVStack 现行逐字不变；开则单列/
    /// independent 回 VStack 全常驻判
    /// 287 churn 增量，flow 本就全常驻
    /// 不动。桥 toggle 置键、@AppStorage
    /// 观察使切臂整树重建。
    @AppStorage(ScrollLazyGate.offKey)
    var scrollLazyOff = false
    /// scrollPosition 落位正式接入
    /// （2026-12-30 裁定）：未置键默认
    /// 开，四面小容器挂系统落位+行栈
    /// scrollTargetLayout；桥 toggle
    /// 显式置 false 回退重试环落位。
    @AppStorage(ScrollPositionProtoGate.key)
    var scrollPositionProto = true
    /// 波0 单宿主判别原型双键：默认关=
    /// 现行多宿主逐字不变；proto 手动开，
    /// measure 与 scrollArmMeasure 同置
    /// 驱动 ABBA 自动翻 proto 键。
    @AppStorage(SingleHostGate.protoKey)
    var singleHostProto = false
    @AppStorage(SingleHostGate.measureKey)
    var singleHostMeasure = false
    /// 整替 A 线正式单宿主编辑面：默认关=
    /// 现行多宿主逐字不变；开则整篇/双栏
    /// 两宿主单 UITextView 自滚动编辑面，
    /// 编译回退整篇回现行（开关隔离可回退）。
    @AppStorage(SingleHostEditorGate.key)
    var singleHostEditor = false
    /// 单宿主异步编译缓存发布观察：编译就
    /// 绪 bump 版本驱动资格判翻面（body
    /// 内零同步编译）。
    @ObservedObject var singleHostCompileStore =
        SingleHostEditorCompile.Store.shared
    // 字体代次观察（fix_dynamic_type_follow）：系
    // 统类别变更时整树重演算，驱动 BlockTextView
    // 的 epoch 重刷与各 dynFont 量测重算——编辑器
    // 经 UIHostingController 承载，trait 转发不作
    // 唯一依赖，变更自 hub 的 UIKit 通知直达。
    @ObservedObject private var fontHub = FontHub.shared
    // 锁定会话观察：解锁/重锁/遮屏翻转驱动门
    // 与遮屏 overlay 重演算。
    @ObservedObject private var lockSession =
        NoteLockSession.shared
    /// 锁定门在位判据：锁定且未会话解锁 ⇒ 正文
    /// 子树不构建（零泄漏），只呈 NoteLockGate。
    private var lockGated: Bool {
        editor.locked
            && !lockSession.isUnlocked(editor.item.id)
    }
    // 语言观察（AUD-C-04）：编辑器整树（含斜杠面板）
    // 随 LangStore 变更重演算，与其余页面同口径。
    @EnvironmentObject private var langStore: LangStore
    /// 波0 三指系统投递原型：默认关=自研
    /// 单主；开=系统 .default+不绑自研两
    /// 引擎，观察翻转整树重建（.id）使旧
    /// 识别器退场、双投结构性不可能。
    @AppStorage(SystemUndoGestureGate.key)
    var systemUndoGestureProto = false
    /// 波0 组字零写档位观察（翻档重演算，
    /// 关档冻结高账首拍重播种清零）。
    @AppStorage(ComposeZeroWriteGate.key)
    var composeZeroWriteProto = 0
    /// D 线系统整替观察（翻转整树重建，
    /// 焦点区虚拟态/冻结账随旧树退场）。
    @AppStorage(SystemBehaviorGate.key)
    var systemBehaviorProto = false
    @Environment(\.dismiss) private var dismiss
    // 明暗入 RowSnap（287 W13）：外观翻转整树
    // 重演算、行快照 dark 差分驱动行壳重绘。
    @Environment(\.colorScheme) var colorScheme
    // M30：减弱动态效果时浮层进出场降级瞬时。
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    // 链接/草稿字段焦点态归 EditorUI 盒
    // （@State 宏插件缺失口径，线N收口）。
    // 字号走 ScaledMetric 相对缩放（基准与既有定值逐值一致）。
    @ScaledMetric(relativeTo: .caption2) var f10: CGFloat = 10
    @ScaledMetric(relativeTo: .caption) var f12: CGFloat = 12
    @ScaledMetric(relativeTo: .body) var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .title) var f28: CGFloat = 28
    @ScaledMetric(relativeTo: .title2) var f22: CGFloat = 22
    @ScaledMetric(relativeTo: .title3) var f19: CGFloat = 19
    // 字形封顶同源度量（impl_dt_layout_resilience）：
    // f20 供斜杠行/菜单行图标封顶（槽 24）、f17 供
    // 双栏行图标封顶（槽 24）、f34 为导出徽章盒
    // （随徽章字 caption2 同源缩放，默认档恒 34）；
    // 均默认档逐值不变。注：菜单/导出面板/双栏行
    // 实属 EditorView 作用域（DT 批 §6 归属口径）。
    @ScaledMetric(relativeTo: .title3) var f20: CGFloat = 20
    @ScaledMetric(relativeTo: .body) var f17: CGFloat = 17
    @ScaledMetric(relativeTo: .caption2) var f34: CGFloat = 34
    @ScaledMetric(relativeTo: .body) var f18: CGFloat = 18
    @ScaledMetric(relativeTo: .caption2) var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .caption2) var f9: CGFloat = 9
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .footnote) var f13: CGFloat = 13
    // bgSheet/导出面板/菜单行的 subheadline 语
    // 义点喂点（fix_dynamic_type_follow 补声明）。
    @ScaledMetric(relativeTo: .subheadline) var f15: CGFloat = 15
    // 大屏铬面缩放观察（DuoChrome 单点令牌）。
    @ObservedObject var duoChrome = DuoChrome.shared

    init(editor: EditorModel,
         onOpenMemo: ((MemoItem) -> Void)? = nil,
         onClose: (() -> Void)? = nil) {
        _editor = ObservedObject(wrappedValue: editor)
        self.onOpenMemo = onOpenMemo
        self.onClose = onClose
        // 首帧发布收敛（0.9.48，治 S2）：标题草稿与
        // 反向链接初值在 UI 状态对象诞生时种子化——
        // 旧实现等 EditorView.onAppear 后逐个回写
        // @Published，首帧平白多一轮全量 body。种子
        // 值与旧 onAppear 回写值同源同口径（标题直
        // 取、反链按标题查库），行为等价。
        let ui = EditorUI()
        ui.titleDraft = editor.title
        ui.backlinks = editor.library.backlinks(
            forTitle: editor.title,
            excludeId: editor.item.id)
        _ui = StateObject(wrappedValue: ui)
    }

    /// accessory 门面构造（G 线，置本体同文件使 private backing 合法）：共享
    /// editor/ui 真源，字号度量由 accessory 根视图 ScaledMetric 喂入同账。
    init(accessoryEditor editor: EditorModel, ui sharedUI: EditorUI, metrics: [CGFloat]?) {
        self.init(editor: editor)
        _ui = StateObject(wrappedValue: sharedUI)
        guard let m = metrics, m.count == 7 else { return }
        _f10 = ScaledMetric(wrappedValue: m[0], relativeTo: .caption2)
        _f11 = ScaledMetric(wrappedValue: m[1], relativeTo: .caption2)
        _f12 = ScaledMetric(wrappedValue: m[2], relativeTo: .caption)
        _f13 = ScaledMetric(wrappedValue: m[3], relativeTo: .footnote)
        _f14 = ScaledMetric(wrappedValue: m[4], relativeTo: .body)
        _f20 = ScaledMetric(wrappedValue: m[5], relativeTo: .title3)
        _f28 = ScaledMetric(wrappedValue: m[6], relativeTo: .title)
    }

    // EditorUI 状态类已按功能迁 MomentEditorUI.swift
    // （SZ216 拆分，extension EditorView 嵌套类不变）。

    /// 锁定门验证单点（自动/手动同路）：结果
    /// 分型落门面——取消静默、失败红字、无密
    /// 码常驻说明、成功清两态（toast+触感在
    /// 会话单点）。
    func performGateUnlock(src: String) {
        Task { @MainActor in
            let result = await lockSession.unlock(
                editor.item.id, src: src)
            switch result {
            case .success:
                ui.lockGateFailed = false
                ui.lockGateUnavailable = false
            case .failed:
                ui.lockGateFailed = true
            case .unavailable:
                ui.lockGateUnavailable = true
                ui.lockGateFailed = false
            case .cancelled, .busy:
                break
            case .stale:
                // 成功作废于切后台/离开（批一代
                // 次）：已回前台且门仍在位则复位
                // 自动标记、按落定节拍重排一次；
                // 仍在后台/遮屏期不排，回前台路
                // 径（遮屏淡完）自会触发。
                ui.lockAutoTried = false
                if !lockSession.privacyShield {
                    autoUnlockIfGated(
                        afterMs: NoteLockSession
                            .gateSettleDelayMs)
                }
            }
        }
    }
    /// 锁定门自动验证排程（批一节拍）：门在
    /// 位、本会话未自动试过才排；延迟到拍复
    /// 查门/遮屏/在飞——push 落定 +60ms（入
    /// 页路）或遮屏 120ms 淡完（回前台路）才
    /// 弹系统提示，转场/淡出与提示串行不同
    /// 拍。排程即置自动标记防双排；到拍遮屏
    /// 在位（又切走）复位标记待回前台路重排。
    /// 无密码时不弹提示、只呈常驻说明+去设
    /// 置。
    func autoUnlockIfGated(afterMs: Int) {
        guard lockGated, !ui.lockAutoTried
        else { return }
        ui.lockAutoTried = true
        ui.lockGateUnavailable =
            !lockSession.canAuthenticate()
        guard !ui.lockGateUnavailable else { return }
        ui.lockAutoSeq += 1
        let seq = ui.lockAutoSeq
        DispatchQueue.main.asyncAfter(
            deadline: .now()
                + .milliseconds(afterMs)) {
            guard ui.lockAutoSeq == seq,
                  lockGated else { return }
            if lockSession.privacyShield {
                ui.lockAutoTried = false
                return
            }
            guard !lockSession.authInFlight
            else { return }
            performGateUnlock(src: "editor-gate-auto")
        }
    }

    // 编辑页口径（Web .detail/.editor-fab/.editor-title-dock）：
    // 悬浮玻璃圆钮（左返回/右更多，46px，top=安全区+7）+
    // 居中标题坞（72 头像圆 + 66 高标题胶囊，标题 14/600
    // 居中、副行 10px 日期·字数）；正文上距 155 口径。
    /// 锁定门分流（正文体 editorBody 独立计算
    /// 属性承载：门条件不与正文长修饰链同表达式
    /// 推断，防类型推断量级膨胀）。
    var body: some View {
        // 锁定动线动画（过渡批二，easeOut 统
        // 一）：揭示门退场与正文入场同 220ms、
        // 同 offset 6（门上移退、正文上移入，
        // 一拍交叉）；立即锁定正文/门交叉
        // 160ms（菜单关毕才翻、门随之全亮）；
        // 减动效全覆盖（批三）：门/正文三支
        // 降 120ms 纯淡零位移。过渡自带动画
        // 值，方向由 insertion/removal 分义，
        // 不靠外层 animation 猜向。
        ZStack {
            if lockGated {
                NoteLockGateView(
                    title: editor.title,
                    failed: ui.lockGateFailed,
                    unavailable:
                        ui.lockGateUnavailable,
                    onUnlock: {
                        performGateUnlock(
                            src: "editor-gate")
                    },
                    onBack: { onClose?() ?? dismiss() })
                // 进入不叠淡入（进入闪根治）：push
                // 系统转场是唯一动画，门面首帧完整
                // 随页滑入。唯立即锁定（菜单关毕
                // 翻重锁、lockGateCrossfade 置位）
                // 门插入认 160ms 淡入与正文 removal
                // 交叉，菜单已关毕、门随交叉全亮。
                // 揭示 removal 与正文 insertion 同
                // 220ms easeOut offset 6。
                .transition(.asymmetric(
                    insertion: ui.lockGateCrossfade
                        ? AnyTransition.opacity
                            .animation(.easeOut(
                                duration: reduceMotion
                                    ? 0.12 : 0.16))
                        : .identity,
                    removal: (reduceMotion
                        ? AnyTransition.opacity
                        : AnyTransition.opacity
                            .combined(with:
                                .offset(y: -6)))
                        .animation(.easeOut(
                            duration: reduceMotion
                                ? 0.12 : 0.22))))
            } else {
                editorBody
                .transition(.asymmetric(
                    insertion: (reduceMotion
                        ? AnyTransition.opacity
                        : AnyTransition.opacity
                            .combined(with:
                                .offset(y: 6)))
                        .animation(.easeOut(
                            duration: reduceMotion
                                ? 0.12 : 0.22)),
                    removal: .opacity.animation(
                        .easeOut(
                            duration: reduceMotion
                                ? 0.12 : 0.16))))
            }
        }
        // 原型翻转整树重建：旧三指识别器随
        // 旧滚动视图退场，组字冻结账重播种。
        .id("proto-\(systemUndoGestureProto ? 1 : 0)"
            + "-\(composeZeroWriteProto)"
            + "-\(systemBehaviorProto ? 1 : 0)")
        // 自动验证等 push 落定（批一）：onAppear
        // 在转场窗内不即弹——已落定呈现（图片
        // 页返回/关联替换后）settleTick>0 按
        // +60ms 排，未落定等下方 settleTick 落
        // 定拍同排，push 与系统提示串行。
        .onAppear {
            if editor.settleTick > 0 {
                autoUnlockIfGated(
                    afterMs: NoteLockSession
                        .gateSettleDelayMs)
            }
        }
        .onChange(of: editor.settleTick) { _ in
            autoUnlockIfGated(
                afterMs: NoteLockSession
                    .gateSettleDelayMs)
        }
        .onChange(of: lockSession.privacyShield) {
            shield in
            guard !shield else { return }
            // 回前台：仅切后台重锁过才复位自动
            // 标记并自动验证一次（Face ID 提示
            // 的 inactive 回 active 不复位，取消
            // 后不循环弹）；无密码态同拍刷新，
            // 自设置返回设好密码即可手动/自动
            // 验。验证挂遮屏淡完拍（批一单时
            // 钟：120ms 淡完再触发，不与淡出同
            // 拍）。
            if lockSession
                .consumeBackgroundAutoVerify() {
                ui.lockAutoTried = false
            }
            if lockGated {
                ui.lockGateUnavailable =
                    !lockSession.canAuthenticate()
            }
            autoUnlockIfGated(
                afterMs: Int(NoteLockSession
                    .shieldFadeDuration * 1000))
        }
        // 离开重锁不在此（批一）：onDisappear
        // 图片页压栈同触发、看图返回会被迫重
        // 验——重锁挂宿主 endSession 真正离开
        // （pop 到根/替换，图片页压栈不达），
        // 门面/正文两路入图节拍统一。
    }

    /// 正文尾修饰链独立成段（动画/对话框/
    /// sheet 族）：与 editorChain 分表达式推断，
    /// 防整链类型检查超时（同卡片浮层先例）。
    var editorBody: some View {
        editorChain
        .animation(.easeOut(duration: 0.18),
                   value: editor.slashBlockId ?? "")
        .confirmationDialog(Lang.t("editor.avatar_title"),
            isPresented: Binding(
                get: { ui.showAvatarChoice },
                set: { ui.showAvatarChoice = $0 }),
            titleVisibility: .visible) {
            Button(Lang.t("editor.avatar_change")) { ui.showAvatarPicker = true }
            Button(Lang.t("editor.avatar_reset"), role: .destructive) {
                editor.library.setAvatar(
                    for: editor.item.id, dataURL: nil)
            }
            Button(Lang.t("action.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: Binding(
            get: { ui.showAvatarPicker }, set: { ui.showAvatarPicker = $0 })) {
            PhotoPicker { data, _ in
                // 统一转 JPEG data URL 存 avatars 通道。
                if let img = UIImage(data: data),
                   let jpg = img.jpegData(
                    compressionQuality: 0.85) {
                    editor.library.setAvatar(
                        for: editor.item.id,
                        dataURL: "data:image/jpeg;base64,"
                            + jpg.base64EncodedString())
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { ui.showBgImagePicker },
            set: { ui.showBgImagePicker = $0 })) {
            PhotoPicker { data, pname in
                guard let fid = editor.library
                    .storeAttachment(
                        data, name: pname)
                else {
                    DiagLog.shared.log(.error,
                        "背景图未生效（附件入店失败）")
                    return
                }
                editor.setBgImage(fid)
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { ui.showPhotoPicker },
            set: { ui.showPhotoPicker = $0 })) {
            PhotoPicker(
                onPick: { data, pname in
                    guard let fid = editor.library
                        .storeAttachment(
                            data, name: pname)
                    else {
                        DiagLog.shared.log(.error,
                            "选图未成块（附件入店失败）")
                        return
                    }
                    editor.addImageBlock(fileId: fid)
                },
                allowVideo: true,
                onPickVideo: { url, _ in
                    // 选片路视频：占位先行+异步入店，
                    // 不再主线程整读冻结页面。
                    editor.startAttachImport(urls: [url])
                })
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { editor.showReplacePicker }, set: { editor.showReplacePicker = $0 })) {
            PhotoPicker { data, pname in
                guard let fid = editor.library
                    .storeAttachment(data, name: pname)
                else {
                    DiagLog.shared.log(.error,
                        "换图未生效（附件入店失败）")
                    return
                }
                editor.replaceImage(fileId: fid)
            }
            .ignoresSafeArea()
        }
        // B-06（m-05）：系统 sheet 唤起前清斜杠会
        // 话（Web 同口径 closeMenu）
        // 关闭后焦点回文本视图重跑 updateSlash，
        // 陈旧会话令面板在选图返回后复现（幽灵面
        // 板）。三 sheet 呈现真值任一转真即清面板
        // 态；token 文本不动（closeMenu 只关菜单
        // 同界），linkForm 会话独立、不在此列。
        .onChange(of: ui.showPhotoPicker) { v in
            if v {
                editor.invalidateSlashSession(
                    reason: "sheet")
            }
        }
        .onChange(of: ui.showFilePicker) { v in
            if v {
                editor.invalidateSlashSession(
                    reason: "sheet")
            }
        }
        .onChange(of: editor.showReplacePicker) { v in
            if v {
                editor.invalidateSlashSession(
                    reason: "sheet")
            }
        }
        .modifier(CardEditSheets(editor: editor, ui: ui))
        .sheet(isPresented: Binding(
            get: { ui.shareURL != nil },
            set: { if !$0 {
                ui.shareURL = nil
                ui.sharePreviewTitle = nil
                ui.sharePreviewImage = nil
            } })) {
            if let url = ui.shareURL {
                ShareSheet(
                    url: url,
                    previewTitle: ui.sharePreviewTitle,
                    previewImage: ui.sharePreviewImage)
            }
        }
        .sheet(isPresented: Binding(
            get: { ui.shareCardTitle != nil },
            set: { if !$0 {
                ui.shareCardTitle = nil
                ui.shareCardText = nil
                ui.shareCardImage = nil
            } })) {
            if let title = ui.shareCardTitle,
               let text = ui.shareCardText {
                ShareCardSheet(
                    title: title, text: text,
                    image: ui.shareCardImage)
            }
        }
        .confirmationDialog(Lang.t("menu.attach"),
            isPresented: Binding(
                get: { ui.showAttachChoice },
                set: { ui.showAttachChoice = $0 }),
            titleVisibility: .visible) {
            Button(Lang.t("attach.pick_media")) { ui.showPhotoPicker = true }
            Button(Lang.t("attach.pick_file")) {
                // dialog 退场完成后再呈现，杜绝竞态吞点按。
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.4) {
                    ui.showFilePicker = true
                }
            }
            Button(Lang.t("action.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: Binding(
            get: { ui.showFilePicker },
            set: { ui.showFilePicker = $0 })) {
            DocumentPicker(types: [.item], multi: true) {
                urls in
                ui.showFilePicker = false
                editor.startAttachImport(urls: urls)
            }
            .ignoresSafeArea()
        }
    }

    var editorChain: some View {
        // CREATE 量测：body 轮数（S2），仅新建回合在位
        // 时计数，普通打开零开销（guard 即返回）。
        editor.noteBodyPass()
        return ZStack(alignment: .top) {
            // 286 整替：系统键盘安全区在位、内容
            // 可见带由系统 inset 派生；自研三账
            // （顶距回收/kbPad/followCaret）整删，
            // reveal 只认 scrollRectToVisible。
            // 287 W11 分账：safeAreaInset 只挂遮
            // 挡占位（mdBarInsetSpacer，胶囊高入
            // 底账），胶囊本体悬浮层认键盘帧停
            // 靠（mdBarLayer 下挂）——inset 内容
            // 横屏紧凑高落键盘后（286 真机双栏
            // 仅露淡影、12-11 首页胶囊同证）。
            contentArea
                .safeAreaInset(edge: .bottom,
                               spacing: 0) {
                    mdBarInsetSpacer
                }
                .onTapGesture {
                    // 卡编辑态点外退出（惰性区域路）：
                    // 本容器级 tap 只达行间空白/热区
                    // 等无自有手势的区域；行上点按由
                    // BlockRow 的 simultaneousGesture
                    // 汇聚 noteRowTap（fix_card_edit_
                    // chrome_lifecycle——旧形态只有
                    // 本路，子面手势/按钮/文本视图截
                    // 断后父级收不到、点其他块恒退出
                    // 不能）。两路同归 exitCardEdit
                    // 单点。
                    if editor.cardEditBlockId != nil {
                        editor.exitCardEdit(via: "tap")
                    }
                }
            EditorHeaderView(editor: editor, ui: ui,
                             scroll: editor.scrollState,
                             onBack: onClose)
            // 面板挂载认会话单谓词（线E F1）：
            // 链接表单同挂载，旧条件漏 linkForm
            // 致斜杠转链接面板永不呈现。
            if editor.panelSessionActive {
                slashLayer
            }
            // MD 胶囊悬浮层（287 W11）：整页一
            // 份挂 ZStack、认键盘帧停靠键盘上
            // 方，呈现谓词 mdBarPresented 单源
            // （面板/查找期让位、双栏左右焦点
            // 同账）；遮挡占位在 contentArea
            // safeAreaInset 同谓词占带。
            mdBarLayer
            findBar
            // 外接键盘 Cmd+F 开查找（轻量版）。
            Button("") { ui.showFind = true }
                .keyboardShortcut("f",
                                  modifiers: .command)
                .opacity(0)
                .accessibilityHidden(true)
            // 拾起浮层菜单（形态 U 全块型单层，拾
            // 起骑乘呈现，锚块面）。
            if editor.cardMenuBlockId != nil {
                cardMenuLayer
                    .transition(.scale(
                        scale: 0.92, anchor: .top)
                        .combined(with: .opacity))
            }
            // ••• 菜单进出场（M13）：右上锚点 scale 0.92 +
            // 上移 10 + 淡入，220ms 弹簧；常驻挂载、隐藏
            // 时禁命中（Web 关闭播满再卸载的等价处理）。
            // 0.9.48 惰性构建（治 S2）：整树（ScrollView +
            // 菜单项）在 ui.menuBuilt 前不构建——旧实现隐
            // 藏态仍每轮 body 全量重构。预建时点 = 转场
            // 落定事件（settleTick，偿还批一 A-7 改挂，
            // 见 onAppear/onChange），窗内抢先打开由
            // showMenu 的 onChange 兜底即时建（首开无进
            // 场动画、其后与旧口径一致）。
            if ui.menuBuilt {
                menuPanel
                    .opacity(ui.showMenu ? 1 : 0)
                    .scaleEffect(ui.showMenu ? 1 : 0.92,
                                 anchor: .topTrailing)
                    .offset(y: ui.showMenu ? 0 : -10)
                    .allowsHitTesting(ui.showMenu)
                    .animation(.spring(response: 0.22,
                                       dampingFraction: 0.82),
                               value: ui.showMenu)
            }
            // 背景色浮动底表（Web .sheet-wrap + .bg-sheet
            // 全形态）：悬浮卡（左右 14、底 = 安全区+14、
            // 全角 radius 28、上限 600 居中）+ 进出场
            // （opacity 200ms / 下移 20px + 250ms 弹簧
            // timingCurve(0.34,1.56,0.64,1)，出场 220ms
            // 后卸载且颜色在卸载时才生效）。不用系统
            // sheet（detent 几何两度翻车）、不用贴底全
            // 宽（那是上版自创形态、且丢了动画）。
            if ui.showBgSheet {
                GeometryReader { geo in
                    ZStack(alignment: .bottom) {
                        Color.clear
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                ui.beginBgClose(
                                    apply: false, color: nil)
                            }
                            // P-06：遮罩冗余关闭路隐藏。
                            .accessibilityHidden(true)
                        bgSheet
                            .frame(maxWidth: 600)
                            .padding(.horizontal, 14)
                            .padding(.bottom,
                                     geo.safeAreaInsets.bottom
                                        + 14)
                            .offset(y: ui.bgClosing ? 20 : 0)
                            .opacity(ui.bgClosing ? 0 : 1)
                            .animation(reduceMotion
                                           ? nil
                                           : .timingCurve(
                                               0.34, 1.56, 0.64, 1,
                                               duration: 0.25),
                                       value: ui.bgClosing)
                    }
                }
                .onAppear { ui.bgClosing = false }
            }
            // 一次性手势提示浮层（impl_image_
            // gesture_hint，审计 P-09）：ZStack
            // 尾子级、底部浮出不占位；呈现与只出
            // 一次的裁决在 GestureHintCenter 单
            // 点，本行只挂呈现面。
            GestureHintOverlay()
        }
        // 面板锚坐标单源：页眉钮与菜单面板同
        // 在本 ZStack，钮帧认本命名系、面板
        // pad 同系派生，整页原点位移不双计。
        .coordinateSpace(name: "editorChain")
        // 非活跃遮屏认根视图不透明专用面（锁定
        // 批一，MomentApp 挂载）：编辑页半透明
        // 斜纹层退役，全应用面同遮、零透字。
        // 自检驱动注册（U1）：••• 菜单面锚点挂编
        // 辑器根（编辑器在位期间恒在层级）——
        // open/close 与页眉钮 toggle 同写
        // ui.showMenu 一个状态位（显式两向版），
        // frame 读 menuPanelFrame 量测通道。
        .background(UITestAnchor(providesFrame: true) {
            UITestSurfaceEntry(
                id: "editor.menuPanel", kind: "panel",
                instance: "-",
                frameInWindow: { ui.menuPanelFrame },
                actions: [
                    "open": { _ in
                        ui.showMenu = true
                    },
                    "close": { _ in
                        ui.showMenu = false
                    },
                ],
                state: [
                    "open": {
                        ui.showMenu ? "true" : "false"
                    },
                    "renderedH": {
                        ui.menuPanelFrame.map {
                            "\($0.height)"
                        } ?? ""
                    },
                    "contentH": { "\(ui.menuPanelH)" },
                    "capped": {
                        ui.menuPanelH
                            > max(200, ui.fullViewH - 67)
                            ? "true" : "false"
                    },
                ])
        })
        // 自检驱动注册（fix_bg_sheet_remove_stale_
        // r2）：背景底表面挂编辑器根（恒在层级）——
        // open 与菜单背景行同两写（bgClosing 先置、
        // showBgSheet 后置），removeImage 与底表
        // 移除钮同调模型单点 setBgImage(nil)，close
        // 走 beginBgClose 不生效路；状态 presented-
        // Branch 读 BgSheetView 呈报通道（派生完成
        // 更新才推进），与 modelFid（模型现值）对
        // 读即分判「派生未达 / 呈现未随」。
        .background(UITestAnchor {
            UITestSurfaceEntry(
                id: "editor.bgSheet", kind: "panel",
                instance: "-",
                actions: [
                    "open": { _ in
                        ui.bgClosing = true
                        ui.showBgSheet = true
                    },
                    "close": { _ in
                        ui.beginBgClose(
                            apply: false, color: nil)
                    },
                    "removeImage": { _ in
                        editor.setBgImage(nil)
                    },
                ],
                state: [
                    "open": {
                        ui.showBgSheet ? "true" : "false"
                    },
                    "presentedBranch": {
                        ui.bgSheetPresentedBranch
                    },
                    "modelFid": {
                        editor.bgImageFileId ?? "-"
                    },
                    "columns": { "\(ui.bgSheetColumns)" },
                    "sheetH": { "\(ui.bgSheetH)" },
                    "viewH": { "\(ui.viewH)" },
                ])
        })
        // 自检驱动注册（U4a）：斜杠面板面挂编辑器
        // 根（恒在层级，面板未开时 open=false 可
        // 读）——状态直读 EditorModel 斜杠三位
        // （slashBlockId/slashQuery/slashSel），选
        // 中命令由 SlashCmds.rowCommands 单源派
        // 生；动作走 slashMoveSel/slashApply-
        // Selected 具名入口（与键盘导航/回车执行
        // 同体），close 为模型 close() 同写（直
        // 置 slashBlockId=nil）。
        .background(UITestAnchor(providesFrame: true) {
            UITestSurfaceEntry(
                id: "editor.slashPanel", kind: "panel",
                instance: "-",
                actions: [
                    "applySelected": { _ in
                        editor.slashApplySelected()
                    },
                    "moveSel": { d in
                        editor.slashMoveSel(
                            Int(d ?? 1))
                    },
                    "close": { _ in
                        editor.invalidateSlashSession(
                            reason: "driverClose")
                    },
                ],
                state: [
                    "open": {
                        editor.slashBlockId != nil
                            ? "true" : "false"
                    },
                    // 面板型单派生（线E F1）：链接
                    // 面板挂载判读认 kind=link。
                    "kind": { editor.panelKind },
                    "query": { editor.slashQuery },
                    "sel": { "\(editor.slashSel)" },
                    "count": {
                        "\(SlashCmds.rowCommands(editor.slashQuery).count)"
                    },
                    "selAct": {
                        let cmds = SlashCmds
                            .rowCommands(editor.slashQuery)
                        guard !cmds.isEmpty else {
                            return ""
                        }
                        let i = min(max(editor.slashSel, 0),
                                    cmds.count - 1)
                        return cmds[i].act
                    },
                    // U2 P3 扩展三值（EDT-36）：
                    // panelH = 内容高实测回写（任务
                    // 22 口径见探针注）、panelMaxH
                    // = cap 同点回写。
                    "panelH": { "\(ui.slashPanelH)" },
                    "panelMaxH": {
                        "\(ui.slashPanelMaxH)"
                    },
                ])
        })
        // 自检驱动注册（impl_image_gesture_hint）：
        // 一次性手势提示面——两持久旗与在位类直
        // 读 GestureHintCenter 单点；reset 为自
        // 检专用复位（清两旗 + 收在位 + 清节流
        // 账），供桥场景复跑「只出一次」全程判
        // 读。编辑器在位期间恒在层级（与菜单面
        // 同纪律），未出提示时三值恒可读。
        .background(UITestAnchor {
            UITestSurfaceEntry(
                id: "editor.gestureHint", kind: "hint",
                instance: "-",
                actions: [
                    "reset": { _ in
                        GestureHintCenter.shared
                            .resetForProbe()
                    },
                ],
                state: [
                    "imageShown": {
                        GestureHintCenter.hasShown(
                            .imageCard)
                            ? "true" : "false"
                    },
                    "avatarShown": {
                        GestureHintCenter.hasShown(
                            .avatar)
                            ? "true" : "false"
                    },
                    "active": {
                        GestureHintCenter.shared
                            .active?.rawValue ?? "none"
                    },
                ])
        })
        .onChange(of: ui.showMenu) { open in
            // 菜单惰性构建的抢先兜底：预建时点（转场
            // 落定）未到就打开，立即建整树。
            if open && !ui.menuBuilt { ui.menuBuilt = true }
            if open {
                // 锚位决策行（L1 编辑面）：钮同系
                // 帧/面板 pad/窗尺寸/双栏显隐同
                // 行，横屏布局异常一行分清锚账
                // 与尺寸账（src=editor-menu）。
                DiagLog.shared.log(.info,
                    "EDIT menu anchor btnMaxY="
                    + "\(Int(ui.moreBtnLocalFrame?.maxY ?? -1))"
                    + " pad=\(Int(menuPanelTopPad))"
                    + " win=\(Int(duoChrome.winSize.width))"
                    + "x\(Int(duoChrome.winSize.height))"
                    + " viewW=\(Int(ui.viewW))"
                    + " twoPane="
                    + "\(duoChrome.twoPaneVisibleNow(CGSize(width: ui.viewW, height: ui.viewH)) ? 1 : 0)"
                    + " form=\(duoChrome.homeForm.rawValue)"
                    + " src=editor-menu")
            }
        }
        .modifier(SurfaceKbDismiss(
            editor: editor, ui: ui))
        .onChange(of: editor.twoPaneIndependent) {
            _ in
            // 手机横屏手动开/关即时入/出双栏。
            syncWide(CGSize(width: ui.viewW,
                            height: ui.viewH))
        }
        .onChange(of: editor.settleTick) { _ in
            // 菜单预建的落定触发面（A-7）：转场落
            // 定后推迟一帧建整树（过渡批二：落定
            // 拍与揭示/转场同帧建树抢帧，下一
            // runloop 建不挡首帧），此后稳态打开
            // 带进出场动画；落定前打开由上方
            // showMenu 兜底即时建。
            DispatchQueue.main.async {
                if !ui.menuBuilt { ui.menuBuilt = true }
            }
        }
        // 底表关闭编排（线 N 暂存落盘+离场收口）：
        // 修饰器单点，见 MomentEditorBg。
        .modifier(BgCloseOrchestration(
            editor: editor, ui: ui))
        // viewH 满屏语义（286）：量测面忽略键盘
        // 安全区，键盘升起不翻转 syncWide 形态
        // 判定（内容面认系统安全区、量测面认满
        // 屏，两账分开）。
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    syncWide(geo.size)
                    ui.safeBottom =
                        geo.safeAreaInsets.bottom
                    if !ui.kbVisible {
                        ui.deviceSafeBottom =
                            ui.safeBottom
                    }
                }
                .onChange(of: geo.size) { newSize in
                    syncWide(newSize)
                }
                .onChange(of: geo.safeAreaInsets.bottom) {
                    sb in
                    // CREATE kb 打点：首次由 0 变非零
                    // ≈ 键盘开始呈现（落定近似）。
                    if ui.safeBottom == 0 && sb > 0 {
                        editor.noteCreateKb()
                    }
                    ui.safeBottom = sb
                    if !ui.kbVisible {
                        ui.deviceSafeBottom = sb
                    }
                    // 键盘可见边沿（完成胶囊触发源）
                    // 不在此发布：safeBottom 静息 = 设
                    // 备安全区（非 0），sb > 0 派生会
                    // 在首次升起后闩锁为真、胶囊永不
                    // 回缩（0.9.56 真机回归，定案
                    // fix_donecapsule_retract.md）；
                    // kbVisible 已移交 EditorUI 的键
                    // 盘通知单点喂入，本段只管量测类
                    // 两件（safeBottom/CREATE）；
                    // 几何路只记 safeBottom 量测。
                }
                .ignoresSafeArea(.keyboard,
                                 edges: .bottom)
        })
        .onAppear {
            Library.markScene(LaunchStep.sceneEditor)
            // 出现单点（线 CO）：打开留痕+活动捐
            // 赠+新建计时出现点归模型侧
            // noteEditorAppear，本页只留 UI 面。
            editor.noteEditorAppear()
            restoreScrollAnchorIfNeeded()
            // 标题草稿/反链初值已在 init 种子化
            // （0.9.48），此处不再回写 @Published 触
            // 发二次全量 body（治 S2）。
            // 菜单整树惰性预建：改挂转场落定事件
            // （editor.settleTick，宿主在转场落定单
            // 点发布）——已落定呈现（关联替换/
            // 解锁揭示挂载正文等）settleTick 已
            // >0、推迟一帧建（过渡批二：揭示
            // 220ms 首帧不与菜单整树构建同拍）；
            // 普通 push 由上方 onChange 在落定后
            // 一帧建。旧 onAppear + 0.6s 经验常数
            // 定时预建已删（补丁债偿还批一
            // A-7），稳态打开动画口径不变。
            if editor.settleTick > 0, !ui.menuBuilt {
                DispatchQueue.main.async {
                    if !ui.menuBuilt {
                        ui.menuBuilt = true
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        // 图片页呈现已移交转场宿主（0.9.50）：旧形态
        // 经本视图的 navigationDestination 挂在首页
        // NavigationStack 上；编辑器改由 UIKit push
        // 承载后无栈祖先可挂，改由宿主订阅
        // editor.imageTarget 直接 push 图片页承载控
        // 制器（置位 push/清空 pop/关闭反向清空，语
        // 义逐项等价，见 MomentEditorTransition）。
        .onChange(of: editor.linkFormBlockId) { id in
            if id != nil {
                ui.linkDraft = "https://"
                ui.linkError = false
            }
        }
        // 落位开关翻转全清：pending/武装/
        // 陈旧 id 不带入另一态抢滚。
        .onChange(of: scrollPositionProto) { _ in
            protoDisarmAll(reason: "toggle")
        }
        .onDisappear {
            let estH = editor.blocks.reduce(0) {
                $0 + $1.height
            } + CGFloat(max(0, editor.blocks.count - 1)) * 6
                + 155 + 220 + 40
            DiagLog.shared.log(.trace,
                "SCROLL close maxY=\(Int(editor.scrollState.maxScrollY)) "
                + "estContentH=\(Int(estH)) "
                + "viewH=\(Int(ui.viewH)) "
                + "heights=\(editor.blocks.map { Int($0.height) })")
            // 全选离开零副作用（线 N）：虚拟选
            // 区态离开即清，不触发任何同步/合并。
            captureScrollAnchor()
            editor.clearFocusSelectAll(
                reason: "leave")
            editor.saveNow()
            // 离开重锁不在此（批一）：图片页压栈
            // 同触发 onDisappear、看图返回保持会
            // 话；真离开重锁挂宿主 endSession
            // （pop 到根/替换）单点。
            // Spotlight 批量提交点（线 CP 裁定
            // ⑤）：离开编辑器即落盘批量点，防抖
            // 待提交快照立即提交，不等防抖窗。
            SpotlightIndexer.shared
                .flushIndex(src: "editor-exit")
        }
    }

    // 斜杠面板（Web 口径）：空查询 = 最近使用 + 基础块 +
    // 媒体块分组；有查询 = 拼音/关键词/中文过滤平铺；
    // 无匹配出提示行。点选即执行（Editor 作用域）。
    /// 卡片浮层菜单呈现层（Web CardMenuLayer 口径）：
    /// 贴卡下 8px、放不下上翻、宽 216、高按项数（有
    /// 编辑 114 / 无 64）；点遮罩关闭（并退出可能残
    /// 留的卡编辑态，Web 口径）。独立成段避免 EditorView
    /// body 类型检查超时。

}

// 编辑器模型层（拆分 B14 迁出，纯搬移）：ImageTarget
// + EditorScrollState + EditorModel 状态单点。
import Foundation
import SwiftUI
import UIKit

// ── 编辑器 ─────────────────────────────────────────
struct ImageTarget: Identifiable {
    let id = UUID()
    var fileId: String?
    var urlString: String?
    var name: String
}

/// 编辑页滚动状态（独立对象，0.9.6 隔离定案）：
/// 连续量 scrollY 非发布（写者 updateScrollY 不变，
/// 读方自检面/阈值派生），页眉只认紧凑布尔边沿
/// ——逐帧发布整删（滚动优化 A，2026-12-25）。
final class EditorScrollState: ObservableObject {
    var scrollY: CGFloat = 0 {
        didSet {
            let c = scrollY > 30
            if c != dockCompact { dockCompact = c }
        }
    }
    /// 紧凑坞布尔（阈值字面单点）：仅翻转发布。
    @Published var dockCompact = false
    var maxScrollY: CGFloat = 0
    /// 静止基线捕获制（首个有效探针值+形态，切换重捕）。
    var baseY: CGFloat?
    var baseMode = -1
    /// 双栏逐栏账+恢复种子（2026-12-28）。
    var baseYByCol: [CGFloat?] = [nil, nil]
    var colY: [CGFloat] = [0, 0]
    var lastRawByCol: [CGFloat] = [.nan, .nan]
    var seedY: [CGFloat?] = [nil, nil, nil]
    var seedMode = -1
    /// SCROLL 轨迹打点节流（诊断用）：上次记行值与时刻。
    var traceY: CGFloat = .nan
    var traceAt: Date = .distantPast
}

final class EditorModel: ObservableObject {
    let scrollState = EditorScrollState()
    let wordCountCache = WordCountCache()
    @Published var title: String
    @Published var blocks: [BlockState]
    /// 附件异步导入占位队列（不落盘）。
    @Published var pendingImports: [AttachImportJob] = []
    @Published var draggingId: String?
    /// 按压充能块 id（任务34）：引擎 arm/end 单点置清。
    @Published var pressingId: String?
    @Published var dragDy: CGFloat = 0
    /// 横向跟手量（P-08 跨栏）：仅 independent
    /// 且几何快照在位时入呈现/落点；余模式恒被
    /// 消费面忽略（落点仍走 dy 路）。
    @Published var dragDx: CGFloat = 0
    /// 跨栏几何快照（P-08，非 Published）：拾起
    /// 瞬间冻结的各行窗口帧 + 拾起指针原点（窗
    /// 口坐标），与 dragGeomIds 同步校验（拖拽
    /// 期间块集变化即失效回退）。落点单点
    /// dragTargetIndex 在 DragExport 段。
    var dragGeomRects: [DragTargetRect] = []
    var dragGeomIds: [String] = []
    var dragPointer0: CGPoint?
    /// 落点变化打点的已记值（变化才记，防刷屏）。
    var dragTargetLogged = -1
    /// 跨栏几何快照在位判据（呈现面消费）。
    var dragGeomActive: Bool {
        !dragGeomRects.isEmpty && dragPointer0 != nil
    }
    /// 落位回弹（M20）：drop 后被拖块在新位的起始偏
    /// 移，弹簧归零（settleId 标记块、settleDy 偏移）。
    @Published var settleId: String?
    @Published var settleDy: CGFloat = 0
    /// 抓握补偿（Web liftComp，fix_native_123_
    /// verdicts_20261205 件 3c）：拾起缩放绕帧心、
    /// 抓握点随缩放漂移——dragPickupCore 按抓握
    /// 点与帧心距 ×(1−scale) 算平移、两呈现面
    /// （BlockRow 行偏移 / 游程快照浮层偏移）共
    /// 同消费；落位时 y 分量折入 settleDy 起点、
    /// 随拖拽态清零单点（clearDragState /
    /// commitDrag）归零。
    @Published var dragLiftComp: CGPoint = .zero
    @Published var imageTarget: ImageTarget?
    /// 图片页路由单点（fix_image_tap_regression）：
    /// 全部可开面（图块/gallery 瓦/附件整幅图与
    /// 图片文件行/图文卡图区）的点按恒经此置位
    /// imageTarget、呈现由转场宿主订阅单点承接；
    /// 无名回退（imgpage.untitled）在此收口，各
    /// 面不再自拼 ImageTarget——路由全集以本函
    /// 数调用点普查为准（verify [70] 锁）。
    func presentImagePage(fileId: String?,
                          urlString: String?,
                          name: String?) {
        imageTarget = ImageTarget(
            fileId: fileId, urlString: urlString,
            name: name ?? Lang.t("imgpage.untitled"))
    }
    /// 笔记锁定态（打开时认 item.locked，更多
    /// 菜单锁定行经验证后翻转并落盘）：编辑门
    /// 判据 = locked && 未会话解锁
    /// （NoteLockSession 单点）。
    @Published var locked: Bool
    @Published var bgColor: String?
    /// 背景色暂存意图（线 N pop 窗根治）：底表选色
    /// 在关闭发起时点即暂存并同步落盘（意图即落
    /// 盘），220ms 出场编排只管关表面与渲染生效
    /// （applyBgSheetColor 消费暂存）。旧口径意图
    /// 只存 EditorUI、生效回调 + 防抖落盘两段异步
    /// 均可被 pop 析构吞没：pop 在生效窗内完成时
    /// onDisappear/session-end 的 saveNow 存旧色，
    /// 生效回调虽强引用模型至 +220ms，其
    /// scheduleSave 的弱引用工作项在模型析构后
    /// 空转，所选色永不落盘。暂存使 preparedItem
    /// 恒认意图值，任一落盘点（stage 同步落盘/
    /// saveNow/防抖）都存所选色，析构无可丢失。
    var stagedBgApply = false
    var stagedBgColor: String? = nil
    /// 背景图引用（feat_bg_image_option）：附件
    /// fileId、nil = 无图。与 bgColor 并存（选图
    /// 不清色、作回落），呈现派生图优先；生效与
    /// 清除的单点在 applyBgSheetColor/setBgImage。
    @Published var bgImageFileId: String?
    /// 双栏布局锚（Web MemoLayout 口径）：{version, mode,
    /// left, right}，left/right 为两栏块 id 名单；persist
    /// 时写回 raw["layout"]，与 Web 互通同一字段。
    @Published var layout: [String: Any]?
    /// 双栏独立滚动模式（true=independent、false=flow）。
    /// 决议序同 Web：layout.mode 在位优先；有 layout 无
    /// mode 默认 independent（G-2）；无 layout 读用户默认。
    @Published var twoPaneIndependent = false
    /// 当前是否处于宽屏双栏呈现（EditorView 同步进来，
    /// 供拖拽栏内钳制与落锚判定）。
    var columnsActive = false
    /// flow 分界编辑期冻结账（2026-12-28 双栏
    /// 跟随审计）：规范分界认估高，连续输入
    /// 折行长高致分界漂移、编辑块跨栏迁移、
    /// 跟随面与光标行同拍跳栏，与竖屏单面
    /// 跟随不等价。编辑会话内冻结右栏首块
    /// id（nil=右栏空、恒文末），会话结束解
    /// 冻重衡；independent 锚分界本不漂移。
    var frozenFlowBoundaryActive = false
    var frozenFlowBoundaryBlockId: String?
    private var anchorCaptureDone = false
    @Published var focusBlockId: String?
    @Published var focusCaretEnd = false
    @Published var editingBlockId: String?
    /// 组字帧高失效代次账（232 去发布：无消费方读值、@Published 却整页 body 重评；重测认 invalidateIntrinsic+caretEventAt 单发布）。
    var composeMeasureGen = 0
    var bodyPassTotal = 0; var publishTotal = 0 // 234 成本账
    /// 行几何刷新代次：面板锚行开门刷新后 bump，
    /// 浮层据此以新帧重演算（滚动优化 A）。
    @Published var geometryEpoch = 0
    /// 焦点会话起点戳（fix_native_123_verdicts_
    /// 20261205 件 3a）：「新会话开始」的
    /// editingBlockId 置位必经 noteFocusSession-
    /// Began 盖戳——拾起收敛以此区分「按压自身
    /// 开启的会话」（辞焦抑制键盘）与「按压前已
    /// 存在的他段会话」（游程豁免保护）；会话内
    /// 光标迁移的写点不经盖戳点。
    var focusSessionBeganAt: CFAbsoluteTime = 0
    // 长按分工（259）：文本族长按全认系统选区，
    // 卡族拾起认 pickupAllowed 注册面；旧规则
    // 谓词与文本侧死裁决同批退役、零消费方。
    /// 原子块选中态（F-08，Web sel_block 同位）：段
    /// 首退格撞原子前驱时置位、行面描边呈现；纯视
    /// 图态不落盘，键盘永不据此删块（Web 选中态下
    /// 退格/删除一律无操作、删块走卡菜单明路）。
    /// 清除面：进入文本编辑（didBeginEditing）、选
    /// 中块被删、再次退格撞另一原子块时覆写。
    @Published var selectedBlockId: String?
    /// 焦点区全选虚拟态（F6/F9）：游程伸出宿主时记叶块 id 列，宿主只投影；全在宿主内恒 nil 认系统选区。纯视图态。
    @Published var focusSelectAllIds: [String]?
    /// 空图占位点按 → 选图替换该块（EditorView 呈现）。
    @Published var showReplacePicker = false
    var replaceImageBlockId: String?

    func replaceImage(fileId: String) {
        guard let id = replaceImageBlockId,
              let b = blocks.first(where: { $0.id == id })
        else { return }
        pushHistory()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        attrs["fileId"] = fileId
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        replaceImageBlockId = nil
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT card replace image \(id) fid=\(fileId)")
    }

    // ── 拾起浮层菜单 + 卡编辑态（F1/F2，Web layers.rs
    // CardMenuLayer 口径；2026-12-04 形态 U 起菜单泛
    // 化全块型、单层单字段 cardMenuBlockId）──
    // 卡片防误触机制的成员单点：本集现只喂结构守卫
    // 分类（BlockState.isStructuralAtomic）——成员
    // 的编辑/删除只经拾起菜单、键盘永不删除/溶解成
    // 员。基线 = Web CARD_MENU_TYPES 九型；codeBlock
    // 与 embedCard 为原生扩展（用户 2026-11-28 指令：
    // 代码块接入本机制 + 全块型普查归一，定案
    // impl_card_guard_unify.md）：codeBlock 是源码态
    // 字面块（Web B11 同类），embedCard 是原子兜底
    // 块、二者原先游离于集外（代码块走文本合并流四
    // 向可溶解、embedCard 拾起误走文本族菜单）。与
    // Web 的此两处差异为有意偏离、报告在案。其中可
    // 进编辑态/有编辑动作的为 editCardTypes（Web
    // has_edit 名单），musicCard 的「编辑」是即时输
    // URL 动作、不设持续编辑态；新成员不入
    // editCardTypes——菜单只出「删除此块」（与
    // divider/attachment/video/link-card 同形态），
    // 代码块打字编辑仍是点按直入（其主功能路径）。
    // 形态 U 解耦（2026-12-04，用户裁定）：拾起菜
    // 单置位无条件、不再经本集路由——本集回归结构
    // 分类单一职责，成员逐字不动（菜单路由与原子
    // 分类解耦为评估硬约束：误扩本集会毁文本合并
    // 模型；verify J14-6 负对照 + CG66-4 恰一处消
    // 费同守）。
    static let cardMenuTypes: Set<String> = [
        "imgTextCard", "imageTextRow", "image", "gallery",
        "musicCard", "link-card", "attachment", "video",
        "divider", "codeBlock", "embedCard",
    ]
    static let editCardTypes: Set<String> = [
        "imgTextCard", "imageTextRow", "image", "gallery",
        "musicCard",
    ]
    @Published var cardMenuBlockId: String?
    @Published var cardEditBlockId: String?
    /// 头像编辑态哨兵 id（feat_avatar_longpress_
    /// gate，用户 2026-11-30 裁定 D-7）：头像非
    /// 块、无块 id，其编辑态借同一 cardEditBlockId
    /// 状态机承载——判定仍走 isCardEditing 单点、
    /// 退出汇聚（行点按/容器点按/完成/Esc）与卡
    /// 全共用，不另起第二套状态。块 id 恒 b- 前
    /// 缀、与哨兵不撞。
    static let avatarEditId = "__avatar__"

    /// 蓝框出现谓词（单点，fix_card_edit_chrome_
    /// lifecycle）：卡编辑态的唯一判定——呈现
    /// （BlockRow 蓝框）与各消费面（拖拽退场/图
    /// 区点按分流/图库编辑门）只读本谓词，不再各
    /// 写 cardEditBlockId == id（手写出现条件曾
    /// 散在六处、任一处漂移即框与状态脱钩）。
    func isCardEditing(_ id: String) -> Bool {
        cardEditBlockId == id
    }

    /// 进入卡编辑态（状态机写单点）：卡菜单「编
    /// 辑」项唯一进入口（EditorView.cardMenuEdit-
    /// Action 消费），与 exitCardEdit 成对、Diag
    /// 同前缀。
    func enterCardEdit(_ block: BlockState) {
        cardEditBlockId = block.id
        DiagLog.shared.log(.trace,
            "EDIT card edit enter \(block.id) "
            + "(\(block.type))")
    }

    /// 头像进入编辑态（与 enterCardEdit 同状态机
    /// 写面、Diag 同前缀）：标题坞头像长按唯一进
    /// 入口；进入后点按头像才走换图链（门禁与图
    /// 片类卡块同规，用户 2026-11-30 裁定）。
    func enterAvatarEdit() {
        cardEditBlockId = Self.avatarEditId
        avatarEditEnteredAt = Date()
        DiagLog.shared.log(.trace,
            "EDIT card edit enter \(Self.avatarEditId) "
            + "(avatar)")
    }

    /// 头像编辑态进入时刻：区分「进入长按的收尾
    /// 抬手」与「进入后的新点按」——长按手势与钮
    /// 点按孰先孰后不押框架手势仲裁的未文档化次
    /// 序，由本时戳在分流点确定性判定（见
    /// avatarTapIsEnterTail）。
    private var avatarEditEnteredAt: Date?

    /// 头像分流点的收尾抬手判定：进入后 0.3s 内
    /// 的点按判为同触摸序列的抬手、吞掉不走换图
    /// 链；其后的点按（人类节奏恒逾此窗）放行。
    func avatarTapIsEnterTail() -> Bool {
        guard let t = avatarEditEnteredAt else {
            return false
        }
        return Date().timeIntervalSince(t) < 0.3
    }

    /// 行点按的卡编辑态退出汇聚（单点）：任一行
    /// 被点按时，若正编辑的是别的卡则退出（Web
    /// 点卡外退出编辑态口径）；点编辑卡自身行不
    /// 退（行内分流自理）。BlockRow 的
    /// simultaneousGesture 与自检驱动行面 tap 动
    /// 作同体调用本点；内容区惰性区域（行间空
    /// 白/热区）的点按由 EditorView 容器级 tap
    /// 直调 exitCardEdit。
    func noteRowTap(_ id: String) {
        if let eid = cardEditBlockId, eid != id {
            exitCardEdit(via: "tapRow")
        }
    }

    func exitCardEdit(via: String) {
        guard let id = cardEditBlockId else { return }
        cardEditBlockId = nil
        if id == Self.avatarEditId {
            avatarEditEnteredAt = nil
        }
        // 图库排序会话随卡编辑态收口（F-14）：防拖拽
        // 中途退出后 armed 旗残留、下一拖漏压历史。
        endGalleryReorder()
        DiagLog.shared.log(.trace,
            "EDIT card edit exit \(id) (\(via))")
    }

    // 图库选图（编辑态）：add = 多选追加、replace =
    // 单选换指定张；状态由 EditorView 的 sheet 消费。
    @Published var showGalleryAddPicker = false
    @Published var showGalleryReplacePicker = false
    var galleryPickBlockId: String?
    var galleryReplaceIndex: Int?

    func applyGalleryAdd(blockId: String, fileIds: [String]) {
        guard let b = blocks.first(where: { $0.id == blockId }),
              !fileIds.isEmpty else { return }
        pushHistory()
        endGalleryReorder()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        for fid in fileIds {
            items.append(["fileId": fid])
        }
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery add \(blockId) +\(fileIds.count)")
    }

    func applyGalleryReplace(blockId: String, index: Int,
                             fileId: String) {
        guard let b = blocks.first(where: { $0.id == blockId })
        else { return }
        pushHistory()
        endGalleryReorder()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(index) else { return }
        items[index] = ["fileId": fileId]
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery replace \(blockId) idx=\(index)")
    }

    /// 图库删项（F-14，2026-11-27 裁定原生增强；Web
    /// 同缺）：只摘节点里的项引用——附件字节与清单
    /// 登记不删（现行口径：FFI 无附件删除面，换图/
    /// 删块同样只摘引用、字节留存待备份层处理），与
    /// applyGalleryReplace 的旧图处置同轨。删空后回
    /// GalleryBlockView 的空态双占位（加图路现成）。
    func applyGalleryRemove(blockId: String, index: Int) {
        guard let b = blocks.first(where: { $0.id == blockId })
        else { return }
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(index) else { return }
        pushHistory()
        endGalleryReorder()
        items.remove(at: index)
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery remove \(blockId) idx=\(index)"
            + " left=\(items.count)")
    }

    /// 图库排序会话（F-14）：编辑态瓦长按拖拽期间的
    /// 实时换位。历史只在会话首动压一次（一拖 = 一
    /// 个撤销步，与块拖拽 commitDrag 的单步口径同）；
    /// 会话由 endGalleryReorder / 退出卡编辑态收口，
    /// 其余离散操作（加/换/删）自带压栈、亦复位此旗。
    private var galleryReorderArmed = false
    /// 拖拽中的源瓦位（拖起时写、dropEntered 链式
    /// 跟进、会话收口清零）：同进程内拖拽的源位传
    /// 递走模型侧会话变量，不经 NSItemProvider 异
    /// 步读回。
    var galleryDragTileIndex: Int?

    func applyGalleryMove(blockId: String, from: Int,
                          to: Int) {
        guard from != to,
              let b = blocks.first(where: { $0.id == blockId })
        else { return }
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(from),
              items.indices.contains(to) else { return }
        if !galleryReorderArmed {
            pushHistory()
            galleryReorderArmed = true
        }
        let it = items.remove(at: from)
        items.insert(it, at: to)
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery move \(blockId) \(from)->\(to)")
    }

    func endGalleryReorder() {
        galleryReorderArmed = false
        galleryDragTileIndex = nil
    }
    let item: MemoItem
    let library: Library
    var saveWork: DispatchWorkItem?

    /// 详情 meta 时间活值（fix_timezone_list_
    /// detail）：item 为打开时刻快照、其 ago 恒冻
    /// 结在打开前 updatedAt——会话内编辑落盘后
    /// 列表卡已是新时刻、详情 meta 仍旧时刻，两
    /// 处差可达时区偏移量级（Web updated_sig 落
    /// 盘即跟随、本端此前无镜像）。本值初值 =
    /// item.updatedAt，每次 persist 后自库镜像
    /// 回读（落盘成功才变、失败恒旧值与列表同
    /// 真值），meta/导出副行经 liveAgo/liveItem
    /// 消费，与列表卡同一 updatedAt 同一 agoLabel。
    @Published var liveUpdatedAt: String
    var liveAgo: String {
        MemoItem.agoLabel(
            for: Clock.parseISO(liveUpdatedAt)
                ?? item.updatedDate)
    }
    var liveItem: MemoItem {
        var it = item
        it.updatedAt = liveUpdatedAt
        it.locked = locked
        return it
    }
    func refreshLiveUpdatedAt() {
        if let m = library.memos.first(
            where: { $0.id == item.id }) {
            liveUpdatedAt = m.updatedAt
        }
    }

    // 撤销/重做历史（E2 根治，审计 F-10/F-11）：记
    // 账单点 UndoHistoryCore（MomentUndo.swift）——
    // 返回点记录（去重 + 上限 100）+ 文本爆发合并
    // （600ms）+ 条目附选区快照（恢复用）。旧形态
    // （两裸数组、上限 50、无去重、粒度 = 整个聚
    // 焦会话、恢复不带焦点）整套退役。
    var history = UndoHistoryCore<[String: Any]>()
    @Published var canUndo = false
    @Published var canRedo = false

    /// 新建篇初始落焦意图（创建方置位）：由首个文本
    /// 块视图认领（BlockTextView.updateUIView），不经
    /// EditorView.onAppear 的状态往返。0.9.50 呈现重
    /// 构起认领须先过转场门（focusGateOpen）：旧形态
    /// 在安装帧（push 第 0 帧）即认领，键盘动画与转
    /// 场全程重叠成两段感；现由转场宿主在转场
    /// completion 后开门，键盘在页面落定后单独升起。
    var wantsInitialFocus = false
    var emptyNewNote: EmptyNewNoteSession? // 本次新建账（MomentEmptyNote，nil=存量篇）

    /// 转场认领门（0.9.50）：宿主在 push 转场落定后
    /// 经 openFocusGate 打开；门未开时块视图不认领。
    /// tick 为发布型推手——开门时 +1 触发一轮块视图
    /// 更新，认领仍走 BlockTextView.claimInitialFocus
    /// 单点实现（成功校验/有界重试/记账都在那里）。
    var focusGateOpen = false
    @Published var focusGateTick = 0

    func openFocusGate() {
        focusGateOpen = true
        focusGateTick += 1
    }

    /// 转场落定发布（补丁债偿还批一 A-7）：宿主在
    /// 每次呈现的转场落定单点（transitionCompleted，
    /// push 落定与关联替换同点）经 noteTransition-
    /// Settled 推一拍。编辑页「落定后才做」的事项
    /// （••• 菜单整树惰性预建）挂此事件——旧制以
    /// EditorView.onAppear + 0.6s 经验常数定时近
    /// 似（onAppear 在转场前构建期即触发、与落定
    /// 无因果关系），已删。
    @Published var settleTick = 0

    func noteTransitionSettled() {
        settleTick += 1
    }

    // ── CREATE 计时（新建→编辑页首帧分段量测）──
    /// 四个时刻点：建篇起/止（Library.create 两端）、
    /// 模型 init 止、EditorView 出现、初始落焦认领。
    /// 仅当本篇是刚新建的那篇时 init 认领计时痕；
    /// 纯读时钟打点，不改任何业务时序。
    var traceCreateStart: CFAbsoluteTime = 0
    var traceCreateEnd: CFAbsoluteTime = 0
    var traceInitEnd: CFAbsoluteTime = 0
    var traceAppear: CFAbsoluteTime = 0
    var traceFocusLogged = false
    /// 分段点（0.9.48 补齐，第二轮排查第六节）：置
    /// 位点 dest、认领成功/收口点 claim、键盘落定近
    /// 似点 kb、EditorView body 轮数 bodypass、settle
    /// 总账。基点未记（== 0）时对应段输出 na，绝不
    /// 以 0 为基点算出量级巨值（旧 focus 段缺陷）。
    var traceDest: CFAbsoluteTime = 0
    var traceClaim: CFAbsoluteTime = 0
    /// 认领结果位（settle 的 claim 段以 ok/inwindow
    /// 形态出，0.9.50 规范化——旧形态印 ms 值、认领
    /// 未达时成「claim=nams」不可判读）。
    var traceClaimOk = false
    var traceClaimInWindow = false
    var traceKb: CFAbsoluteTime = 0
    /// 首块可见戳（量测口径统一批，audit_dev_
    /// dimensions §七.3 开篇改判）：首个块行
    /// onAppear 时刻——与 CREATE 的 appear 戳
    /// 同机制（SwiftUI 出现回调），供 TRANSITION
    /// 行 firstblock 段与 Web「点击→首块出现」
    /// 同口径判读；全 kind 通记（非仅新建篇），
    /// 未记时段输出 na。
    var traceFirstBlock: CFAbsoluteTime = 0
    var traceBodyPasses = 0
    var traceClaimLogged = false
    var traceSettleLogged = false
    /// 初始落焦认领已失败次数（有界重试 ≤3，见
    /// BlockTextView.claimInitialFocus）。
    var createClaimAttempts = 0

    init(item: MemoItem, library: Library) {
        // E4 量测点：init 全程计时（普查行出，见 init 末）。
        let initT0 = CFAbsoluteTimeGetCurrent()
        self.item = item
        self.library = library
        self.liveUpdatedAt = item.updatedAt
        // 撤销引擎本体打点接线（AUD-E-05①）：引擎
        // 内部分支（去重/钳制逐出/空栈步进）经
        // eventSink 自记，Diag 词形在此单点承接；
        // 消费方代记（旧馈入代记两支）已删
        // 除收敛，防双记。
        history.eventSink = { event in
            DiagLog.shared.log(.info,
                "EDIT undo core " + event)
        }
        // 步进落点派生接线（fix_redo_caret_real_path）：
        // 以载荷前后态文本差分派生重做落点（deriveSpanSels
        // 静态面；单单元与旧 deriveAfterSel 逐值等价）。
        history.selDeriver = { before, after in
            EditorModel.deriveSpanSels(
                before: before, after: after)?.after
        }
        title = item.title
        blocks = item.blocks
        locked = item.locked
        bgColor = item.bgColor
        bgImageFileId = item.bgImageFileId
        DiagLog.shared.log(.info, "EDIT bg load color=\(bgColor ?? "-") fid=\(bgImageFileId ?? "-") src=item") // L1 回读行（线 H）
        // 双栏决议（Web hooks/columns.rs 口径）：mode 在位
        // 优先；有 layout 无 mode 默认 independent（G-2）；
        // 无 layout 读用户级默认（开关切换时写入）。
        layout = item.raw["layout"] as? [String: Any]
        twoPaneIndependent = Self.twoPaneIndependent(for: item)
        // 空文档打开守卫（E4/F-19①）：空 doc 无块即无
        // 落焦入口的死页——打开路径补空段（删块路径同
        // 守卫，见 deleteBlock），与 Web 空 doc 有插段/
        // 落焦路径的口径对齐。物化随原子尾随同路异步
        // 落盘（只读态 persist 自有 writeBlocked 闸、
        // 无副作用）。
        if blocks.isEmpty {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
            DiagLog.shared.log(.info,
                "EDIT empty doc seeded memo=\(item.id)")
            DispatchQueue.main.async { [weak self] in
                self?.scheduleSave()
            }
        }
        // 原子块收尾时物化尾随空段（Web 口径）：末尾恒有
        // 可落焦的文本段，不必点原子块才能续写。
        if let last = blocks.last,
           BlockKind.isTrailEndAtomic(last.type) {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
            DispatchQueue.main.async { [weak self] in
                self?.scheduleSave()
            }
        }
        // 卡片补拉（Web hydrate 口径）：有 url 的音乐/
        // 链接卡打开时补走解析链，跳过条件与 Web 逐项
        // 等价——仅「已有标题 meta 且 status 非
        // loading」跳过；其余（meta 缺失/无标题、
        // status=loading、error 无标题）全补拉。旧原
        // 生口径把 loading 整类排除在补拉外：种子卡
        // （meta null + status loading）永不达解析、
        // 骨架永恒（fix_music_card_hydrate 定因）。
        let pending = blocks.filter { b in
            guard b.type == "musicCard"
                || b.type == "link-card" else { return false }
            let url = b.node["url"] as? String ?? ""
            if url.isEmpty { return false }
            let status = b.node["status"] as? String ?? ""
            let metaTitle = (b.node["meta"]
                as? [String: Any])?["title"] as? String
                ?? ""
            return metaTitle.isEmpty || status == "loading"
        }
        if !pending.isEmpty {
            let musicPending = pending.filter {
                $0.type == "musicCard" }
            if !musicPending.isEmpty {
                DiagLog.shared.log(.trace,
                    "MUSIC hydrate memo=\(item.id) "
                    + "pending=\(musicPending.count) ids="
                    + musicPending.map { $0.id }
                        .joined(separator: ","))
            }
            DispatchQueue.main.async { [weak self] in
                for b in pending {
                    var n = b.node
                    n["status"] = "loading"
                    b.node = n
                    b.nodeVersion += 1
                    self?.startResolveCard(b)
                }
            }
        }
        // I5 未聚焦存量物化后尾随空段物化（打开先行）。
        materializeImportedSegmentsOnOpen()
        materializeMdTrails()
        // 开篇预解码（fix_image_first_entry_flash）：
        // 本篇全部附件图 fid 在打开单点呈 Media-
        // Decode.prefetch 后台预热共享解码缓存——
        // 手指/桥/关联三路打开全经本 init、是唯一
        // 汇合点。收集口径与呈现面同源：图块/图文
        // （fileId）、画廊（items fileId）、附件
        // （items/attrs fileId 中判图者——非图附件
        // 字节可能很大、预读纯浪费，按 attIsImage
        // 清单优先口径过滤，枚举与 Attachment-
        // BlockView.files 同形）。URL 图不预取
        // （远端面、呈现层自有异步路）。
        var pfIds: [String] = []
        for b in blocks {
            let attrs = b.node["attrs"]
                as? [String: Any]
            let items = attrs?["items"]
                as? [[String: Any]]
            if b.type == "attachment" {
                var cand: [(String, String?)] = []
                if let items {
                    cand = items.compactMap { it in
                        (it["fileId"] as? String)
                            .map {
                                ($0, it["name"]
                                    as? String)
                            }
                    }
                } else if let fid = b.fileId {
                    cand = [(fid, attrs?["name"]
                        as? String)]
                }
                for (fid, nodeName) in cand {
                    let nm = library
                        .attachmentNames[fid]
                        ?? nodeName ?? fid
                    if attIsImage(
                        name: nm,
                        mimeType: library
                            .attachmentTypes[fid]) {
                        pfIds.append(fid)
                    }
                }
                continue
            }
            if let fid = b.fileId {
                pfIds.append(fid)
            }
            if b.type == "gallery", let items {
                pfIds += items.compactMap {
                    $0["fileId"] as? String
                }
            }
        }
        // 会话驻留登记（fix_img_skeleton_
        // audit）：本篇 fid 集先登记为驻留兴
        // 趣、再派预热——预热与后续面加载的
        // 解析产物经汇合点同集回填驻留层，
        // 在席期间整集不随共享解码缓存的逐
        // 出漂移（MediaDecode 驻留层注）。
        // 注销在 deinit（模型随会话收口释
        // 放、与转场宿主会话同寿）。
        MediaDecode.pinSessionBegin(
            token: ObjectIdentifier(self),
            sources: pfIds.map {
                ImageSourceKey(fileId: $0,
                               urlString: nil)
            },
            maxPixel: MediaDecode.blockMaxPixel)
        MediaDecode.prefetch(fileIds: pfIds,
                             library: library)
        // CREATE 计时认领：本篇恰为刚新建的那篇时取
        // 走计时痕（按 id 对位），普通打开零命中。
        if let tr = library.consumeCreateTrace(
            for: item.id) {
            traceCreateStart = tr.start
            traceCreateEnd = tr.end
            traceInitEnd = CFAbsoluteTimeGetCurrent()
        }
        // E4 长文档量测普查（F-19② 的自变量面）：打开
        // 每篇一行的块构成普查——UITextView 实例数 ≈
        // text + callout + listItems（呈现层全量 VStack
        // 实例化、无窗口化）；因变量（首帧构建耗时）
        // 读同 id 的 TRANSITION build= 段。样本口径与
        // 护栏裁定见 impl_editor_robust_e4.md。
        let censusText = blocks.filter { $0.isText }.count
        let censusCallout = blocks.filter {
            $0.type == "callout" }.count
        let censusItems = blocks.filter { $0.isList }
            .reduce(0) { $0 + $1.itemStates.count }
        let censusAtomic = blocks.filter {
            BlockKind.isTrailEndAtomic($0.type) }.count
        let censusUnknown = blocks.filter {
            !$0.isText && !$0.isList
                && !BlockKind.censusKnown.contains($0.type)
        }.count
        let censusChars = blocks.reduce(0) {
            $0 + Self.plainText(of: $1).count }
        let censusInitMs = Int(
            (CFAbsoluteTimeGetCurrent() - initT0) * 1000)
        DiagLog.shared.log(.trace,
            "EDIT open census memo=\(item.id) "
            + "blocks=\(blocks.count) "
            + "text=\(censusText) "
            + "callout=\(censusCallout) "
            + "listItems=\(censusItems) "
            + "atomic=\(censusAtomic) "
            + "unknown=\(censusUnknown) "
            + "chars=\(censusChars) "
            + "init=\(censusInitMs)ms")
        captureHistoryBaseline(via: "init")
    }

    /// 会话驻留注销（fix_img_skeleton_
    /// audit）：模型随编辑器会话收口释放，
    /// 本篇驻留兴趣在此摘除（驻留图随最后
    /// 属主注销回账，见 MediaDecode.pin-
    /// SessionEnd）。
    deinit {
        MediaDecode.pinSessionEnd(
            token: ObjectIdentifier(self))
    }

    /// 空段落节点（三处共用、形状单点：打开守卫/原子
    /// 尾随物化/删块兜底——防三处字面漂移）。
    static func emptyParagraphNode() -> [String: Any] {
        [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ]
    }

    // ── 双栏分界（Web editor/columns.rs 逐项移植） ──
    /// 块的纯文本（递归含列表项，与 Web plain_text 口径
    /// 一致，供估高折行）。
    static func plainText(of b: BlockState) -> String {
        // 展开面（原子占位字不入估高/纯文本账）。
        var s = b.expandedText
        for it in b.itemStates { s += plainText(of: it) }
        if let n = b.nestedList { s += plainText(of: n) }
        return s
    }

    /// 规范估高（Web est_block_height 回退表）：图片/画廊
    /// /图文卡 280，音乐/链接/嵌入卡 120，附件带图 280
    /// 否则 120，其余按 UTF-16 长度 44 字/行折行
    /// 28 + 行数×25。
    static func estBlockHeight(_ b: BlockState) -> Double {
        switch b.type {
        case "image", "gallery", "imgTextCard", "imageTextRow":
            return 280
        case "musicCard", "link-card", "embedCard":
            return 120
        case "attachment":
            return (b.node["image"] as? Bool) == true
                ? 280 : 120
        default:
            let len = plainText(of: b).utf16.count
            let lines = max(1.0, (Double(len) / 44.0)
                .rounded(.up))
            return 28 + lines * 25
        }
    }

    /// 无锚规范分界：在 [1, len-1] 取左右估高最接近点；
    /// 不足两块全归左栏。
    static func canonicalBoundary(
        blocks: [BlockState]) -> Int {
        if blocks.count < 2 { return blocks.count }
        let weights = blocks.map { estBlockHeight($0) }
        let total = weights.reduce(0, +)
        var running = 0.0
        var split = 1
        var best = Double.infinity
        for i in 1..<blocks.count {
            running += weights[i - 1]
            let diff = abs(total - running * 2)
            if diff < best { best = diff; split = i }
        }
        return split
    }

    /// 锚归一：right 名单第一个存活块为右栏起点；right
    /// 全灭时取 left 名单最后一个存活块之后；名单任一
    /// 缺失或两边无存活 id 返回 nil（视同无锚）。
    static func normalizeBoundary(
        blocks: [BlockState],
        layout: [String: Any]) -> Int? {
        guard let left = layout["left"] as? [String],
              let right = layout["right"] as? [String]
        else { return nil }
        let ids = blocks.map { $0.id }
        let positions = { (arr: [String]) in
            arr.compactMap { ids.firstIndex(of: $0) }
        }
        if let first = positions(right).min() { return first }
        if let last = positions(left).max() {
            return min(last + 1, blocks.count)
        }
        return nil
    }

    /// 独立双栏首次宽屏渲染且无有效锚时，按规范分界一
    /// 次性落锚写库（Web 落锚口径）；此后成员由锚决定。
    func captureAnchorIfNeeded() {
        if anchorCaptureDone { return }
        anchorCaptureDone = true
        guard twoPaneIndependent, blocks.count >= 2
        else { return }
        if let l = layout,
           Self.normalizeBoundary(
               blocks: blocks, layout: l) != nil {
            return
        }
        let b = Self.canonicalBoundary(blocks: blocks)
        let ids = blocks.map { $0.id }
        layout = ["version": 1, "mode": "independent",
                  "left": Array(ids[..<b]),
                  "right": Array(ids[b...])]
        scheduleSave()
        DiagLog.shared.log(.trace,
            "EDIT column anchor captured boundary=\(b)")
    }

    /// 光标意图单槽+代次（线X）：任一写入 bump
    /// 代次，异步清账只清同代意图，防误清新落点
    /// 致回车/插入后跳段首（D4 实证机制）。
    var pendingCaretOffset: Int? { didSet { caretIntentGen &+= 1 } }
    var pendingSelectionLength = 0 { didSet { caretIntentGen &+= 1 } }
    /// 跨段选区恢复待投递（线X C2 项6，History 面消费）。
    var pendingSpanRestore: UndoSel?
    private(set) var caretIntentGen = 0
    /// 异步清账单点：代次已变（新意图在位）不碰。
    func clearCaretIntent(ifGen gen: Int) {
        guard caretIntentGen == gen else { return }
        pendingCaretOffset = nil
        pendingSelectionLength = 0
    }
    // ── 斜杠菜单（E14/I1 会话显式化） ─────────────
    /// 斜杠会话单源（I1）：全字段收 SlashSession
    /// 一值（定义在 ModelNav）；slash* 为同名计算面。
    @Published var slashSession = SlashSession()
    var slashBlockId: String? {
        get { slashSession.blockId }
        set { slashSession.blockId = newValue }
    }
    var slashQuery: String {
        get { slashSession.query }
        set { slashSession.query = newValue }
    }
    /// 键盘选中行（Web .slash-row.sel 单源态）：
    /// 查询变更/新开面板归零（首行选中）。
    var slashSel: Int {
        get { slashSession.sel }
        set { slashSession.sel = newValue }
    }
    /// 面板横向锚（J2-F18）：触发块光标矩形窗口 X，
    /// textViewDidChange 调 updateSlash 时同步写入。
    var slashAnchorRelX: CGFloat {
        get { slashSession.anchorRelX }
        set { slashSession.anchorRelX = newValue }
    }
    /// 面板纵向锚（B-03）：触发行窗上下缘+块 id；缺失/异块回退块底公式。
    var slashAnchorRelTopY: CGFloat {
        get { slashSession.anchorRelTopY }
        set { slashSession.anchorRelTopY = newValue }
    }
    /// 光标行底/顶窗口 Y（量测账、非 Published：
    /// 219 窗位退出跟随签名、发布只剩 body 自激）。
    var caretWinBottom: CGFloat = 0
    var caretWinTop: CGFloat = 0
    /// 最近光标事件时刻（矩形真变化盖戳）：手动
    /// 滚动抢回裁决量 + 跟随签名选区事件项。
    @Published var caretEventAt: TimeInterval = 0
    /// 光标窗矩形喂入单点（体检线3 A3①）：选区回调/落点/present 尾/
    /// updateSlash 共用，纯选区移动亦刷新行底触发跟随（旧形态仅斜杠
    /// 在位时更新，下移到键盘下行不滚）。同值不发布（防 body 自激环）。
    func noteCaretRect(_ rect: CGRect) {
        // 负坐标不丢弃：整行在窗上方旧守卫留陈旧值不触发上行跟随。
        guard rect.height > 0, rect.minY.isFinite,
              rect.maxY.isFinite else { return }
        var changed = false
        if abs(rect.maxY - caretWinBottom) > 0.5
            { caretWinBottom = rect.maxY; changed = true }
        if abs(rect.minY - caretWinTop) > 0.5
            { caretWinTop = rect.minY; changed = true }
        if changed { publishTotal += 1; caretEventAt = CFAbsoluteTimeGetCurrent() }
    }
    var slashAnchorRelBottomY: CGFloat {
        get { slashSession.anchorRelBottomY }
        set { slashSession.anchorRelBottomY = newValue }
    }
    var slashAnchorBlockId: String? {
        get { slashSession.anchorBlockId }
        set { slashSession.anchorBlockId = newValue }
    }
    @Published var linkFormBlockId: String?
    /// 行内子编辑会话：点按面开启，提交写回 runs。
    struct AtomEditState {
        var blockId: String; var atomId: String
        var type: String; var variant: String
        var draft: String; var origDraft: String = ""
        var level: Int = 2; var lang: String = "" // 级别/语言
        var checked: Bool = false; var start: Int = 1
        var markKind: String = ""; var url: String = "" // 标记面
        var markStart: Int = 0; var markLen: Int = 0
        var markRun: [String: Any] = [:] // 原标记集
        // MD 预览源码 span 会话：srcFullLen>0=按 span 回写字面保源码。
        var srcFullStart: Int = 0; var srcFullLen: Int = 0
        var srcOrigFull: String = ""; var srcOrigUrl: String = ""
    }
    @Published var atomEdit: AtomEditState?
    /// 面板开启前光标快照（线X 项4，PanelFocus 单点读写）。
    var prePanelCaret: PanelCaretSnapshot?
    /// 面板/按钮行帧量测通道（线H）：回写 window 系帧供景断言。
    var atomPanelFrame: CGRect? = nil
    var atomPanelBtnFrame: CGRect? = nil
    /// 面板保存/取消逐钮帧（线 S）：真点认逐钮
    /// 实测帧中心，不认按钮行帧内偏移估式。
    var atomPanelSaveFrame: CGRect? = nil
    var atomPanelCancelFrame: CGRect? = nil
    /// 文本视图弱注册表（block.id → EditorTextView）：
    /// 方向键落焦直对目标视图定选区。
    var tvRegistry: [String: WeakTVBox] = [:]
    /// MD 预览承载弱注册表（全选方案 A）：按
    /// 编辑器作用域入选区绘制面，纯呈现不入册。
    var mdCarrierRegistry: [ObjectIdentifier: WeakCarrierBox] = [:]
    /// 目标列会话：连续 ↑↓ 维持起始列 X，散场清。
    var arrowGoalX: CGFloat?
    var arrowManual = false
    // token 区间与触发选区（字符偏移，与 runs 同
    // 口径；I1 起为 slashSession 计算面）。
    var slashTokenStart: Int {
        get { slashSession.tokenStart }
        set { slashSession.tokenStart = newValue }
    }
    /// 选区条状态（MD 菜单入口②③分流源）：当
    /// 前聚焦文本视图的选区所在块与「有非零选
    /// 区」位，由两协调器 didChangeSelection 单
    /// 点回写；条面据此分流（有选区 = 套用条、
    /// 无选区 = 开菜单钮）。仅呈现分流消费，不
    /// 入任何编辑判据（套用执行时按活视图选区
    /// 现取现算，见 applySlashFromSelection）。
    @Published var liveSelBlockId: String?
    @Published var liveSelHasRange = false
    var linkSelStart = 0
    var linkSelLen = 0
    var linkTokenStart = 0
    // F-13 延迟剥离：打开表单时 token 未剥，本
    // 字段记其长，提交（applyLink）时据此剥除。
    var linkTokenLen = 0
    /// 音乐输入胶囊的聚焦请求（斜杠 musicCard 落点）。
    @Published var focusMusicId: String?
    static let musicHosts = ["music.163.com", "163cn.tv",
        "y.qq.com", "i.y.qq.com", "open.spotify.com",
        "music.apple.com"]
    var pdfMaker: PdfMaker?
}

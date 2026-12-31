// ── 编辑器块行·图面点按与拖拽段（自 MomentEditorBlockRow.swift 拆分）──
// BlockRow 的 extension：图面点按驱动同体 + 拖拽四入口 + 拾起几何。
// 行为等价、只移不改；本段 15 处 private 随迁放宽为 internal，逐处登记于拆分报告。

import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension BlockRow {
    // ── 图面点按驱动同体（fix_image_area_tap_
    // matrix）：editor.blockRow 面的 tapFace/
    // tapTile 动作体——按块型分发到 MomentImage-
    // Face 的分流入口，与各图面手势逐字同调
    // （单一来源规则）。附件只覆盖单图面形态
    // （文件行点按不是图面、不入矩阵）。

    /// 图面点按（图块/图文两形态/附件单图面）。
    func tapFaceAction() {
        switch block.type {
        case "image":
            editor.tapImageBlockFace(block)
        case "imgTextCard", "imageTextRow":
            editor.tapImgTextFace(block)
        case "attachment":
            let attrs = block.node["attrs"]
                as? [String: Any] ?? [:]
            if block.cardFace == .singleImage,
               let fid = attrs["fileId"] as? String {
                editor.tapAttachmentFace(
                    fileId: fid,
                    name: attrs["name"] as? String)
            }
        default:
            break
        }
    }

    /// 画廊瓦点按（参数 = 瓦序）。
    func tapTileAction(_ d: Double?) {
        editor.tapGalleryTileFace(
            block, index: Int(d ?? 0))
    }

    // ── 拖拽四入口（U3 单点化）──
    // DragPressAnchor 的四回调与自检驱动
    // editor.blockRow 面的四动作共用同一组方法
    // （S3 定案：驱动调识别器回调的同一组入口、
    // 不另起合成路径；合成 touches 喂识别器已
    // 否决）。方法体与抽取前行内闭包逐字等价
    // （行为等价重构，verify [68] 锁接线）。

    /// 拾起（驱动面入口：无窗口拾起点，几何快
    /// 照的指针原点回退被拖块自身帧中心）。
    func dragPickup() {
        dragPickup(at: nil)
    }

    /// 拾起（原 onPickup 闭包体；P-08 起引擎路
    /// 携窗口拾起点，供跨栏落点判定的指针原点）。
    /// 本体已抽 EditorModel.dragPickupCore（游
    /// 程成员块的拾起同走此单点，文本层原生化
    /// 重构 S3；行为逐字等价）。
    func dragPickup(at point: CGPoint?) {
        editor.dragPickupCore(block: block, at: point)
    }

    /// 跟手（驱动面入口：只给纵向位移，横向保
    /// 持当前值——与引擎路共用双轴核心）。
    func dragMove(_ dy: CGFloat) {
        dragMove(dx: editor.dragDx, dy: dy)
    }

    /// 跟手（原 onDrag 闭包体；P-08 起双轴）。
    /// 本体已抽 EditorModel.dragMoveCore（同
    /// dragPickupCore 注）。
    func dragMove(dx: CGFloat, dy: CGFloat) {
        editor.dragMoveCore(block: block, dx: dx, dy: dy)
    }

    /// 落位（原 onDrop 闭包体）。本体已抽
    /// EditorModel.dragDropCore（reduceMotion
    /// 由行面环境值穿入）。
    func dragDrop() {
        editor.dragDropCore(block: block,
                            reduceMotion: reduceMotion)
    }

    /// 取消（原 onCancel 闭包体）。
    func dragCancel() {
        // 任务34：手势取消走回落弹簧核心（菜
        // 单同清）；行卸载仍瞬时复位。
        editor.dragCancelCore(block: block,
                              reduceMotion: reduceMotion)
    }

    /// 行纵向偏移三态：拖拽中跟手（dragDy）、刚落位
    /// 回弹中（settleDy）、兄弟让位（dragShift）。
    /// 拾起缩放单因子（任务31）：公式单点在
    /// DragLift.uniformScale，本面只给面尺寸
    /// （收宽面 faceW/H 优先、未量到回落行
    /// 盒）——双轴异因子旧转发已退役。
    var liftUniformScale: CGFloat {
        DragLift.uniformScale(
            width: block.faceW > 0
                ? block.faceW : block.rowW,
            height: block.faceH > 0
                ? block.faceH : block.height)
    }

    /// 行级拾起框的面半径（nil = 行级不挂框）。
    /// 0.9.52 根治：与各卡真实面同源——Radius 令牌
    /// + 与呈现分支同判据的状态派生，不再独立维护
    /// 第二张表。旧表三处漂移、拾起框与面不同心
    /// （用户点名的圆角不配）：图文/混排卡真面 22
    /// 误作 32、附件常态面 32 误作 22、音乐丸态真
    /// 面胶囊误作 32。对账见 fix_card_radius.md。
    /// image 有图时面是图本体（子视图内挂）、无图
    /// 占位面即行；gallery 面是格网（子视图内挂）。
    /// 补丁债偿还批二（A-2）：音乐/链接/附件三型
    /// 的状态派生已收口 CardFace 单点（呈现分发、
    /// 呈现本体、拾起面共消费同一面型值），旧音
    /// 乐/附件两份拾起面复制判别整删——本 switch
    /// 只剩类型令牌直给面与卡片三型的面型委托。
    var liftFaceRadius: CGFloat? {
        switch block.type {
        case "quote", "callout", "codeBlock":
            return T.mdFaceRadius
        case "imgTextCard", "imageTextRow":
            return Radius.cardS
        case "video": return Radius.cardS
        case "musicCard", "link-card", "attachment":
            return cardLiftRadius
        case "image":
            // 面恒在子视图内（图本体 cardS / 空占位
            // 面 cardL 各挂各的 LiftFrame），行级恒不
            // 出框（fix_lift_spacing.md）。
            return nil
        case "gallery": return nil
        default: return 0
        }
    }

    /// 拾起框四边外扩量（留白归一，DragLift
    /// 令牌单点）：有面块（liftFaceRadius > 0，
    /// 含卡族）恒等距 liftInset 不变；无面块按
    /// 墨迹界近似归一——MD 预览以子块内容界
    /// 为墨迹界（收宽面框随内容收宽），真型
    /// 按行盒几何表（待办圆左缘 19/文尾 8、
    /// 分隔线上下 16、标题顶距+leading、列表
    /// 标记左 0）。墨迹未量到回落等距。
    var liftFrameInsets: EdgeInsets? {
        guard liftFaceRadius == 0 else { return nil }
        let box = CGSize(
            width: block.rowW > 0
                ? block.rowW : block.faceW,
            height: block.height)
        guard box.width > 0, box.height > 0 else {
            return nil
        }
        if editor.mdBranch(for: block) == "preview",
           block.mdContentW > 0 {
            return DragLift.frameInsets(
                ink: CGRect(
                    x: block.mdContentMinX,
                    y: block.mdContentMinY,
                    width: block.mdContentW,
                    height: block.mdContentH > 0
                        ? block.mdContentH
                        : box.height),
                box: box)
        }
        let ink: CGRect
        switch block.type {
        case "divider":
            ink = CGRect(x: 0, y: 16,
                         width: box.width,
                         height: max(1, box.height - 32))
        case "todo":
            ink = CGRect(x: 19, y: 8,
                         width: max(1, box.width - 27),
                         height: max(1, box.height - 16))
        case "heading":
            let top: CGFloat = block.level <= 1
                ? 28 : block.level == 2 ? 24 : 22
            ink = CGRect(x: 0, y: top,
                         width: box.width,
                         height: max(1,
                             box.height - top - 2))
        default:
            // 文本/列表/公式等：墨顶含行 leading
            // 约 6、墨底近贴盒底 2、左墨贴边。
            ink = CGRect(x: 0, y: 6,
                         width: box.width,
                         height: max(1, box.height - 8))
        }
        return DragLift.frameInsets(ink: ink,
                                    box: box)
    }

    /// 拾起框半径覆写：无面块 previewRadius；
    /// MD 预览面型（代码/引用/callout/表格）
    /// 内容界即面、半径随 MdFace 同心；有面块
    /// nil 走面半径派生。
    var liftFrameRadius: CGFloat? {
        guard liftFaceRadius == 0 else { return nil }
        if editor.mdBranch(for: block) == "preview" {
            switch editor.mdKind(for: block) {
            case "code", "quote", "callout",
                 "table":
                return T.mdFaceRadius
                    + Radius.liftInset
            default:
                return DragLift.previewRadius
            }
        }
        return DragLift.previewRadius
    }

    /// 蓝框面半径派生（fix_card_edit_chrome_
    /// lifecycle，单点）：与呈现面同令牌同判据——
    /// 面即行盒的块型直读 liftFaceRadius（与拾起
    /// 面同源的面半径表，只读不改）；面在子视图
    /// 的两型在此按呈现分支同判据给值：image 有
    /// 媒体 = 图本体 cardS、无媒体 = 空占位面
    /// cardL（与 ImageBlockView 两分支的面令牌逐
    /// 值同），gallery = 格网面 cardS（与格网裁
    /// 切同令牌）。蓝框实际半径由 EditStroke 以
    /// 同心式自本值派生，本点只给面半径。
    var editStrokeFaceRadius: CGFloat {
        if let r = liftFaceRadius { return r }
        switch block.type {
        case "image":
            return (block.fileId != nil
                || block.imageURL != nil)
                ? Radius.cardS : Radius.cardL
        case "gallery":
            return Radius.cardS
        default:
            return Radius.cardL
        }
    }

    /// 蓝框实际半径（EditStroke 同心派生同源，
    /// 自检回读 editRadius 的读面）。
    var editStrokeRadius: CGFloat {
        EditStroke.radius(face: editStrokeFaceRadius)
    }

    /// 卡片拾起面半径：面型经 CardFace.derive 单
    /// 点派生（与呈现同值），本点只把面型的半径
    /// 令牌绑到 Radius 数值（文件行面经 Radius.
    /// attachmentFile 与 AttachmentRow 行面同派
    /// 生：宽屏 cardS、常态 cardL）。
    var cardLiftRadius: CGFloat {
        switch block.cardFace.radiusToken {
        case .pill: return Radius.pill
        case .cardL: return Radius.cardL
        case .attachmentFile:
            return Radius.attachmentFile(
                wide: editor.columnsActive)
        }
    }

    var rowDragOffset: CGFloat {
        if editor.draggingId == block.id {
            // 抓握补偿同拍入偏移（件 3c）：缩放
            // 绕帧心、补偿把抓握点拉回指下。
            return editor.dragDy
                + editor.dragLiftComp.y
        }
        if editor.settleId == block.id {
            return editor.settleDy
        }
        return dragShift
    }

    /// 行横向偏移（P-08）：被拖行恒含抓握补偿
    /// x（件 3c）；跨栏跟指横移仅 inde-
    /// pendent 且跨栏几何快照在位时叠加
    /// （Web 被拖单元双轴 translate 同口径）；
    /// 单栏/flow/回退路横移不入呈现（与旧口径
    /// 一致、只余补偿分量）。
    var rowDragOffsetX: CGFloat {
        if editor.draggingId == block.id {
            var x = editor.dragLiftComp.x
            if editor.columnsActive,
               editor.twoPaneIndependent,
               editor.dragGeomActive {
                x += editor.dragDx
            }
            return x
        }
        return 0
    }

    /// M20 兄弟让位量：与 commitDrag 完全同源的落点
    /// 判定——被拖块落点越过本行时，本行反向让出被
    /// 拖块全高。P-08 起两路：跨栏几何快照在位时
    /// 落点由 DragTargetCore 指针规则给出，让位按
    /// (from, to) 文档序区间统一算（区间天然可跨
    /// 分界，两栏兄弟同式让位，与 Web 两栏 FLIP
    /// 同构）；无快照回退旧路（实测高累加、过半换
    /// 位、栏内钳制）。
    var dragShift: CGFloat {
        guard let did = editor.draggingId,
              did != block.id,
              let from = editor.blocks.firstIndex(
                  where: { $0.id == did }),
              let me = editor.blocks.firstIndex(
                  where: { $0.id == block.id })
        else { return 0 }
        if editor.columnsActive,
           editor.twoPaneIndependent,
           let to = editor.dragTargetIndex() {
            if to == from { return 0 }
            let gap: CGFloat = 6
            let dragH = (editor.blocks[from].height > 0
                ? editor.blocks[from].height : 40) + gap
            if to > from {
                return (me > from && me <= to)
                    ? -dragH : 0
            }
            return (me < from && me >= to)
                ? dragH : 0
        }
        if editor.columnsActive,
           editor.twoPaneIndependent,
           editor.blocks.count > 1 {
            let b = editor.columnBoundaryIndex
            if (from < b) != (me < b) { return 0 }
        }
        let gap: CGFloat = 6
        func h(_ i: Int) -> CGFloat {
            (editor.blocks[i].height > 0
                ? editor.blocks[i].height : 40) + gap
        }
        let dragH = h(from)
        let dy = editor.dragDy
        if dy > 0, me > from {
            var acc: CGFloat = 0
            var j = from
            while j + 1 <= me {
                let step = h(j + 1)
                if dy > acc + step / 2 {
                    acc += step
                    j += 1
                } else { break }
            }
            return j >= me ? -dragH : 0
        }
        if dy < 0, me < from {
            var acc: CGFloat = 0
            var j = from
            while j - 1 >= me {
                let step = h(j - 1)
                if -dy > acc + step / 2 {
                    acc += step
                    j -= 1
                } else { break }
            }
            return j <= me ? dragH : 0
        }
        return 0
    }

    /// 行底恒为块自身常态底、拾起期不换（0.9.50 根
    /// 治，定案 fix_drag_pickup_visual.md）：Web
    /// .mn-lifted 不给单元加底/换底，拾起反馈由
    /// LiftFrame（视觉面 ⊕4 玻璃框）+ 缩放专责。
    /// 旧实现拾起期把行盒底换成 T.glassTint——面即
    /// 行盒的块型凭空多一层白板；image/gallery 的
    /// 面在行盒内内缩 36pt，白板左右各外凸 36pt，
    /// 即真机截图的「卡片拾起多出白色背景块」（该
    /// 内缩本身已于 2026-11-28 卡内几何改判退役、
    /// 面与行盒同源，本段为 0.9.50 当时定案的历
    /// 史前提）；引
    /// 用/提示/代码块则自身淡底被白板覆盖。三型同
    /// 根、一并清零（尾巴不留）。
    var rowBackground: Color {
        switch block.type {
        case "callout": return block.calloutBg
        case "quote": return T.mdFaceBg
        case "codeBlock":
            return T.mdFaceCodeBg(
                surface: BlockStyleStore.shared
                    .tokens.codeBlock.codeSurface)
        default: return .clear
        }
    }

    /// 武装口径（0.9.49，用户纠正 + Web 对账）：全部
    /// 块型一律武装（Web pickup 对 text / atomic /
    /// composite 单元一视同仁）；仅剩两类真守卫——
    /// 正在编辑的文本块长按 = 文本选择，永不拾起；
    /// 按钮类子视图由引擎 shouldReceive 先行排除。
    /// 卡片类 0.9.49 前恒 disarmed（0.9.19 范围裁
    /// 剪、非 Web 口径）已废。卡编辑态的行另行退场
    /// （F-14）：编辑的是卡内容而非块本身，且图库
    /// 瓦的拖拽排序同为长按起手——行保持武装则同
    /// 一触点双路竞抢（拾起史三轮根治的同型病灶），
    /// 退出编辑态（点卡外）即恢复武装。
    var dragAllowed: Bool {
        editor.pickupAllowed(block)
    }

}

// ── 拖拽四入口的模型核心（文本层原生化重构
// S3 抽取）：BlockRow 四入口与游程成员块的拾
// 起（RunCoordinator 经 DragPressEngine 注册
// 回调）共用本单点——本体自 BlockRow 方法逐字
// 迁出（行为等价），行面只剩环境值（reduce-
// Motion）穿入与签名保留（verify [68] U68-4
// 锁四签名在行面）。
extension EditorModel {
    /// 拾起武装单点（2026-12-22 全删文本族拾起）：
    /// 文本族永不拾起（长按原生选区、键盘删除真
    /// 源）；卡族/codeBlock/divider/未知型保留，
    /// 卡编辑态退场不变。注册面与拾起核心共消费。
    func pickupAllowed(_ block: BlockState) -> Bool {
        !block.isTextFamily
            && !isCardEditing(block.id)
    }

    /// 拾起核心（原 BlockRow.dragPickup(at:)
    /// 本体）。
    func dragPickupCore(block: BlockState,
                        at point: CGPoint?,
                        pressStart: CFAbsoluteTime? = nil) {
        // 文本族拾起已全删（2026-12-22 裁定）：
        // 核心守卫使引擎/驱动/行面全入口同界。
        guard pickupAllowed(block) else { return }
        if draggingId == nil {
            draggingId = block.id
            // 抓握补偿（件 3c）：与几何快照同拍算
            // （帧在拾起瞬间为真值、跟手期不重算）。
            computeLiftComp(block: block, at: point)
            // 跨栏几何快照（P-08）：independent
            // 时拾起瞬间冻结各行窗口帧（让位/落
            // 位期间帧随偏移变，不可现读）；帧
            // 缺失即回退 dy 累加路 + 栏内钳制
            // （行为不劣于旧口径，模型侧记行）。
            captureDragGeom(pointer: point)
            // M21 触觉：拾起中震（Web hapticTap
            // 在 iOS Safari 不可靠，原生补齐属
            // 等价更优）。
            DragLift.Haptics.pickup()
            DiagLog.shared.log(.info,
                "DRAG pickup id=\(block.id) "
                + "type=\(block.type)")
            // 拾起收敛选区（0.9.49）：文本块拾
            // 起瞬间清本块选区/辞焦（Web pickup
            // 的 removeAllRanges 对应），防并行
            // 放开后选区长按的放大镜与拾起同屏。
            // pressStart 透传（件 3a）：游程面据
            // 会话起点戳分诊按压自创会话的辞焦。
            if convergeSelectionOnPickup(
                blockId: block.id,
                pressStart: pressStart) {
                DiagLog.shared.log(.trace,
                    "DRAG converge id=\(block.id)")
            }
            // 菜单改落位呈现（2026-12-22 212
            // 真机）：拾起期插入全屏菜单层扰动
            // 在途触点；原地松手才弹菜单、拖动
            // 落位不弹（见 dragDropCore）。
        }
    }

    /// 跟手核心（原 BlockRow.dragMove(dx:dy:)
    /// 本体）。
    func dragMoveCore(block: BlockState,
                      dx: CGFloat, dy: CGFloat) {
        if draggingId == block.id {
            dragDx = dx
            dragDy = dy
            // 转入拖动即收起拾起菜单（任一轴
            // >10px，形态 U 单层单字段；任务34
            // 淡出而非瞬消，与入场弹簧成对）。
            if abs(dx) > 10 || abs(dy) > 10 {
                if cardMenuBlockId == block.id {
                    withAnimation(.easeOut(
                        duration:
                            DragLift.menuHideDuration)) {
                        cardMenuBlockId = nil
                    }
                }
            }
            // 落点跨位刻度（任务34）：落点下标
            // 变化即选择触感，账与 commitDrag
            // 同源（dragCurrentTarget）；首帧
            // 只记账不响（拾起触感已响）。
            let prevTarget = dragTargetLogged
            logDragTargetIfChanged()
            if let t = dragCurrentTarget() {
                if prevTarget >= 0, t != prevTarget {
                    DragLift.Haptics.targetTick()
                }
                dragTargetLogged = t
            }
        }
    }

    /// 抓握补偿计算（Web liftComp，件 3c）：
    /// comp = (抓握点 − 帧心) × (1 − scale) 双
    /// 轴——缩放绕帧心时抓握点的视觉位移恰为此
    /// 量的反数、平移补回即抓握点不漂移。几何
    /// 源按面分流：游程成员 = 段盒（视图坐标）
    /// 经宿主视图窗口原点换算、宽 = 视图宽；单
    /// 块行 = BlockState 量测回写帧（faceH ≤ 0
    /// 回落 height）。点缺失（桥驱动）/帧未回写
    /// 恒零补偿（确定性回落、与旧呈现等价）。
    private func computeLiftComp(
        block: BlockState, at point: CGPoint?) {
        dragLiftComp = .zero
        guard let point else { return }
        var origin: CGPoint?
        var size: CGSize?
        if let tv = tvForBlock(block.id),
           let rc = tv.delegate as? RunCoordinator,
           let box = rc.segmentBoxes[block.id] {
            let o = tv.convert(CGPoint.zero, to: nil)
            origin = CGPoint(x: o.x,
                             y: o.y + box.top)
            size = CGSize(width: tv.bounds.width,
                          height: box.height)
        } else if block.rowMeasured,
                  block.rowW > 0 {
            origin = CGPoint(x: block.winMinX,
                             y: block.winMinY)
            size = CGSize(
                width: block.rowW,
                height: block.faceH > 0
                    ? block.faceH : block.height)
        }
        guard let origin, let size,
              size.width > 0, size.height > 0
        else { return }
        let cx = origin.x + size.width / 2
        let cy = origin.y + size.height / 2
        // 单因子（任务31）：呈现面已等比缩放，
        // 补偿双轴同因子，抓握点不漂移。
        let s = DragLift.uniformScale(
            width: size.width, height: size.height)
        dragLiftComp = CGPoint(
            x: (point.x - cx) * (1 - s),
            y: (point.y - cy) * (1 - s))
    }

    /// 落位核心（原 BlockRow.dragDrop 本体）。
    func dragDropCore(block: BlockState,
                      reduceMotion: Bool) {
        if draggingId == block.id {
            let dy = dragDy
            let dx = dragDx
            // 补偿 y 在 commitDrag 清零前留存：
            // 落位回弹的起点 = 拖尾偏移 + 补偿
            // （呈现面在拖拽期以此合成值显示、
            // 起点不同值即跳帧，件 3c）。
            let compY = dragLiftComp.y
            commitDrag()
            DragLift.Haptics.drop()
            if abs(dx) <= 10, abs(dy) <= 10 {
                withAnimation(DragLift.menuSpring) {
                    cardMenuBlockId = block.id
                }
                DiagLog.shared.log(.info,
                    "DRAG menu show id=\(block.id) "
                    + "src=editor-drag")
            }
            // M20 落位回弹：数据已重排，块在新
            // 位以拖尾偏移为起点弹簧归零。
            let startDy = dy + compY
            if startDy != 0 {
                settleId = block.id
                settleDy = startDy
                DispatchQueue.main.async {
                    if reduceMotion {
                        self.settleDy = 0
                    } else {
                        withAnimation(
                            DragLift.settleSpring) {
                            self.settleDy = 0
                        }
                    }
                }
                DispatchQueue.main
                    .asyncAfter(deadline: .now()
                        + 0.35) {
                    if self.settleId == block.id {
                        self.settleId = nil
                    }
                }
            }
        }
    }

    /// 取消回落核心（任务34）：系统取消/失败
    /// 时块自拖尾偏移弹簧回原位（与落位回弹
    /// 同参 settleSpring），旧路 clearDragState
    /// 瞬时清零令块跳帧回位、与落位手感分叉。
    /// 行卸载/驱动复位仍走 clearDragState 瞬时
    /// 路（视图已不在场、动画无消费方）。
    func dragCancelCore(block: BlockState,
                        reduceMotion: Bool) {
        guard draggingId == block.id else {
            clearDragState(for: block.id)
            return
        }
        let startDy = dragDy + dragLiftComp.y
        clearDragState(for: block.id)
        DragLift.Haptics.cancel()
        DiagLog.shared.log(.trace,
            "DRAG cancel settle id=\(block.id) "
            + "dy=\(Int(startDy))")
        guard startDy != 0 else { return }
        settleId = block.id
        settleDy = startDy
        DispatchQueue.main.async {
            if reduceMotion {
                self.settleDy = 0
            } else {
                withAnimation(DragLift.settleSpring) {
                    self.settleDy = 0
                }
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.35) {
            if self.settleId == block.id {
                self.settleId = nil
            }
        }
    }
}

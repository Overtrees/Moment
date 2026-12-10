import SwiftUI
import UIKit

// ── 拾起缩放/运动/触感令牌单点（自 MomentDrag.swift
// 拆出，任务34 体量锁；消费面见各调用点）──

/// 拾起缩放单点（Web liftScaleFor 逐值同规）：
/// dim 方向缩小后恰内收 LIFT_INSET×2 = 8，scale
/// = max((dim−8)/dim, 0.9)；量测未到（dim ≤ 0）
/// 回退 0.97。全部拾起呈现面（BlockRow 活视图 /
/// 游程快照浮层 / 抓握补偿 / 桥探针期望）共用本
/// 点、不再各持公式副本（fix_native_123_
/// verdicts_20261205 件 3c 收敛）。
enum DragLift {
    static func scale(for dim: CGFloat) -> CGFloat {
        dim > 0 ? max((dim - 8) / dim, 0.9) : 0.97
    }

    /// 单因子等比缩放（任务31，2026-12-09 用户
    /// 真机判读）：双轴异因子下高 < 80 的块纵轴
    /// 恒钳 0.9、横轴约 0.98，字形相对压扁约
    /// 8%「扁扁的」；游程快照面已先行单因子
    /// （RunRow 件 3b），BlockRow 活视图与抓握
    /// 补偿同病未收。统一取双轴之小者：因子随
    /// 块高/面宽动态派生（高 > 80 后随高递增
    /// 趋 1、窄面随宽），纵横比恒等、内部度量
    /// 与源逐值同比例，预览高 = 块高 × 因子。
    static func uniformScale(width: CGFloat,
                             height: CGFloat)
        -> CGFloat {
        min(scale(for: width), scale(for: height))
    }

    // ── 拾起预览留白令牌单点（2026-12-09 用户真机
    // 图证：待办预览文本贴底、顶留白偏大、右空
    // 大片）──
    // 定因：拾起框恒为「视觉面 ⊕ 4」，有面块
    // （引用/callout/代码/卡）面内已有 14/10-12
    // 内距故观感正常；无面块（文本/标题/待办/
    // 列表/分隔线/公式等）面即行盒/段盒，盒内
    // 墨迹四边内距天然不对称——段盒顶含段间
    // gap 6 + 行盒上 leading（墨顶距盒顶约
    // 15）、盒底墨迹近贴（约 0）、短行右空整
    // 行宽。框只外扩 4 必然顶大底小右空。
    // 根治：无面块拾起框按墨迹界归一——框四边
    // 距墨迹恒 previewPadH/V（与有面块墨距框
    // 18/14-16 同族略收），短行框随墨收宽；
    // 有面块维持面 ⊕ liftInset 不变（卡冻结面
    // 零触碰）。Web drag.js 同值同式。
    /// 无面块墨迹→框横向留白。
    static let previewPadH: CGFloat = 12
    /// 无面块墨迹→框纵向留白。
    static let previewPadV: CGFloat = 10
    /// 无面块拾起框半径（面半径 0 + 4 的旧小
    /// 圆角与新留白不配，取 MdFace 18 同族收
    /// 一档）。
    static let previewRadius: CGFloat = 14

    /// 拾起框四边外扩量（正 = 框在盒外、负 =
    /// 框内收进盒内空白带）。ink = 墨迹界（盒
    /// 坐标系）；nil（有面块/墨迹未量到）回落
    /// 恒外扩 liftInset。内收恒放开（fix_
    /// plain_text_enter_sync，用户短行右留
    /// 白 177px 椭圆长条）：旧钳制内收下限
    /// -pad*4（横 -48），短行右空白 225 时
    /// trailing 只内收 48、框右缘距墨 177，
    /// 框随墨收宽失效。墨迹先裁进盒内（异常
    /// 界防翻转的真守卫），其后四边恒 pad-
    /// 空白带精确值：框宽恒 = 墨宽+2*padH、
    /// 框高恒 = 墨高+2*padV，由构造保证不
    /// 翻转；外扩上钳 pad 保留（墨贴边时框
    /// 边恒在墨外 pad）。Web drag.js 同式。
    static func frameInsets(ink: CGRect?,
                            box: CGSize)
        -> EdgeInsets {
        let d = Radius.liftInset
        guard let ink, ink.width > 0,
              ink.height > 0, box.width > 0,
              box.height > 0 else {
            return EdgeInsets(top: d, leading: d,
                              bottom: d, trailing: d)
        }
        let clipped = ink.intersection(CGRect(
            origin: .zero, size: box))
        guard !clipped.isNull,
              clipped.width > 0,
              clipped.height > 0 else {
            return EdgeInsets(top: d, leading: d,
                              bottom: d, trailing: d)
        }
        return EdgeInsets(
            top: min(previewPadV - clipped.minY,
                     previewPadV),
            leading: min(
                previewPadH - clipped.minX,
                previewPadH),
            bottom: min(
                previewPadV
                    - (box.height - clipped.maxY),
                previewPadV),
            trailing: min(
                previewPadH
                    - (box.width - clipped.maxX),
                previewPadH))
    }

    // ── 拾起运动/触感令牌单点（任务34 打磨）──
    // 全拾起面（BlockRow/游程快照/菜单/落位回
    // 弹/取消回落）共用本组参数，不再各持字面
    // 量——双面手感分叉的根源即参数散写。Web
    // 对应规格见 docs/reports/
    // pickup_polish_spec_20261209.md。
    /// 长按武装时长（Web 触摸 480ms 同值）。
    static let pressDuration: TimeInterval = 0.48
    /// 按压充能终值亮度（Web .mn-pressing
    /// brightness 0.97→0.92 的 iOS 等价：0→-0.08
    /// 线性充能，拾起瞬间由升起接棒）。
    static let pressChargeBrightness: Double = -0.08
    /// 升起/放下缩放弹簧。
    static var liftSpring: Animation {
        .spring(response: 0.22, dampingFraction: 0.8)
    }
    /// 兄弟让位曲线（Web --motion-reorder 同值）。
    static var shiftCurve: Animation {
        .timingCurve(0.22, 0.61, 0.36, 1,
                     duration: 0.26)
    }
    /// 落位/取消回落弹簧（两路同参，取消不再
    /// 瞬时复位跳帧）。
    static var settleSpring: Animation {
        .spring(response: 0.26, dampingFraction: 0.82)
    }
    /// 拾起菜单入场弹簧（缩放+淡入，锚块缘）。
    static var menuSpring: Animation {
        .spring(response: 0.28, dampingFraction: 0.86)
    }
    /// 菜单转入拖动收起时长。
    static let menuHideDuration: TimeInterval = 0.15

    /// 触感分档单点：拾起中、落位/取消轻、
    /// 落点跨位选择刻度、删除通知。生成器即
    /// 用即弃与旧两处同式，prepare 在武装期
    /// 预热（pressArm 调 preparePickup）。
    enum Haptics {
        private static var pickupGen:
            UIImpactFeedbackGenerator?
        static func preparePickup() {
            let g = UIImpactFeedbackGenerator(
                style: .medium)
            g.prepare()
            pickupGen = g
        }
        static func pickup() {
            if let g = pickupGen {
                g.impactOccurred()
                pickupGen = nil
            } else {
                UIImpactFeedbackGenerator(
                    style: .medium).impactOccurred()
            }
        }
        static func drop() {
            UIImpactFeedbackGenerator(style: .light)
                .impactOccurred()
        }
        static func cancel() {
            UIImpactFeedbackGenerator(style: .light)
                .impactOccurred()
        }
        static func targetTick() {
            UISelectionFeedbackGenerator()
                .selectionChanged()
        }
        static func delete() {
            UINotificationFeedbackGenerator()
                .notificationOccurred(.warning)
        }
    }
}

/// 墨迹扫描（第六合流自 MomentEditorRunLayout
/// 迁入守体量锁，拾起留白归一量测单点）。
extension RunCoordinator {
    /// 内容墨量 + 墨迹界（快照内容断言与拾起
    /// 预览留白归一的量测单点）：图按 1/4 步
    /// 进降采样入位图、计 alpha > 8 的采样点
    /// 并求其包围盒（pt，盒坐标系）——字形/
    /// 面饰/缘饰任一类内容在位即非零量级，
    /// 纯透明图恒 0 且界 nil。墨迹界供
    /// DragLift.frameInsets 把无面块拾起框四
    /// 边归一到墨外恒定留白。
    static func inkScan(
        _ image: UIImage)
        -> (count: Int, rect: CGRect?) {
        guard let cg = image.cgImage,
              cg.width > 0, cg.height > 0
        else { return (0, nil) }
        let sw = max(1, cg.width / 4)
        let sh = max(1, cg.height / 4)
        guard let ctx = CGContext(
            data: nil, width: sw, height: sh,
            bitsPerComponent: 8, bytesPerRow: sw * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return (0, nil) }
        ctx.draw(cg, in: CGRect(
            x: 0, y: 0, width: sw, height: sh))
        guard let data = ctx.data else {
            return (0, nil)
        }
        let px = data.bindMemory(
            to: UInt8.self, capacity: sw * sh * 4)
        var n = 0
        var minX = sw, minY = sh, maxX = -1, maxY = -1
        for y in 0..<sh {
            for x in 0..<sw
            where px[(y * sw + x) * 4 + 3] > 8 {
                n += 1
                if x < minX { minX = x }
                if x > maxX { maxX = x }
                if y < minY { minY = y }
                if y > maxY { maxY = y }
            }
        }
        guard n > 0 else { return (0, nil) }
        // 采样格 → pt：图 pt 尺寸 / 采样尺寸。
        let sx = image.size.width / CGFloat(sw)
        let sy = image.size.height / CGFloat(sh)
        let rect = CGRect(
            x: CGFloat(minX) * sx,
            y: CGFloat(minY) * sy,
            width: CGFloat(maxX - minX + 1) * sx,
            height: CGFloat(maxY - minY + 1) * sy)
        return (n, rect)
    }
}

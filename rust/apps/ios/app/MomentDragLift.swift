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

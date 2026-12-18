// ── 首页网格卡左滑揭示面（线 V SZ216 体量拆分
// 自 MomentHomeMultiSelect.swift 迁出；Multi-
// GridCardTail 修饰器本体仍在原文件转调本面）──
import Foundation
import SwiftUI
import UIKit

/// 网格卡左滑揭示状态（单卡一份，Face 以
/// StateObject 持有）：拖拽位移/揭示态/轴向
/// 锁定/吸附起时（动画时长量测）。
final class GridCardSwipeState: ObservableObject {
    @Published var dragX: CGFloat = 0
    @Published var revealed = false
    var axis = 0
    /// 上帧位移幅值与本拖拽定轴行已记标记：
    /// DragGesture 被取消时 onEnded 不调用，
    /// axis 靠新拖拽检测复位（幅值回落判据）。
    var prevMag: CGFloat = 0
    var axisLogged = false
    var snapStart: Date?
}

struct MultiGridCardFace<Content: View>: View {
    let memo: MemoItem
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject var store: MultiSelectStore
    let expand: (() -> Void)?
    let onOpen: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void
    @ViewBuilder let content: () -> Content

    @StateObject private var swipe = GridCardSwipeState()

    /// 左滑钮宽（与原生 swipeActions 单钮同
    /// 值 74，双钮相贴、置顶内删除贴尾缘）。
    private static var btnW: CGFloat { 74 }
    private var revealW: CGFloat { Self.btnW * 2 }
    /// 吸附弹簧（原生量级约 0.3s、不过冲）。
    private static var snapAnim: Animation {
        .spring(response: 0.32,
                dampingFraction: 0.88)
    }

    private var shownW: CGFloat {
        min(revealW, max(0, -swipe.dragX))
    }

    private func closeReveal() {
        // 收起落点同步复位轴向（取消残留不带
        // 入下一次拖拽）。
        swipe.axis = 0
        swipe.axisLogged = false
        swipe.prevMag = 0
        guard swipe.revealed || swipe.dragX != 0
        else { return }
        if store.gridRevealId == memo.id {
            store.gridRevealId = nil
        }
        swipe.snapStart = Date()
        withAnimation(Self.snapAnim) {
            swipe.revealed = false
            swipe.dragX = 0
        } completion: {
            settled()
        }
        DiagLog.shared.log(.info,
            "HOME grid swipe close id=\(memo.id)"
            + " src=grid")
    }

    private func settled() {
        guard let t0 = swipe.snapStart else { return }
        swipe.snapStart = nil
        let ms = Int(Date().timeIntervalSince(t0)
                     * 1000)
        DiagLog.shared.log(.info,
            "HOME grid swipe settled id=\(memo.id)"
            + " ms=\(ms) src=grid")
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                swipeButton(
                    title: memo.pinned
                        ? Lang.t("action.unpin")
                        : Lang.t("action.pin"),
                    icon: memo.pinned
                        ? Icons.pinSlash : Icons.pin,
                    color: .orange) {
                    closeReveal()
                    onPin()
                }
                swipeButton(
                    title: Lang.t("action.delete"),
                    icon: Icons.trash,
                    color: T.danger) {
                    closeReveal()
                    onDelete()
                }
            }
            .frame(width: shownW)
            .clipShape(RoundedRectangle(
                cornerRadius: Radius.grid))
            // 揭示未开时钮不入辅助功能树（卡面覆
            // 盖）；等价动作经卡面
            // accessibilityActions 承担。
            .accessibilityHidden(shownW == 0)
            card
                .offset(x: swipe.dragX)
        }
        // 卡面左移按格界裁剪（原生 List 单元
        // 同口径）：不溢出格外、不压相邻卡；
        // 内容卡无投影，裁剪不损卡面。
        .clipShape(RoundedRectangle(
            cornerRadius: Radius.grid))
        // 与 ScrollView 纵滚同时仲裁：纵向占
        // 优时滚动照常（卡面拖拽不吞滚动），
        // 横向占优时本手势捕获揭示。
        .simultaneousGesture(swipeDrag)
        .onChange(of: store.active) { _, _ in
            closeReveal()
        }
        .onChange(of: store.gridRevealId) { _, new in
            if new != memo.id {
                closeReveal()
            }
        }
    }

    private var card: some View {
        content()
            .contentShape(Rectangle())
            .onTapGesture {
                if store.gridRevealId != nil {
                    // 点按他处收起（原生同行为）：
                    // 任一卡揭示开时点按只收起、
                    // 不打开/不勾选。
                    store.gridRevealId = nil
                    closeReveal()
                } else if store.active {
                    store.toggleFromRow(id: memo.id)
                } else if let expand {
                    expand()
                } else {
                    onOpen()
                }
            }
            .onLongPressGesture(
                minimumDuration: 0.45,
                maximumDistance: 12) {
                if !store.active {
                    store.enterFromRow(id: memo.id)
                }
            } onPressingChanged: { pressing in
                if !store.active {
                    store.pressingId = pressing
                        ? memo.id : nil
                }
            }
            // 选中高亮挂卡面形状层（Selection-
            // Tint 单点、方卡半径 grid 与卡面
            // glassCard 同值；旧裸 Color 矩形底
            // 已退役，见 MultiListRowTail 同注）。
            .selectionTint(
                store.selection.contains(memo.id),
                radius: Radius.grid)
            // 勾选框改位让位（同 MultiListRowTail
            // 口径）：卡本体左内缩 32、右缘不动，
            // 勾选框居让位带内垂直居中；同弹簧。
            .padding(.leading, store.active ? 32 : 0)
            .overlay(alignment: .leading) {
                if store.active {
                    MultiCheckCircle(
                        selected: store.selection
                            .contains(memo.id))
                        .accessibilityHidden(true)
                }
            }
            .scaleEffect(
                store.pressingId == memo.id ? 0.98 : 1)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.pressingId)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.selection)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.active)
            .accessibilityActions {
                Button {
                    onPin()
                } label: {
                    Text(memo.pinned
                         ? Lang.t("action.unpin")
                         : Lang.t("action.pin"))
                }
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Text(Lang.t("action.delete"))
                }
                if !store.active {
                    Button {
                        store.enterFromRow(
                            id: memo.id)
                    } label: {
                        Text(Lang.t(
                            "list.multi_select"))
                    }
                }
            }
    }

    private func swipeButton(
        title: String, icon: String,
        color: Color,
        action: @escaping () -> Void) -> some View {
        let w = shownW / 2
        let iconP = min(1, max(0, w / 24))
        let labelP = min(1, max(0, (w - 28) / 24))
        return Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(FontFactory.font(
                        size: 17, weight: .bold))
                    .opacity(iconP)
                    .accessibilityHidden(true)
                Text(title)
                    .font(FontFactory.font(
                        size: 13, weight: .regular))
                    .opacity(labelP)
                    .lineLimit(1)
            }
            .foregroundStyle(T.onAccent)
            .frame(width: w)
            .frame(maxHeight: .infinity)
            .background(color)
            .clipped()
        }
        .buttonStyle(.plain)
        // 钮名显式单点：图标+文字组合标签会拼
        // 入符号名，辅助功能与景判读均认纯标题。
        .accessibilityLabel(title)
        .disabled(shownW < revealW - 1)
    }

    /// 橡皮筋：揭示宽内 1:1 跟指，超出按
    /// 0.35 阻尼衰减、钳在揭示宽外 48 内
    /// （原生 overscroll 曲线同型）。
    private func rubber(_ raw: CGFloat) -> CGFloat {
        if raw >= -revealW { return min(0, raw) }
        return max(-revealW - 48,
                   -revealW + (raw + revealW) * 0.35)
    }

    private var swipeDrag: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { v in
                let dx = v.translation.width
                let dy = v.translation.height
                let mag = max(abs(dx), abs(dy))
                // 新拖拽检测复位：上次拖拽被取消
                // （onEnded 未调用）时 axis 残留；
                // 本帧幅值回落至 <30 且较上帧跌
                // 超 40 即新拖拽，先复位再定轴。
                if swipe.axis != 0, mag < 30,
                   mag < swipe.prevMag - 40 {
                    swipe.axis = 0
                    swipe.axisLogged = false
                }
                swipe.prevMag = mag
                if swipe.axis == 0 {
                    if abs(dx) < 10 && abs(dy) < 10 {
                        return
                    }
                    // 横向优先判向（斜向首段不误
                    // 锁纵轴，与原生滚动仲裁同向）。
                    swipe.axis = abs(dx) >= abs(dy)
                        ? 1 : 2
                    // L1 决策行：定轴时刻记一行
                    // （每拖拽至多一行），拒绝路径
                    // 在 Diag 可读断点。
                    if !swipe.axisLogged {
                        swipe.axisLogged = true
                        DiagLog.shared.log(.info,
                            "HOME grid swipe axis="
                            + "\(swipe.axis)"
                            + " id=\(memo.id)"
                            + " src=grid")
                    }
                } else if swipe.axis == 2,
                          abs(dx) > 30,
                          abs(dx) > abs(dy) * 1.5 {
                    // 首段斜向误锁纵轴后横向明
                    // 显占优时改锁横轴（真手指拖
                    // 拽轨迹同口径恢复）。
                    swipe.axis = 1
                }
                guard swipe.axis == 1 else { return }
                let base: CGFloat = swipe.revealed
                    ? -revealW : 0
                swipe.dragX = rubber(base + dx)
            }
            .onEnded { v in
                defer {
                    swipe.axis = 0
                    swipe.axisLogged = false
                    swipe.prevMag = 0
                }
                guard swipe.axis == 1 else { return }
                let base: CGFloat = swipe.revealed
                    ? -revealW : 0
                // 吸附判据：预测终点过揭示宽半
                // 即开（位移过半与 flick 速度同
                // 入预测量，原生同口径）。
                let predicted = base
                    + v.predictedEndTranslation.width
                let open = predicted < -revealW / 2
                swipe.snapStart = Date()
                if open {
                    store.gridRevealId = memo.id
                    withAnimation(Self.snapAnim) {
                        swipe.revealed = true
                        swipe.dragX = -revealW
                    } completion: {
                        settled()
                    }
                    DiagLog.shared.log(.info,
                        "HOME grid swipe open"
                        + " id=\(memo.id)"
                        + " w=\(Int(revealW))"
                        + " src=grid")
                } else {
                    closeReveal()
                }
            }
    }
}


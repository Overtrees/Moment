// 编辑页页眉完成胶囊分册（SZ216 体量锁拆分：
// MomentEditorHeader.swift 1047>1000，完成展开派生与
// 完成胶囊整段迁出为 EditorHeaderView extension，
// 纯搬移零行为变更；跨文件共用面 f22/duo/
// toggleEditorMenu 随迁改 internal）。
import Foundation
import SwiftUI
import UIKit

extension EditorHeaderView {

/// 完成胶囊展开派生（单点）：键盘可见且无更高层
/// 浮层/手势占用时展开。抑制格（状态矩阵，定案
/// impl_editor_done_capsule.md）：菜单/导出面板
/// 在位（showMenu/showExport）、背景底表在位
/// （showBgSheet）、拖拽拾起中（draggingId）、
/// 拾起菜单在位（cardMenuBlockId，形态 U 后全块
/// 型单字段）——这些浮层都在页眉之上或接管手
/// 势，完成段一律抑制、胶囊保持圆钮（点 ••• 开
/// 菜单时胶囊同拍缩回、面板自上方盖入，无稳态重
/// 叠）。斜杠面板与链接表单不抑制：同属编辑会
/// 话，完成即既有失焦链的确定性出口（与旧键盘
/// 上方工具栏钮在位时的可达口径一致）。
/// 沿革：0.9.123 件 1 曾将 ✓ 迁键盘附件条、本
/// 派生降为桥面状态记账；用户 2026-12-06 装机
/// 裁定 ✓ 改回原位——胶囊展开呈现恢复，本派生
/// 复任呈现单源（桥面 expanded 读与记行不变）。
var doneExpanded: Bool {
    ui.kbVisible
        && !ui.showMenu && !ui.showExport
        && !ui.showBgSheet
        && editor.draggingId == nil
        && editor.cardMenuBlockId == nil
}

/// 尾随竖向胶囊（用户 2026-11-27 规格、
/// 2026-12-06 装机裁定恢复）：••• 圆钮与键盘
/// 态「完成」同容器变形——键盘弹起时圆钮向下
/// 延展成竖向胶囊（上段 •••、下段打勾），点勾
/// 收键盘、胶囊随键盘落下缩回圆钮。单容器单
/// 玻璃面：宽恒 46（玻璃钮直径）、帧高 46↔92
/// 动画、顶锚定（容器帧 .top 对齐 + 页眉
/// HStack .top 对齐，••• 段一像素不动、只向下
/// 生长），展开高 = 两段各 46 同径相接（段间
/// 0、无分隔线）；玻璃半径 999 在宽 46 下钳为
/// 23，圆↔胶囊随高连续变形，GlassCard 的
/// clipShape 同步裁切下段。勾淡入滞后于高度
/// 动画（展开延迟 0.1s 起淡、0.15s 完），收起
/// 反序（勾无延迟先淡出、高度随后缩）。浮层
/// 不占位：页眉本身是 EditorView ZStack 的悬
/// 浮层，胶囊增高不推正文；右边距 = 页眉横距
/// 16（与圆钮现行一致），z 序在正文之上、菜
/// 单面板之下（ZStack 序）。done 走 finish-
/// EditingSession 单点（0.9.123 自 Header 迁
/// EditorModel 的具名入口、与 122 本地
/// finishEditing 逐项同体）。
var moreCapsule: some View {
    let expanded = doneExpanded
    return VStack(spacing: 0) {
        Button {
            toggleEditorMenu()
        } label: {
            Image(systemName: Icons.ellipsis)
                // 无障碍标签（G-9）：既有 editor.
                // menu_aria 键此前零消费。
                .accessibilityLabel(
                    Lang.t("editor.menu_aria"))
                // 字形封顶（impl_dt_layout_resilience）：
                // 椭圆字形宽 ≈ 1.0em，f22 在大字号档达
                // ≈69pt、超 46 槽且玻璃 clipShape 裁切
                // 两侧圆点——封顶 34（字形 ≈34 宽、槽
                // 内余量 6/侧），帧公式 46↔92 不动、
                // 默认档逐值不变（22 < 34 不触发）。
                .font(FontFactory.font(
                              size: min(f22, 34)
                                  * duo.chromeScale,
                              weight: .bold))
                .foregroundStyle(T.textMain)
                .frame(width: 46 * duo.chromeScale,
                       height: 46 * duo.chromeScale)
                .contentShape(Rectangle())
        }
        // ••• 钮帧量测（自检 editor.moreBtn 面
        // frame 通道）：非 @Published 回写，不
        // 触发重演算，与 menuPanelFrame 同纪律。
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear {
                        ui.moreBtnFrame =
                            geo.frame(in: .global)
                        ui.moreBtnLocalFrame =
                            geo.frame(in: .named(
                                "editorChain"))
                    }
                    .onChange(
                        of: geo.frame(in: .global)
                    ) { f in
                        ui.moreBtnFrame = f
                        ui.moreBtnLocalFrame =
                            geo.frame(in: .named(
                                "editorChain"))
                    }
            }
        }
        Button {
            editor.finishEditingSession()
        } label: {
            CheckmarkGlyph()
                .stroke(T.textMain, style: StrokeStyle(
                    lineWidth: 2.8 * duo.chromeScale,
                    lineCap: .round,
                    lineJoin: .round))
                .frame(width: 22 * duo.chromeScale,
                       height: 22 * duo.chromeScale)
                .frame(width: 46 * duo.chromeScale,
                       height: 46 * duo.chromeScale)
                .contentShape(Rectangle())
        }
        .opacity(expanded ? 1 : 0)
        .allowsHitTesting(expanded)
        .accessibilityHidden(!expanded)
        .accessibilityLabel(Lang.t("editor.done_aria"))
        .animation(.easeInOut(duration: 0.15)
            .delay(expanded ? 0.1 : 0),
                   value: expanded)
    }
    .frame(width: 46 * duo.chromeScale,
           height: (expanded ? 92 : 46)
               * duo.chromeScale,
           alignment: .top)
    // 自检驱动注册（U4a）：完成胶囊面——done 走
    // finishEditingSession 具名入口（与勾钮同
    // 一体），expanded 读 doneExpanded 派生单
    // 源、kbVisible 读键盘通知单点写位（EDT-09
    // 断言源）。
    .background(UITestAnchor(providesFrame: false) {
        UITestSurfaceEntry(
            id: "editor.doneCapsule",
            kind: "capsule", instance: "-",
            actions: [
                "done": { _ in
                    editor.finishEditingSession()
                },
            ],
            state: [
                "expanded": {
                    doneExpanded ? "true" : "false"
                },
                "kbVisible": {
                    ui.kbVisible ? "true" : "false"
                },
            ])
    })
    .glassControl(radius: Radius.pill)
    .animation(.easeInOut(duration: 0.25),
               value: expanded)
    .onChange(of: expanded) { ex in
        // 完成胶囊升降为 L1 会话决策点，info
        // 常开（线 BU：原 trace 挂 L3 流水开关，
        // 非事件靠 Diag 读不出，改判常开）。
        DiagLog.shared.log(.info,
            "EDIT donecapsule \(ex ? "expand" : "collapse") src=editor-capsule")
    }
    // 自检驱动注册：••• 钮面锚点随胶囊挂载
    // ——frame 读 moreBtnFrame 量测通道（真点
    // 坐标认实测帧），tap 与页眉钮同写
    // ui.showMenu 一个状态位。
    .background(moreBtnAnchor)
}

/// ••• 钮面锚点（editor.moreBtn）：帧量测
/// 通道 + tap 动作（与 toggleEditorMenu 同
/// 写 showMenu 单状态位）。
var moreBtnAnchor: some View {
    UITestAnchor(providesFrame: true) {
        UITestSurfaceEntry(
            id: "editor.moreBtn", kind: "button",
            instance: "-",
            frameInWindow: { ui.moreBtnFrame },
            actions: [
                "tap": { _ in
                    ui.showMenu.toggle()
                },
            ],
            state: [
                "open": {
                    ui.showMenu ? "true" : "false"
                },
            ])
    }
}

}


/// 帧量测修饰器（自检真点通道）：把宿主面
/// .global 帧回写闭包，非 @Published 量测
/// 纪律（与 menuPanelFrame 同型）。
struct FrameMeasure: ViewModifier {
    let report: (CGRect) -> Void
    func body(content: Content) -> some View {
        content.background {
            GeometryReader { geo in
                Color.clear
                    .onAppear {
                        report(geo.frame(in: .global))
                    }
                    .onChange(
                        of: geo.frame(in: .global)
                    ) { f in
                        report(f)
                    }
            }
        }
    }
}

/// 无文本面打开收键盘呈现层单点
/// （fix_ios_editor_popup_kb）：全部入口经
/// 状态位收口，不逐钮打补丁；文本 adjunct
/// （斜杠/原子/链接/标题/音乐 URL）不在列。
struct SurfaceKbDismiss: ViewModifier {
    let editor: EditorModel
    @ObservedObject var ui: EditorView.EditorUI
    func body(content: Content) -> some View {
        content
            .onChange(of: ui.showMenu) { o in
                if o { editor
                    .dismissKeyboardForSurface(
                        reason: "menu") } }
            .onChange(of: ui.showBgSheet) { o in
                if o { editor
                    .dismissKeyboardForSurface(
                        reason: "bgSheet") } }
            .onChange(of: ui.showExport) { o in
                if o { editor
                    .dismissKeyboardForSurface(
                        reason: "export") } }
            .onChange(of: ui.showAttachChoice) { o in
                if o { editor
                    .dismissKeyboardForSurface(
                        reason: "attach") } }
            .onChange(of: ui.showAvatarChoice) { o in
                if o { editor
                    .dismissKeyboardForSurface(
                        reason: "avatar") } }
            .onChange(of: ui.showAvatarPicker) { o in
                if o { editor
                    .dismissKeyboardForSurface(
                        reason: "avatarPicker") } }
            .onChange(of: ui.shareURL) { u in
                if u != nil { editor
                    .dismissKeyboardForSurface(
                        reason: "share") } }
    }
}

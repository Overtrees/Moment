// 编辑页 MD 悬浮条承载面（SZ216 体量拆分自
// MomentEditorMenus.swift 迁出，纯搬移零行
// 为变更）：mdBarLayer 悬浮胶囊层、底距认
// kbHeight+kbCapsuleGap 令牌（extension
// EditorView）。
import Foundation
import SwiftUI
import UIKit

extension EditorView {

    /// MD 悬浮条（恢复 122 mdBarLayer 形态、
    /// 用户 2026-12-06 裁定）：胶囊控件本身悬
    /// 浮于系统键盘上方、无条形底衬——有非零
    /// 选区 = 套用项胶囊横滑条（项集 = 基础组，
    /// 普查 F6；点项 applySlashFromSelection
    /// 套用不丢选区）；仅光标 = 样式钮胶囊开
    /// 浏览面板（openSlashBrowse、入口③）。呈
    /// 现条件与 122 同：编辑会话在位 ∧ 斜杠面
    /// 板未开 ∧ 原子面板未开（两面板在位时条
    /// 均让位，2026-12-28 双栏审计：原子面板
    /// 期胶囊与面板重叠），挂载点在
    /// EditorView 本体 ZStack、显隐随键盘（宿
    /// 主层以 kbVisible 把关）。
    /// 停靠：底距认 EditorUI.kbHeight（键盘与
    /// 窗重叠高，KeyboardFrameFact 单点喂入、
    /// 不认帧高本身），
    /// 胶囊外框底边紧贴键盘顶（间距 ≤1，用户
    /// 2026-12-08 裁定；选中态套用条同层同口
    /// 径）；层帧显式满幅（Spacer 顶底定位有
    /// 据）。本层必须忽略键盘与容器底安全区
    /// ——kbHeight 帧高已含主屏指示条区，宿主
    /// ZStack 若再计容器 bottom inset（34）会
    /// 双计、胶囊距键盘约 40（模拟器量测实
    /// 证）；contentArea 已单独免疫，条须自身
    /// 双免疫才能让 kbHeight 按满屏语义生效。
    var mdBarLayer: some View {
        Group {
            // 底位单占（线E F1/F3）：面板会话
            // （含链接表单）/查找栏在位时让位，
            // 标题期认输入带单谓词不呈现；正文
            // 焦点为斜杠功能面自有要求。
            if !editor.panelSessionActive,
               !ui.showFind,
               editor.inputBandActive(
                   kbVisible: ui.kbVisible,
                   titleFocused:
                       ui.titleControl.focused),
               editor.editingBlockId != nil
                || editor.focusBlockId != nil {
                VStack(spacing: 0) {
                    Spacer()
                    Group {
                        if editor.liveSelHasRange {
                            // 选中态工具栏整体居中、固
                            // 定显示 4 个控件、其余横滑
                            // 同样固定 4 个（用户
                            // 2026-12-08 裁定）：单控件
                            // 定宽 = 可用宽四等分（封顶
                            // 96），容器宽恒 4 控件 +
                            // 3 间距并居中，第五个起横
                            // 向滚动进入同一 4 槽位。
                            let slotW = min(
                                96 * duoChrome.chromeScale,
                                max(64 * duoChrome.chromeScale,
                                    (ui.viewW - 20 - 18)
                                        / 4))
                            ScrollView(.horizontal,
                                       showsIndicators:
                                        false) {
                                HStack(spacing: 6) {
                                    ForEach(
                                        SlashCmds.all
                                            .filter {
                                                $0.group == 0
                                            },
                                        id: \.act) {
                                        cmd in
                                        Button {
                                            editor
                                                .applySlashFromSelection(
                                                    cmd.act)
                                        } label: {
                                            HStack(
                                                spacing: 4) {
                                                // 标题三项图标
                                                // 乘 iconScale
                                                // 字号梯度（与
                                                // 斜杠行同单源，
                                                // 2026-12-11
                                                // 裁定4：此前三
                                                // 项同呈 AA 同
                                                // 号无别）；其余
                                                // 项 iconScale
                                                // 恒1不变。
                                                Image(
                                                    systemName:
                                                        cmd.icon)
                                                    .font(FontFactory
                                                        .font(
                                                            size: f13 * duoChrome.chromeScale * cmd.iconScale,
                                                            weight: .regular))
                                                Text(cmd
                                                    .title)
                                                    .lineLimit(1)
                                                    .minimumScaleFactor(0.8)
                                            }
                                            .font(FontFactory
                                                .font(
                                                    size: f13 * duoChrome.chromeScale,
                                                    weight: .regular))
                                            .foregroundStyle(
                                                T.textMain)
                                            .padding(
                                                .horizontal,
                                                10)
                                            .padding(
                                                .vertical,
                                                6 * duoChrome.chromeScale)
                                            .frame(width: slotW)
                                            .glassControl(
                                                radius:
                                                    Radius.pill)
                                        }
                                        .buttonStyle(
                                            .plain)
                                    }
                                }
                                .padding(.horizontal,
                                         0)
                            }
                            .frame(width: slotW * 4 + 18)
                            .frame(maxWidth: .infinity)
                        } else {
                            // 胶囊钮停靠（2026-12-08
                            // 居中定版；2026-12-28 横
                            // 屏改判）：竖栏形态右置
                            // 对齐右栏钮中心线、键盘
                            // 上方右侧就近打字手，
                            // inline 居中不变。停靠
                            // 谓词与 offset 认 DuoChrome
                            // mdBarSlash* 单源。
                            HStack(spacing: 0) {
                                Spacer()
                                Button {
                                    editor
                                        .openSlashBrowse()
                                } label: {
                                    // / 菜单入口字形
                                    // （斜杠+双块，
                                    // SlashMenuGlyph
                                    // 单源；胶囊尺寸/
                                    // 贴键盘间距不动）。
                                    SlashMenuGlyph()
                                        .stroke(
                                            T.textMain,
                                            style: StrokeStyle(
                                                lineWidth: 1.6 * duoChrome.chromeScale,
                                                lineCap: .round,
                                                lineJoin: .round))
                                        .frame(width: 22 * duoChrome.chromeScale,
                                               height: 22 * duoChrome.chromeScale)
                                        .frame(width: 40 * duoChrome.chromeScale,
                                               height: duoChrome.mdBarCapsuleH)
                                        .glassControl(
                                            radius:
                                                Radius.pill)
                                }
                                // P-06：纯图标钮补标签
                                // （三入口③样式钮）。
                                .accessibilityLabel(
                                    Lang.t(
                                        "a11y.md_styles"))
                                .buttonStyle(.plain)
                                .offset(x: duoChrome
                                    .mdBarSlashOffsetX)
                                if !duoChrome
                                    .mdBarSlashRightAligned {
                                    Spacer()
                                }
                            }
                            .padding(.horizontal, 10)
                        }
                    }
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .padding(.bottom,
                         ui.kbHeight
                             + duoChrome.kbCapsuleGap)
            }
        }
        .ignoresSafeArea(.all, edges: .bottom)
        // 键盘帧动画同步（体检线3 A1）：kbHeight
        // 在 WillShow/ChangeFrame 瞬时置终值，无
        // 动画事务则胶囊先于键盘到位、升降过程
        // 间距不恒 ≤1。按通知自带时长动画停靠
        // 底距，与键盘同拍落定（稳态间距仍 1）。
        .animation(.easeOut(
            duration: ui.kbAnimDuration),
            value: ui.kbHeight)
        // 输入带同拍（线E F3）：标题/面板/
        // 查找底位切换与坞/内容顶同 0.25。
        .animation(.easeInOut(duration: 0.25),
                   value: editor.panelSessionActive
                       || ui.showFind
                       || ui.titleControl.focused)
    }
}

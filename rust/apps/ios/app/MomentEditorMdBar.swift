// 编辑页 MD 悬浮条承载面（SZ216 体量拆分自
// MomentEditorMenus.swift 迁出，纯搬移零行
// 为变更）：mdBarLayer 胶囊悬浮层、停靠认
// 键盘帧 kbHeight+kbCapsuleGap、遮挡占位认
// mdBarInsetSpacer（287 W11 整替，extension
// EditorView）。
import Combine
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
    /// 期胶囊与面板重叠）。
    /// 呈现谓词单源（287 W11）：悬浮层与遮挡
    /// 占位同认本谓词，两账恒同进同退；谓词
    /// 无栏别项——双栏左右焦点切换同账，胶囊
    /// 恒整页一份不入单栏。底位单占（线E
    /// F1/F3）：面板会话（含链接表单）/查找
    /// 栏在位时让位，标题期认输入带单谓词不
    /// 呈现；正文焦点为斜杠功能面自有要求。
    var mdBarPresented: Bool {
        ui.kbVisible
            && !editor.panelSessionActive
            && !ui.showFind
            && editor.inputBandActive(
                kbVisible: ui.kbVisible,
                titleFocused:
                    ui.titleControl.focused)
            && (editor.editingBlockId != nil
                || editor.focusBlockId != nil)
    }

    /// 遮挡占位（287 W11）：contentArea 的
    /// safeAreaInset(edge:.bottom) 内容只占带
    /// 不渲染——胶囊高+间距入系统底账，滚动
    /// adjustedContentInset 与 reveal 带界口
    /// 径同 286 不变；呈现谓词不满足时高 0
    /// 不占带。禁命中防挡胶囊点按（占位带与
    /// 悬浮胶囊同位）。
    var mdBarInsetSpacer: some View {
        Color.clear
            .frame(height: mdBarPresented
                       ? duoChrome.mdBarCapsuleH
                           + duoChrome.kbCapsuleGap
                       : 0)
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// 停靠（287 W11 整替，286 真机横屏双栏
    /// 胶囊被键盘覆盖仅露淡影定因）：286 把胶
    /// 囊本体作 safeAreaInset 内容，横屏紧凑
    /// 高下键盘安全区不收缩、inset 内容落键
    /// 盘后——同形态 2026-12-11 首页搜索胶囊
    /// 已模拟器实证并改认键盘帧（HomeHeader
    /// 注），286 回潮该已证伪停靠。整替分账：
    /// 渲染停靠认键盘帧事实（kbHeight = 键盘
    /// 与窗重叠高、KeyboardFrameFact 单点，
    /// 含主屏指示条区）+ kbCapsuleGap，层自
    /// 身忽略底安全区防容器 inset 双计（同
    /// 286 前与首页胶囊口径）；遮挡占位仍认
    /// safeAreaInset（mdBarInsetSpacer）。胶
    /// 囊底边恒距键盘顶 kbCapsuleGap（≤1），
    /// 单列/双栏/左右焦点同账。
    var mdBarLayer: some View {
        Group {
            if mdBarPresented {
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
                                    // toolbar 位插件
                                    // 命令胶囊（声明∩
                                    // 授权∩启用，内置
                                    // 套用项之后横滑）。
                                    pluginToolbarCapsules(
                                        slotW: slotW)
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
                                // toolbar 位插件命令
                                // 圆钮（斜杠胶囊旁）。
                                pluginToolbarButtons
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
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .padding(.bottom,
                         ui.kbHeight
                             + duoChrome.kbCapsuleGap)
            }
        }
        // 底安全区双免疫（287 W11）：kbHeight
        // 已含主屏指示条区，宿主 ZStack 再计容
        // 器/键盘 bottom inset 即双计或沉键盘
        // 后；只忽略底边，横向安全区保留（斜
        // 杠钮右置 offset 认 trailing 安全区）。
        .ignoresSafeArea(.all, edges: .bottom)
        // 升降同拍（287 W11）：kbHeight 在
        // WillShow/ChangeFrame 瞬时置终值，按
        // 通知自带时长动画底距与键盘同拍落
        // 定，升降过程间距恒 kbCapsuleGap。
        .animation(.easeOut(
            duration: ui.kbAnimDuration),
            value: ui.kbHeight)
        // 输入带同拍（线E F3）：标题/面板/
        // 查找底位切换与坞/内容顶同 0.25。
        .animation(.easeInOut(duration: 0.25),
                   value: editor.panelSessionActive
                       || ui.showFind
                       || ui.titleControl.focused)
        // 停靠决策行（287 W11，L1 编辑面）：
        // 呈现翻转/帧高变记呈现位、键盘重叠
        // 高、胶囊底距键盘顶间距与双栏位，一
        // 行分清谓词未呈现/帧事实缺失/停靠算
        // 错三候选（src=editor-mdbar）。
        .onChange(of: mdBarPresented) { shown in
            DiagLog.shared.logOnce(
                "mdbar-dock-\(shown ? 1 : 0)"
                    + "-\(Int(ui.kbHeight))"
                    + "-\(ui.wide ? 1 : 0)",
                .info,
                "EDIT mdbar dock shown="
                + "\(shown ? 1 : 0) "
                + "kbH=\(Int(ui.kbHeight)) "
                + "gap=\(Int(duoChrome.kbCapsuleGap)) "
                + "wide=\(ui.wide ? 1 : 0) "
                + "src=editor-mdbar")
        }
    }
}

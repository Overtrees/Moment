// 编辑热区与滚动面探针（SZ216 拆分自 MomentEditorViewContent，纯搬移）。
import Foundation
import SwiftUI
import UIKit

extension EditorView {
    /// 行间 6pt 可点带：点块间空白 → 下一行行首（无下行
    /// 则在本行末块后新建空段），与行下缘点按同体。
    /// 复用 focusBelowMd（其分支已覆盖：下一块文本 →
    /// 落其行首；下一块原子/无下一块 → trailingParagraph
    /// 新建；independent 左栏末行 gap 由其栏界截断在
    /// 本栏新建、不跳右栏），不另立第二套落点逻辑。
    ///
    /// 无障碍：纯几何命中面、无独立语义（6pt 带不适合做
    /// VoiceOver 焦点），故 accessibilityHidden 收口；等价
    /// 功能由块本体既有面承担（BlockRow/MdPreviewView 的
    /// below 落点 + 「编辑」自定义动作），见 AX218-4。
    @ViewBuilder
    func gapHotZone(after unit: RunFormation.Unit)
        -> some View {
        Color.clear
            // 空段行本身即行间留白，其后不再叠
            // 6pt 热区（标题间双份留白根因之一）。
            .frame(height: unit.lastBlock.map({
                ($0.type == "paragraph"
                    && $0.text.isEmpty)
                    || editor.mdKind(for: $0)
                        == "heading"
            }) == true ? 0 : 6)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                guard let b = unit.lastBlock else { return }
                editor.focusBelowMd(b)
            }
            .accessibilityHidden(true)
    }

    /// 正文下方空白点按落焦（Web canvasFocusRoute +
    /// 2026-12-07 跨端统一：点末块下方空白 → 末块后新建
    /// 空段、光标落其行首）。旧口径为「落本栏末文本块末
    /// 尾」——用户点空白想「新起一行」却把光标塞回已有段
    /// 落尾，与 Web 的 insertPara 不一致，原生端表现为
    /// 「下缘点不出新行」。
    /// 整页化口径：各形态内容 VStack 挂 frame
    /// (minHeight: 视口高 − 上下 padding 账) 撑满视
    /// 口，热区 minHeight 220 + 弹性吸收余高至
    /// 页底（219 设计，用户 2026-12-25 令恢复：
    /// 收键盘后文末下方保留约 6.6 行空白行数；
    /// 220 改 44 后空白过少，整替回 219 量，
    /// kbPad 单源派生不变不回双写残留）；
    /// 点按即时落焦（原生手势无 Web 的位移门/
    /// 触摸回声问题，手势内同步兑现、等价更优）。
    /// range = 本栏块序区间（单列为全文）：锚恒
    /// 取本栏末块，independent 栏尾新建由
    /// focusBelowMd 栏界截断承接、空栏在栏界位
    /// 新建（focusNewParagraph），不回退全文末
    /// 块跳栏；单列/flow 空切片回退口径不变。
    func focusHotZone(range: Range<Int>)
        -> some View {
        Color.clear
            .frame(minHeight: 220, maxHeight: .infinity)
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(
                Lang.t("a11y.tap_to_edit"))
            .accessibilityAddTraits(.isButton)
            .onTapGesture {
                let lo = max(0, min(range.lowerBound,
                                    editor.blocks.count))
                let hi = max(lo, min(range.upperBound,
                                     editor.blocks.count))
                if lo == hi, editor.columnsActive,
                   editor.twoPaneIndependent {
                    editor.focusNewParagraph(at: lo)
                    return
                }
                let anchor = editor.blocks[lo..<hi].last
                    ?? editor.blocks.last
                guard let anchor else { return }
                // 末块已是空段（连点空白/回车留下的）：
                // 直接聚焦它，避免空段堆积。
                if anchor.isText, anchor.text.isEmpty {
                    editor.focusBlockId = anchor.id
                    editor.focusCaretEnd = false
                    editor.pendingCaretOffset = 0
                    DiagLog.shared.log(
                        .info,
                        "EDIT canvas focus -> \(anchor.id) (empty)")
                    return
                }
                editor.focusBelowMd(anchor)
            }
    }

    /// 反向链接区（Web .wiki-backlinks 口径）：宽
    /// min(100%, 720)、上距 24、顶分隔线 1px + 内
    /// 距 14、标题 12/650 次级、列表 gap 2；行扁平
    /// ——min-height 44、padding 6/8、radius 10 命
    /// 中形、透明底、「↗」次级前缀、标题 link 色。
    @ViewBuilder
}

/// 滚动面认领探针（fix_ios_kb_caret_visibi-
/// lity）：挂滚动内容背景，沿 superview 链认
/// 领宿主 UIScrollView（排除 UITextView）弱注
/// 册进 EditorUI，供 followCaret 按 delta 直
/// 调 contentOffset。layoutSubviews/didMove-
/// ToWindow 双点认领（宽屏形态切换滚动面重建
/// 时新面自认领、旧面弱引用自失效）。
struct EditorScrollSurfaceProbe: UIViewRepresentable {
    let surface: String
    let ui: EditorView.EditorUI

    final class ProbeView: UIView {
        var onClaim: (() -> Void)?
        override func layoutSubviews() {
            super.layoutSubviews()
            onClaim?()
        }
        override func didMoveToWindow() {
            super.didMoveToWindow()
            onClaim?()
        }
    }

    func makeUIView(context: Context) -> ProbeView {
        let v = ProbeView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ v: ProbeView,
                      context: Context) {
        let surface = self.surface
        let ui = self.ui
        v.onClaim = { [weak v] in
            guard let v, v.window != nil else { return }
            var cur: UIView? = v.superview
            while let c = cur {
                if let sv = c as? UIScrollView,
                   !(c is UITextView) {
                    if ui.scrollViewByKey[surface]?.sv
                        !== sv {
                        let box = EditorView.EditorUI
                            .WeakScrollBox()
                        box.sv = sv
                        ui.scrollViewByKey[surface] = box
                        // 滚动面换代：旧面跟随目标
                        // 与观测账作废、不跨面恢复。
                        ui.followTargetOffsetByKey[
                            surface] = nil
                        ui.followObservedOffsetByKey[
                            surface] = nil
                        ui.observeScrollOffset(surface, sv)
                    }
                    // layout 拍 offset 重置守卫
                    // （219 单真源）：语义位置在
                    // 本拍重置 offset 时同拍恢复
                    // 跟随目标、不待呈现后上拉。
                    ui.restoreFollowOffsetIfReset(
                        surface, via: "layout")
                    return
                }
                cur = c.superview
            }
        }
        v.onClaim?()
    }
}

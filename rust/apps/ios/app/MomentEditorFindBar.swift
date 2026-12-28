// 编辑器页内查找（SZ216 体量拆分自
// MomentEditorViewPanels.swift 迁出，纯搬移零行为变更）。
// 页内查找轻量版（2026-12-26 裁定，大纲登记
// 下批）：临时呈现层，不写正文、不碰选区机制；
// 匹配认块可见文本（卡块内文本可定位到卡，
// 原子内不可见文本不命中），大小写/全半角
// 折叠与首页搜索同口径；跳转滚动定位、光标
// 不强制移动，关闭清高亮目标。
import Foundation
import SwiftUI

extension EditorView {
    /// 命中块 id 集（按块序，块内多次只计块，
    /// 命中数口径 = 命中块数）。
    var findMatches: [String] {
        let q = ui.findQuery.folding(
            options: [.caseInsensitive,
                      .widthInsensitive],
            locale: nil)
        guard !q.isEmpty else { return [] }
        return editor.blocks.compactMap { b in
            let text = EditorModel.plainText(of: b)
                .folding(
                    options: [.caseInsensitive,
                              .widthInsensitive],
                    locale: nil)
            return text.contains(q) ? b.id : nil
        }
    }
    func findStep(_ delta: Int) {
        let matches = findMatches
        guard !matches.isEmpty else { return }
        ui.findIndex = (ui.findIndex + delta
            + matches.count) % matches.count
        ui.findTargetKey = matches[ui.findIndex]
        DiagLog.shared.log(.info,
            "EDIT find step n=\(ui.findIndex + 1)"
            + "/\(matches.count) src=editor-find")
    }
    @ViewBuilder var findBar: some View {
        // 底位单占（线E F1）：面板会话在位时
        // 查找栏让位（同底位重叠），关面板后
        // showFind 仍在位自动回呈。
        if ui.showFind,
           !editor.panelSessionActive {
            HStack(spacing: 8) {
                Image(systemName: Icons.magnifyingglass)
                    .iconToken(.glyph, color: T.panelGlyphMuted)
                ComposeTextField(
                    text: $ui.findQuery,
                    placeholder: Lang.t("editor.find"),
                    src: "editor-find")
                    .onChange(of: ui.findQuery) { _ in
                        ui.findIndex = 0
                        ui.findTargetKey =
                            findMatches.first
                    }
                    .accessibilityLabel(
                        Lang.t("editor.find"))
                Text(Lang.tf("editor.find_count", [
                    "n": "\(findMatches.isEmpty ? 0 : ui.findIndex + 1)",
                    "m": "\(findMatches.count)"]))
                    .foregroundStyle(T.glassSubtitle)
                Button {
                    findStep(-1)
                } label: {
                    Image(systemName: Icons.chevronUp)
                        .iconToken(.glyph, color: T.panelGlyphMuted)
                }
                .accessibilityLabel(
                    Lang.t("editor.find_prev"))
                Button {
                    findStep(1)
                } label: {
                    Image(systemName: Icons.chevronDown)
                        .iconToken(.glyph, color: T.panelGlyphMuted)
                }
                .accessibilityLabel(
                    Lang.t("editor.find_next"))
                Button {
                    ui.showFind = false
                    ui.findTargetKey = nil
                } label: {
                    Image(systemName: Icons.xmark)
                        .iconToken(.glyph, color: T.panelGlyphMuted)
                }
                .accessibilityLabel(
                    Lang.t("editor.find_close"))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .glassCard(radius: Radius.panel)
            .padding(.horizontal, 16)
            .padding(.bottom, ui.kbHeight + 12)
            .frame(maxHeight: .infinity,
                   alignment: .bottom)
        }
    }
}

extension EditorView {
    /// 命中块 → 行单元键（游程锚块口径）。
    func findUnitKey(_ blockId: String) -> String? {
        for unit in rowUnits(for: editor.blocks) {
            switch unit {
            case .run(let blocks)
                where blocks.contains(where: {
                    $0.id == blockId
                }):
                return unit.key
            case .listRun(let host)
                where host.id == blockId:
                return unit.key
            case .single(let block)
                where block.id == blockId:
                return unit.key
            default:
                continue
            }
        }
        return nil
    }
}

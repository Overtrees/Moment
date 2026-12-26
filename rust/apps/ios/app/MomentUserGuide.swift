// ── 使用指南页（feat_user_guide，用户 2026-12-26
// 裁定）：设置「使用技巧」组常驻入口，内容按模块
// 分节纯文本+系统符号；原手势预览页合并为本页
// 「手势」节（行本体与演示口径不降级，独立页与
// 入口退役）。内容与现行功能逐项核对（DESIGN/
// CONTEXT 为准），功能变更同批核销本页文案。
import Foundation
import SwiftUI
import UIKit

struct UserGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    // 字阶对齐设置族单源：行题 f16 粗（SetRow）、
    // 正文 f13（BackupRow 描述）、图标槽 24 accent。
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }

    /// 分组（2026-12-26 整理）：编辑与排版 /
    /// 数据与扩展 / 快捷操作；手势行并入第三组。
    private var groups: [(String, [(String, String, String)])] {
        [
            (Lang.t("guide.g1_title"), [
                (Icons.pencil, Lang.t("guide.s1_title"),
                 Lang.t("guide.s1_body")),
                (Icons.textCursor, Lang.t("guide.s2_title"),
                 Lang.t("guide.s2_body")),
                (Icons.photo, Lang.t("guide.s3_title"),
                 Lang.t("guide.s3_body")),
                (Icons.rectangleSplit2x1,
                 Lang.t("guide.s4_title"),
                 Lang.t("guide.s4_body")),
            ]),
            (Lang.t("guide.g2_title"), [
                (Icons.squareAndArrowUp,
                 Lang.t("guide.s5_title"),
                 Lang.t("guide.s5_body")),
                (Icons.link, Lang.t("guide.s6_title"),
                 Lang.t("guide.s6_body")),
            ]),
            (Lang.t("guide.g3_title"), [
                (Icons.lightbulbFill,
                 Lang.t("guide.s7_title"),
                 Lang.t("guide.s7_body")),
            ] + gestureRows),
        ]
    }

    /// 手势节行（原手势预览页整段并入，键 gestures.*
    /// 沿用、行本体同构）。
    private var gestureRows: [(String, String, String)] {
        [
            (Icons.handDraw, Lang.t("gestures.swipe_name"),
             Lang.t("gestures.swipe_desc")),
            (Icons.checklist, Lang.t("gestures.multiselect_name"),
             Lang.t("gestures.multiselect_desc")),
            (Icons.handTap, Lang.t("gestures.longpress_name"),
             Lang.t("gestures.longpress_desc")),
            (Icons.personCropCircle, Lang.t("gestures.avatar_name"),
             Lang.t("gestures.avatar_desc")),
            (Icons.textCursor, Lang.t("gestures.slash_name"),
             Lang.t("gestures.slash_desc")),
            (Icons.rectangleSplit2x1, Lang.t("gestures.columns_name"),
             Lang.t("gestures.columns_desc")),
            (Icons.magnifyingglass, Lang.t("gestures.search_name"),
             Lang.t("gestures.search_desc")),
        ]
    }

    private func guideRow(icon: String, title: String,
                          body: String) -> some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: icon)
                .font(FontFactory.font(size: min(f16, 24),
                                       weight: .regular))
                .foregroundStyle(T.accent)
                .frame(width: 24
                       * SubpageLayout.tier.chromeScale,
                       height: 24
                       * SubpageLayout.tier.chromeScale)
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(FontFactory.font(size: f16,
                                           weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(body)
                    .font(FontFactory.font(size: f13,
                                           weight: .regular))
                    .lineSpacing(4)
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 16 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14 * SubpageLayout.tier.rowPadV)
    }

    var body: some View {
        RenderedLangProbe.record(
            "guide.firstGestureRowName",
            Lang.t("gestures.swipe_name"))
        return ChromeView(title: Lang.t("guide.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 分组版式：宽屏组头+双列卡网格
                // （cardColumns 单源，槽距 20 同卡
                // 网格族），compact 组头+单卡行列
                // （分隔线只在行间）；组距认
                // SectionHeader 默认顶距 24。
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(groups.enumerated()),
                            id: \.offset) { gi, group in
                        SectionHeader(
                            text: group.0,
                            topPad: gi == 0 ? 4 : 24)
                        if SubpageLayout.tier.cardColumns > 1 {
                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible(),
                                             spacing: 20),
                                    GridItem(.flexible(),
                                             spacing: 20),
                                ], spacing: 20) {
                                ForEach(Array(group.1.enumerated()),
                                        id: \.offset) { _, r in
                                    guideRow(icon: r.0,
                                             title: r.1,
                                             body: r.2)
                                        .frame(maxWidth: .infinity,
                                               maxHeight: .infinity,
                                               alignment: .topLeading)
                                        .glassCard(
                                            radius: Radius.panel)
                                }
                            }
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(group.1.enumerated()),
                                        id: \.offset) { idx, r in
                                    guideRow(icon: r.0,
                                             title: r.1,
                                             body: r.2)
                                    if idx < group.1.count - 1 {
                                        Rectangle()
                                            .fill(T.borderSoft)
                                            .frame(height: 0.5)
                                            .padding(.horizontal, 16)
                                    }
                                }
                            }
                            .glassCard(radius: Radius.panel)
                        }
                    }
                }
                .settingsContentFrame(.wide)
            }
        }
        .onAppear {
            DiagLog.shared.log(.trace, "SET guide enter")
        }
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.guide",
                kind: "page",
                instance: "-",
                state: [
                    "sections": { "\(groups.reduce(0) { $0 + $1.1.count })" },
                    "gestureRows": { "\(gestureRows.count)" },
                    "firstRowRendered": {
                        RenderedLangProbe.read(
                            "guide.firstGestureRowName")
                    },
                ])
        })
    }
}

/// 首页空态一次性轻提示（feat_user_guide）：空库
/// 态下显一行指引提示，可关、关后不重复（User
/// Defaults 单点）；非空库不显，不做强制流程。
struct GuideHintRow: View {
    @AppStorage("guide.hintDismissed")
    private var dismissed = false
    @EnvironmentObject private var langStore: LangStore

    var body: some View {
        if !dismissed {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: Icons.lightbulbFill)
                    .foregroundStyle(T.textSecondary)
                Text(Lang.t("guide.hint"))
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            13, style: .body),
                        weight: .regular))
                    .foregroundStyle(T.textSecondary)
                Spacer()
                Button(Lang.t("guide.hint_close")) {
                    dismissed = true
                }
                .font(FontFactory.font(
                    size: FontFactory.scaledSize(
                        13, style: .body),
                    weight: .bold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .glassCard(radius: Radius.panel)
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
}

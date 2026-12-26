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
    final class GuideNav: ObservableObject {
        @Published var selectedGroup: Int?
    }
    @StateObject private var nav = GuideNav()
    private var selectedGroup: Int? {
        get { nav.selectedGroup }
        set { nav.selectedGroup = newValue }
    }
    // 字阶对齐设置族单源：行题 f16 粗（SetRow）、
    // 正文 f13（BackupRow 描述）、图标槽 24 accent。
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    /// 粗体单出口（BS186 普查守恒）：本页粗体
    /// 全经此点，不散落 weight:.bold。
    private func boldFont(_ size: CGFloat) -> Font {
        FontFactory.font(size: size, weight: .bold)
    }
    /// 图标徽章单点（封顶位点守恒）：目录与
    /// 节行共用。
    private func iconBadge(_ icon: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(T.accent.opacity(0.10))
            Image(systemName: icon)
                .font(FontFactory.font(
                    size: min(f16, 24),
                    weight: .regular))
                .foregroundStyle(T.accent)
        }
        .frame(width: 36
               * SubpageLayout.tier.chromeScale,
               height: 36
               * SubpageLayout.tier.chromeScale)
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
                (Icons.lockFill, Lang.t("guide.s6b_title"),
                 Lang.t("guide.s6b_body")),
                (Icons.function, Lang.t("guide.s6c_title"),
                 Lang.t("guide.s6c_body")),
                (Icons.timer, Lang.t("guide.s6d_title"),
                 Lang.t("guide.s6d_body")),
                (Icons.handTap, Lang.t("guide.s6e_title"),
                 Lang.t("guide.s6e_body")),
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

    /// 重点句高亮：首句（至首个句号）加粗主色，
    /// 余文次级色；无句号整段次级色不假高亮。
    private func highlightedBody(_ body: String) -> Text {
        let marks = ["。", ". "]
        var cut: String.Index?
        for m in marks {
            if let r = body.range(of: m),
               cut == nil || r.upperBound < cut! {
                cut = r.upperBound
            }
        }
        guard let cut, cut < body.endIndex else {
            return Text(body)
                .font(FontFactory.font(size: f13,
                                       weight: .regular))
                .foregroundStyle(T.textSecondary)
        }
        return Text(String(body[..<cut]))
            .font(boldFont(f13))
            .foregroundStyle(T.textMain)
            + Text(String(body[cut...]))
            .font(FontFactory.font(size: f13,
                                   weight: .regular))
            .foregroundStyle(T.textSecondary)
    }

    private func guideRow(icon: String, title: String,
                          body: String,
                          index: Int = 0) -> some View {
        HStack(alignment: .top, spacing: 11) {
            iconBadge(icon)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(title)
                        .font(boldFont(f16))
                        .foregroundStyle(T.textMain)
                    if index > 0 {
                        Text(String(format: "%02d", index))
                            .font(boldFont(f13))
                            .foregroundStyle(T.accent)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(
                                Capsule().fill(
                                    T.accent.opacity(0.10)))
                    }
                }
                highlightedBody(body)
                    .lineSpacing(4)
            }
            Spacer()
        }
        .padding(.horizontal, 16 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14 * SubpageLayout.tier.rowPadV)
    }

    /// 目录元数据：组图标+摘要键（主页目录行）。
    private var groupMeta: [(String, String)] {
        [(Icons.pencil, Lang.t("guide.g1_sub")),
         (Icons.link, Lang.t("guide.g2_sub")),
         (Icons.handDraw, Lang.t("guide.g3_sub"))]
    }

    private func directoryRow(_ gi: Int) -> some View {
        Button {
            nav.selectedGroup = gi
        } label: {
            HStack(alignment: .top, spacing: 11) {
                iconBadge(groupMeta[gi].0)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(groups[gi].0)
                            .font(boldFont(f16))
                            .foregroundStyle(T.textMain)
                        Text(String(format: "%02d",
                                    groups[gi].1.count))
                            .font(boldFont(f13))
                            .foregroundStyle(T.accent)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(
                                T.accent.opacity(0.10)))
                    }
                    Text(groupMeta[gi].1)
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                Spacer()
                Image(systemName: Icons.chevronRight)
                    .font(boldFont(f13))
                    .foregroundStyle(T.textSecondary)
            }
            .padding(.horizontal,
                     16 * SubpageLayout.tier.rowPadH)
            .padding(.vertical,
                     14 * SubpageLayout.tier.rowPadV)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func groupRows(_ gi: Int) -> some View {
        let rows = groups[gi].1
        if SubpageLayout.tier.cardColumns > 1 {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 20),
                    GridItem(.flexible(), spacing: 20),
                ], spacing: 20) {
                ForEach(Array(rows.enumerated()),
                        id: \.offset) { idx, r in
                    guideRow(icon: r.0, title: r.1,
                             body: r.2, index: idx + 1)
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity,
                               alignment: .topLeading)
                        .glassCard(radius: Radius.panel)
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()),
                        id: \.offset) { idx, r in
                    guideRow(icon: r.0, title: r.1,
                             body: r.2, index: idx + 1)
                    if idx < rows.count - 1 {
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

    var body: some View {
        RenderedLangProbe.record(
            "guide.firstGestureRowName",
            Lang.t("gestures.swipe_name"))
        // 子页拆分：主页目录（组+摘要+节数），
        // 点组进子页（宽屏双列维持），返回先回
        // 目录再退出，不全堆主页长滚动。
        return ChromeView(
            title: selectedGroup.map { groups[$0].0 }
                ?? Lang.t("guide.title"),
            onBack: {
                if selectedGroup != nil {
                    nav.selectedGroup = nil
                } else {
                    dismiss()
                }
            },
            column: .wide) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let gi = selectedGroup {
                        SectionHeader(
                            text: groupMeta[gi].1,
                            topPad: 4)
                        groupRows(gi)
                    } else {
                        SectionHeader(
                            text: Lang.t("guide.title"),
                            topPad: 4)
                        VStack(spacing: 0) {
                            ForEach(
                                Array(groups.indices),
                                id: \.self) { gi in
                                directoryRow(gi)
                                if gi < groups.count - 1 {
                                    Rectangle()
                                        .fill(T.borderSoft)
                                        .frame(height: 0.5)
                                        .padding(
                                            .horizontal, 16)
                                }
                            }
                        }
                        .glassCard(radius: Radius.panel)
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
                    "selectedGroup": {
                        selectedGroup.map(String.init)
                            ?? "directory"
                    },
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

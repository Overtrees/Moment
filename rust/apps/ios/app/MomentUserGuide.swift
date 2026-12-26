// ── 使用指南页（feat_user_guide，用户 2026-12-26
// 裁定）：设置「使用技巧」组常驻入口，内容按模块
// 分节纯文本+系统符号；原手势预览页合并为本页
// 「手势」节（行本体与演示口径不降级，独立页与
// 入口退役）。内容与现行功能逐项核对（DESIGN/
// CONTEXT 为准），功能变更同批核销本页文案。
import Foundation
import SwiftUI
import UIKit

// 设置二级页单一构造点（自 MomentSettings.swift
// 迁出守 1000 行限；手势页合并指南后页数不变）。
struct SettingsSubPage: View {
    let sub: SettingsView.Sub
    let library: Library

    var body: some View {
        switch sub {
        case .backup:
            BackupView(library: library)
        case .recycle:
            RecycleBinView(library: library)
        case .guide:
            UserGuideView()
        case .language:
            LanguageView()
        case .advanced:
            AdvancedView(library: library)
        case .weather:
            WeatherView()
        case .permissions:
            PermissionsView()
        }
    }
}

struct UserGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    private var f25: CGFloat {
        FontFactory.scaledSize(25, style: .title1)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }

    /// 模块节（图标/标题键/正文键）：文案走语言包
    /// guide.sN_*，五语同键。
    private var sections: [(String, String, String)] {
        [
            (Icons.pencil, Lang.t("guide.s1_title"),
             Lang.t("guide.s1_body")),
            (Icons.textCursor, Lang.t("guide.s2_title"),
             Lang.t("guide.s2_body")),
            (Icons.photo, Lang.t("guide.s3_title"),
             Lang.t("guide.s3_body")),
            (Icons.rectangleSplit2x1, Lang.t("guide.s4_title"),
             Lang.t("guide.s4_body")),
            (Icons.squareAndArrowUp, Lang.t("guide.s5_title"),
             Lang.t("guide.s5_body")),
            (Icons.link, Lang.t("guide.s6_title"),
             Lang.t("guide.s6_body")),
            (Icons.lightbulbFill, Lang.t("guide.s7_title"),
             Lang.t("guide.s7_body")),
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
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(FontFactory.font(size: min(f25, 25),
                                       weight: .regular))
                .foregroundStyle(T.textMain)
                .frame(width: 25, height: 25)
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(FontFactory.font(size: f14,
                                           weight: .bold))
                    .lineSpacing(5.6)
                    .foregroundStyle(T.textMain)
                Text(body)
                    .font(FontFactory.font(size: f12,
                                           weight: .regular))
                    .lineSpacing(6.6)
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 16 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 13 * SubpageLayout.tier.rowPadV)
    }

    var body: some View {
        RenderedLangProbe.record(
            "guide.firstGestureRowName",
            Lang.t("gestures.swipe_name"))
        return ChromeView(title: Lang.t("guide.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 双列口径（子页双列内容宽≥432 触发，
                // cardColumns 单源）：宽屏节行双列卡
                // 网格、compact 单卡列表；手势节同口径。
                if SubpageLayout.tier.cardColumns > 1 {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 20),
                            GridItem(.flexible(), spacing: 20),
                        ], spacing: 20) {
                        ForEach(Array(sections.enumerated()),
                                id: \.offset) { _, s in
                            guideRow(icon: s.0, title: s.1,
                                     body: s.2)
                                .frame(maxWidth: .infinity,
                                       maxHeight: .infinity,
                                       alignment: .topLeading)
                                .glassCard(radius: Radius.panel)
                        }
                    }
                    .settingsContentFrame(.wide)
                    SectionHeader(
                        text: Lang.t("gestures.title"),
                        topPad: 20)
                        .settingsContentFrame(.wide)
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 20),
                            GridItem(.flexible(), spacing: 20),
                        ], spacing: 20) {
                        ForEach(Array(gestureRows.enumerated()),
                                id: \.offset) { _, r in
                            guideRow(icon: r.0, title: r.1,
                                     body: r.2)
                                .frame(maxWidth: .infinity,
                                       maxHeight: .infinity,
                                       alignment: .topLeading)
                                .glassCard(radius: Radius.panel)
                        }
                    }
                    .settingsContentFrame(.wide)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(sections.enumerated()),
                                id: \.offset) { idx, s in
                            guideRow(icon: s.0, title: s.1,
                                     body: s.2)
                            Rectangle()
                                .fill(T.borderSoft)
                                .frame(height: 0.5)
                                .padding(.horizontal, 16)
                        }
                        SectionHeader(
                            text: Lang.t("gestures.title"),
                            topPad: 20)
                        ForEach(Array(gestureRows.enumerated()),
                                id: \.offset) { idx, r in
                            guideRow(icon: r.0, title: r.1,
                                     body: r.2)
                            if idx < gestureRows.count - 1 {
                                Rectangle()
                                    .fill(T.borderSoft)
                                    .frame(height: 0.5)
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                    .glassCard(radius: Radius.panel)
                    .settingsContentFrame(.wide)
                }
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
                    "sections": { "\(sections.count)" },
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

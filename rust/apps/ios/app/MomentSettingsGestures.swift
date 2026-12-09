// ── 设置族·手势预览页（上帝文件第二轮拆分，自 MomentSettings.swift 迁出）──
// GesturesView 整段。行为等价、只移不改；跨文件引用
// 成员的访问级放宽逐处登记于拆分报告。

import Foundation
import SwiftUI
import UIKit

// ── 手势预览页（文案走 Web 语言包 gestures.*，
// 原生 i18n I2 换键） ────────────────────────────
struct GesturesView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f25: CGFloat {
        FontFactory.scaledSize(25, style: .title1)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }

    private var rows: [(String, String, String)] {
        [
            (Icons.handDraw, Lang.t("gestures.swipe_name"),
             Lang.t("gestures.swipe_desc")),
            (Icons.checklist,
             Lang.t("gestures.multiselect_name"),
             Lang.t("gestures.multiselect_desc")),
            (Icons.handTap, Lang.t("gestures.longpress_name"),
             Lang.t("gestures.longpress_desc")),
            (Icons.personCropCircle,
             Lang.t("gestures.avatar_name"),
             Lang.t("gestures.avatar_desc")),
            (Icons.textCursor, Lang.t("gestures.slash_name"),
             Lang.t("gestures.slash_desc")),
            (Icons.rectangleSplit2x1,
             Lang.t("gestures.columns_name"),
             Lang.t("gestures.columns_desc")),
            (Icons.magnifyingglass,
             Lang.t("gestures.search_name"),
             Lang.t("gestures.search_desc")),
        ]
    }

    private func gestureRow(
        _ row: (String, String, String)
    ) -> some View {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: row.0)
                                // 字形封顶（布局韧性批）：
                                // 图示字形槽即字面 25，f25 在
                                // 大字号档达 ≈78pt 溢出槽压说
                                // 明文字——封顶至槽宽 25（图
                                // 示不随字号胀，平台行图标惯
                                // 例），默认档逐值不变。
                                .font(FontFactory.font(size: min(f25, 25), weight: .regular))
                                .foregroundStyle(T.textMain)
                                .frame(width: 25, height: 25)
                            // 名称→说明盒距 6（M1）：
                            // Web .item-left gap 4 +
                            // .gesture-desc margin-top 2
                            // 合成（批 E 只落了后者）。
                            VStack(alignment: .leading,
                                   spacing: 6) {
                                Text(row.1)
                                    .font(FontFactory.font(
                                        size: f14, weight: .bold))
                                    .lineSpacing(5.6)
                                    .foregroundStyle(T.textMain)
                                Text(row.2)
                                    .font(FontFactory.font(size: f12, weight: .regular))
                                    .lineSpacing(6.6)
                                    .foregroundStyle(T.textSecondary)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 16
                                 * SubpageLayout.tier
                                     .rowPadH)
                        .padding(.vertical, 13
                                 * SubpageLayout.tier
                                     .rowPadV)
    }

    var body: some View {
        // 渲染探针（fix_i18n_live_refresh）：首行
        // 名本帧渲染串入账。
        RenderedLangProbe.record(
            "gestures.firstRowName",
            rows.first?.1 ?? "")
        return ChromeView(title: Lang.t("gestures.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 手势条目彼此独立：大屏双列卡网
                // 格，compact 单卡列表逐值不变。
                if SubpageLayout.tier.cardColumns > 1 {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(),
                                     spacing: 20),
                            GridItem(.flexible(),
                                     spacing: 20),
                        ],
                        spacing: 20) {
                        ForEach(
                            Array(rows.enumerated()),
                            id: \.offset) { _, row in
                            gestureRow(row)
                                .frame(
                                    maxWidth: .infinity,
                                    maxHeight: .infinity,
                                    alignment: .topLeading)
                                .glassCard(
                                    radius: Radius.panel)
                        }
                    }
                    .settingsContentFrame(.wide)
                } else {
                    VStack(spacing: 0) {
                        ForEach(
                            Array(rows.enumerated()),
                            id: \.offset) { idx, row in
                            gestureRow(row)
                            if idx < rows.count - 1 {
                                Rectangle()
                                    .fill(T.borderSoft)
                                    .frame(height: 0.5)
                                    .padding(
                                        .horizontal, 16)
                            }
                        }
                    }
                    .glassCard(radius: Radius.panel)
                    .settingsContentFrame(.wide)
                }
            }
        }
        .onAppear {
            // 页进入行（G5，Web SET gestures enter）。
            DiagLog.shared.log(.trace, "SET gestures enter")
        }
        // 自检驱动注册（U5）：手势页结构读抽样。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.gestures",
                kind: "page",
                instance: "-",
                state: [
                    "rows": { "\(rows.count)" },
                    // 首行名渲染回读（fix_i18n_live_
                    // refresh）：探针本帧渲染值，非
                    // rows 计算属性现读。
                    "firstRowRendered": {
                        RenderedLangProbe.read(
                            "gestures.firstRowName")
                    },
                ])
        })
    }
}

import AppIntents
import SwiftUI
import WidgetKit

// 主屏小组件内容体面（2027-01-02 收口拆分）：
// MomentHomeWidgetView 的行/待办勾选/空态/
// 天气/逐时体自 MomentHomeWidgets.swift 纯
// 搬移 extension 分文件（单文件 1000 行上限
// 无豁免）；跨文件 extension 消费的成员认
// internal，呈现令牌与高度账一字未改。
extension MomentHomeWidgetView {
    var rowsBody: some View {
        let rows = content.rows.isEmpty
            ? [WidgetRow(title: content.title,
                detail: "",
                noteId: content.noteId)]
                + content.lines.map {
                    WidgetRow(title: $0)
                }
            : content.rows
        let visible = entry.hideChecked
            ? rows.filter { !$0.checked } : rows
        let shown = Array(visible.prefix(rowLimit))
        return VStack(alignment: .leading,
                      spacing: 0) {
            ForEach(
                Array(shown.enumerated()),
                id: \.offset) { idx, row in
                if idx > 0 {
                    // 分隔线淡化、四型左缘与标题
                    // 对齐（待办认圆圈+间距槽）。
                    Divider()
                        .opacity(0.5)
                        .padding(.leading,
                            content.kind == "todo"
                                ? 23 * scale : 0)
                }
                HStack(spacing: 8) {
                    if content.kind == "todo" {
                        todoToggle(row)
                    }
                    Link(destination:
                        URL(string: row.noteId.isEmpty
                            ? content.deepLink
                            : "moment://note/\(row.noteId)")
                        ?? URL(string:
                            "moment://home")!) {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading,
                                   spacing: 2) {
                                Text(row.title)
                                    .font(.system(
                                        size: (family == .systemSmall ? 13 : 15) * scale,
                                        weight: LiveOpStyle
                                            .fontWeight(spec)))
                                    .foregroundStyle(
                                        row.checked
                                        ? LiveOpStyle.muted
                                        : .primary)
                                    .strikethrough(
                                        row.checked)
                                    .lineLimit(1)
                                if entry.widgetField(
                                        "excerpt"),
                                   (family == .systemLarge
                                    || (family
                                        == .systemMedium
                                        && shown.count <= 2)),
                                   !row.excerpt.isEmpty {
                                    Text(row.excerpt)
                                        .font(.system(
                                            size: 11 * scale))
                                        .foregroundStyle(
                                            LiveOpStyle.muted)
                                        .lineLimit(
                                        family
                                            == .systemMedium
                                            && shown.count <= 1
                                            ? 2 : 1)
                                }
                            }
                            Spacer(minLength: 8)
                            if entry.widgetField(
                                    "detail"),
                               family != .systemSmall,
                               content.kind != "pinned",
                               !row.detail.isEmpty {
                                Text(row.detail)
                                    .font(.system(
                                        size: 11 * scale))
                                    .foregroundStyle(
                                        LiveOpStyle.muted)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .frame(height: rowHeight(shown.count))
            }
        }
    }

    /// 待办勾选钮（A+B 交互式）：认
    /// ToggleTodoWidgetIntent 入队+乐观置位；
    /// 已勾/无块 id 只呈现不重复触发。
    @ViewBuilder
    func todoToggle(
        _ row: WidgetRow
    ) -> some View {
        let glyph = row.checked
            ? "checkmark.circle.fill" : "circle"
        if row.checked || row.blockId.isEmpty {
            Image(systemName: glyph)
                .font(.system(size: 15 * scale))
                .foregroundStyle(
                    row.checked ? accent
                        : LiveOpStyle.muted)
                .widgetAccentable()
        } else {
            Button(intent: ToggleTodoWidgetIntent(
                noteId: row.noteId,
                blockId: row.blockId)) {
                Image(systemName: glyph)
                    .font(.system(size: 15 * scale))
                    .foregroundStyle(accent)
                    .widgetAccentable()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(row.title)
        }
    }

    var emptyBody: some View {
        // 空态去与页眉重复大图标（A+B），
        // 只留文案+动作。
        // 空态居中填满（真机待办空态下半空）：
        // 文案+动作整组居中，不贴顶左。
        VStack(alignment: .center, spacing: 8) {
            Text(content.emptyText.isEmpty
                 ? content.heading
                 : content.emptyText)
                .font(.system(size: 13 * scale))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            if !content.emptyAction.isEmpty {
                Text(content.emptyAction)
                    .font(.system(size: 14 * scale,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .foregroundStyle(accent)
                    .widgetAccentable()
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .center)
    }

    func weatherBody(
        _ temp: Int
    ) -> some View {
        // 高度账重排（2027-01-02 中卡溢出，
        // 行高按字号×1.21、scale 上限 1.05）：
        // 页眉认位置+状况（去型名），温度行
        // 只留高低温右列不重复城市状况。
        // 中158=内距32+页眉23+下距8+温度行
        // 51+距4+逐时31≈149，余量逐时锚底
        // 分摊；小158=内距24+页眉21+下距6
        // +温度行44+距4+逐时31≈130，余量
        // 逐时锚底分摊不留空洞；大354≈266。
        // 逐时中档去图标两行，更新时刻中档
        // 并页眉、大档更新+来源锚底。
        VStack(alignment: .leading,
               spacing: family == .systemLarge
                   ? 6 : 4) {
            HStack(alignment: .center, spacing: 8) {
                Text("\(temp)°")
                    // 大温度恒常规字重（2027-01-02
                    // 327 真机仍指太粗）：无描边/
                    // 合成加粗/legibility 叠加，粗源
                    // 即 semibold 本身乘 36/40/58
                    // 大字；不认样式 weight。
                    .font(.system(size: tempSize,
                        weight: .regular))
                    .lineLimit(1)
                Spacer(minLength: 0)
                VStack(alignment: .trailing,
                       spacing: 2) {
                    if entry.widgetField("high")
                        || entry.widgetField("low"),
                       let high = content.high,
                       let low = content.low {
                        if family == .systemSmall {
                            Text("↑\(high)°")
                            Text("↓\(low)°")
                        } else {
                            Text("↑\(high)° ↓\(low)°")
                        }
                    }
                }
                .font(.system(size: 13 * scale,
                    weight: .semibold))
                .foregroundStyle(LiveOpStyle.muted)
                .lineLimit(1)
            }
            if entry.showHourly,
               entry.widgetField("hourly"),
               !content.hourly.isEmpty {
                // 位置状况上页眉后下方去重，
                // 小/中档逐时锚底填空洞不贴顶
                // 留下半空；大档同锚底。
                Spacer(minLength: 8)
                hourlyStrip
                    .padding(.top,
                        family == .systemLarge ? 6 : 0)
            }
            if family == .systemLarge {
                Spacer(minLength: 8)
            }
            if family == .systemLarge,
               !content.updatedLabel.isEmpty
                || (family == .systemLarge
                    && entry.showSource
                    && !content.sourceLabel.isEmpty) {
                HStack(spacing: 6) {
                    if !content.updatedLabel
                        .isEmpty {
                        Text(content.updatedLabel)
                    }
                    Spacer(minLength: 0)
                    if entry.showSource,
                       !content.sourceLabel
                        .isEmpty {
                        Text(content.sourceLabel)
                    }
                }
                .font(.system(size: 11 * scale))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
        }
    }

    /// 逐时横排：时标/图标/温度三行一列，
    /// 中档 5 时段、大档 6 时段等分填满。
    var hourlyStrip: some View {
        let count = family == .systemLarge ? 6 : family == .systemSmall ? 4 : 5
        return HStack(spacing: 0) {
            ForEach(
                Array(content.hourly
                    .prefix(count).enumerated()),
                id: \.offset) { _, h in
                VStack(spacing: 3) {
                    Text(h.label)
                        .font(.system(
                            size: (family
                                == .systemLarge
                                ? 13 : 11) * scale))
                        .foregroundStyle(
                            LiveOpStyle.muted)
                    if family == .systemLarge {
                        Image(systemName:
                            LiveOpStyle.glyph(
                                h.symbol, spec: spec))
                            .font(.system(
                                size: 18 * scale))
                            .foregroundStyle(headerTint)
                            .widgetAccentable()
                    }
                    Text("\(h.temp)°")
                        .font(.system(
                            size: (family
                                == .systemLarge
                                ? 15 : 13) * scale,
                            weight: .semibold))
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

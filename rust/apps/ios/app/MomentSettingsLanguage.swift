// ── 设置族·语言页（上帝文件第二轮拆分，自 MomentSettings.swift 迁出）──
// LanguageView 整段。行为等价、只移不改；跨文件引用
// 成员的访问级放宽逐处登记于拆分报告。

import Foundation
import SwiftUI
import UIKit

// ── 语言页（原生 i18n I2）：双列独立卡网格、
// 单列整卡分隔线；选中态勾选+淡染（状态词
// 入无障碍标签）；五包全内置使状态坍
// 缩为「使用中/内置」（E3：Web 的下载/已下载是平
// 台妥协，原生不抄，此即终局）；点行即切换（E4：
// 写偏好 + 即时换包，LANG 打点在 LangStore.apply）。
// 首行「跟随系统」为原生三态（立项 §3 + 用户裁定
// 2026-11-26），副文案显示当前解析到的语言本名。
struct LanguageView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    var body: some View {
        ChromeView(title: Lang.t("lang.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 语言卡彼此独立：双列谓词认
                // cardColumns（独立卡族 202/20
                // 封顶双列）入双列网格，选中态/
                // 勾选本体不变；单列逐值不变
                // （2026-12-26 补齐：此前注释写
                // 双列、实现单列限宽）。
                Group {
                    if SubpageLayout.tier
                        .cardColumns > 1 {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(),
                                         spacing: 20),
                                GridItem(.flexible(),
                                         spacing: 20),
                            ], spacing: 20) {
                            // 行序认 settingsRows
                            // languageList 段（骨架
                            // 分期四）：followSystem
                            // 行 + languageChoices
                            // 逐码展开。
                            ForEach(languageRowKeys,
                                    id: \.self) { key in
                                languageRow(key)
                                    .frame(
                                        maxWidth: .infinity,
                                        maxHeight: .infinity,
                                        alignment: .topLeading)
                                    .glassCard(
                                        radius: Radius.panel)
                            }
                        }
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(languageRowKeys
                                .enumerated()),
                                id: \.element) {
                                idx, key in
                                if idx > 0 {
                                    Rectangle()
                                        .fill(T.borderSoft)
                                        .frame(height: 0.5)
                                        .padding(
                                            .horizontal, 16)
                                }
                                languageRow(key)
                            }
                        }
                        .glassCard(radius: Radius.panel)
                    }
                }
                .settingsContentFrame(.wide)
            }
        }
        .onAppear {
            // 页进入行（G5）；切换打点随 i18n 落地
            // 于 LangStore（LANG applied /
            // follow-system ->，不在本页重复记）。
            DiagLog.shared.log(.trace, "SET language enter")
        }
    }

    /// 表行展开键序：followSystem 本行 +
    /// languageChoices 逐语言码；未知行键
    /// 跳过留决策行（src=skeleton）。
    private var languageRowKeys: [String] {
        (SettingsSkeleton.section("languageList")?
            .visibleRows ?? []).flatMap { row in
            switch row.kind {
            case .choice: return [row.key]
            case .choiceList:
                return LangStore.codes
            default:
                SettingsSkeleton.noteUnknownRow(
                    row.key, page: "language")
                return []
            }
        }
    }
    @ViewBuilder private func languageRow(
        _ key: String) -> some View {
        if key == "followSystem" {
            followCard
        } else {
            langCard(key)
        }
    }

    /// 跟随系统行：生效时状态「使用中」，未生效时
    /// 状态空；副文案恒显当前解析到的语言本名。
    private var followCard: some View {
        Button {
            langStore.applyFollowSystem()
        } label: {
            rowCard(
                badge: nil,
                name: Lang.t("lang.follow_system"),
                sub: LangStore.nativeName(langStore.code),
                status: langStore.followSystem
                    ? Lang.t("lang.active") : "",
                active: langStore.followSystem)
        }
        .buttonStyle(CardPressStyle())
    }

    private func langCard(_ code: String) -> some View {
        let active = !langStore.followSystem
            && langStore.code == code
        return Button {
            langStore.apply(code)
        } label: {
            rowCard(
                badge: code,
                name: LangStore.nativeName(code),
                sub: LangStore.englishName(code),
                status: active
                    ? Lang.t("lang.active") : "",
                active: active)
        }
        .buttonStyle(CardPressStyle())
    }

    /// 行卡形态：前置语言代码字标（2026-12-27
    /// 修正：zh/tw/us/jp/kr 小写代码单色、无
    /// 包裹底/环，字色认国旗主色；跟随系统非
    /// 语言保留 globe）+ 名 16 粗体 + 英文名
    /// 副文案 12 次级；选中勾选在尾。
    private func rowCard(badge: String?,
                         name: String, sub: String,
                         status: String,
                         active: Bool) -> some View {
        HStack(spacing: IconToken.rowSpacing(
            scale: SubpageLayout.tier.chromeScale)) {
            if let badge {
                LangCodeBadge(code: badge)
            } else {
                Image(systemName: Icons.globe)
                    .iconToken(.row, color: T.iconConnect)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(FontFactory.font(size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(sub)
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
            if active {
                Image(systemName:
                    Icons.checkmarkCircleFill)
                    .iconToken(.glyph, color: T.accentFg)
                    .accessibilityLabel(status)
            }
        }
        .padding(.horizontal, 16
                 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14
                 * SubpageLayout.tier.rowPadV)
        .contentShape(Rectangle())
        .background(active
            ? T.accent.opacity(T.capsuleTintOpacity)
            : Color.clear)
    }
}

/// 语言代码字标（色值单源 T.lang*，双端同值
/// Web --lang-*）：代码取地区俗称小写两字母，
/// 单色无包裹（无底/环/框），浅色认国旗主色、
/// 深色同色相提亮保可辨；槽 28 与行图标同几何。
struct LangCodeBadge: View {
    let code: String
    private var spec: (label: String, fg: Color) {
        switch code {
        case "zh-CN": return ("zh", T.langZh)
        case "zh-TW": return ("tw", T.langTw)
        case "en-US": return ("us", T.langUs)
        case "ja-JP": return ("jp", T.langJp)
        case "ko-KR": return ("kr", T.langKr)
        default:
            return (String(code.prefix(2)).lowercased(),
                    T.accentFg)
        }
    }
    var body: some View {
        let s = spec
        Text(s.label)
            .font(FontFactory.font(size: 13, weight: .bold))
            .foregroundStyle(s.fg)
            .frame(width: 28, height: 28)
            .accessibilityHidden(true)
    }
}

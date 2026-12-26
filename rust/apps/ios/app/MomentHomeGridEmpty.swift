// ── 首页宽屏网格空态面（ListView 扩展）（SZ216 体量拆分 自 MomentHomeGrid.swift 迁出，
// 纯搬移零行为变更；gridEmpty 访问级 private→internal 供同型扩展跨文件引用） ──
import Foundation
import SwiftUI
import UIKit

extension ListView {
    var gridEmpty: some View {
        // 三态（H3）：与窄屏 emptyRow 同构成——加载
        // 失败 / 搜索零结果 / 空库。此前只有两态：
        // 宽屏搜索无结果（visibleMemos 空）时误显
        // 空库态、动作还是「新建备忘」；搜索态标题
        // 含 query、动作应为「清除搜索」。度量沿批
        // A 已核的网格口径（钮 22/9 + top 10、纵
        // 56），只补状态不改度量。
        let state: (icon: String, title: String,
                    desc: String, action: String,
                    run: () -> Void) = {
            if library.loadFailed {
                return (Icons.exclamationmarkTriangle,
                        Lang.t("empty.load_error_title"),
                        Lang.t("empty.load_error_sub"),
                        Lang.t("empty.retry"),
                        { library.retryLoad() })
            }
            if library.searchHits != nil {
                return (Icons.magnifyingglass,
                        Lang.tf("empty.search_title",
                                ["q": nav.query]),
                        Lang.t("empty.search_sub"),
                        Lang.t("empty.clear_search"), {
                            nav.query = ""
                            library.search("")
                        })
            }
            return (Icons.noteText,
                    Lang.t("empty.library_title"),
                    Lang.t("list.empty_tip"),
                    Lang.t("empty.new_memo"), {
                        createAndOpen()
                    })
        }()
        return VStack(spacing: 8) {
            Image(systemName: state.icon)
                .font(FontFactory.font(size: f44, weight: .regular))
                .foregroundStyle(
                    T.textSecondary.opacity(0.55))
            Text(state.title)
                .font(FontFactory.font(size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(state.desc)
                .font(FontFactory.font(size: f13, weight: .regular))
                .lineSpacing(7)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: 280)
                .multilineTextAlignment(.center)
            Button {
                state.run()
            } label: {
                Text(state.action)
                    .font(FontFactory.font(size: groupFontSize,
                                  weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 9)
                    .background(T.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
            if !library.loadFailed
                && library.searchHits == nil {
                GuideHintRow()
            }
        }
        .padding(.vertical, 56)
    }

}

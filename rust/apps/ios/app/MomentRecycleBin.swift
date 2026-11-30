// ── 回收页（feat_recycle_bin）────────────────
// 设置页数据区入口的二级页：回收集（Library
// .pendingDeletions，软删打标落盘的持久集）的
// 唯一呈现面——列表（标题 / 删除时间 / 块数）、
// 单项恢复 / 彻底删除、清空回收页。两态模型
// （用户 2026-11-30 裁定）：备忘只有在库 / 在
// 回收页两态，本页「删除」才定删（走 Library
// .commitPendingDeletion 全定删唯一漏斗，附件
// 回收在漏斗内由孤儿回收线收口）、「恢复」走
// Library.restorePendingDeletion 核心单点（与
// 首页撤销 toast、桥 notes_restore_deleted 同
// 体）。行集由待删集单点派生，不另起双源。
//
// 形态语言沿设置族：ChromeView 页头 +
// settingsContentFrame 内容框 + glassCard 行
// 卡；删除/清空二次确认沿备份确认底表 C6 定案
// 形态（透明遮罩点按取消、标题居中、按钮纵列、
// 进场仅淡入无位移），破坏性主钮走 danger 实色。
// Diag 四动作打点：进页 RECYCLE enter / 恢复
// RECYCLE restore / 定删 RECYCLE purge / 清空
// RECYCLE purge_all（定删本体另有漏斗内的
// 「备忘已删除（定删）」结果行，链路可稽）。

import SwiftUI

struct RecycleBinView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    // 字体代次观察 + hub 派生喂点（设置族同宿面，
    // 与 BackupView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    private var f18: CGFloat {
        FontFactory.scaledSize(18, style: .body)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }

    /// 确认面状态：定删单篇（带 id）/ 清空全集，
    /// 二选一呈现（C6 底表单实例口径）。承载走
    /// 工具链定案口径（@State 宏插件缺失、状态
    /// 一律 ObservableObject + @StateObject，
    /// 与 PillState/BackupUI 同式；本文件落线
    /// 时误用 @State、0.9.81 组版 tree 冒烟构建
    /// 段实红后改判至此）。
    final class ConfirmState: ObservableObject {
        @Published var confirmPurgeId: String?
        @Published var confirmEmptyAll = false
    }
    @StateObject private var confirm = ConfirmState()

    /// 行集单点派生：待删集按删除时刻降序（最近
    /// 删的在前），同值 id 升序定序——与核心登记
    /// 序同定序口径，呈现不随字典迭代序漂移。
    private var entries: [(item: MemoItem, atMs: Int64)] {
        library.pendingDeletions.values.sorted { a, b in
            a.atMs != b.atMs
                ? a.atMs > b.atMs
                : a.item.id < b.item.id
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ChromeView(title: Lang.t("recycle.title"),
                       onBack: { dismiss() }) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if entries.isEmpty {
                            Text(Lang.t("recycle.empty"))
                                .font(FontFactory.font(
                                    size: f14, weight: .regular))
                                .foregroundStyle(T.glassLabel)
                                .frame(maxWidth: .infinity,
                                       alignment: .center)
                                .padding(.vertical, 28)
                                .glassCard(radius: Radius.panel)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(entries
                                    .enumerated()),
                                        id: \.element.item.id) {
                                    idx, entry in
                                    recycleRow(entry.item,
                                               atMs: entry.atMs)
                                    if idx < entries.count - 1 {
                                        Rectangle()
                                            .fill(T.borderSoft)
                                            .frame(height: 0.5)
                                            .padding(
                                                .horizontal, 16)
                                    }
                                }
                            }
                            .glassCard(radius: Radius.panel)
                            // 清空行：整宽破坏性动作行
                            // （与行卡同形态语言，独立
                            // 卡承接，点按走二次确认）。
                            Button {
                                confirm.confirmEmptyAll = true
                            } label: {
                                Text(Lang.t("recycle.empty_all"))
                                    .font(.system(
                                        size: f14,
                                        weight: .bold))
                                    .foregroundStyle(T.danger)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 44)
                            }
                            .buttonStyle(.plain)
                            .glassCard(radius: Radius.panel)
                            .padding(.top, 18)
                        }
                    }
                    .settingsContentFrame()
                }
            }
            if confirm.confirmPurgeId != nil
                || confirm.confirmEmptyAll {
                confirmSheet
                    .transition(.opacity)
                    .animation(.spring(response: 0.25,
                                       dampingFraction: 0.86),
                               value: confirm.confirmPurgeId != nil
                                   || confirm.confirmEmptyAll)
            }
        }
        .onAppear {
            DiagLog.shared.log(.info,
                "RECYCLE enter n="
                + "\(library.pendingDeletions.count)")
        }
    }

    /// 单行：标题（空回退无标题）+ 删除时间/块数
    /// meta + 恢复/彻底删除两动作（行内直达，无
    /// 滑动菜单——设置族行形态无滑动先例，且两
    /// 动作皆高频目标）。
    private func recycleRow(_ item: MemoItem,
                            atMs: Int64) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title.isEmpty
                    ? Lang.t("list.untitled") : item.title)
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(1)
                Text(Lang.tf("recycle.meta", [
                    "when": Fmt.backupWhen(
                        Double(atMs) / 1000),
                    "n": "\(item.blocks.count)",
                ]))
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            Button {
                DiagLog.shared.log(.info,
                    "RECYCLE restore id=\(item.id)")
                library.restorePendingDeletion(id: item.id)
            } label: {
                Text(Lang.t("recycle.restore"))
                    .font(.system(size: f14, weight: .bold))
                    .foregroundStyle(T.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }
            .buttonStyle(CardPressStyle())
            Button {
                confirm.confirmPurgeId = item.id
            } label: {
                Text(Lang.t("recycle.purge"))
                    .font(.system(size: f14, weight: .bold))
                    .foregroundStyle(T.danger)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }
            .buttonStyle(CardPressStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    /// 二次确认底表（C6 定案形态，沿 BackupView
    /// backupConfirmSheet）：透明遮罩点按取消；
    /// 卡左右 14、底距 safe+14、max-width 600、
    /// radius 28；标题 18 bold 居中、消息 13 次级
    /// 居中；按钮纵列 gap 10、minHeight 44、
    /// radius pill，主钮 danger 实色白字（破坏性
    /// 定案色，与备份 accent 主钮分工）、取消钮
    /// 内容档。进场 250ms 弹簧仅淡入无位移由外层
    /// transition/animation 承接（同备份面）。
    private var confirmSheet: some View {
        let purgeItem = confirm.confirmPurgeId.flatMap {
            library.pendingDeletions[$0]?.item
        }
        let isEmptyAll = confirm.confirmEmptyAll
        return GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.clear
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        confirm.confirmPurgeId = nil
                        confirm.confirmEmptyAll = false
                    }
                VStack(spacing: 0) {
                    Text(isEmptyAll
                        ? Lang.t("recycle.empty_title")
                        : Lang.t("recycle.purge_title"))
                        .font(.system(size: f18,
                                      weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text(isEmptyAll
                        ? Lang.tf("recycle.empty_msg",
                                  ["n": "\(entries.count)"])
                        : Lang.tf("recycle.purge_msg", [
                            "title": purgeItem.map {
                                $0.title.isEmpty
                                    ? Lang.t("list.untitled")
                                    : $0.title
                            } ?? "",
                        ]))
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .lineSpacing(6)
                        .foregroundStyle(T.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 12)
                    VStack(spacing: 10) {
                        Button {
                            if isEmptyAll {
                                let ids = entries.map {
                                    $0.item.id
                                }
                                DiagLog.shared.log(.info,
                                    "RECYCLE purge_all n="
                                    + "\(ids.count)")
                                confirm.confirmEmptyAll = false
                                for id in ids {
                                    library
                                        .commitPendingDeletion(
                                            id: id)
                                }
                            } else if let id = confirm.confirmPurgeId {
                                DiagLog.shared.log(.info,
                                    "RECYCLE purge id=\(id)")
                                confirm.confirmPurgeId = nil
                                library.commitPendingDeletion(
                                    id: id)
                            }
                        } label: {
                            Text(isEmptyAll
                                ? Lang.t("recycle.empty_all")
                                : Lang.t("recycle.purge"))
                                .font(.system(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.onAccent)
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 44)
                                .background(
                                    T.danger,
                                    in: RoundedRectangle(
                                        cornerRadius: Radius.pill))
                        }
                        .buttonStyle(.plain)
                        Button {
                            confirm.confirmPurgeId = nil
                            confirm.confirmEmptyAll = false
                        } label: {
                            Text(Lang.t("action.cancel"))
                                .font(.system(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.textMain)
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 44)
                                .background(
                                    T.contentBg,
                                    in: RoundedRectangle(
                                        cornerRadius: Radius.pill))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 12)
                }
                .padding(.horizontal, 14)
                .padding(.top, 14)
                .padding(.bottom,
                         14 + geo.safeAreaInsets.bottom)
                .frame(maxWidth: 600)
                .glassCard(radius: Radius.panel)
                .padding(.horizontal, 14)
                .padding(.bottom,
                         geo.safeAreaInsets.bottom + 14)
            }
        }
    }
}

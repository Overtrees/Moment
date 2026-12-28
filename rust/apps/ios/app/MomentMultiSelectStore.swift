// 多选状态承载与勾选框（SZ216 体量拆分自
// MomentHomeMultiSelect.swift 迁出，纯搬移零行为变更）。
import Foundation
import SwiftUI
import UIKit

/// 行帧上报视图（帧通道单点）：实例令牌认写
/// 者，消失只清自己令牌的帧——跨区移动时旧格
/// 消失清净陈旧帧、新格先写不被误清（机制见
/// RowFrameStore 令牌注）。网格卡与列表行同
/// 消费本视图，帧寿命单点维护。令牌持盒走
/// ObservableObject（@State 宏插件缺失禁用）。
struct FrameReporter: View {
    final class Token: ObservableObject {
        let id = UUID()
    }
    let store: ListView.RowFrameStore
    let id: String
    @StateObject private var token = Token()
    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear {
                    store.write(
                        id, geo.frame(in: .global),
                        token.id)
                }
                .onChange(of: geo.frame(
                    in: .global)) { f in
                    store.write(id, f, token.id)
                }
                .onDisappear {
                    store.clear(id, token.id)
                }
        }
    }
}

/// 多选会话状态承载（与回收页 RecycleUIState 同
/// 形：模式与勾选集住独立 ObservableObject，行视
/// 图与操作栏同读一份）。呈现态（栏在屏/面板阶
/// 段/分享项）与会话态（勾选集）分开——栏退场不
/// 动勾选集，动作完成由 ListView 单点收尾退出。
final class MultiSelectStore: ObservableObject {
    @Published var active = false
    @Published var selection: Set<String> = []
    /// 长按按下中的行 id（按下态呈现的驱动源；
    /// 识别/取消即清）。
    @Published var pressingId: String?
    /// 导出面板阶段：none/format/package（多篇选
    /// 完格式后再进 package，单篇直出不进）。
    @Published var sheetStage: MultiSheetStage = .none
    /// 最近一次多选分享已上屏的文件名（线 CI）：
    /// UIKit 呈现链完成回调写入，桥场景与 Diag
    /// 对账面（呈现真上屏的证据，非请求已发）。
    @Published var shareShownFile = ""
    /// 最近一次多选导出的清单（名:字节,逗号序=
    /// 勾选呈现序）——桥场景与 Diag 的对账面。
    @Published var lastManifest = ""
    /// 网格卡左滑揭示中的卡 id（单揭示协调单
    /// 点：新卡揭示即关旧卡，与 List 左滑单开
    /// 同口径；MultiGridCardTail 读写）。
    @Published var gridRevealId: String?
    /// 网格卡左滑状态注册表（单卡一份、按 id
    /// 复用）：Face 呈现与 GridPanBridge 拖拽
    /// 驱动同读一份，桥经本表定位被拖卡状态。
    var gridSwipeStates: [String: GridCardSwipeState] = [:]
    func gridSwipeState(for id: String)
        -> GridCardSwipeState {
        if let s = gridSwipeStates[id] { return s }
        let s = GridCardSwipeState()
        gridSwipeStates[id] = s
        return s
    }
    /// 单文件 MD 体积引导（线 AO）：面板呈现时
    /// 经 core 估算单源判定（选中篇合计），MD
    /// 行明细文案据此引导资产包。
    @Published var mdRecommendBundle = false
    /// MD 子面板形态（线 AS）：默认随引导（超
    /// 阈值资产包），用户改选记 mdFormUser。
    @Published var mdFormBundle = false
    @Published var mdFormUser = false
    /// 选项面重绘戳（偏好 UserDefaults 单源）。
    @Published var optsStamp = 0
    /// 导出选项段内容高（线 BA 贴合 detent）。
    @Published var optionsSheetH: CGFloat = 0
    /// 锁定导出验证在飞（批二）：面板行禁用+
    /// 转圈，失败阶段保留（守卫在
    /// MomentNoteLock.runMultiExport）。
    @Published var lockVerifying = false
    /// 已选格式（面板两段间传递）。
    var format = "md"
    /// PDF 生成器持有（PdfMaker 自持离屏 WebView，
    /// 完成前须强引，与 EditorModel.pdfMaker 同式）。
    var pdfMaker: PdfMaker?
}

enum MultiSheetStage {
    case none, format, package, mdOptions, htmlOptions
}

/// 多选导出的打包方式（用户改判：多篇两选；单篇
/// 恒 single 直出、无打包选择）。
enum MultiPackage {
    case single, zip, merge
}

struct MultiShareItem: Identifiable {
    let url: URL
    /// HTML 自备分享预览（任务25，单篇/合并同
    /// 口径；ZIP/其余格式 nil 走系统缩略图）。
    var previewTitle: String? = nil
    var previewImage: UIImage? = nil
    var id: String { url.path }
}

/// 勾选框（列表行与网格卡共用呈现，
/// impl_multiselect_check_left_20261203 改位）：
/// 形态复用回收页勾选框单点口径（recycleRow：
/// 20 号 circle/checkmark.circle.fill 图标、无
/// 底盘、未选次级色/已选 accent——图标单源同
/// 出 Icons）；位置在卡片本体左侧外（调用侧
/// padding 让位带内、垂直居中），进场走左滑入
/// + 淡入（与卡片让位同弹簧）。旧右上 22 号带
/// padding 圈已退役。填充切换由调用侧
/// .animation 作用于 selection 值驱动。
struct MultiCheckCircle: View {
    let selected: Bool
    var body: some View {
        Image(systemName: selected
              ? Icons.checkmarkCircleFill
              : Icons.circle)
            .font(FontFactory.font(size: 20,
                                   weight: .regular))
            .foregroundStyle(selected
                             ? T.accentFg : T.textSecondary)
            .transition(.move(edge: .leading)
                .combined(with: .opacity))
    }
}

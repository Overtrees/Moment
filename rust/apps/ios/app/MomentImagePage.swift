// 图片页（上帝文件拆分 B3 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。ImagePageView（独立
// 图片页：页头返回 + 文件名标题 + 图 contain 适
// 配 + 缩放查看）整段迁出（含原节注释头）。
import Foundation
import SwiftUI

// ── 图片页（对齐 Web：页头返回+文件名标题，图 contain
// 适配可用区、大图只缩、小图不放大、区内居中） ──────
struct ImagePageView: View {
    var fileId: String?
    var urlString: String?
    var name: String
    var library: Library
    /// 返回出口（0.9.50）：转场宿主注入（pop 图片
    /// 页承载控制器）；在位时优先于环境 dismiss。
    var onClose: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    @StateObject private var loader = ImageLoader()
    @StateObject private var flags = ImgPageFlags()
    // 语义字体喂点（fix_dynamic_type_follow）：失
    // 败文案此前无字体、继承环境默认 body——与语
    // 义样式同通道，一并收口至喂点。
    @ScaledMetric(relativeTo: .body)
    private var f17: CGFloat = 17

    /// 打点去重标志（@State 宏在本工具链不可用，走
    /// ObservableObject 持有）。
    private final class ImgPageFlags: ObservableObject {
        @Published var loggedOpen = false
        @Published var loggedClose = false
        /// 可用区量测通道（U5）：body 的
        /// GeometryReader 回写（页宽与 availH，
        /// 与呈现判定同源同点），供 image.view
        /// 注册面的适配几何状态读。
        @Published var viewportW: CGFloat = 0
        @Published var availH: CGFloat = 0
    }

    /// 标题（Web 口径）：fileId 在时按 attachment-
    /// Name 查名序取真实名（清单优先 → 节点名兜
    /// 底），查无才用调用点传入名；URL 图无清单
    /// 名，用节点名（多为兜底「图片」）。
    private var displayName: String {
        if let fid = fileId,
           let real = library.attachmentName(for: fid) {
            return real
        }
        return name
    }

    /// 页头呈现名（用户 2026-11-26 定）：真实文件名
    /// 超过 12 字时只显前 12 字 + 「…」；截断仅作用
    /// 于呈现，Diag 的 IMGPAGE 行仍记全名。
    private var titleText: String {
        let n = displayName
        guard n.count > 12 else { return n }
        return String(n.prefix(12)) + "…"
    }

    private func logCloseOnce() {
        guard !flags.loggedClose else { return }
        flags.loggedClose = true
        DiagLog.shared.log(.trace, "IMGPAGE close")
    }

    var body: some View {
        // 图片页全幅出血：页头贴屏缘（column
        // nil），钮径仍随档缩放。
        ChromeView(title: titleText, onBack: {
            logCloseOnce()
            if let onClose { onClose() } else { dismiss() }
        }, column: nil) {
            GeometryReader { geo in
                // 可用区（Web .img-page-content 沿用
                // .page-content 口径，panels.css）：顶
                // 让 126、底让 40 + safeBottom。图判定
                // 与呈现同用 availH（0.9.34 的同源口径
                // 保留，本批只换让位数值对齐 Web，
                // 审计 L-4）。
                let availH = geo.size.height - 126
                    - 40 - geo.safeAreaInsets.bottom
                Group {
                    if let img = loader.image {
                        // 缩放查看（用户 2026-11-26 裁
                        // 定）：初始 contain 适配（判定高
                        // availH 与呈现同口径），捏合/双
                        // 击缩放、平移、动图播放在承载
                        // 视图内（ZoomableImageView）。
                        ZoomableImageView(
                            image: img,
                            viewport: CGSize(
                                width: geo.size.width,
                                height: availH))
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity)
                    } else if loader.failed {
                        // 失败面点按重试（audit_
                        // perf_data_20261130 D-8）：
                        // 旧形态只有静态文案、重进
                        // 页面外无恢复路（且同键闸
                        // 门恒 .skip、重调 load 无
                        // 效）；重试经 loader.retry
                        // 的闸门复位单点全程重走。
                        VStack(spacing: 10) {
                            Text(Lang.t("imgpage.load_failed"))
                                .font(FontFactory.font(size: f17, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                            Button {
                                loader.retry(
                                    fileId: fileId,
                                    urlString: urlString,
                                    library: library,
                                    maxPixel: nil)
                            } label: {
                                Text(Lang.t("media.retry"))
                                    .font(FontFactory.font(size: f17, weight: .regular))
                                    .foregroundStyle(T.accentFg)
                            }
                        }
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity)
                    } else {
                        ProgressView()
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity)
                    }
                }
                .padding(.top, 126)
                .padding(.bottom,
                         40 + geo.safeAreaInsets.bottom)
                // 可用区回写（U5）：与上方 availH
                // 判定同点同源，探针/场景据此对读
                // 适配几何，不在消费方重算公式。
                .onAppear {
                    flags.viewportW = geo.size.width
                    flags.availH = availH
                }
                .onChange(of: geo.size) { s in
                    flags.viewportW = s.width
                    flags.availH = s.height - 126
                        - 40 - geo.safeAreaInsets.bottom
                }
            }
        }
        .onAppear {
            loader.load(fileId: fileId, urlString: urlString,
                        library: library)
        }
        .onChange(of: loader.image != nil) { ready in
            // IMGPAGE open 行（Web 口径）：图就绪后记，
            // 带文件名与自然像素尺寸（size 为点、乘
            // scale 还原像素——批 K F2，此前直记点数
            // 在 3× 机上只有 Web 的 1/3）；失败记
            // nat=error。
            guard ready, !flags.loggedOpen,
                  let img = loader.image else { return }
            flags.loggedOpen = true
            DiagLog.shared.log(.trace,
                "IMGPAGE open name=\(displayName) "
                + "nat=\(Int(img.size.width * img.scale))x"
                + "\(Int(img.size.height * img.scale))")
        }
        .onChange(of: loader.failed) { failed in
            guard failed, !flags.loggedOpen else { return }
            flags.loggedOpen = true
            DiagLog.shared.log(.error,
                "IMGPAGE open name=\(displayName) nat=error")
        }
        .onDisappear {
            // 侧滑返回不走页头钮：兜底记 close（与钮
            // 路径去重，Web 只记钮、此为覆盖增强）。
            logCloseOnce()
        }
        // 自检驱动注册（U5）：图片页面——标题与
        // 适配几何状态读（fit = contain 适配式：
        // scale = min(availW/图宽, availH/图高,
        // 1)，大图只缩、小图不放大，与呈现判定
        // 同式）；close 与页头返回同体。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "image.view", kind: "page",
                instance: "-",
                actions: [
                    "close": { _ in
                        logCloseOnce()
                        if let onClose {
                            onClose()
                        } else {
                            dismiss()
                        }
                    },
                ],
                state: [
                    "title": { titleText },
                    "name": { displayName },
                    "hasImage": {
                        loader.image != nil
                            ? "true" : "false"
                    },
                    "failed": {
                        loader.failed
                            ? "true" : "false"
                    },
                    "natW": {
                        loader.image.map {
                            "\($0.size.width)"
                        } ?? ""
                    },
                    "natH": {
                        loader.image.map {
                            "\($0.size.height)"
                        } ?? ""
                    },
                    "availW": { "\(flags.viewportW)" },
                    "availH": { "\(flags.availH)" },
                    "fitW": {
                        guard let img = loader.image,
                              flags.viewportW > 0,
                              flags.availH > 0
                        else { return "" }
                        let s = min(
                            flags.viewportW
                                / img.size.width,
                            flags.availH
                                / img.size.height,
                            1)
                        return "\(img.size.width * s)"
                    },
                    "fitH": {
                        guard let img = loader.image,
                              flags.viewportW > 0,
                              flags.availH > 0
                        else { return "" }
                        let s = min(
                            flags.viewportW
                                / img.size.width,
                            flags.availH
                                / img.size.height,
                            1)
                        return "\(img.size.height * s)"
                    },
                ])
        })
    }
}

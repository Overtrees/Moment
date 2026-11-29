// Moment 原生阶段 2 首版：SwiftUI + moment-ffi（Rust Core）。
// 列表（日期分组/搜索/置顶/删除/新建）+ 块编辑器（段落/
// 标题/todo 可编辑、长按拖拽重排、块增删、自动存回）。
// 现状（0.5.0）：列表/搜索/编辑/行内标记（含 link 段 url
// 保真）/图片/gallery/卡片/视频/附件/imgText 块、块类型
// 切换、ZIP 互通、Diag lite 均已入。余：双栏宽屏形态、
// 斜杠菜单。
// 工具链口径：@State 的 $ 投影不可用，状态一律走
// ObservableObject + 显式 Binding（见 spike/SPIKE.md）。
import SwiftUI
import UIKit
import ImageIO
import UniformTypeIdentifiers
import WebKit
import WebKit
import AVKit
import PhotosUI
import CoreLocation

enum Clock {
    static let t0 = ProcessInfo.processInfo.systemUptime
    static func ms() -> Int {
        Int((ProcessInfo.processInfo.systemUptime - t0) * 1000)
    }
    // 共享 formatter（0.9.48，治 S1 单价）：ISO8601
    // DateFormatter 的构造是已知贵操作，此前 isoNow/
    // parseISO 每次调用新建一个——列表归组每趟对全
    // 库逐篇付一遍构造价。两形态（带/不带小数秒）各
    // 预建一个共享实例；formatter 本身非线程安全，
    // 全部访问经锁串行（解析是短临界区）。解析结果
    // 按篇缓存未取：MemoItem 为值类型、getter 不可
    // memoize，构造期缓存需显式 init 手术改造全部加
    // 载路径——共享 formatter 已除去构造价这一主项，
    // 余下纯解析为 µs 级，二阶收益不值当（报告方向
    // 2 的取舍）。
    private static let isoLock = NSLock()
    private static let isoFull: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime,
                           .withFractionalSeconds]
        return f
    }()
    private static let isoPlain: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()
    static func isoNow() -> String {
        isoLock.lock()
        defer { isoLock.unlock() }
        return isoFull.string(from: Date())
    }
    static func parseISO(_ s: String) -> Date? {
        isoLock.lock()
        defer { isoLock.unlock() }
        return isoFull.date(from: s)
            ?? isoPlain.date(from: s)
    }
}

/// 图片页缩放查看（用户 2026-11-26 裁定，破例于
/// 2024 定案的无手势口径）：UIScrollView 承载——初
/// 始按 contain 适配（小图不放大、上限 1:1），捏合
/// 缩放至适配倍率 ×4、双击在适配↔2.5 倍间切换、缩
/// 放后可平移，图小于视口时居中。动图由 UIImageView
/// 播 animatedImage（decodeImage 组装）。
struct ZoomableImageView: UIViewRepresentable {
    var image: UIImage
    var viewport: CGSize

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIScrollView {
        let sv = UIScrollView()
        sv.delegate = context.coordinator
        sv.showsVerticalScrollIndicator = false
        sv.showsHorizontalScrollIndicator = false
        sv.bouncesZoom = true
        let iv = UIImageView(image: image)
        iv.frame = CGRect(origin: .zero, size: image.size)
        sv.addSubview(iv)
        context.coordinator.imageView = iv
        context.coordinator.scrollView = sv
        let dbl = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.doubleTap(_:)))
        dbl.numberOfTapsRequired = 2
        sv.addGestureRecognizer(dbl)
        // 状态栏像素保底源在位注册（图面存续期）。
        context.coordinator.registerStatusBarSource()
        return sv
    }

    static func dismantleUIView(_ sv: UIScrollView,
                                coordinator: Coordinator) {
        StatusBarEngine.shared.setImagePixelSource(nil)
    }

    func updateUIView(_ sv: UIScrollView,
                      context: Context) {
        let c = context.coordinator
        if c.imageView?.image !== image {
            c.imageView?.image = image
            c.imageView?.frame = CGRect(origin: .zero,
                                         size: image.size)
            sv.zoomScale = 0
        }
        c.fit(in: sv, viewport: viewport, imageSize: image.size)
        // 图就绪/换图落定必实算一次（状态栏触发
        // 口径：终态不停在中间态）。
        StatusBarEngine.shared.inputChanged()
    }

    final class Coordinator: NSObject, UIScrollViewDelegate {
        weak var imageView: UIImageView?
        weak var scrollView: UIScrollView?

        /// 状态栏像素保底源（impl_statusbar_native_
        /// adaptation）：带中心（window 坐标）映射
        /// 进图视图本地坐标，图覆盖该点才经
        /// StatusBarPixel 采样。回采样三态（fix_
        /// statusbar_sampling_integrity）：视图未入
        /// 窗 / 图未备好回 .notReady（引擎暂缓判
        /// 定）；覆盖门为裁剪感知——带中心须落在
        /// 图视图的可见区（图帧 ∩ 滚动框帧，滚动
        /// 框是本链唯一的裁剪祖先）内才采样，旧
        /// convert + bounds 门不感知裁剪：缩放平
        /// 移后图帧可伸出滚动框、其内容在带下并
        /// 不可见，旧门会在该形态下把不存在的图
        /// 色当实测（对照案 L1/L4 同型）；门外回
        /// .notCovered（带下实景即页背景）。采样
        /// 点恒为带中心单点，不放大采样面。
        func registerStatusBarSource() {
            StatusBarEngine.shared.setImagePixelSource {
                [weak self] ctx in
                guard let self, ctx.bandH > 0,
                      let iv = imageView,
                      let sv = scrollView
                else { return .notReady }
                guard let window = sv.window,
                      let img = iv.image
                else { return .notReady }
                let bandCenter = CGPoint(
                    x: ctx.viewSize.width / 2,
                    y: ctx.bandH / 2)
                let visible = iv.convert(iv.bounds,
                                         to: window)
                    .intersection(sv.convert(sv.bounds,
                                             to: window))
                guard visible.contains(bandCenter)
                else { return .notCovered }
                let p = iv.convert(bandCenter, from: window)
                guard iv.bounds.contains(p)
                else { return .notCovered }
                return StatusBarPixel.imagePoint(
                    image: img, pointInImageView: p)
            }
        }
        /// 上次 fit 的视口（L-5）：尺寸变化（旋转/
        /// 分栏）即触发倍率与偏移复位；不变时 fit 只
        /// 做下限抬回，不打扰用户缩放态。
        var lastViewport: CGSize = .zero

        func viewForZooming(in sv: UIScrollView) -> UIView? {
            imageView
        }

        func fit(in sv: UIScrollView, viewport: CGSize,
                 imageSize: CGSize) {
            guard viewport.width > 0, imageSize.width > 0
            else { return }
            let fitScale = min(viewport.width / imageSize.width,
                               viewport.height / imageSize.height)
            let base = min(fitScale, 1)
            sv.minimumZoomScale = base
            // 缩放上限 = 适配倍率 ×4、保底 1.0（批 K
            // F3 裁定保留）：超大图 base<0.25 时保底
            // 使 1:1 像素级查看恒可达，属增强；常规
            // 图与小图（base≥0.25）保底不触发、与 ×4
            // 口径逐值等价。verify [22] K22-2 锁此式。
            sv.maximumZoomScale = max(base * 4, 1)
            sv.contentSize = imageSize
            // 视口尺寸变化（旋转/分栏，审计 L-5）：
            // 旧倍率可大于新 base、旧平移在新视口无
            // 意义——倍率钳回 base、偏移归零居中。
            let resized = lastViewport != viewport
            lastViewport = viewport
            if resized {
                sv.zoomScale = base
            } else if sv.zoomScale < base
                        || sv.zoomScale == 0 {
                sv.zoomScale = base
            }
            center(in: sv, viewport: viewport)
            if resized {
                sv.contentOffset = CGPoint(
                    x: -sv.contentInset.left,
                    y: -sv.contentInset.top)
            }
        }

        func scrollViewDidZoom(_ sv: UIScrollView) {
            center(in: sv, viewport: sv.bounds.size)
            // 缩放跨区 → 状态栏重估（引擎内去抖/
            // 驻留把关，滚动高频回调不直接翻转）。
            StatusBarEngine.shared.inputChanged()
        }

        /// 滚动跨区重估（同 DidZoom 口径）。
        func scrollViewDidScroll(_ sv: UIScrollView) {
            StatusBarEngine.shared.inputChanged()
        }

        /// 拖动/减速落定必实算一次（终态不停在中
        /// 间态，与图就绪落定同口径）。
        func scrollViewDidEndDragging(
            _ sv: UIScrollView, willDecelerate: Bool) {
            StatusBarEngine.shared.inputChanged()
        }

        func scrollViewDidEndDecelerating(
            _ sv: UIScrollView) {
            StatusBarEngine.shared.inputChanged()
        }

        /// 图（缩放后）小于视口时以 contentInset 居中。
        func center(in sv: UIScrollView, viewport: CGSize) {
            guard let iv = imageView else { return }
            let c = iv.frame.size
            let x = max((viewport.width - c.width) / 2, 0)
            let y = max((viewport.height - c.height) / 2, 0)
            sv.contentInset = UIEdgeInsets(
                top: y, left: x, bottom: y, right: x)
        }

        @objc func doubleTap(_ r: UITapGestureRecognizer) {
            guard let sv = scrollView, let iv = imageView
            else { return }
            if sv.zoomScale > sv.minimumZoomScale + 0.01 {
                sv.setZoomScale(sv.minimumZoomScale,
                                animated: true)
            } else {
                let p = r.location(in: iv)
                let target = min(sv.minimumZoomScale * 2.5,
                                 sv.maximumZoomScale)
                let w = sv.bounds.width / target
                let h = sv.bounds.height / target
                sv.zoom(to: CGRect(x: p.x - w / 2,
                                   y: p.y - h / 2,
                                   width: w, height: h),
                        animated: true)
            }
        }
    }
}

struct ItemImageView: View {
    let fileId: String?
    let urlString: String?
    var library: Library
    /// 占位面族（fix_card_skeleton_face_color）：
    /// 占位面恒与所在卡面同源同变量——编辑器内
    /// 各面（画廊瓦/附件单图/链接卡封面）卡面为
    /// 实色 T.contentBg（默认支）；首页卡面为玻
    /// 璃合成（GlassCard 同式），其封面调用点传
    /// true、占位走同合成。面族由调用点按所在
    /// 卡面声明、本视图不自判。
    var glassFace: Bool = false
    /// 注册面地标域（fix_bridge_verify_
    /// followups）：image.item 的 instance 键
    /// 此前由全部调用点共用裸 fid/url——同 fid
    /// 的封面（首页 coverPair 派生 = 文档序首
    /// 图、与画廊首瓦恒同 fid）与瓦面同键，后
    /// 注册者夺键、属主注销后键悬空，场景按
    /// fid 读 tone 时读到的可能是封面 loader
    /// 或空缺（EDT-63 装机两跑 step4 全
    /// none 定性：探针地标假设失配、非渲染
    /// 缺陷）。现仅画廊瓦用裸键（全部既有场
    /// 景读点皆指瓦面），其余调用点必须传非
    /// 空域：实例键 = 域 + ":" + 裸键；结构
    /// 由 verify [87] BF87-1 普查锁。
    var anchorScope: String = ""
    /// 接缝分割线（fix_card_zone_divider）：
    /// 复合卡图区在占位态与相邻文区同引卡面
    /// 变量后无界——本面底缘即图/文接缝的调
    /// 用点（链接/音乐卡封面）传 true、占位
    /// 支底缘恒挂发丝线（供色 T.borderSoft
    /// 单点）；成图态本支不达、天然无线（以
    /// 图边为界）。面族由调用点声明、本视图
    /// 不自判（与 glassFace 同式）；纯图区调
    /// 用点（画廊瓦/附件单图/首页封面）不
    /// 传、恒无线。
    var bottomSeam: Bool = false
    @StateObject private var loader = ImageLoader()

    /// 换面动画键（fix_card_edit_image_transi-
    /// tions）：图身份一变，Group 内随图派生的
    /// 几何（附件单图等高随图比的面）走既有
    /// 0.2 easeInOut 动画、不跳变；定高面
    /// （gallery 瓦/封面）几何恒定、无感。
    private var swapID: ObjectIdentifier? {
        loader.image.map(ObjectIdentifier.init)
    }

    var body: some View {
        Group {
            if let img = loader.image {
                // 动图承载（AUD-D-01）：fill 语义
                // 由 AnimImageView 复刻，GIF 逐帧
                // 由 UIImageView 驱动。
                AnimImageView(image: img,
                              mode: .scaleAspectFill)
            } else {
                // 占位面 = 卡面同源（fix_card_
                // skeleton_face_color，用户
                // 2026-11-29 定：卡类块骨架/
                // 占位面颜色统一为卡面同一变
                // 量）：默认支引卡面令牌
                // T.contentBg；glassFace 支走
                // 玻璃合成面单点 GlassComposite-
                // Face（与 GlassCard 同一合成、
                // 无边——边与裁切由所在卡面本
                // 体承担）。沿革：初代 Color.
                // secondary 0.15 散写 →
                // fillSubtle 族（黑 3% 叠备忘
                // 底、与白卡面异色成灰 patch，
                // 用户截图实报）→ 本批收口。
                Group {
                    if glassFace {
                        GlassCompositeFace(
                            shape: Rectangle())
                    } else {
                        Rectangle()
                            .fill(T.contentBg)
                    }
                }
                .overlay {
                    Image(systemName: loader.failed
                        ? "photo.badge.exclamationmark"
                        : "photo")
                        .foregroundStyle(.secondary)
                }
                .overlay(alignment: .bottom) {
                    // 接缝分割线（fix_card_
                    // zone_divider）：仅
                    // bottomSeam 声明面（复合
                    // 卡封面）在占位态底缘挂线。
                    if bottomSeam {
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(height: 0.5)
                    }
                }
            }
        }
        .clipped()
        .animation(.easeInOut(duration: 0.2),
                   value: swapID)
        .onAppear {
            loader.load(fileId: fileId, urlString: urlString,
                        library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        // 源键变化重呈 loader（fix_image_card_
        // load）：gallery 换图/删项移位后瓦随项走
        // 靠此钩 + 闸门键控，旧图不再按位留守。
        .onChange(of: fileId) { _ in
            loader.load(fileId: fileId,
                        urlString: urlString,
                        library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        .onChange(of: urlString) { _ in
            loader.load(fileId: fileId,
                        urlString: urlString,
                        library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        .background(UITestAnchor(providesFrame: false) {
            UITestSurfaceEntry(
                id: "image.item", kind: "image",
                instance: anchorScope.isEmpty
                    ? (fileId ?? urlString ?? "none")
                    : anchorScope + ":"
                        + (fileId ?? urlString
                            ?? "none"),
                state: [
                    "fid": { fileId ?? "" },
                    "url": { urlString ?? "" },
                    "hasImage": {
                        loader.image != nil
                            ? "true" : "false"
                    },
                    "failed": {
                        loader.failed ? "true" : "false"
                    },
                    "viaCache": {
                        loader.viaCache ? "true" : "false"
                    },
                    "tone": { imgToneHex(loader.image) },
                ])
        })
    }
}

struct ImageBlockView: View {
    @ObservedObject var block: BlockState
    @ObservedObject var editor: EditorModel
    var library: Library
    /// 拾起态（图本体即视觉面，框挂图上、半径 22）。
    var lifted: Bool = false
    @StateObject private var loader = ImageLoader()
    // 语义字体喂点（fix_dynamic_type_follow：
    // relativeTo = 被替样式本身、与 UIFontMetrics
    // 同表；下同各视图）。
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15

    /// 换面动画键（fix_card_edit_image_transi-
    /// tions）：图块高随图比派生——换图/加图
    /// 落图时高变化走既有 0.2 easeInOut 动画
    /// （与承载内像素交叉淡化同拍），不跳变。
    private var swapID: ObjectIdentifier? {
        loader.image.map(ObjectIdentifier.init)
    }

    var body: some View {
        Group {
            if block.fileId == nil && block.imageURL == nil {
                // 空图占位面（Web .atomic-placeholder
                // 口径：实色卡面 + padding 24 +
                // radius 32）——旧实现只是无面文案
                // 行、拾起框只能挂行盒借位；现面在子
                // 视图内、框随面派生（fix_lift_
                // spacing.md）。面族沿革：初版误把
                // Web「glass-content」命名读作玻璃
                // 合成、落 glassCard（面纱 + 罩层、
                // 透出 16% 页底）——Web 该变量实值
                // 为实色（tokens.css #FFFFFF），且
                // 编辑器其余卡面恒实色 contentBg，
                // 本面独透、与同篇诸卡色差（用户
                // 2026-11-29 实报）；SK89 普查以
                // fill 形态枚举、本面为修饰器形态
                // 未入普查。fix_image_card_face_
                // delta 改判 contentCard 实色、与
                // 卡面变量同源，SK89-7 / S23-7 锁。
                HStack(spacing: 6) {
                    Image(systemName: "photo.badge.plus")
                    // 空态文案状态感知（与图文
                    // 卡同式、Web add_image_
                    // key 同式）：卡编辑态示
                    // 「点击添加图片」、非卡编
                    // 辑态示统一引导键「长按编
                    // 辑添加」（统一门禁下非编
                    // 辑态点按惰性，fix_image_
                    // edit_gate_uniform）。
                    Text(editor.isCardEditing(
                            block.id)
                        ? Lang.t("media.add_image")
                        : Lang.t("media.edit_add_hint"))
                        .font(.system(size: f15))
                }
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(24)
                .contentCard(radius: Radius.cardL)
                .background {
                    if lifted {
                        LiftFrame(faceRadius: Radius.cardL)
                    }
                }
            } else if let img = loader.image {
                // Web 口径（线 1 #31/#32）：圆角 22、
                // 自然宽居中、不放大（宽上限=自然宽）、
                // 限高 668 内 contain。承载换 Anim-
                // ImageView（AUD-D-01）：fit 尺寸协
                // 商由其 sizeThatFits 复刻上列口径、
                // GIF 逐帧由 UIImageView 驱动。
                // 命中形不在本链：承载恒被动
                // （isUserInteractionEnabled =
                // false）不提供命中体，命中形与
                // 点按已收口面根 imageFaceHit 单
                // 点（fix_image_area_tap_matrix，
                // 沿革见该批报告——旧行级手势 +
                // 本链 contentShape 的双处接线已
                // 退役）。
                AnimImageView(image: img,
                              mode: .scaleAspectFit,
                              fitMaxHeight: 668)
                    .clipShape(RoundedRectangle(
                        cornerRadius: Radius.cardS))
                    .background {
                        if lifted {
                            LiftFrame(faceRadius: Radius.cardS)
                        }
                    }
            } else if loader.failed {
                HStack(spacing: 6) {
                    Image(systemName: "photo.badge.exclamationmark")
                    Text(Lang.t("media.image_unavailable"))
                        .font(.system(size: f15))
                }
                .foregroundStyle(.secondary)
                .padding(.vertical, 10)
                // 面宽恒满行（内容保持左对齐）：
                // 旧形态面宽随字形条收缩、面根命
                // 中形只剩字形域、失败态点按大半
                // 落空（fix_image_area_tap_
                // matrix 普查死格）。
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
        }
        // 图面命中单点（fix_image_area_tap_
        // matrix）：四态共用本声明、分流经
        // tapImageBlockFace 单点；状态分支永不
        // 自带手势（verify [85] TM85 锁本段
        // onTapGesture 零残留）。声明序与旧成
        // 图链同机制：命中形先于下方居中帧声
        // 明——成图态命中域 = 图幅本身（旧
        // contentShape 声明位逐项等价），空/
        // 失败/加载三态各分支自带满宽帧、命中
        // 域恒满面。
        .imageFaceHit(Rectangle()) {
            editor.tapImageBlockFace(block)
        }
        .frame(maxWidth: .infinity)
        .animation(.easeInOut(duration: 0.2),
                   value: swapID)
        .onAppear {
            loader.load(block: block, library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        // 源键变化重呈 loader（fix_image_card_
        // load）：斜杠空块后 replaceImage 原位塞
        // fid、已有图块换图——块视图不重建，靠此
        // 钩 + 闸门键控当场重载，不再恒失败/恒旧图。
        .onChange(of: block.fileId) { _ in
            loader.load(block: block, library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        .onChange(of: block.imageURL) { _ in
            loader.load(block: block, library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        .background(UITestAnchor(providesFrame: false) {
            UITestSurfaceEntry(
                id: "image.block", kind: "image",
                instance: block.id,
                state: [
                    "fid": { block.fileId ?? "" },
                    "url": { block.imageURL ?? "" },
                    "hasImage": {
                        loader.image != nil
                            ? "true" : "false"
                    },
                    "failed": {
                        loader.failed ? "true" : "false"
                    },
                    "viaCache": {
                        loader.viaCache ? "true" : "false"
                    },
                    "tone": { imgToneHex(loader.image) },
                ])
        })
    }
}

// PHPicker（UIKit 口径；SwiftUI 的 PhotosPicker 在本
// 工具链的 27.2 SwiftUI 模块里不可见）。
/// 选图器给出的真实文件名：suggestedName 优先；无
/// 扩展名时按内容类型补扩展（IMG_1234 → IMG_1234.
/// jpeg）。图片页标题的查名来源在此登记进清单。
func pickerFileName(_ provider: NSItemProvider) -> String {
    var name = provider.suggestedName ?? ""
    if !name.contains(".") {
        let ext = provider.registeredTypeIdentifiers
            .first.flatMap {
                UTType($0)?.preferredFilenameExtension
            }
        if let ext, !ext.isEmpty {
            name = name.isEmpty ? "photo.\(ext)"
                : "\(name).\(ext)"
        }
    }
    return name
}

struct PhotoPicker: UIViewControllerRepresentable {
    var onPick: (Data, String) -> Void
    /// 视频通道（F-15）：默认关——头像/换图/图库换
    /// 图等既有调用点只收图、行为不变；仅「添加附
    /// 件 · 图片/视频」一路开启，选中视频时经文件
    /// 表示读字节走 onPickVideo（成 video 块）。
    var allowVideo = false
    var onPickVideo: ((Data, String) -> Void)? = nil

    func makeUIViewController(
        context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = allowVideo
            ? .any(of: [.images, .videos]) : .images
        config.selectionLimit = 1
        let vc = PHPickerViewController(configuration: config)
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(
        _ vc: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject,
        PHPickerViewControllerDelegate {
        var parent: PhotoPicker
        init(_ p: PhotoPicker) { parent = p }
        func picker(_ picker: PHPickerViewController,
                    didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let provider = results.first?.itemProvider
            else { return }
            let name = pickerFileName(provider)
            // 视频支（F-15）：loadFileRepresentation 给
            // 临时文件 URL，回调内即读成 Data（URL 在
            // 回调返回后即被系统回收）。
            if let onPickVideo = parent.onPickVideo,
               provider.hasItemConformingToTypeIdentifier(
                UTType.movie.identifier) {
                provider.loadFileRepresentation(
                    forTypeIdentifier: UTType.movie.identifier
                ) { url, _ in
                    guard let url,
                          let data = try? Data(
                            contentsOf: url) else { return }
                    DispatchQueue.main.async {
                        onPickVideo(data, name)
                    }
                }
                return
            }
            provider.loadDataRepresentation(
                forTypeIdentifier: UTType.image.identifier
            ) { data, _ in
                if let data {
                    DispatchQueue.main.async {
                        self.parent.onPick(data, name)
                    }
                }
            }
        }
    }
}

/// 多选选图（图库编辑态追加用）：回调按选择序逐张
/// 给数据，全部到齐后一次性回主线程。
struct MultiPhotoPicker: UIViewControllerRepresentable {
    var onPick: ([(Data, String)]) -> Void

    func makeUIViewController(
        context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 0
        let vc = PHPickerViewController(configuration: config)
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(
        _ vc: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject,
        PHPickerViewControllerDelegate {
        var parent: MultiPhotoPicker
        init(_ p: MultiPhotoPicker) { parent = p }
        func picker(_ picker: PHPickerViewController,
                    didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard !results.isEmpty else { return }
            var datas: [(Data, String)?] =
                Array(repeating: nil, count: results.count)
            let group = DispatchGroup()
            for (i, r) in results.enumerated() {
                group.enter()
                let name = pickerFileName(r.itemProvider)
                r.itemProvider.loadDataRepresentation(
                    forTypeIdentifier: UTType.image.identifier
                ) { data, _ in
                    if let data { datas[i] = (data, name) }
                    group.leave()
                }
            }
            group.notify(queue: .main) {
                self.parent.onPick(datas.compactMap { $0 })
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    /// 分享结局回调（completed / error）：附件打开
    /// 路径传之记 ATT 结局行（Web open_js_file 同
    /// 口径，批 K F4）；备份导出面传之锚 toast 于
    /// 分享完成（BK-3）；其余调用点不传、行为不变。
    var onComplete: ((Bool, Error?) -> Void)? = nil
    func makeUIViewController(
        context: Context) -> UIActivityViewController {
        let vc = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil)
        if let onComplete {
            vc.completionWithItemsHandler = {
                _, completed, _, error in
                onComplete(completed, error)
            }
        }
        return vc
    }
    func updateUIViewController(
        _ vc: UIActivityViewController, context: Context) {}
}

// ── 斜杠命令表（Web render.rs SLASH_CMDS 逐项移植：
// 标题/副标题存语言包键、呈现经 Lang.t 解析（I4 批
// 换键，与 Web 存键同构）；kw/py 为过滤全集） ──
struct SlashCmd {
    var act: String
    var oid: String
    /// 原版 type（过滤 haystack 一员，Web render.rs
    /// SLASH_CMDS.ty 逐项对表）。
    var ty: String
    var icon: String
    /// 标题/副标题存键（titleLangKey/subLangKey），
    /// title/sub 计算属性即解析面——rows 过滤/排序/
    /// 面板渲染等全部消费方零感知、随语言即时重演
    /// 算。字段名避与 PermKind.titleKey 同名（深检
    /// D4 按同名声明溯源、同名存储属性会遮蔽之）。
    var titleLangKey: String
    var subLangKey: String
    var title: String { Lang.t(titleLangKey) }
    var sub: String { Lang.t(subLangKey) }
    var shortcut: String
    var group: Int  // 0 基础、1 媒体
    var kw: String
    var py: String
}

enum SlashCmds {
    static let all: [SlashCmd] = [
        .init(act: "heading1", oid: "heading", ty: "heading", icon: "textformat.size", titleLangKey: "slash.heading1", subLangKey: "slash.heading1_sub", shortcut: "# ", group: 0, kw: "h1 heading 标题 一级", py: "bt1"),
        .init(act: "heading2", oid: "heading2", ty: "heading", icon: "textformat.size", titleLangKey: "slash.heading2", subLangKey: "slash.heading2_sub", shortcut: "## ", group: 0, kw: "h2 heading2 标题 二级", py: "bt2"),
        .init(act: "heading3", oid: "heading3", ty: "heading", icon: "textformat.size", titleLangKey: "slash.heading3", subLangKey: "slash.heading3_sub", shortcut: "### ", group: 0, kw: "h3 heading3 标题 三级", py: "bt3"),
        .init(act: "paragraph", oid: "paragraph", ty: "paragraph", icon: "text.alignleft", titleLangKey: "slash.paragraph", subLangKey: "slash.paragraph_sub", shortcut: "", group: 0, kw: "p paragraph 文本", py: "wb"),
        .init(act: "quote", oid: "quote", ty: "quote", icon: "quote.opening", titleLangKey: "slash.quote", subLangKey: "slash.quote_sub", shortcut: "> ", group: 0, kw: "q quote 引用", py: "yy"),
        .init(act: "todo", oid: "todo", ty: "todo", icon: "checklist", titleLangKey: "slash.todo", subLangKey: "slash.todo_sub", shortcut: "[ ] ", group: 0, kw: "t todo 待办", py: "db"),
        .init(act: "divider", oid: "divider", ty: "divider", icon: "minus", titleLangKey: "slash.divider", subLangKey: "slash.divider_sub", shortcut: "---", group: 0, kw: "d divider 分割线", py: "fgx"),
        .init(act: "bold", oid: "bold", ty: "inline_bold", icon: "bold", titleLangKey: "slash.bold", subLangKey: "slash.bold_sub", shortcut: "** **", group: 0, kw: "b bold 加粗 粗体", py: "jc"),
        .init(act: "italic", oid: "italic", ty: "inline_italic", icon: "italic", titleLangKey: "slash.italic", subLangKey: "slash.italic_sub", shortcut: "* *", group: 0, kw: "i italic 斜体 倾斜", py: "xt"),
        .init(act: "highlight", oid: "highlight", ty: "inline_highlight", icon: "highlighter", titleLangKey: "slash.highlight", subLangKey: "slash.highlight_sub", shortcut: "== ==", group: 0, kw: "h highlight 高亮", py: "gl"),
        .init(act: "codeBlock", oid: "codeBlock", ty: "code_block", icon: "chevron.left.forwardslash.chevron.right", titleLangKey: "slash.code_block", subLangKey: "slash.code_block_sub", shortcut: "```", group: 0, kw: "code codeblock 代码块", py: "dmk"),
        .init(act: "mathBlock", oid: "mathBlock", ty: "math_block", icon: "sum", titleLangKey: "slash.math_block", subLangKey: "slash.math_block_sub", shortcut: "$$", group: 0, kw: "math formula block 公式块", py: "gsk"),
        .init(act: "bulletList", oid: "unorderedList", ty: "unordered_list", icon: "list.bullet", titleLangKey: "slash.bullet_list", subLangKey: "slash.bullet_list_sub", shortcut: "- ", group: 0, kw: "list ul 无序列表 列表", py: "wxl"),
        .init(act: "numberList", oid: "orderedList", ty: "ordered_list", icon: "list.number", titleLangKey: "slash.number_list", subLangKey: "slash.number_list_sub", shortcut: "1. ", group: 0, kw: "ol list 有序列表 列表", py: "yxl"),
        .init(act: "callout", oid: "callout", ty: "callout", icon: "exclamationmark.bubble", titleLangKey: "slash.callout", subLangKey: "slash.callout_sub", shortcut: "> [!]", group: 0, kw: "callout note tip warning 提示 警告", py: "callout"),
        .init(act: "link", oid: "link", ty: "inline_link", icon: "link", titleLangKey: "slash.link", subLangKey: "slash.link_sub", shortcut: "[](url)", group: 0, kw: "l link 链接 超链接", py: "lj"),
        .init(act: "code", oid: "code", ty: "inline_code", icon: "chevron.left.forwardslash.chevron.right", titleLangKey: "slash.code", subLangKey: "slash.code_sub", shortcut: "` `", group: 0, kw: "c code 代码 内联", py: "dm"),
        .init(act: "mathInline", oid: "mathInline", ty: "inline_math", icon: "function", titleLangKey: "slash.math_inline", subLangKey: "slash.math_inline_sub", shortcut: "$ $", group: 0, kw: "math formula inline 公式 行内", py: "gs"),
        .init(act: "strikethrough", oid: "strikethrough", ty: "inline_strike", icon: "strikethrough", titleLangKey: "slash.strikethrough", subLangKey: "slash.strikethrough_sub", shortcut: "~~ ~~", group: 0, kw: "s strike strikethrough 删除线", py: "scx"),
        .init(act: "imgTextCard", oid: "imgTextCard", ty: "imgTextCard", icon: "doc.richtext", titleLangKey: "slash.img_text_card", subLangKey: "slash.img_text_card_sub", shortcut: "", group: 1, kw: "image text card 图文 卡片", py: "twkp"),
        .init(act: "imageTextRow", oid: "imageTextRow", ty: "imageTextRow", icon: "rectangle.split.2x1", titleLangKey: "slash.image_text_row", subLangKey: "slash.image_text_row_sub", shortcut: "", group: 1, kw: "image text row 图文 混排 左右", py: "twhp"),
        .init(act: "musicCard", oid: "musicCard", ty: "musicCard", icon: "music.note", titleLangKey: "slash.music_card", subLangKey: "slash.music_card_sub", shortcut: "", group: 1, kw: "m music 音乐 卡片", py: "yykp"),
        .init(act: "image", oid: "image", ty: "image", icon: "photo", titleLangKey: "slash.image", subLangKey: "slash.image_sub", shortcut: "", group: 1, kw: "i image 图片", py: "tp"),
        .init(act: "gallery", oid: "gallery", ty: "gallery", icon: "photo.on.rectangle.angled", titleLangKey: "slash.gallery", subLangKey: "slash.gallery_sub", shortcut: "", group: 1, kw: "g gallery 画廊", py: "hl"),
    ]

    /// 面板行单源（Web render.rs SlashPanel 的 rows
    /// 构成）：面板渲染、首帧估高、键盘导航三方共用
    /// 同一序列——组头行 + 命令行（cidx = 命令行序，
    /// 选中态按此索引）。空查询 = 最近（置顶）+ 基
    /// 础/媒体两组（组内剔除最近）；有查询 = 命中重
    /// 排（Web 口径）：hay = title+sub+kw+ty+py 小
    /// 写 contains；前缀命中（title+kw 或 py 前缀）
    /// 优先、余按标题 localeCompare zh-Hans-CN。
    enum Row {
        case head(String)
        case cmd(SlashCmd, recent: Bool, cidx: Int)
    }

    static func normQuery(_ q: String) -> String {
        q.trimmingCharacters(in: .whitespaces).lowercased()
    }

    static func rows(_ q: String) -> [Row] {
        let query = normQuery(q)
        var out: [Row] = []
        var cidx = 0
        if query.isEmpty {
            let recents = recents()
            let recentActs = Set(recents.map(\.act))
            if !recents.isEmpty {
                out.append(.head(Lang.t("slash.recent")))
                for c in recents {
                    out.append(.cmd(c, recent: true,
                                    cidx: cidx))
                    cidx += 1
                }
            }
            for (g, key) in [(0, "slash.group_basic"),
                             (1, "slash.group_media")] {
                let items = all.filter {
                    $0.group == g
                        && !recentActs.contains($0.act)
                }
                if items.isEmpty { continue }
                out.append(.head(Lang.t(key)))
                for c in items {
                    out.append(.cmd(c, recent: false,
                                    cidx: cidx))
                    cidx += 1
                }
            }
            return out
        }
        var hits = all.filter { c in
            (c.title + " " + c.sub + " " + c.kw + " "
                + c.ty + " " + c.py)
                .lowercased().contains(query)
        }
        hits.sort { a, b in
            func starts(_ c: SlashCmd) -> Int {
                ((c.title + " " + c.kw).lowercased()
                    .hasPrefix(query)
                    || c.py.hasPrefix(query)) ? 0 : 1
            }
            let sa = starts(a), sb = starts(b)
            if sa != sb { return sa < sb }
            return a.title.compare(
                b.title,
                locale: Locale(identifier: "zh-Hans-CN"))
                == .orderedAscending
        }
        for c in hits {
            out.append(.cmd(c, recent: false, cidx: cidx))
            cidx += 1
        }
        return out
    }

    /// 行序中的命令列（键盘导航/回车执行按 slashSel
    /// 索引此列）。
    static func rowCommands(_ q: String) -> [SlashCmd] {
        rows(q).compactMap { r in
            if case .cmd(let c, _, _) = r { return c }
            return nil
        }
    }

    /// 命中切分（Web slash_hl_parts 逐字移植）：首
    /// 个大小写不敏感命中切 pre/mid/post；q 须已规
    /// 范化（小写）；文本字符的小写形须恰为单字符
    /// 且与 q 对应字符全等。无命中 mid = nil。
    static func hlParts(_ text: String, _ q: String)
        -> (pre: String, mid: String?, post: String) {
        let miss = (text, nil as String?, "")
        if q.isEmpty || text.isEmpty { return miss }
        let t = Array(text)
        let p = Array(q)
        if p.isEmpty || p.count > t.count { return miss }
        outer: for i in 0...(t.count - p.count) {
            for (j, qc) in p.enumerated() {
                let low = String(t[i + j]).lowercased()
                if low.count != 1
                    || low.first != qc {
                    continue outer
                }
            }
            return (String(t[..<i]),
                    String(t[i..<(i + p.count)]),
                    String(t[(i + p.count)...]))
        }
        return miss
    }

    static func recents() -> [SlashCmd] {
        let ids = UserDefaults.standard
            .stringArray(forKey: "slashRecentOids") ?? []
        return ids.compactMap { oid in
            all.first { $0.oid == oid }
        }
    }

    static func recordRecent(_ act: String) {
        guard let cmd = all.first(where: { $0.act == act })
        else { return }
        var ids = UserDefaults.standard
            .stringArray(forKey: "slashRecentOids") ?? []
        ids.removeAll { $0 == cmd.oid }
        ids.insert(cmd.oid, at: 0)
        UserDefaults.standard.set(Array(ids.prefix(6)),
                                  forKey: "slashRecentOids")
    }
}

// ── 编辑器 ─────────────────────────────────────────
struct ImageTarget: Identifiable {
    let id = UUID()
    var fileId: String?
    var urlString: String?
    var name: String
}

/// 编辑页滚动状态（独立对象）：scrollY 的发布只失效
/// 观察它的页眉子树。教训——ObservableObject 订阅是
/// 对象粒度，scrollY 与 EditorUI 共居一对象时，滚动
/// 逐帧发布会连带整个编辑页重演算（0.9.6 隔离无效
/// 的根源，三线审计定案）。
final class EditorScrollState: ObservableObject {
    @Published var scrollY: CGFloat = 0
    var maxScrollY: CGFloat = 0
    /// 静止基线（首个有效探针值捕获）与捕获时的形态；
    /// 形态切换即作废重捕。0.9.9 曾改常数 168 推算，
    /// 与真机探针实际静止值不符、页眉开篇即紧凑——
    /// 退回捕获制（0.9.7 真机形态）并加两道守卫。
    var baseY: CGFloat?
    var baseMode = -1
    /// SCROLL 轨迹打点节流（诊断用）：上次记行值与时刻。
    var traceY: CGFloat = .nan
    var traceAt: Date = .distantPast
}

final class EditorModel: ObservableObject {
    let scrollState = EditorScrollState()
    @Published var title: String
    @Published var blocks: [BlockState]
    @Published var draggingId: String?
    @Published var dragDy: CGFloat = 0
    /// 落位回弹（M20）：drop 后被拖块在新位的起始偏
    /// 移，弹簧归零（settleId 标记块、settleDy 偏移）。
    @Published var settleId: String?
    @Published var settleDy: CGFloat = 0
    @Published var imageTarget: ImageTarget?
    /// 图片页路由单点（fix_image_tap_regression）：
    /// 全部可开面（图块/gallery 瓦/附件整幅图与
    /// 图片文件行/图文卡图区）的点按恒经此置位
    /// imageTarget、呈现由转场宿主订阅单点承接；
    /// 无名回退（imgpage.untitled）在此收口，各
    /// 面不再自拼 ImageTarget——路由全集以本函
    /// 数调用点普查为准（verify [70] 锁）。
    func presentImagePage(fileId: String?,
                          urlString: String?,
                          name: String?) {
        imageTarget = ImageTarget(
            fileId: fileId, urlString: urlString,
            name: name ?? Lang.t("imgpage.untitled"))
    }
    @Published var bgColor: String?
    /// 双栏布局锚（Web MemoLayout 口径）：{version, mode,
    /// left, right}，left/right 为两栏块 id 名单；persist
    /// 时写回 raw["layout"]，与 Web 互通同一字段。
    @Published var layout: [String: Any]?
    /// 双栏独立滚动模式（true=independent、false=flow）。
    /// 决议序同 Web：layout.mode 在位优先；有 layout 无
    /// mode 默认 independent（G-2）；无 layout 读用户默认。
    @Published var twoPaneIndependent = false
    /// 当前是否处于宽屏双栏呈现（EditorView 同步进来，
    /// 供拖拽栏内钳制与落锚判定）。
    var columnsActive = false
    private var anchorCaptureDone = false
    @Published var focusBlockId: String?
    @Published var focusCaretEnd = false
    @Published var editingBlockId: String?
    /// 跨块虚拟选区（F-09 一期，MomentXSel.swift /
    /// MomentXSelBridge.swift）：模型层选区状态单
    /// 点，桥接层状态机维护；nil = 无跨块选区（原
    /// 生选区收拢在锚点块内）。
    @Published var xsel: XSel?
    /// 原子块选中态（F-08，Web sel_block 同位）：段
    /// 首退格撞原子前驱时置位、行面描边呈现；纯视
    /// 图态不落盘，键盘永不据此删块（Web 选中态下
    /// 退格/删除一律无操作、删块走卡菜单明路）。
    /// 清除面：进入文本编辑（didBeginEditing）、选
    /// 中块被删、再次退格撞另一原子块时覆写。
    @Published var selectedBlockId: String?
    /// 空图占位点按 → 选图替换该块（EditorView 呈现）。
    @Published var showReplacePicker = false
    var replaceImageBlockId: String?

    func replaceImage(fileId: String) {
        guard let id = replaceImageBlockId,
              let b = blocks.first(where: { $0.id == id })
        else { return }
        pushHistory()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        attrs["fileId"] = fileId
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        replaceImageBlockId = nil
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT card replace image \(id) fid=\(fileId)")
    }

    // ── 卡片浮层菜单 + 卡编辑态（F1/F2，Web layers.rs
    // CardMenuLayer 口径）──
    // 卡片防误触机制的成员单点：拾起菜单路由（BlockRow
    // .isCardType）与结构守卫分类（BlockState
    // .isStructuralAtomic）同集消费——成员的编辑/删除
    // 只经拾起卡菜单、键盘永不删除/溶解成员。基线 =
    // Web CARD_MENU_TYPES 九型；codeBlock 与
    // embedCard 为原生扩展（用户 2026-11-28 指令：
    // 代码块接入本机制 + 全块型普查归一，定案
    // impl_card_guard_unify.md）：codeBlock 是源码态
    // 字面块（Web B11 同类），embedCard 是原子兜底
    // 块、二者原先游离于集外（代码块走文本合并流四
    // 向可溶解、embedCard 拾起误走块菜单）。与 Web
    // 的此两处差异为有意偏离、报告在案。其中可进编
    // 辑态/有编辑动作的为 editCardTypes（Web
    // has_edit 名单），musicCard 的「编辑」是即时输
    // URL 动作、不设持续编辑态；新成员不入
    // editCardTypes——菜单只出「删除此块」（与
    // divider/attachment/video/link-card 同形态），
    // 代码块打字编辑仍是点按直入（其主功能路径）。
    static let cardMenuTypes: Set<String> = [
        "imgTextCard", "imageTextRow", "image", "gallery",
        "musicCard", "link-card", "attachment", "video",
        "divider", "codeBlock", "embedCard",
    ]
    static let editCardTypes: Set<String> = [
        "imgTextCard", "imageTextRow", "image", "gallery",
        "musicCard",
    ]
    @Published var cardMenuBlockId: String?
    @Published var cardEditBlockId: String?
    /// 块类型转换菜单（0.9.47）：由按压引擎拾起呈现
    /// （替代已删的 .contextMenu），状态与呈现见
    /// EditorView.blockMenuLayer。
    @Published var blockMenuBlockId: String?

    /// 蓝框出现谓词（单点，fix_card_edit_chrome_
    /// lifecycle）：卡编辑态的唯一判定——呈现
    /// （BlockRow 蓝框）与各消费面（拖拽退场/图
    /// 区点按分流/图库编辑门）只读本谓词，不再各
    /// 写 cardEditBlockId == id（手写出现条件曾
    /// 散在六处、任一处漂移即框与状态脱钩）。
    func isCardEditing(_ id: String) -> Bool {
        cardEditBlockId == id
    }

    /// 进入卡编辑态（状态机写单点）：卡菜单「编
    /// 辑」项唯一进入口（EditorView.cardMenuEdit-
    /// Action 消费），与 exitCardEdit 成对、Diag
    /// 同前缀。
    func enterCardEdit(_ block: BlockState) {
        cardEditBlockId = block.id
        DiagLog.shared.log(.info,
            "EDIT card edit enter \(block.id) "
            + "(\(block.type))")
    }

    /// 行点按的卡编辑态退出汇聚（单点）：任一行
    /// 被点按时，若正编辑的是别的卡则退出（Web
    /// 点卡外退出编辑态口径）；点编辑卡自身行不
    /// 退（行内分流自理）。BlockRow 的
    /// simultaneousGesture 与自检驱动行面 tap 动
    /// 作同体调用本点；内容区惰性区域（行间空
    /// 白/热区）的点按由 EditorView 容器级 tap
    /// 直调 exitCardEdit。
    func noteRowTap(_ id: String) {
        if let eid = cardEditBlockId, eid != id {
            exitCardEdit(via: "tapRow")
        }
    }

    func exitCardEdit(via: String) {
        guard let id = cardEditBlockId else { return }
        cardEditBlockId = nil
        // 图库排序会话随卡编辑态收口（F-14）：防拖拽
        // 中途退出后 armed 旗残留、下一拖漏压历史。
        endGalleryReorder()
        DiagLog.shared.log(.info,
            "EDIT card edit exit \(id) (\(via))")
    }

    // 图库选图（编辑态）：add = 多选追加、replace =
    // 单选换指定张；状态由 EditorView 的 sheet 消费。
    @Published var showGalleryAddPicker = false
    @Published var showGalleryReplacePicker = false
    var galleryPickBlockId: String?
    var galleryReplaceIndex: Int?

    func applyGalleryAdd(blockId: String, fileIds: [String]) {
        guard let b = blocks.first(where: { $0.id == blockId }),
              !fileIds.isEmpty else { return }
        pushHistory()
        endGalleryReorder()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        for fid in fileIds {
            items.append(["fileId": fid])
        }
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery add \(blockId) +\(fileIds.count)")
    }

    func applyGalleryReplace(blockId: String, index: Int,
                             fileId: String) {
        guard let b = blocks.first(where: { $0.id == blockId })
        else { return }
        pushHistory()
        endGalleryReorder()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(index) else { return }
        items[index] = ["fileId": fileId]
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery replace \(blockId) idx=\(index)")
    }

    /// 图库删项（F-14，2026-11-27 裁定原生增强；Web
    /// 同缺）：只摘节点里的项引用——附件字节与清单
    /// 登记不删（现行口径：FFI 无附件删除面，换图/
    /// 删块同样只摘引用、字节留存待备份层处理），与
    /// applyGalleryReplace 的旧图处置同轨。删空后回
    /// GalleryBlockView 的空态双占位（加图路现成）。
    func applyGalleryRemove(blockId: String, index: Int) {
        guard let b = blocks.first(where: { $0.id == blockId })
        else { return }
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(index) else { return }
        pushHistory()
        endGalleryReorder()
        items.remove(at: index)
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery remove \(blockId) idx=\(index)"
            + " left=\(items.count)")
    }

    /// 图库排序会话（F-14）：编辑态瓦长按拖拽期间的
    /// 实时换位。历史只在会话首动压一次（一拖 = 一
    /// 个撤销步，与块拖拽 commitDrag 的单步口径同）；
    /// 会话由 endGalleryReorder / 退出卡编辑态收口，
    /// 其余离散操作（加/换/删）自带压栈、亦复位此旗。
    private var galleryReorderArmed = false
    /// 拖拽中的源瓦位（拖起时写、dropEntered 链式
    /// 跟进、会话收口清零）：同进程内拖拽的源位传
    /// 递走模型侧会话变量，不经 NSItemProvider 异
    /// 步读回。
    var galleryDragTileIndex: Int?

    func applyGalleryMove(blockId: String, from: Int,
                          to: Int) {
        guard from != to,
              let b = blocks.first(where: { $0.id == blockId })
        else { return }
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(from),
              items.indices.contains(to) else { return }
        if !galleryReorderArmed {
            pushHistory()
            galleryReorderArmed = true
        }
        let it = items.remove(at: from)
        items.insert(it, at: to)
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery move \(blockId) \(from)->\(to)")
    }

    func endGalleryReorder() {
        galleryReorderArmed = false
        galleryDragTileIndex = nil
    }
    let item: MemoItem
    let library: Library
    private var saveWork: DispatchWorkItem?

    // 撤销/重做历史（E2 根治，审计 F-10/F-11）：记
    // 账单点 UndoHistoryCore（MomentUndo.swift）——
    // 返回点记录（去重 + 上限 100）+ 文本爆发合并
    // （600ms）+ 条目附选区快照（恢复用）。旧形态
    // （两裸数组、上限 50、无去重、粒度 = 整个聚
    // 焦会话、恢复不带焦点）整套退役。
    private var history = UndoHistoryCore<[String: Any]>()
    @Published var canUndo = false
    @Published var canRedo = false

    /// 新建篇初始落焦意图（创建方置位）：由首个文本
    /// 块视图认领（BlockTextView.updateUIView），不经
    /// EditorView.onAppear 的状态往返。0.9.50 呈现重
    /// 构起认领须先过转场门（focusGateOpen）：旧形态
    /// 在安装帧（push 第 0 帧）即认领，键盘动画与转
    /// 场全程重叠成两段感；现由转场宿主在转场
    /// completion 后开门，键盘在页面落定后单独升起。
    var wantsInitialFocus = false

    /// 转场认领门（0.9.50）：宿主在 push 转场落定后
    /// 经 openFocusGate 打开；门未开时块视图不认领。
    /// tick 为发布型推手——开门时 +1 触发一轮块视图
    /// 更新，认领仍走 BlockTextView.claimInitialFocus
    /// 单点实现（成功校验/有界重试/记账都在那里）。
    var focusGateOpen = false
    @Published var focusGateTick = 0

    func openFocusGate() {
        focusGateOpen = true
        focusGateTick += 1
    }

    /// 转场落定发布（补丁债偿还批一 A-7）：宿主在
    /// 每次呈现的转场落定单点（transitionCompleted，
    /// push 落定与关联替换同点）经 noteTransition-
    /// Settled 推一拍。编辑页「落定后才做」的事项
    /// （••• 菜单整树惰性预建）挂此事件——旧制以
    /// EditorView.onAppear + 0.6s 经验常数定时近
    /// 似（onAppear 在转场前构建期即触发、与落定
    /// 无因果关系），已删。
    @Published var settleTick = 0

    func noteTransitionSettled() {
        settleTick += 1
    }

    // ── CREATE 计时（新建→编辑页首帧分段量测）──
    /// 四个时刻点：建篇起/止（Library.create 两端）、
    /// 模型 init 止、EditorView 出现、初始落焦认领。
    /// 仅当本篇是刚新建的那篇时 init 认领计时痕；
    /// 纯读时钟打点，不改任何业务时序。
    var traceCreateStart: CFAbsoluteTime = 0
    var traceCreateEnd: CFAbsoluteTime = 0
    var traceInitEnd: CFAbsoluteTime = 0
    var traceAppear: CFAbsoluteTime = 0
    var traceFocusLogged = false
    /// 分段点（0.9.48 补齐，第二轮排查第六节）：置
    /// 位点 dest、认领成功/收口点 claim、键盘落定近
    /// 似点 kb、EditorView body 轮数 bodypass、settle
    /// 总账。基点未记（== 0）时对应段输出 na，绝不
    /// 以 0 为基点算出量级巨值（旧 focus 段缺陷）。
    var traceDest: CFAbsoluteTime = 0
    var traceClaim: CFAbsoluteTime = 0
    /// 认领结果位（settle 的 claim 段以 ok/inwindow
    /// 形态出，0.9.50 规范化——旧形态印 ms 值、认领
    /// 未达时成「claim=nams」不可判读）。
    var traceClaimOk = false
    var traceClaimInWindow = false
    var traceKb: CFAbsoluteTime = 0
    var traceBodyPasses = 0
    var traceClaimLogged = false
    var traceSettleLogged = false
    /// 初始落焦认领已失败次数（有界重试 ≤3，见
    /// BlockTextView.claimInitialFocus）。
    var createClaimAttempts = 0

    /// 分段毫秒（0.9.48 口径）：两端基点都已记且
    /// 后者晚于前者才出数，否则 "na"——取代旧 ms()
    /// 的 -1/巨值双缺陷（基点未记时旧实现以 0 为基
    /// 点返回 Int(now×1000) 量级假数，focus 段曾不
    /// 可作判据，第二轮排查第六节定案）。
    private func traceMs(_ a: CFAbsoluteTime,
                         _ b: CFAbsoluteTime) -> String {
        (a > 0 && b > a)
            ? "\(Int((b - a) * 1000))" : "na"
    }

    /// 置位点（四新建入口在 nav.dest 置位后调用）：
    /// 把 pre 段切成「建篇+模型」与「置位→出现」。
    func noteCreateDest() {
        guard traceCreateStart > 0, traceDest == 0
        else { return }
        traceDest = CFAbsoluteTimeGetCurrent()
        DiagLog.shared.log(.info,
            "CREATE dest id=\(item.id) "
            + "model2dest=\(traceMs(traceInitEnd, traceDest))ms")
    }

    /// 认领收口点（成功或有界重试耗尽时调用）：ok
    /// 位 + 认领时刻，S4 脆弱点（静默丢失）据此与
    /// 「一次成功」分辨。
    func recordCreateClaim(ok: Bool, inWindow: Bool) {
        guard traceCreateStart > 0, !traceClaimLogged
        else { return }
        traceClaimLogged = true
        traceClaim = CFAbsoluteTimeGetCurrent()
        traceClaimOk = ok
        traceClaimInWindow = inWindow
        DiagLog.shared.log(.info,
            "CREATE claim id=\(item.id) "
            + "ok=\(ok ? 1 : 0) "
            + "inwindow=\(inWindow ? 1 : 0)")
    }

    /// 键盘落定近似点（EditorView 背景读数 safeArea
    /// Insets.bottom 首次由 0 变非零时调用）。
    func noteCreateKb() {
        guard traceCreateStart > 0, traceKb == 0
        else { return }
        traceKb = CFAbsoluteTimeGetCurrent()
        DiagLog.shared.log(.info,
            "CREATE kb id=\(item.id) "
            + "dest2kb=\(traceMs(traceDest, traceKb))ms")
    }

    /// EditorView body 轮数（S2 量测）：body 入口
    /// 每轮 +1，settle 行汇总。
    func noteBodyPass() {
        guard traceCreateStart > 0 else { return }
        traceBodyPasses += 1
    }

    /// 出现点（EditorView.onAppear 调用）：记出现
    /// 时刻，先出一行 create/pre 两段；并约 0.5s 后
    /// 出 settle 总账（转场 0.35s + 键盘落定都在窗
    /// 内，一行定案四嫌疑）。
    func markCreateAppear() {
        guard traceCreateStart > 0, traceAppear == 0
        else { return }
        traceAppear = CFAbsoluteTimeGetCurrent()
        let createMs = Int((traceCreateEnd
            - traceCreateStart) * 1000)
        let preMs = Int((traceAppear
            - traceCreateEnd) * 1000)
        DiagLog.shared.log(.info,
            "CREATE appear id=\(item.id) "
            + "create=\(createMs)ms pre=\(preMs)ms")
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.5) { [weak self] in
            self?.logCreateSettle()
        }
    }

    /// 落焦收口（初始落焦认领成功点调用）：全程分
    /// 段一行出齐——create=建篇（落盘+入列）、model=
    /// 模型构造、appear=模型→出现、focus=置位→认
    /// 领（0.9.48 改基点：旧口径以出现点为基，认领
    /// 早于出现点时基点未记会算出巨值；现基点未记
    /// 一律 na）。
    func logCreateFocusTiming() {
        guard traceCreateStart > 0, !traceFocusLogged
        else { return }
        traceFocusLogged = true
        DiagLog.shared.log(.info,
            "CREATE timing id=\(item.id) "
            + "create=\(traceMs(traceCreateStart, traceCreateEnd))ms "
            + "model=\(traceMs(traceCreateEnd, traceInitEnd))ms "
            + "appear=\(traceMs(traceInitEnd, traceAppear))ms "
            + "focus=\(traceMs(traceDest, traceClaim))ms")
    }

    /// settle 总账（onAppear 后 0.5s，markCreateAppear
    /// 约定）：create/model/dest/appear 分段 + 列表
    /// 归组趟数与总耗时 + 头像 FFI 耗时 + 编辑页
    /// body 轮数 + claim/kb 段，一行定案；收口后清
    /// Library 的量测开账旗。
    func logCreateSettle() {
        guard traceCreateStart > 0, !traceSettleLogged
        else { return }
        traceSettleLogged = true
        let lib = library
        let avatarSeg = lib.createTraceAvatarMs >= 0
            ? "\(lib.createTraceAvatarMs)" : "na"
        // claim 段口径（0.9.50 规范化）：与 CREATE
        // claim 行同形态 ok/inwindow；认领未达（戳未
        // 记）输出 na，不再印无判读意义的 ms 值。
        let claimSeg = traceClaim > 0
            ? "ok\(traceClaimOk ? 1 : 0)"
              + "/inwindow\(traceClaimInWindow ? 1 : 0)"
            : "na"
        DiagLog.shared.log(.info,
            "CREATE settle id=\(item.id) "
            + "create=\(traceMs(traceCreateStart, traceCreateEnd))ms "
            + "model=\(traceMs(traceCreateEnd, traceInitEnd))ms "
            + "dest=\(traceMs(traceInitEnd, traceDest))ms "
            + "appear=\(traceMs(traceDest, traceAppear))ms "
            + "listpass=\(lib.createTraceListPasses)x"
            + "\(lib.createTraceListMs)ms "
            + "avatar=\(avatarSeg)ms "
            + "bodypass=\(traceBodyPasses) "
            + "claim=\(claimSeg) "
            + "kb=\(traceMs(traceDest, traceKb))ms")
        lib.createTraceActive = false
    }

    init(item: MemoItem, library: Library) {
        // E4 量测点：init 全程计时（普查行出，见 init 末）。
        let initT0 = CFAbsoluteTimeGetCurrent()
        self.item = item
        self.library = library
        // 撤销引擎本体打点接线（AUD-E-05①）：引擎
        // 内部分支（去重/钳制逐出/空栈步进）经
        // eventSink 自记，Diag 词形在此单点承接；
        // 消费方代记（旧馈入代记两支）已删
        // 除收敛，防双记。
        history.eventSink = { event in
            DiagLog.shared.log(.info,
                "EDIT undo core " + event)
        }
        title = item.title
        blocks = item.blocks
        bgColor = item.bgColor
        // 双栏决议（Web hooks/columns.rs 口径）：mode 在位
        // 优先；有 layout 无 mode 默认 independent（G-2）；
        // 无 layout 读用户级默认（开关切换时写入）。
        let rawLayout = item.raw["layout"] as? [String: Any]
        layout = rawLayout
        if let mode = rawLayout?["mode"] as? String {
            twoPaneIndependent = (mode == "independent")
        } else if rawLayout != nil {
            twoPaneIndependent = true
        } else {
            twoPaneIndependent = UserDefaults.standard.bool(
                forKey: "editorIndependentScroll")
        }
        // 空文档打开守卫（E4/F-19①）：空 doc 无块即无
        // 落焦入口的死页——打开路径补空段（删块路径同
        // 守卫，见 deleteBlock），与 Web 空 doc 有插段/
        // 落焦路径的口径对齐。物化随原子尾随同路异步
        // 落盘（只读态 persist 自有 writeBlocked 闸、
        // 无副作用）。
        if blocks.isEmpty {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
            DiagLog.shared.log(.info,
                "EDIT empty doc seeded memo=\(item.id)")
            DispatchQueue.main.async { [weak self] in
                self?.scheduleSave()
            }
        }
        // 原子块收尾时物化尾随空段（Web 口径）：末尾恒有
        // 可落焦的文本段，不必点原子块才能续写。
        if let last = blocks.last,
           BlockKind.isTrailEndAtomic(last.type) {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
            DispatchQueue.main.async { [weak self] in
                self?.scheduleSave()
            }
        }
        // 卡片补拉（Web hydrate 口径）：有 url、未就绪的
        // 音乐/链接卡打开时补走解析链。
        let pending = blocks.filter {
            ($0.type == "musicCard" || $0.type == "link-card")
                && ($0.node["url"] as? String)
                    .map({ !$0.isEmpty }) ?? false
                && !["ready", "input", "loading"].contains(
                    $0.node["status"] as? String ?? "")
        }
        if !pending.isEmpty {
            DispatchQueue.main.async { [weak self] in
                for b in pending {
                    var n = b.node
                    n["status"] = "loading"
                    b.node = n
                    b.nodeVersion += 1
                    self?.startResolveCard(b)
                }
            }
        }
        // MD 块级预览段的尾随空段物化（打开时先行一趟，
        // 与 Web init 口径一致）。
        materializeMdTrails()
        // CREATE 计时认领：本篇恰为刚新建的那篇时取
        // 走计时痕（按 id 对位），普通打开零命中。
        if let tr = library.consumeCreateTrace(
            for: item.id) {
            traceCreateStart = tr.start
            traceCreateEnd = tr.end
            traceInitEnd = CFAbsoluteTimeGetCurrent()
        }
        // E4 长文档量测普查（F-19② 的自变量面）：打开
        // 每篇一行的块构成普查——UITextView 实例数 ≈
        // text + callout + listItems（呈现层全量 VStack
        // 实例化、无窗口化）；因变量（首帧构建耗时）
        // 读同 id 的 TRANSITION build= 段。样本口径与
        // 护栏裁定见 impl_editor_robust_e4.md。
        let censusText = blocks.filter { $0.isText }.count
        let censusCallout = blocks.filter {
            $0.type == "callout" }.count
        let censusItems = blocks.filter { $0.isList }
            .reduce(0) { $0 + $1.itemStates.count }
        let censusAtomic = blocks.filter {
            BlockKind.isTrailEndAtomic($0.type) }.count
        let censusUnknown = blocks.filter {
            !$0.isText && !$0.isList
                && !BlockKind.censusKnown.contains($0.type)
        }.count
        let censusChars = blocks.reduce(0) {
            $0 + Self.plainText(of: $1).count }
        let censusInitMs = Int(
            (CFAbsoluteTimeGetCurrent() - initT0) * 1000)
        DiagLog.shared.log(.info,
            "EDIT open census memo=\(item.id) "
            + "blocks=\(blocks.count) "
            + "text=\(censusText) "
            + "callout=\(censusCallout) "
            + "listItems=\(censusItems) "
            + "atomic=\(censusAtomic) "
            + "unknown=\(censusUnknown) "
            + "chars=\(censusChars) "
            + "init=\(censusInitMs)ms")
    }

    /// 空段落节点（三处共用、形状单点：打开守卫/原子
    /// 尾随物化/删块兜底——防三处字面漂移）。
    static func emptyParagraphNode() -> [String: Any] {
        [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ]
    }

    // ── 双栏分界（Web editor/columns.rs 逐项移植） ──
    /// 块的纯文本（递归含列表项，与 Web plain_text 口径
    /// 一致，供估高折行）。
    static func plainText(of b: BlockState) -> String {
        var s = b.text
        for it in b.itemStates { s += plainText(of: it) }
        if let n = b.nestedList { s += plainText(of: n) }
        return s
    }

    /// 规范估高（Web est_block_height 回退表）：图片/画廊
    /// /图文卡 280，音乐/链接/嵌入卡 120，附件带图 280
    /// 否则 120，其余按 UTF-16 长度 44 字/行折行
    /// 28 + 行数×25。
    static func estBlockHeight(_ b: BlockState) -> Double {
        switch b.type {
        case "image", "gallery", "imgTextCard", "imageTextRow":
            return 280
        case "musicCard", "link-card", "embedCard":
            return 120
        case "attachment":
            return (b.node["image"] as? Bool) == true
                ? 280 : 120
        default:
            let len = plainText(of: b).utf16.count
            let lines = max(1.0, (Double(len) / 44.0)
                .rounded(.up))
            return 28 + lines * 25
        }
    }

    /// 无锚规范分界：在 [1, len-1] 取左右估高最接近点；
    /// 不足两块全归左栏。
    static func canonicalBoundary(
        blocks: [BlockState]) -> Int {
        if blocks.count < 2 { return blocks.count }
        let weights = blocks.map { estBlockHeight($0) }
        let total = weights.reduce(0, +)
        var running = 0.0
        var split = 1
        var best = Double.infinity
        for i in 1..<blocks.count {
            running += weights[i - 1]
            let diff = abs(total - running * 2)
            if diff < best { best = diff; split = i }
        }
        return split
    }

    /// 锚归一：right 名单第一个存活块为右栏起点；right
    /// 全灭时取 left 名单最后一个存活块之后；名单任一
    /// 缺失或两边无存活 id 返回 nil（视同无锚）。
    static func normalizeBoundary(
        blocks: [BlockState],
        layout: [String: Any]) -> Int? {
        guard let left = layout["left"] as? [String],
              let right = layout["right"] as? [String]
        else { return nil }
        let ids = blocks.map { $0.id }
        let positions = { (arr: [String]) in
            arr.compactMap { ids.firstIndex(of: $0) }
        }
        if let first = positions(right).min() { return first }
        if let last = positions(left).max() {
            return min(last + 1, blocks.count)
        }
        return nil
    }

    /// 当前有效分界：independent 走锚优先、flow 恒走
    /// 规范估高（Web 口径：flow 不读不写 layout 分界）。
    var columnBoundaryIndex: Int {
        if twoPaneIndependent, let l = layout,
           let b = Self.normalizeBoundary(
               blocks: blocks, layout: l) {
            return b
        }
        return Self.canonicalBoundary(blocks: blocks)
    }

    /// 独立双栏首次宽屏渲染且无有效锚时，按规范分界一
    /// 次性落锚写库（Web 落锚口径）；此后成员由锚决定。
    func captureAnchorIfNeeded() {
        if anchorCaptureDone { return }
        anchorCaptureDone = true
        guard twoPaneIndependent, blocks.count >= 2
        else { return }
        if let l = layout,
           Self.normalizeBoundary(
               blocks: blocks, layout: l) != nil {
            return
        }
        let b = Self.canonicalBoundary(blocks: blocks)
        let ids = blocks.map { $0.id }
        layout = ["version": 1, "mode": "independent",
                  "left": Array(ids[..<b]),
                  "right": Array(ids[b...])]
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT column anchor captured boundary=\(b)")
    }

    // ── MD 预览（E16 接线；解析走 core 同一解析器） ──
    /// 段落的 MD 分类（FFI md_classify；仅 paragraph
    /// 入判据，结果按文本缓存）。
    func mdKind(for block: BlockState) -> String {
        guard block.type == "paragraph" else { return "none" }
        if block.mdCacheText == block.text {
            return block.mdCacheKind
        }
        let kind = mdClassify(text: block.text)
        // 文本已变：先经失效单点作废旧解析树（清树与
        // 复位 done 同点，fix_md_cache_stale），再回
        // 填新文本与分类。漏复位 done 时，其后 mdBlocks
        // 会以「文本已对齐 + done 为真」命中空树。
        block.invalidateMdCache()
        block.mdCacheText = block.text
        block.mdCacheKind = kind
        return kind
    }

    /// 段落的 MD 解析树（FFI md_parse_json；元素为单键
    /// dict 或单元变体字符串如 "Divider"）。
    func mdBlocks(for block: BlockState) -> [Any] {
        if block.mdCacheText == block.text,
           block.mdCacheDone {
            return block.mdCacheBlocks
        }
        let json = mdParseJson(text: block.text)
        let arr = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        block.mdCacheText = block.text
        block.mdCacheBlocks = arr
        block.mdCacheDone = true
        return arr
    }

    /// 点按预览回源码（Web 口径）：光标恒落源码末尾。
    func beginMdEdit(_ block: BlockState) {
        editingBlockId = block.id
        focusBlockId = block.id
        focusCaretEnd = true
    }

    /// 块级预览段判据（Web trail_judges 口径）。
    private func isBlockPreviewPara(_ b: BlockState)
        -> Bool {
        b.type == "paragraph" && mdKind(for: b) != "none"
            && mdIsBlockPreview(text: b.text)
    }

    /// 尾随空段物化（Web materialize_trails 口径）：块级
    /// 预览段（列表段除外）之后接文末/原子块/列表段/另
    /// 一预览段时，补一真实空段落（会落盘）；编辑中块
    /// 跳过、失焦时再补。重复调用幂等。
    func materializeMdTrails() {
        var inserted = 0
        var i = 0
        while i < blocks.count {
            let b = blocks[i]
            if isBlockPreviewPara(b),
               mdKind(for: b) != "list",
               editingBlockId != b.id {
                var need = false
                if i + 1 >= blocks.count {
                    need = true
                } else {
                    let next = blocks[i + 1]
                    need = BlockKind.trailAfterAtomic
                        .contains(next.type)
                        || next.isList
                        || mdKind(for: next) == "list"
                        || isBlockPreviewPara(next)
                }
                if need {
                    blocks.insert(BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "paragraph",
                        "children": [["text": ""]],
                    ]), at: i + 1)
                    inserted += 1
                    i += 2
                    continue
                }
            }
            i += 1
        }
        if inserted > 0 { scheduleSave() }
    }

    /// 双栏开关（Web toggle_twopane 口径）：翻转模式、
    /// 写用户级默认、按当前分界把 layout 重写为带新
    /// mode 的名单落库（切 flow 也写锚）。
    func toggleTwoPane() {
        pushHistory()
        let b = columnBoundaryIndex
        twoPaneIndependent.toggle()
        UserDefaults.standard.set(
            twoPaneIndependent,
            forKey: "editorIndependentScroll")
        let ids = blocks.map { $0.id }
        let bb = min(b, ids.count)
        layout = ["version": 1,
                  "mode": twoPaneIndependent
                      ? "independent" : "flow",
                  "left": Array(ids[..<bb]),
                  "right": Array(ids[bb...])]
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT twoPane toggled -> "
            + (twoPaneIndependent ? "independent" : "flow"))
    }

    private func snapshot() -> [String: Any] {
        ["title": title,
         "doc": blocks.map { $0.flushedNode() },
         "layout": layout ?? NSNull()]
    }

    /// 快照规范键（去重判等）：JSONSerialization
    /// sortedKeys 规范序列化——同一文档恒同键。
    /// 序列化失败（理论不可达，快照全为 JSON 形）
    /// 以唯一串兜底：去重永不误并、仅退化为不去重。
    private func snapshotKey(_ s: [String: Any])
        -> String {
        guard let data = try? JSONSerialization.data(
            withJSONObject: s, options: [.sortedKeys]),
              let str = String(data: data,
                               encoding: .utf8)
        else { return UUID().uuidString }
        return str
    }

    /// UTF-16 偏移 → 字符口径偏移（与 pendingCaret-
    /// Offset 消费面 tv.text.count 同单位；越界钳
    /// 制、切代理对时回退为原值——BMP 文本恒等）。
    static func charOffset(text: String,
                           utf16Offset: Int) -> Int {
        let u = text.utf16
        let clamped = min(max(utf16Offset, 0), u.count)
        let ui = u.index(u.startIndex,
                         offsetBy: clamped)
        guard let si = String.Index(ui, within: text)
        else { return clamped }
        return text.distance(from: text.startIndex,
                             to: si)
    }

    /// 当前选区（历史条目附带，F-11）：编辑中块视
    /// 图的实时选区优先（字符口径）；其次焦点请求
    /// 在飞（其落点即选区，文末请求记 Int.max、恢
    /// 复时按目标单元长度钳制）；皆无则 nil（恢复
    /// 走兜底落点）。
    private func currentSel() -> UndoSel? {
        if let bid = editingBlockId,
           let tv = tvForBlock(bid) {
            let text = tv.text ?? ""
            let r = tv.selectedRange
            let loc = Self.charOffset(
                text: text, utf16Offset: r.location)
            let end = Self.charOffset(
                text: text,
                utf16Offset: r.location + r.length)
            return UndoSel(blockId: bid,
                           location: loc,
                           length: end - loc)
        }
        if let fid = focusBlockId {
            return UndoSel(
                blockId: fid,
                location: pendingCaretOffset
                    ?? (focusCaretEnd ? Int.max : 0),
                length: 0)
        }
        return nil
    }

    /// 操作边界记录（结构 op 与文本编辑会话开始的
    /// 全部调用点共用单点，签名沿旧 pushHistory、
    /// 调用点零改动）：变更前把当前状态记为返回
    /// 点——去重（幻影步根治）、上限 100、恒清重
    /// 做尾、断文本合并链。语义全在 UndoHistory-
    /// Core（E2/F-10）。
    func pushHistory() {
        let s = snapshot()
        _ = history.recordOpBoundary(
            payload: s, key: snapshotKey(s),
            sel: currentSel())
        syncHistoryFlags()
    }

    /// 文本变更前馈入（F-10 爆发合并）：should-
    /// ChangeTextIn 的普通文本放行点（代码块换行/
    /// 软换行/末尾兜底三处）在变更落模型前调——
    /// 600ms 内连续键入合并为一个返回点，撤销一
    /// 次回到爆发前（Web hist_push coalesce 同口
    /// 径）。快照取调用时刻的模型态（本键 runs 尚
    /// 未同步 = 变更前态），选区取被替换范围。非
    /// 空范围被非空文本替换（选区替换）恒起新返
    /// 回点、不被先行爆发链吞并（breaksBurst，
    /// EDT-14 步 5 定案，fix_undo_step5_selection
    /// .md）；纯删除（replacement 为空、含退格）
    /// 不置位、仍走爆发合并。
    func noteTextWillChange(blockId: String,
                            text: String,
                            range: NSRange,
                            replacement: String) {
        let loc = Self.charOffset(
            text: text, utf16Offset: range.location)
        let end = Self.charOffset(
            text: text,
            utf16Offset: range.location + range.length)
        // 快照经惰性工厂传入：窗内合并的逐键馈入
        // 不求值（不付全量快照 + 规范序列化成本）。
        let r = history.noteTextWillChange(
            entry: { let s = snapshot()
                     return (s, snapshotKey(s)) },
            sel: UndoSel(blockId: blockId,
                         location: loc,
                         length: end - loc),
            now: ProcessInfo.processInfo.systemUptime,
            breaksBurst: range.length > 0
                && !replacement.isEmpty)
        if r != .withinBurst { syncHistoryFlags() }
    }

    private func syncHistoryFlags() {
        canUndo = history.canUndo
        canRedo = history.canRedo
    }

    private func applySnapshot(_ s: [String: Any]) {
        title = s["title"] as? String ?? title
        let doc = s["doc"] as? [[String: Any]] ?? []
        blocks = doc.map { BlockState(node: $0) }
        // 历史与 doc+layout 成对回退（Web 口径）：锚随
        // 快照恢复；模式开关状态本身不入历史。
        layout = s["layout"] as? [String: Any]
        scheduleSave()
    }

    /// 按 id 找文本单元（顶层文本块或列表项）：返
    /// 回 id + 字符数（选区恢复的钳制口径）。
    private func textUnit(
        id: String) -> (id: String, chars: Int)? {
        for b in blocks {
            if b.id == id, b.isText {
                return (b.id, b.text.count)
            }
            for item in b.itemStates
            where item.id == id {
                return (item.id, item.text.count)
            }
        }
        return nil
    }

    /// 第一个文本单元（恢复兜底落点，Web restore_
    /// focus 的 first_editable 同口径）。
    private func firstTextUnit()
        -> (id: String, chars: Int)? {
        for b in blocks {
            if b.isText { return (b.id, b.text.count) }
            if let item = b.itemStates.first {
                return (item.id, item.text.count)
            }
        }
        return nil
    }

    /// 撤销/重做后选区恢复（F-11）：优先回到条目
    /// 所附选区——块在恢复后文档中仍为文本单元
    /// 时，落点按该单元字符数钳制、选区长度随附
    /// （经 focusBlockId/pendingCaretOffset/
    /// pendingSelectionLength 既有消费面投递）；
    /// 块已不存在则落第一个文本单元首；全文无文
    /// 本单元则清焦点请求。返回判读串供 Diag。
    private func restoreSelection(_ sel: UndoSel?)
        -> String {
        if let sel, let unit = textUnit(id: sel.blockId) {
            let loc = min(max(sel.location, 0),
                          unit.chars)
            focusBlockId = unit.id
            pendingCaretOffset = loc
            pendingSelectionLength = min(
                max(sel.length, 0), unit.chars - loc)
            return "\(unit.id)@\(loc)"
                + "+\(pendingSelectionLength)"
        }
        if let first = firstTextUnit() {
            focusBlockId = first.id
            pendingCaretOffset = 0
            pendingSelectionLength = 0
            return "\(first.id)@0(fallback)"
        }
        focusBlockId = nil
        pendingCaretOffset = nil
        pendingSelectionLength = 0
        return "none"
    }

    /// 撤销漏斗单点（F-12）：菜单 / Cmd+Z / 三指
    /// 手势 / 标题字段 Cmd+Z 四入口只经此二函数。
    func undo() {
        let cur = snapshot()
        guard let target = history.performUndo(
            currentPayload: cur,
            currentKey: snapshotKey(cur),
            currentSel: currentSel()) else { return }
        applySnapshot(target.payload)
        let restored = restoreSelection(target.sel)
        syncHistoryFlags()
        DiagLog.shared.log(.info,
            "EDIT undo 余栈 undo=\(history.undoDepth) "
            + "redo=\(history.redoDepth) "
            + "merged=\(history.mergedCount) "
            + "dedup=\(history.dedupedCount) "
            + "focus=\(restored)")
    }

    func redo() {
        let cur = snapshot()
        guard let target = history.performRedo(
            currentPayload: cur,
            currentKey: snapshotKey(cur),
            currentSel: currentSel()) else { return }
        applySnapshot(target.payload)
        let restored = restoreSelection(target.sel)
        syncHistoryFlags()
        DiagLog.shared.log(.info,
            "EDIT redo 余栈 undo=\(history.undoDepth) "
            + "redo=\(history.redoDepth) "
            + "merged=\(history.mergedCount) "
            + "dedup=\(history.dedupedCount) "
            + "focus=\(restored)")
    }

    /// 正文字数（Web 口径：只计正文文本块，不含标题）。
    var wordCount: Int {
        blocks.filter { $0.isText }
            .reduce(0) { $0 + $1.text.count }
    }

    private func preparedItem() -> MemoItem {
        var it = item
        it.title = title
        it.blocks = blocks
        if let bg = bgColor {
            it.raw["bgColor"] = bg
        } else {
            it.raw.removeValue(forKey: "bgColor")
        }
        if let l = layout {
            it.raw["layout"] = l
        } else {
            it.raw.removeValue(forKey: "layout")
        }
        return it
    }

    func scheduleSave() {
        saveWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.library.persist(self.preparedItem())
        }
        saveWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6,
                                      execute: work)
    }

    func saveNow() {
        saveWork?.cancel()
        library.persist(preparedItem())
    }

    func setBgColor(_ hex: String?) {
        pushHistory()
        bgColor = hex
        scheduleSave()
    }

    // ── 块型转换单点（E3，Web apply_type +
    // clear_type_fields 等价） ──
    /// 旧类型字段清理（Web clear_type_fields 等
    /// 价）：摘 attrs 的 level/checked 两键。attrs
    /// 清空后整键摘除（不留空壳，与 Web 序列化省
    /// 略空 attrs 同果）。calloutType 不清——Web
    /// clear 同口径（变体字段转出保留、转回提示
    /// 时复活，两侧一致，审计定案登记）。
    private func clearTypeFields(_ n: inout [String: Any]) {
        guard var attrs = n["attrs"] as? [String: Any]
        else { return }
        attrs.removeValue(forKey: "level")
        attrs.removeValue(forKey: "checked")
        n["attrs"] = attrs.isEmpty ? nil : attrs
    }

    /// 块型转换单点（Web apply_type 口径）：块菜
    /// 单 setBlockType 与斜杠 applySlash 的 convert
    /// 两路径共用——先清旧类型字段、再按目标设新
    /// 字段（heading 设 level、todo 恒设 checked
    /// =false），根除 checked/level 残留落盘与
    /// 「转回待办勾选复活」（F-03）；待办重转两
    /// 路径 checked 口径随之收敛一致（m-02）。
    /// calloutType 不设：重转提示保留既有变体
    /// （M-04），新转入缺省呈现 note 与旧菜单路
    /// 径同果。children 不在此动（两路径各有口
    /// 径：菜单保留原 children、斜杠以当前 runs
    /// 重组后调用本点）；checked 镜像同步（转入
    /// todo 恒 false）；nodeVersion 由调用方 bump。
    func convertNodeType(_ b: BlockState, type: String,
                         level: Int = 2) {
        var n = b.node
        n["type"] = type
        clearTypeFields(&n)
        if type == "heading" || type == "todo" {
            var attrs = n["attrs"] as? [String: Any]
                ?? [:]
            if type == "heading" {
                attrs["level"] = level
            } else {
                attrs["checked"] = false
            }
            n["attrs"] = attrs
        }
        b.node = n
        if type == "todo" { b.checked = false }
    }

    /// 尾随空段补插（Web needsTrailingParagraph
    /// 口径）：转 todo/callout 后下一块不是现成
    /// 空段就补一段（M-03，菜单/斜杠顶层路径共
    /// 用；callout 与 todo 同臂系 Web op_convert
    /// 顶层口径，斜杠审计 S7）；焦点不动。现成
    /// 空段判定与 Web is_empty_para 同式
    /// （paragraph 且纯文本 trim 后为空）。
    private func ensureTrailingEmptyPara(
        after b: BlockState) {
        if let i = blocks.firstIndex(where: { $0 === b }),
           i + 1 < blocks.count,
           blocks[i + 1].type == "paragraph",
           blocks[i + 1].text.trimmingCharacters(
               in: .whitespaces).isEmpty {
            return
        }
        _ = trailingParagraph(after: b)
    }

    /// 有序列表起始号读取（Web list_start 口
    /// 径）：非 numbered 恒 1；字段缺失/非法
    /// （<1）读 1（存量无 start 按 1，读取不回写）。
    private func listStart(of list: BlockState) -> Int {
        guard list.type == "numbered-list" else { return 1 }
        let attrs = list.node["attrs"] as? [String: Any]
        let s = attrs?["start"] as? Int ?? 1
        return s >= 1 ? s : 1
    }

    /// 有序列表起始号写入（Web set_list_start
    /// 口径）：仅 numbered 生效；start ≤ 1 删字
    /// 段（常态不落冗余字节）。
    private func setListStart(_ list: BlockState,
                              _ start: Int) {
        guard list.type == "numbered-list" else { return }
        var n = list.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        if start <= 1 {
            attrs.removeValue(forKey: "start")
        } else {
            attrs["start"] = start
        }
        n["attrs"] = attrs.isEmpty ? nil : attrs
        list.node = n
    }

    /// 列表头部摘除 removed 项后 start 递增
    /// （Web shift_list_start 口径）：存续项显示
    /// 号不变（F-05）。可见性为内部级：跨块选区
    /// replaceRange（MomentXSelBridge.swift 的
    /// EditorModel 扩展）共用此单点，不另写一份。
    func shiftListStart(_ list: BlockState,
                        by removed: Int) {
        guard removed > 0 else { return }
        setListStart(list, listStart(of: list) + removed)
    }

    /// 待办勾选切换（具名入口，U4a 抽取）：勾选钮
    /// 与自检驱动共用同一体——压历史、翻转、回写
    /// node attrs、版本自增、排保存，五步恒同序。
    func toggleTodoChecked(_ b: BlockState) {
        pushHistory()
        b.checked.toggle()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        attrs["checked"] = b.checked
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
    }

    func setBlockType(_ b: BlockState, type: String,
                      level: Int = 2) {
        pushHistory()
        convertNodeType(b, type: type, level: level)
        if type == "todo" || type == "callout" {
            ensureTrailingEmptyPara(after: b)
        }
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT convert \(b.id) -> \(type)"
            + (type == "heading" ? " level=\(level)" : ""))
    }

    /// 智能前缀命中（F-02，Web ops.rs smart_prefix_
    /// match 逐条镜像）：只看首行（多行文本首行之外
    /// 的内容在 Web 转换时一并丢弃、同口径）；捕获
    /// 正文为 trim 后文本（rest 仅空白时正文为空串
    /// 仍命中，与 Web 同式）。
    private enum SmartPrefixHit {
        case heading(Int, String)
        case quote(String)
        case todo(String)
        case divider
    }

    private static func smartPrefixMatch(
        _ raw: String) -> SmartPrefixHit? {
        if raw.isEmpty { return nil }
        let firstLine = raw.prefix(while: { $0 != "\n" })
        // ### / ## / # + 字面空格 + 至少一字符。
        for (prefix, level) in [("### ", 3), ("## ", 2),
                                ("# ", 1)] {
            if firstLine.hasPrefix(prefix) {
                let rest = firstLine.dropFirst(prefix.count)
                if !rest.isEmpty {
                    return .heading(level, String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // > + 至少一字符；> [!TYPE] 是标注源段、不
        // 转引用（与 md_classify 的 Callout 同界）。
        if firstLine.hasPrefix(">") {
            let rest = firstLine.dropFirst()
            if !rest.isEmpty {
                let t = rest.drop(while: { c in
                    c.unicodeScalars.allSatisfy({
                        CharacterSet.whitespaces
                            .contains($0)
                    })
                })
                var callout = false
                if t.hasPrefix("[!") {
                    let after = t.dropFirst(2)
                    if let c = after.first,
                       !c.unicodeScalars.allSatisfy({
                           CharacterSet.whitespaces
                               .contains($0)
                       }) {
                        callout = true
                    }
                }
                if !callout {
                    return .quote(String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // [ ] / [] + 字面空格 + 至少一字符 → 待办。
        for prefix in ["[ ] ", "[] "] {
            if firstLine.hasPrefix(prefix) {
                let rest = firstLine.dropFirst(prefix.count)
                if !rest.isEmpty {
                    return .todo(String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // 分隔线：全文恰为 ---（不 trim、全串相等）。
        if raw == "---" { return .divider }
        return nil
    }

    /// 智能前缀尾扫（F-02，Web apply_smart_prefix
    /// 口径）：扫全 doc 顶层段落（文档序），首个命
    /// 中者转块型、每次只转一处；转换形态与斜杠转
    /// 换同构（同 id、单文本子节点、类型字段走转
    /// 换单点 convertNodeType 先清后设、正文为捕
    /// 获的纯文本——行内格式随 Web 同口径不保
    /// 留）；焦点落新块文末。divider 只原地替换、
    /// 不补尾随段，焦点落 divider 本身（caret 0）。
    /// 斜杠面板/链接表单打开时跳过（Web showSlash
    /// 守卫）。调用点与 Web 文本类消息尾一一对应：
    /// didChange（inputSync）、insertLines（paste
    /// Text）、splitBlock（split）、merge 两路
    /// （merge）；组字期由 didChange 守卫天然不到
    /// 此处。
    func applySmartPrefixIfNeeded() {
        guard slashBlockId == nil,
              linkFormBlockId == nil else { return }
        for b in blocks where b.type == "paragraph" {
            guard let hit = Self.smartPrefixMatch(b.text)
            else { continue }
            pushHistory()
            switch hit {
            case .divider:
                b.node = ["id": b.id, "type": "divider"]
                b.nodeVersion += 1
                if editingBlockId == b.id {
                    editingBlockId = nil
                }
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> divider "
                    + "\(b.id)")
            case .heading(let level, let text):
                convertSmartPrefix(b, type: "heading",
                                   level: level, text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> heading"
                    + "\(level) \(b.id)")
            case .quote(let text):
                convertSmartPrefix(b, type: "quote",
                                   text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> quote \(b.id)")
            case .todo(let text):
                convertSmartPrefix(b, type: "todo",
                                   text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> todo \(b.id)")
            }
            scheduleSave()
            return
        }
    }

    /// 智能前缀的文本类转换落点（与 applySlash 的
    /// convert 同形：children 以新 runs 重组后走转
    /// 换单点，焦点落转换后文本末尾）。
    private func convertSmartPrefix(_ b: BlockState,
                                    type: String,
                                    level: Int = 2,
                                    text: String) {
        b.runs = text.isEmpty ? [] : [["text": text]]
        var n = b.node
        n["children"] = BlockState.childrenFrom(
            runs: b.runs)
        b.node = n
        convertNodeType(b, type: type, level: level)
        b.text = text
        b.nodeVersion += 1
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset = text.count
    }

    func addImageBlock(fileId: String) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "image",
            "attrs": ["fileId": fileId],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT add image block \(fileId)")
    }

    /// 视频块新建（F-15，2026-11-27 裁定原生增强；
    /// Web 无插入路、仅存量呈现）：节点形与 image 块
    /// 同位（attrs.fileId 为规范位——Web blocks.rs 的
    /// video 分支正是按 file_id 渲染 BlobMedia、原生
    /// VideoBlockView 亦按 block.fileId 取数），入块
    /// 路由在附件/选片两处按 UTType.movie 分流。
    func addVideoBlock(fileId: String) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "video",
            "attrs": ["fileId": fileId],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT add video block \(fileId)")
    }

    /// 粘贴图片成块（E17）：存附件后在当前块后插图片
    /// 块；图后非文本块则补尾随空段并落焦（原子块收尾
    /// 口径），是文本块则落焦其首。
    func insertPastedImage(block: BlockState, data: Data) {
        let fid = "att-" + UUID().uuidString
            .prefix(12).lowercased()
        // 写失败不成块：不留引用空附件的死块。
        guard library.putAttachment(fid, data) else {
            DiagLog.shared.log(.error,
                "粘贴图片未成块（附件写入失败）fid=\(fid)")
            return
        }
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "image",
            "attrs": ["fileId": fid],
            "children": [],
        ])
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            blocks.insert(b, at: i + 1)
            if i + 2 < blocks.count, blocks[i + 2].isText {
                focusBlockId = blocks[i + 2].id
                focusCaretEnd = false
            } else {
                let p = trailingParagraph(after: b)
                focusBlockId = p.id
                focusCaretEnd = false
            }
        } else {
            blocks.append(b)
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT paste image -> block \(fid)")
    }

    func addAttachmentBlock(fileId: String, name: String,
                            size: Int) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "attachment",
            "attrs": ["fileId": fileId, "name": name,
                      "size": size],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT attach \(fileId) \(name)")
    }

    func deleteBlock(_ b: BlockState) {
        pushHistory()
        // 卡状态机卫生（fix_card_edit_chrome_
        // lifecycle）：删的正是编辑/菜单在席块时
        // 在本单点收口——旧形态只有卡菜单删除项
        // 一处手动预清，经其他路径删块（撤销链/
        // 块菜单）后 cardEditBlockId 悬空指向已删
        // 块：框无处呈现而状态非空、撤销复活该块
        // 时框无由重现。收口后菜单项不再手动预清。
        if cardEditBlockId == b.id {
            exitCardEdit(via: "delete")
        }
        if cardMenuBlockId == b.id {
            cardMenuBlockId = nil
        }
        if selectedBlockId == b.id {
            selectedBlockId = nil
        }
        blocks.removeAll { $0.id == b.id }
        if blocks.isEmpty {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT delete block \(b.id) type=\(b.type)")
    }

    /// 回车拆块（Web 口径）：当前块留 before，新块承
    /// after 并聚焦（光标落新块首）。
    func splitBlock(_ b: BlockState,
                    before: NSAttributedString,
                    after: NSAttributedString) {
        pushHistory()
        let base = Marks.baseFont(for: b)
        b.runs = Marks.runs(from: before, base: base)
        b.text = before.string
        b.nodeVersion += 1
        var node: [String: Any] = [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": b.type == "heading" ? "paragraph" : b.type,
            "children": [["text": after.string]],
        ]
        if b.type == "todo" {
            node["attrs"] = ["checked": false]
        }
        let nb = BlockState(node: node)
        nb.runs = Marks.runs(from: after, base: base)
        nb.text = after.string
        if let i = blocks.firstIndex(where: { $0.id == b.id }) {
            blocks.insert(nb, at: i + 1)
        } else {
            blocks.append(nb)
        }
        focusBlockId = nb.id
        focusCaretEnd = false
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT split \(b.type) \(b.id) -> \(nb.id)")
        // 智能前缀尾扫（F-02，Web split 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// T-4：空待办/空引用回车——自身转段落退出该类
    /// 型（摘 todo 的 checked 属性），不拆块、光标留
    /// 原块。非空时不走此路（回车仍拆块产同型新块）。
    func exitEmptyBlock(_ b: BlockState) {
        pushHistory()
        var n = b.node
        n["type"] = "paragraph"
        n.removeValue(forKey: "attrs")
        b.node = n
        b.nodeVersion += 1
        focusBlockId = b.id
        focusCaretEnd = true
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT split-exit-styled \(b.id)")
    }

    /// 并块后光标落点（字符偏移），BlockTextView 消费。
    var pendingCaretOffset: Int?
    // E2/F-11：待投递选区长度（字符口径）——撤销/
    // 重做恢复非零选区时与 pendingCaretOffset 配
    // 对投递（updateUIView 两支消费后随落点一并
    // 异步清零），其余路径恒 0。
    var pendingSelectionLength = 0

    /// 向前找最近的文本块（跳过原子块，T-11 口径）。
    private func nearestTextBlock(before i: Int) -> BlockState? {
        var j = i - 1
        while j >= 0 {
            if blocks[j].isText { return blocks[j] }
            j -= 1
        }
        return nil
    }

    /// 段首退格并块（Web 口径）：并入上一文本块，光标
    /// 落接合处；当前块为空时删块并向前跳过原子块落
    /// 最近文本块末尾（T-11，无目标则保留空块）；prev
    /// 为列表块时并入其末项（T-13）。结构守卫成员
    /// （isStructuralAtomic，卡片机制）两向例外：自身
    /// 为成员时不并入前块、prev 为成员时落 F-08 选
    /// 中支（impl_card_guard_unify；Web 文本流口径的
    /// 有意偏离，仅限成员集）。
    func mergeBlockBackward(_ b: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0.id == b.id }), i > 0 else { return }
        let prev = blocks[i - 1]
        if b.text.isEmpty {
            guard let target = nearestTextBlock(before: i)
            else {
                // 无更早文本块：保留空块、无动作
                // （Web 同口径，Diag 对齐其 kept 行）。
                DiagLog.shared.log(.info,
                    "EDIT merge empty \(b.id) kept "
                    + "(only atomics before)")
                return
            }
            pushHistory()
            blocks.remove(at: i)
            focusBlockId = target.id
            focusCaretEnd = true
            DiagLog.shared.log(.info,
                "EDIT merge empty \(b.id) -> \(target.id)")
        } else if b.isStructuralAtomic {
            // 结构守卫·自身支（卡片机制，
            // impl_card_guard_unify）：成员（代码块）
            // 段首退格不并入前块——并入即块身份与字
            // 面内容一并溶解（卡片无文本、天然无此
            // 路）。按键已在 shouldChange 吞掉，此处
            // 只落 Diag、不动数据，与 F-08 原子支同
            // 为「键盘无结构动作」收口。空成员自删走
            // 上方空支（无内容可失，不在守卫面内）。
            DiagLog.shared.log(.info,
                "EDIT merge backspace guarded self "
                + "\(b.id) kept (no merge)")
        } else if prev.isText && !prev.isStructuralAtomic {
            pushHistory()
            let junction = prev.text.count
            prev.runs = prev.runs + b.runs
            prev.text = prev.text + b.text
            prev.nodeVersion += 1
            blocks.remove(at: i)
            focusBlockId = prev.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge \(b.id) -> \(prev.id) "
                + "at \(junction)")
        } else if prev.type == "bulleted-list"
            || prev.type == "numbered-list",
            let last = prev.itemStates.last {
            // T-13：段落并入列表末项，光标落接合处。
            pushHistory()
            let junction = last.text.count
            last.runs = last.runs + b.runs
            last.text = last.text + b.text
            last.nodeVersion += 1
            prev.nodeVersion += 1
            blocks.remove(at: i)
            focusBlockId = last.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge \(b.id) -> list-item "
                + "\(last.id)")
        } else {
            // F-08：非空块段首退格撞原子前驱——Web
            // op_merge 原子支口径：不删原子块、不并
            // 文本，只把原子块带入选中态（sel_block
            // 同位），两块与文本全保留；键盘永不删
            // 非文本块（删除走卡菜单明路）。此前三
            // 分支全不命中、按键已被 shouldChange
            // 吞掉，是无效果、无 Diag 的死键。
            selectedBlockId = prev.id
            DiagLog.shared.log(.info,
                "EDIT merge backspace before atomic "
                + "\(prev.id) selected (kept)")
        }
        scheduleSave()
        // 智能前缀尾扫（F-02，Web merge 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// 向后找最近的文本块（跳过原子块与列表，
    /// nearestTextBlock(before:) 的镜像）。
    private func nearestTextBlock(after i: Int)
        -> BlockState? {
        var j = i + 1
        while j < blocks.count {
            if blocks[j].isText { return blocks[j] }
            j += 1
        }
        return nil
    }

    /// 块末前向删除并块（B-05，Web op_merge_forward
    /// 同口径）：与段首退格严格对称——内容恒并入
    /// 较早的存活块、光标落接合处。当前块为空时删
    /// 块、向后跳过原子块落最近文本块块首（无目标
    /// 保留空块）；下一块为列表时其首项并入当前
    /// 块；下一块为原子块时不删、只带入选中态。结
    /// 构守卫成员两向例外与退格镜像：自身为成员时
    /// 不吸收后块、next 为成员时落选中支
    /// （impl_card_guard_unify）。
    func mergeBlockForward(_ b: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0.id == b.id }) else { return }
        if b.text.isEmpty {
            guard let target = nearestTextBlock(
                after: i) else {
                // 无更晚文本块：保留空块、无动作
                // （退格空支镜像，Diag 对齐其 kept
                // 行）。
                DiagLog.shared.log(.info,
                    "EDIT merge fwd empty \(b.id) kept "
                    + "(only atomics after)")
                return
            }
            pushHistory()
            blocks.remove(at: i)
            focusBlockId = target.id
            focusCaretEnd = false
            pendingCaretOffset = 0
            DiagLog.shared.log(.info,
                "EDIT merge fwd empty \(b.id) "
                + "-> \(target.id)")
        } else if i < blocks.count - 1 {
            let next = blocks[i + 1]
            if b.isStructuralAtomic {
                // 结构守卫·自身支（段首退格自守卫的
                // 镜像）：成员（代码块）块末前向删除
                // 不吸收后块入内，只落 Diag、不动数据。
                DiagLog.shared.log(.info,
                    "EDIT merge fwd guarded self "
                    + "\(b.id) kept (no merge)")
            } else if next.isText && !next.isStructuralAtomic {
                pushHistory()
                let junction = b.text.count
                b.runs = b.runs + next.runs
                b.text = b.text + next.text
                b.nodeVersion += 1
                blocks.remove(at: i + 1)
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge fwd \(next.id) "
                    + "-> \(b.id) at \(junction)")
            } else if next.isList,
                      let first = next.itemStates.first {
                // T-13 镜像：下一列表首项并入当前
                // 块，存续首项原号不变 → start +1；
                // 表空删表。
                pushHistory()
                let junction = b.text.count
                b.runs = b.runs + first.runs
                b.text = b.text + first.text
                b.nodeVersion += 1
                next.itemStates.remove(at: 0)
                if next.itemStates.isEmpty {
                    blocks.remove(at: i + 1)
                } else {
                    shiftListStart(next, by: 1)
                }
                next.nodeVersion += 1
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge fwd list-item "
                    + "\(first.id) -> \(b.id) "
                    + "at \(junction)")
            } else {
                // 原子后继（F-08 镜像）：不删原子
                // 块、不并文本，只带入选中态，两块
                // 全保留；删卡走卡菜单明路。
                selectedBlockId = next.id
                DiagLog.shared.log(.info,
                    "EDIT merge fwd before atomic "
                    + "\(next.id) selected (kept)")
            }
        } else {
            // 末块块末：无下一块、无动作。
            return
        }
        scheduleSave()
        // 智能前缀尾扫（F-02，merge 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// 前向删除并块的按键面入口：按 blockId 定位
    /// 编辑单元——顶层文本块走 mergeBlockForward、
    /// 列表项（含嵌套）走 mergeListItemForward；
    /// 定位不到放行原生（理论不可达）。
    func mergeForwardFromKey(blockId: String) -> Bool {
        if let b = blocks.first(
            where: { $0.id == blockId }), b.isText {
            mergeBlockForward(b)
            return true
        }
        for list in blocks where list.isList {
            if let hit = findItem(blockId, in: list) {
                mergeListItemForward(list: hit.list,
                                     item: hit.item)
                return true
            }
        }
        return false
    }

    /// 在列表（含嵌套子表）内按 id 找列表项。
    private func findItem(
        _ id: String, in list: BlockState
    ) -> (list: BlockState, item: BlockState)? {
        for item in list.itemStates {
            if item.id == id { return (list, item) }
            if let nested = item.nestedList,
               let hit = findItem(id, in: nested) {
                return hit
            }
        }
        return nil
    }

    /// 多行文本插入（回车于列表项 / 粘贴多行共用，E17）：
    /// 当前块保留 before+首行，其余行逐行成新块（列表项
    /// 或同类文本块，heading 降段落），末行拼 after。
    func insertLines(_ b: BlockState,
                     listParent: BlockState?,
                     before: NSAttributedString,
                     lines: [String],
                     after: NSAttributedString) {
        guard !lines.isEmpty else { return }
        pushHistory()
        let base = Marks.baseFont(for: b)
        func plainRuns(_ s: String) -> [[String: Any]] {
            s.isEmpty ? [] : [["text": s]]
        }
        let beforeRuns = Marks.runs(from: before, base: base)
        let afterRuns = Marks.runs(from: after, base: base)
        b.runs = beforeRuns + plainRuns(lines[0])
        b.text = before.string + lines[0]
        b.nodeVersion += 1
        var lastBlock = b
        if lines.count > 1 {
            for k in 1..<lines.count {
                let isLast = k == lines.count - 1
                let segRuns = plainRuns(lines[k])
                    + (isLast ? afterRuns : [])
                let segText = lines[k]
                    + (isLast ? after.string : "")
                if let list = listParent {
                    let node: [String: Any] = [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "list-item",
                        "children": [["text": segText]],
                    ]
                    let nb = BlockState(node: node)
                    nb.runs = segRuns
                    nb.text = segText
                    if let i = list.itemStates.firstIndex(
                        where: { $0 === lastBlock }) {
                        list.itemStates.insert(nb, at: i + 1)
                    } else {
                        list.itemStates.append(nb)
                    }
                    lastBlock = nb
                } else {
                    var node: [String: Any] = [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": b.type == "heading"
                            ? "paragraph" : b.type,
                        "children": [["text": segText]],
                    ]
                    if b.type == "todo" {
                        node["attrs"] = ["checked": false]
                    }
                    let nb = BlockState(node: node)
                    nb.runs = segRuns
                    nb.text = segText
                    if let i = blocks.firstIndex(
                        where: { $0 === lastBlock }) {
                        blocks.insert(nb, at: i + 1)
                    } else {
                        blocks.append(nb)
                    }
                    lastBlock = nb
                }
            }
        } else {
            b.runs = b.runs + afterRuns
            b.text = b.text + after.string
            b.nodeVersion += 1
        }
        listParent?.nodeVersion += 1
        focusBlockId = lastBlock.id
        focusCaretEnd = lines.count == 1
        if lines.count > 1 {
            pendingCaretOffset = nil
            focusCaretEnd = false
            // 光标落末块 = 末行文本长度（不含 after 时为行末）
            pendingCaretOffset = lines[lines.count - 1].count
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT insert lines \(lines.count) into \(b.id)")
        // 智能前缀尾扫（F-02，Web pasteText 消息尾
        // 同位：「# 标题行\n正文」首块成标题）。
        applySmartPrefixIfNeeded()
    }

    /// 空项回车退出列表（Web 口径）：该项转空段落落到
    /// 列表后，其后子项自成新列表（列表被劈开）。
    func exitListItem(list: BlockState, item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        pushHistory()
        let trailing = Array(
            list.itemStates.dropFirst(idx + 1))
        list.itemStates.removeSubrange(idx...)
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let li = blocks.firstIndex(where: { $0 === list }) {
            if list.itemStates.isEmpty && trailing.isEmpty {
                blocks[li] = p
            } else if list.itemStates.isEmpty {
                blocks[li] = p
                let nl = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": list.type,
                    "children": [],
                ])
                nl.itemStates = trailing
                // 尾表 start 按首项号传递（F-05，
                // Web op_split 同式：原 start +
                // idx + 1，被退出项占一号）。
                setListStart(nl, listStart(of: list)
                             + idx + 1)
                blocks.insert(nl, at: li + 1)
            } else {
                blocks.insert(p, at: li + 1)
                if !trailing.isEmpty {
                    let nl = BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": list.type,
                        "children": [],
                    ])
                    nl.itemStates = trailing
                    setListStart(nl, listStart(of: list)
                                 + idx + 1)
                    blocks.insert(nl, at: li + 2)
                }
            }
        }
        list.nodeVersion += 1
        focusBlockId = p.id
        focusCaretEnd = false
        scheduleSave()
    }

    // ── 斜杠菜单（E14） ────────────────────────────
    @Published var slashBlockId: String?
    @Published var slashQuery: String = ""
    /// 键盘选中行（命令行序索引，Web .slash-row.sel
    /// 的单源态）：查询变更/新开面板归零（首行选中，
    /// Web render sel 首行口径）。
    @Published var slashSel: Int = 0
    /// 斜杠面板横向锚（J2-F18，Web render.rs 的
    /// anchor_x 口径）：触发块 UITextView 光标矩形
    /// 换算到窗口的 X，由 textViewDidChange 在调
    /// updateSlash 时同步写入；面板 left 按 Web 公
    /// 式以此为锚（编辑器整屏呈现，窗口 X 与面板层
    /// 坐标同源）。
    @Published var slashAnchorX: CGFloat = 0
    /// 斜杠面板纵向锚（B-03）：触发行（光标行）窗
    /// 口上下缘 + 绑定块 id，与横向锚同通道写入
    /// （窗口 Y 与面板层同源，沿 slashAnchorX 既
    /// 有口径）。面板纵向定顶改吃光标行（Web 以
    /// 触发点 getBoundingClientRect 定锚）；旧按
    /// 整块底定顶，长块中段触发时面板脱锚至块尾。
    /// 锚缺失/异块时 slashLayer 逐字回退块底公式。
    @Published var slashAnchorTopY: CGFloat = 0
    @Published var slashAnchorBottomY: CGFloat = 0
    var slashAnchorBlockId: String?
    @Published var linkFormBlockId: String?

    /// 方向键移选（Web 桥 moveSel：环绕）。
    func slashMoveSel(_ dir: Int) {
        let n = SlashCmds.rowCommands(slashQuery).count
        guard n > 0 else { return }
        slashSel = ((slashSel + dir) % n + n) % n
    }

    /// Home/End 跳首/尾（Web 桥 selEdge）。
    func slashSelEdge(last: Bool) {
        let n = SlashCmds.rowCommands(slashQuery).count
        guard n > 0 else { return }
        slashSel = last ? n - 1 : 0
    }

    /// 回车执行选中行（Web 桥 Enter 分支）：按
    /// slashSel 取行序命令走 applySlash 单路（link
    /// 在其内分流表单、行内命令在其内分流包裹）。
    func slashApplySelected() {
        let cmds = SlashCmds.rowCommands(slashQuery)
        guard !cmds.isEmpty else { return }
        let i = min(max(slashSel, 0), cmds.count - 1)
        applySlash(cmds[i].act)
    }

    // ── 跨块方向键导航（Web crossBlockArrow） ──────
    /// 文本视图弱注册表（block.id → EditorTextView）：
    /// 方向键落焦须直接对目标视图 becomeFirstRes-
    /// ponder + 定选区（手势/按键内同步，不走 focus-
    /// BlockId 的滚动管线——那条只定块首）。
    private final class WeakTVBox {
        weak var tv: EditorTextView?
    }
    private var tvRegistry: [String: WeakTVBox] = [:]

    func registerTV(_ tv: EditorTextView, blockId: String) {
        let box = WeakTVBox()
        box.tv = tv
        tvRegistry[blockId] = box
    }

    func unregisterTV(_ tv: EditorTextView) {
        tvRegistry = tvRegistry.filter {
            $0.value.tv != nil && $0.value.tv !== tv
        }
    }

    /// 可见性为内部级：跨块选区二期扩展的几何量
    /// 测（MomentXSelBridge.swift 的 EditorModel
    /// 扩展）共用注册表/行盒/hit-test 三单点，不
    /// 另写一份（shiftListStart 跨文件共用先例）。
    func tvForBlock(_ id: String) -> EditorTextView? {
        tvRegistry[id]?.tv
    }

    /// 拾起收敛选区（0.9.49，Web pickup 的
    /// removeAllRanges 对应动作）：按压引擎与
    /// UITextView 选区长按现并行放开，文本块被拾起
    /// 的瞬间，本块文本视图可能已同步起了选区（放
    /// 大镜/选区柄）——拾起即清选区；本视图若因此
    /// 次长按持了焦点则一并辞焦（武装口径下本块不
    /// 是正在编辑的块，辞焦不伤编辑态）。返回是否
    /// 实际收敛（供行侧留痕）。非文本块无注册视图，
    /// 直接返回 false。
    func convergeSelectionOnPickup(blockId: String)
        -> Bool {
        guard let tv = tvForBlock(blockId) else {
            return false
        }
        var acted = false
        if tv.selectedTextRange != nil {
            tv.selectedTextRange = nil
            acted = true
        }
        if tv.isFirstResponder {
            tv.resignFirstResponder()
            acted = true
        }
        return acted
    }

    /// 可编辑文本单元（Web 扁平链 .text-block,
    /// .callout-edit, .li-text 的 DOM 序）：顶层文本
    /// 块（isText 含 quote/callout）直入；列表递归
    /// itemStates + nestedList（父项先于其嵌套项）。
    struct NavUnit {
        var block: BlockState
        var listParent: BlockState?
    }

    func textUnits() -> [NavUnit] {
        var out: [NavUnit] = []
        func walkList(_ list: BlockState) {
            for item in list.itemStates {
                out.append(NavUnit(block: item,
                                   listParent: list))
                if let nested = item.nestedList {
                    walkList(nested)
                }
            }
        }
        for b in blocks {
            if b.isText {
                out.append(NavUnit(block: b, listParent: nil))
            } else if b.isList {
                walkList(b)
            }
        }
        return out
    }

    /// 目标列会话（Web arrowGoalX/arrowManual）：连
    /// 续 ↑↓ 维持起始列的窗口 X；会话内已手动移过
    /// 行后块内续移也走手动（原生默认列记忆口径不
    /// 同）。散场：非 ↑↓ 键、文本变更、点按。
    private var arrowGoalX: CGFloat?
    private var arrowManual = false

    func resetArrowGoal() {
        arrowGoalX = nil
        arrowManual = false
    }

    /// 硬件键盘按键分发（EditorTextView.pressesBegan
    /// 钩调）：true = 已消费（默认处理不发生）。分
    /// 发序（Web keydown 口径）：斜杠面板开时 ↑↓/
    /// Enter/Home/End 归面板（Esc 不在此消费、归页
    /// 眉既有 Esc 链）；方向键无修饰、非组字、选区
    /// 折叠才进 crossBlockArrow；其余放行（非方向
    /// 键与 ←/→ 散目标列会话）。
    func handleKey(_ tv: EditorTextView, blockId: String,
                   press: UIPress) -> Bool {
        guard let key = press.key else { return false }
        let code = key.keyCode
        // F-09 一期跨块选区命令面（Web keydown 同序、
        // 置撤销拦截之前）：xsel 在位时 Cmd+A 重选全
        // 文、Cmd+C/X 走选区文本（剪贴板写在本面、
        // 模型层不碰）；Cmd+Z/Y 与其余 Cmd 组合先清
        // 选再放行（Web「Ctrl/Cmd 按下清 xsel」口径，
        // 撤销由下方 E2 支照常接管）。xsel 不在位时
        // Cmd+A 建立全文选区（源码态块内不触发，
        // Web !isSrcBlock 同口径）。
        if key.modifierFlags.contains(.command) {
            if xsel != nil {
                switch code {
                case .keyboardA:
                    selectAllXSel()
                    return true
                case .keyboardC:
                    if let t = xselClipboardText(),
                       !t.isEmpty {
                        UIPasteboard.general.string = t
                    }
                    return true
                case .keyboardX:
                    if let t = cutXSelText(), !t.isEmpty {
                        UIPasteboard.general.string = t
                    }
                    return true
                default:
                    clearXSel()
                }
            } else if code == .keyboardA,
                      !isXSelSourceBlock(blockId) {
                selectAllXSel()
                return true
            }
        }
        // E2/F-12 撤销快捷键单轨：Cmd+Z / Cmd+Shift+Z
        // / Cmd+Y 在此拦截消费（pressesBegan 不再上
        // 抛 super），与菜单、三指手势同走 undo()/
        // redo() 漏斗；正文视图 undoManager 已钉
        // nil（EditorTextView），系统撤销轨不介入、
        // 不双撤。
        if key.modifierFlags.contains(.command) {
            if code == .keyboardZ {
                if key.modifierFlags.contains(.shift) {
                    redo()
                } else {
                    undo()
                }
                return true
            }
            if code == .keyboardY {
                redo()
                return true
            }
        }
        if slashBlockId != nil {
            switch code {
            case .keyboardUpArrow:
                slashMoveSel(-1)
                return true
            case .keyboardDownArrow:
                slashMoveSel(1)
                return true
            case .keyboardReturnOrEnter, .keypadEnter:
                slashApplySelected()
                return true
            case .keyboardHome:
                slashSelEdge(last: false)
                return true
            case .keyboardEnd:
                slashSelEdge(last: true)
                return true
            default:
                break
            }
        }
        // F-09 一期：xsel 在位时的编辑键接管（Web
        // keydown xsel 支同序）——删除/回车/覆打/
        // Esc/无修饰方向收拢；组字中不消费（组字开
        // 始已收拢、marked 在位本面整体让路）。Shift
        // +方向 = 二期端点扩展（桥接层 xselExtend，
        // Web 同支）：接管成立即消费；未命中（焦点
        // 视图不可测）按 Web 未命中口径收拢到焦点
        // 端后放行原生块内扩展。其余功能键收拢后
        // 放行（Web else 支）。
        if xsel != nil, tv.markedTextRange == nil {
            let xmods = key.modifierFlags.intersection(
                [.shift, .alternate, .control, .command])
            switch code {
            case .keyboardDeleteOrBackspace,
                 .keyboardDeleteForward:
                if xmods.isEmpty {
                    resetArrowGoal()
                    replaceXSel(text: "", enter: false)
                    return true
                }
            case .keyboardReturnOrEnter, .keypadEnter:
                if xmods.isEmpty || xmods == [.shift] {
                    resetArrowGoal()
                    replaceXSel(text: "", enter: true)
                    return true
                }
            case .keyboardEscape:
                collapseXSel()
                return true
            case .keyboardLeftArrow, .keyboardUpArrow:
                if xmods.isEmpty {
                    collapseXSel(toOrderedStart: true)
                    return true
                }
                if xmods == [.shift] {
                    resetArrowGoal()
                    if xselExtend(
                        dir: code == .keyboardLeftArrow
                            ? .left : .up) {
                        return true
                    }
                    collapseXSel()
                    return false
                }
            case .keyboardRightArrow, .keyboardDownArrow:
                if xmods.isEmpty {
                    collapseXSel(toOrderedStart: false)
                    return true
                }
                if xmods == [.shift] {
                    resetArrowGoal()
                    if xselExtend(
                        dir: code == .keyboardRightArrow
                            ? .right : .down) {
                        return true
                    }
                    collapseXSel()
                    return false
                }
            default:
                break
            }
            let chars = key.characters
            if xmods.isEmpty || xmods == [.shift],
               chars.count == 1,
               chars.unicodeScalars.allSatisfy({
                   !CharacterSet.controlCharacters
                       .contains($0)
               }) {
                // 覆打：无命令/控制修饰的单字符键
                // （Web xk.length === 1 支）；控制字
                // 符（Tab 等）不入、落下方收拢放行。
                resetArrowGoal()
                replaceXSel(text: chars, enter: false)
                return true
            }
            collapseXSel()
            return false
        }
        // F-09 二期：无 xsel 时 Shift+方向的跨块步
        // 进接管（Web keydown 的 else-if 支同位）——
        // 端点源 = 本视图原生选区两端（活动端推定
        // 见 EditorTextView.noteXSelSelection）；
        // 桥接层判块内步进/非边缘行内移动不接管
        // （返回 false）→ 落下方 mods 守卫放行原生
        // 块内扩展。组字中不接管（Web 组字守卫同
        // 位）；Cmd/Ctrl/Alt 组合不入（上方命令面
        // 已各行其道）。
        if tv.markedTextRange == nil,
           key.modifierFlags.contains(.shift),
           key.modifierFlags.intersection(
               [.alternate, .control, .command]).isEmpty {
            let sr = tv.selectedRange
            let nat = (blockId: blockId, loc: sr.location,
                       len: sr.length,
                       focusAtEnd: tv.xselFocusAtEnd)
            switch code {
            case .keyboardLeftArrow:
                if xselExtend(dir: .left, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardRightArrow:
                if xselExtend(dir: .right, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardUpArrow:
                if xselExtend(dir: .up, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardDownArrow:
                if xselExtend(dir: .down, native: nat) {
                    resetArrowGoal()
                    return true
                }
            default:
                break
            }
        }
        // B-05 块末前向删除并块（硬件键盘 Delete，
        // 与段首退格对称）：无修饰、非组字、折叠光
        // 标落块末才接管；不在块末放行原生删下一
        // 字。斜杠面板在位不接管（其按键支已先行
        // 处理导航键，Delete 落到此处须让路）。
        if code == .keyboardDeleteForward,
           slashBlockId == nil,
           key.modifierFlags.intersection(
               [.shift, .alternate, .control, .command])
               .isEmpty,
           tv.markedTextRange == nil,
           tv.selectedRange.length == 0,
           tv.selectedRange.location
               == (tv.text as NSString).length {
            return mergeForwardFromKey(blockId: blockId)
        }
        let dir: String
        switch code {
        case .keyboardUpArrow: dir = "↑"
        case .keyboardDownArrow: dir = "↓"
        case .keyboardLeftArrow: dir = "←"
        case .keyboardRightArrow: dir = "→"
        default:
            resetArrowGoal()
            return false
        }
        if dir == "←" || dir == "→" { resetArrowGoal() }
        let mods = key.modifierFlags.intersection(
            [.shift, .alternate, .control, .command])
        guard mods.isEmpty else { return false }
        guard tv.markedTextRange == nil else { return false }
        guard tv.selectedRange.length == 0 else {
            return false
        }
        return crossBlockArrow(tv: tv, blockId: blockId,
                               dir: dir)
    }

    /// 跨块方向键（Web crossBlockArrow 逐支移植）：
    /// ←/→ 仅在块首/块尾跳相邻单元（首/尾）；↑↓ 按
    /// 视觉行量测——块内未跳跃过放行原生默认，跳跃
    /// 过或跨块按目标列窗口 X hit-test 相邻行、超
    /// 宽钳行尾。消费返回 true。
    func crossBlockArrow(tv: EditorTextView,
                         blockId: String, dir: String)
        -> Bool {
        let units = textUnits()
        guard let idx = units.firstIndex(where: {
            $0.block.id == blockId
        }) else { return false }
        let len = (tv.text as NSString).length
        let caret = tv.selectedRange.location
        switch dir {
        case "←":
            guard caret == 0, idx > 0 else { return false }
            return navFocus(units[idx - 1], offset: nil,
                            from: blockId, dir: dir)
        case "→":
            guard caret == len, idx < units.count - 1
            else { return false }
            return navFocus(units[idx + 1], offset: 0,
                            from: blockId, dir: dir)
        case "↑", "↓":
            let up = dir == "↑"
            let lines = lineBoxes(tv)
            guard let caretPos = tv.position(
                from: tv.beginningOfDocument, offset: caret)
            else { return false }
            let caretWin = tv.convert(
                tv.caretRect(for: caretPos), to: nil)
            if arrowGoalX == nil {
                arrowGoalX = caretWin.minX
            }
            let goalX = arrowGoalX ?? caretWin.minX
            // 当前视觉行（caretRect.minY 落行区间）。
            var li = lines.count - 1
            for (i, l) in lines.enumerated()
            where caretWin.minY >= l.rect.minY - 1
                && caretWin.minY < l.rect.maxY + 1 {
                li = i
                break
            }
            if lines.isEmpty { li = 0 }
            let inBlock = up ? li > 0 : li < lines.count - 1
            if inBlock {
                // 块内：未跳跃过放行原生默认移动。
                guard arrowManual else { return false }
                let target = lines[up ? li - 1 : li + 1]
                tv.selectedRange = NSRange(
                    location: hitOffset(tv: tv, line: target,
                                        xWindow: goalX),
                    length: 0)
                return true
            }
            // 跨块：相邻单元的目标行（↑ 取末行、↓ 取
            // 首行）按目标列 hit-test；无行量测（空
            // 块）退化 ↑ 末尾/↓ 首（Web setCaretEdge
            // 兜底的原生对应）。
            let nIdx = up ? idx - 1 : idx + 1
            guard nIdx >= 0, nIdx < units.count else {
                return false
            }
            let unit = units[nIdx]
            guard let tv2 = tvForBlock(unit.block.id) else {
                // 目标视图未注册（理论不可达：整页同
                // 帧渲染）：退 focusBlockId 块首落焦。
                focusBlockId = unit.block.id
                DiagLog.shared.log(
                    .info,
                    "EDIT caret cross-block \(dir) from \(blockId)")
                return true
            }
            let lines2 = lineBoxes(tv2)
            var offset: Int
            if lines2.isEmpty {
                offset = up
                    ? (tv2.text as NSString).length : 0
            } else {
                let target = up ? lines2[lines2.count - 1]
                    : lines2[0]
                offset = hitOffset(tv: tv2, line: target,
                                   xWindow: goalX)
            }
            arrowManual = true
            return navFocus(unit, offset: offset,
                            tv: tv2, from: blockId, dir: dir)
        default:
            return false
        }
    }

    /// 跨块落焦兑现：目标视图同步成第一响应者 + 定
    /// 选区（offset nil = 文本末尾），记 Diag（Web
    /// dispatch caretMove 同式）。
    private func navFocus(_ unit: NavUnit, offset: Int?,
                          tv known: EditorTextView? = nil,
                          from: String, dir: String) -> Bool {
        guard let tv2 = known ?? tvForBlock(unit.block.id)
        else {
            focusBlockId = unit.block.id
            DiagLog.shared.log(
                .info,
                "EDIT caret cross-block \(dir) from \(from)")
            return true
        }
        let len = (tv2.text as NSString).length
        let off = min(max(offset ?? len, 0), len)
        tv2.becomeFirstResponder()
        tv2.selectedRange = NSRange(location: off, length: 0)
        if dir == "↑" || dir == "↓" { arrowManual = true }
        DiagLog.shared.log(
            .info,
            "EDIT caret cross-block \(dir) from \(from)")
        return true
    }

    /// 视觉行盒（TextKit 2 行片段量测，坐标统一到
    /// 窗口系与 caretRect 同口径）：片段帧 + 行
    /// typographicBounds + 容器内距。可见性内部
    /// 级（跨文件共用，见 tvForBlock 注）。
    struct LineBox {
        var range: NSRange
        var rect: CGRect
    }

    func lineBoxes(_ tv: EditorTextView)
        -> [LineBox] {
        guard let lm = tv.textLayoutManager else { return [] }
        lm.ensureLayout(for: lm.documentRange)
        var out: [LineBox] = []
        let docStart = lm.documentRange.location
        lm.enumerateTextLayoutFragments(
            from: docStart, options: [.ensuresLayout]
        ) { frag in
            let fragStart = lm.offset(
                from: docStart, to: frag.rangeInElement.location)
            for line in frag.textLineFragments {
                var r = line.typographicBounds
                r.origin.x += frag.layoutFragmentFrame.origin.x
                    + tv.textContainerInset.left
                r.origin.y += frag.layoutFragmentFrame.origin.y
                    + tv.textContainerInset.top
                let win = tv.convert(r, to: nil)
                out.append(LineBox(
                    range: NSRange(
                        location: fragStart
                            + line.characterRange.location,
                        length: line.characterRange.length),
                    rect: win))
            }
            return true
        }
        return out
    }

    /// 行内目标列 hit-test（Web caretRangeFromPoint
    /// 的原生等价）：逐偏移取 caretRect 窗口 X、取
    /// 最近者；X 超行尾钳到行末偏移。
    func hitOffset(tv: EditorTextView, line: LineBox,
                   xWindow: CGFloat) -> Int {
        let len = (tv.text as NSString).length
        let start = line.range.location
        let end = min(line.range.location
            + line.range.length, len)
        guard end > start else { return start }
        var best = start
        var bestD = CGFloat.greatestFiniteMagnitude
        for off in start...end {
            guard let pos = tv.position(
                from: tv.beginningOfDocument, offset: off)
            else { continue }
            let x = tv.convert(tv.caretRect(for: pos),
                               to: nil).minX
            let d = abs(x - xWindow)
            if d < bestD {
                bestD = d
                best = off
            }
        }
        return best
    }

    /// 文本变化时跟随（Web 桥 processInput 口径）：光标
    /// 前最后一个「/」起、无空白至光标为 token（块内任意
    /// 位置可触发，含列表项）；URL 形 token 抑制；查询
    /// ≤30 字。token 区间与选区以字符偏移记下，执行时
    /// 按偏移剥离/包裹（审计 C S-1/S-3）。
    func updateSlash(for block: BlockState,
                     selUTF16: NSRange,
                     caretX: CGFloat? = nil,
                     caretLineTop: CGFloat? = nil,
                     caretLineBottom: CGFloat? = nil) {
        // 触发面守卫集（M-01，Web 口径对齐）：Web
        // 于 heading/quote 内不弹（原版 use-slash +
        // blockquote 守卫，audit2 §3.2）；此前仅排
        // codeBlock/callout，heading/quote 仍可弹。
        // 对齐后可弹集 = paragraph / todo / list-item。
        let eligible = (block.isText
            || block.type == "list-item")
            && block.type != "codeBlock"
            && block.type != "callout"
            && block.type != "heading"
            && block.type != "quote"
        guard eligible else {
            if slashBlockId == block.id { slashBlockId = nil }
            return
        }
        let ns = block.text as NSString
        let start16 = min(selUTF16.location, ns.length)
        let end16 = min(selUTF16.location
            + selUTF16.length, ns.length)
        let selStart = ns.substring(to: start16).count
        let caret = ns.substring(to: end16).count
        let selLen = caret - selStart
        let chars = Array(block.text)
        var tokenStart: Int? = nil
        var i = caret
        while i > 0 {
            let c = chars[i - 1]
            if c == " " || c == "\n" || c == "\t" || c == "　" {
                break
            }
            if c == "/" { tokenStart = i - 1; break }
            i -= 1
        }
        func close() {
            if slashBlockId == block.id {
                slashBlockId = nil
            }
        }
        guard let ts = tokenStart else { close(); return }
        // URL 抑制（B-04/m-03 根治，Web editor.js
        // processInput 逐字移植）：含本斜杠的非空白
        // token（自斜杠向前至空白为止、含斜杠本身）
        // 剥前导括号引号后，大小写不敏感地以
        // http://、https:// 或 www. 开头者抑制——该
        // 斜杠是手打 URL 的一部分、非命令触发。旧
        // 口径（前字为 : 或 / 抑制 + 所在词词首判、
        // 大小写敏感、无剥除）在 HTTP://、(www. 等
        // 形态与 Web 分叉，已废。
        var tokStart = ts
        while tokStart > 0
            && !chars[tokStart - 1].isWhitespace {
            tokStart -= 1
        }
        var tok = String(chars[tokStart...ts])
        let leadChars: Set<Character> = [
            "(", "[", "{", "<", "\"", "'", "‘",
        ]
        while let f = tok.first, leadChars.contains(f) {
            tok.removeFirst()
        }
        let tokLow = tok.lowercased()
        if tokLow.hasPrefix("http://")
            || tokLow.hasPrefix("https://")
            || tokLow.hasPrefix("www.") {
            close()
            return
        }
        let query = String(chars[(ts + 1)..<caret])
        guard query.count <= 30 else { close(); return }
        if let caretX { slashAnchorX = caretX }
        if let caretLineTop, let caretLineBottom {
            // 纵向行锚与触发块绑定（B-03）：面板只
            // 对绑定块用行锚，异块/缺失走块底回退。
            slashAnchorTopY = caretLineTop
            slashAnchorBottomY = caretLineBottom
            slashAnchorBlockId = block.id
        }
        if slashBlockId != block.id || slashQuery != query {
            // 新开面板/查询变更：选中归零（首行）。
            slashSel = 0
        }
        if slashBlockId != block.id {
            // 面板新开打点（结果侧量测）：锚点 X 在位
            // 与否据此判读 F18 链路。
            DiagLog.shared.log(.info,
                "SLASH open id=\(block.id) "
                + "anchorX=\(Int(slashAnchorX))")
        }
        slashBlockId = block.id
        slashQuery = query
        slashTokenStart = ts
        slashTokenLen = caret - ts
        slashSelStart = selStart
        slashSelLen = selLen
    }

    // token 区间与触发选区（字符偏移，与 runs 同口径）。
    private var slashTokenStart = 0
    private var slashTokenLen = 0
    private var slashSelStart = 0
    private var slashSelLen = 0
    private var linkSelStart = 0
    private var linkSelLen = 0
    private var linkTokenStart = 0
    // F-13 延迟剥离：打开表单时 token 未剥，本
    // 字段记其长，提交（applyLink）时据此剥除。
    private var linkTokenLen = 0
    /// 音乐输入胶囊的聚焦请求（斜杠 musicCard 落点）。
    @Published var focusMusicId: String?

    /// runs 按字符区间删除（token 剥离），同步 text。
    private func removeRunRange(_ b: BlockState, start: Int,
                                len: Int) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let rEnd = pos + rl
            if rEnd <= start || pos >= start + len {
                out.append(r)
            } else {
                let cutL = max(0, start - pos)
                let cutR = min(rl, start + len - pos)
                let kept = String(t.prefix(cutL))
                    + String(t.dropFirst(cutR))
                if !kept.isEmpty {
                    var nr = r
                    nr["text"] = kept
                    out.append(nr)
                }
            }
            pos = rEnd
        }
        b.runs = out
        var cs = Array(b.text)
        let lo = max(0, min(start, cs.count))
        let hi = max(lo, min(start + len, cs.count))
        cs.removeSubrange(lo..<hi)
        b.text = String(cs)
        b.nodeVersion += 1
    }

    /// runs 区间打标记（必要时在边界切分 run）。
    private func markRunRange(_ b: BlockState, start: Int,
                              len: Int, key: String,
                              value: Any = true) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let segS = max(pos, start)
            let segE = min(pos + rl, start + len)
            if segS >= segE {
                out.append(r)
                pos += rl
                continue
            }
            let l = segS - pos
            let rr = segE - pos
            if l > 0 {
                var a = r
                a["text"] = String(t.prefix(l))
                out.append(a)
            }
            var mid = r
            mid["text"] = String(t.dropFirst(l)
                .prefix(rr - l))
            mid[key] = value
            out.append(mid)
            if rr < rl {
                var c = r
                c["text"] = String(t.dropFirst(rr))
                out.append(c)
            }
            pos += rl
        }
        b.runs = out
        b.nodeVersion += 1
    }

    /// runs 指定字符偏移插入一个 run，同步 text。
    private func insertRun(_ b: BlockState, at: Int,
                           run: [String: Any]) {
        let insText = run["text"] as? String ?? ""
        var out: [[String: Any]] = []
        var pos = 0
        var done = false
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            if !done && at >= pos && at <= pos + rl {
                let l = at - pos
                if l > 0 {
                    var a = r
                    a["text"] = String(t.prefix(l))
                    out.append(a)
                }
                out.append(run)
                if l < rl {
                    var c = r
                    c["text"] = String(t.dropFirst(l))
                    out.append(c)
                }
                done = true
            } else {
                out.append(r)
            }
            pos += rl
        }
        if !done { out.append(run) }
        b.runs = out
        var cs = Array(b.text)
        cs.insert(contentsOf: Array(insText),
                  at: max(0, min(at, cs.count)))
        b.text = String(cs)
        b.nodeVersion += 1
    }

    /// token 剥离后的选区修正（Web applyInline 偏移
    /// 口径）。参数化（F-13）：即时剥离（applyInline-
    /// Slash 传 slash* 快照）与提交延迟剥离（apply-
    /// Link 传 link* 快照）共用同一换算，两路落点同。
    private func adjustedSel(_ s0: Int, _ l0: Int,
                             tokenStart ts: Int,
                             tokenLen tl: Int) -> (Int, Int) {
        var s = s0
        var l = l0
        let te = ts + tl
        if s >= te {
            s -= tl
        } else if s + l > ts {
            let overlap = min(s + l, te) - max(s, ts)
            l = max(0, l - overlap)
            if s > ts { s = ts }
        }
        return (s, l)
    }

    /// 选区首尾空白外置（Web 口径）：全空白选区不收缩。
    private func trimmedSel(_ b: BlockState, _ s: Int,
                            _ l: Int) -> (Int, Int) {
        let cs = Array(b.text)
        guard l > 0, s >= 0, s + l <= cs.count
        else { return (s, l) }
        var lead = 0
        while lead < l && cs[s + lead].isWhitespace {
            lead += 1
        }
        var trail = 0
        while trail < l - lead
            && cs[s + l - 1 - trail].isWhitespace {
            trail += 1
        }
        if lead + trail >= l { return (s, l) }
        return (s + lead, l - lead - trail)
    }

    private func trailingParagraph(after b: BlockState)
        -> BlockState {
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let i = blocks.firstIndex(where: { $0 === b }) {
            blocks.insert(p, at: i + 1)
        } else {
            blocks.append(p)
        }
        return p
    }

    /// runs 按行切分（行内标记随行保留）：以 run
    /// 文本内的 \n 为界、标记键随片段复制；行集
    /// 尾随空行按 Rust lines() 口径摘一（全文以
    /// \n 结尾时末行空段不计）。
    private func runsSplitByLine(_ runs: [[String: Any]])
        -> [[[String: Any]]] {
        var lines: [[[String: Any]]] = [[]]
        var fullText = ""
        for r in runs {
            let t = r["text"] as? String ?? ""
            fullText += t
            if t.isEmpty { continue }
            let parts = t.components(separatedBy: "\n")
            for (k, p) in parts.enumerated() {
                if k > 0 { lines.append([]) }
                if !p.isEmpty {
                    var nr = r
                    nr["text"] = p
                    lines[lines.count - 1].append(nr)
                }
            }
        }
        if fullText.hasSuffix("\n"), lines.count > 1,
           lines[lines.count - 1].isEmpty {
            lines.removeLast()
        }
        return lines
    }

    /// MD 源段落的纯内容行（Web strip_md_prefixes
    /// 的真块型等价，M-05）：经 md_parse_json 同
    /// 一解析器（与 Web strip 所用 classify 同源
    /// core）取载荷——Code 取 code 逐行、List 取
    /// 各项 segs、Callout/Quote 取各段 segs、
    /// Heading 取标题 segs；行内标记经 MdRender
    /// .runs 保真为真 runs（F-07 口径：原生保
    /// runs 优于 Web 的源段落形态）。Rich/Table/
    /// Divider 三类 Web strip 为恒等、非 MD 段落
    /// 同——一律返回 nil 走 runs 原路（恒等价）；
    /// 解析形态与分类不符、子块无 segs 时亦回
    /// nil 兜底（保内容优先于剥前缀）。解析直调
    /// FFI 不走 mdKind/mdBlocks 缓存对：该缓存在
    /// 文本变更时只清 blocks 不复位 done 标记，
    /// 转换路径若经它取树可能读到陈旧空树致剥
    /// 前缀静默失效（隐患定性见 E3 报告，归预览
    /// 领地另行处置）。
    private func stripMdLineRuns(_ b: BlockState)
        -> [[[String: Any]]]? {
        guard b.type == "paragraph" else { return nil }
        let kind = mdKind(for: b)
        guard ["Code", "List", "Callout", "Quote",
               "Heading"].contains(kind) else {
            return nil
        }
        let json = mdParseJson(text: b.text)
        let parsed = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        guard let first = parsed.first,
              let d = first as? [String: Any],
              let k = d.keys.first, k == kind,
              let v = d[k] as? [String: Any]
        else { return nil }
        func plainLines(_ s: String) -> [[[String: Any]]] {
            var ls = s.components(separatedBy: "\n")
                .map { $0.isEmpty
                    ? [[String: Any]]()
                    : [["text": $0]] }
            if s.hasSuffix("\n"), ls.count > 1 {
                ls.removeLast()
            }
            return ls
        }
        switch kind {
        case "Code":
            return plainLines(v["code"] as? String ?? "")
        case "List":
            return (v["items"] as? [Any] ?? []).map {
                MdRender.runs(
                    ($0 as? [String: Any])?["segs"]
                        as? [Any] ?? [])
            }
        case "Callout", "Quote":
            var out: [[[String: Any]]] = []
            for sub in v["blocks"] as? [Any] ?? [] {
                guard let sd = sub as? [String: Any],
                      let sk = sd.keys.first,
                      let sv = sd[sk] as? [String: Any],
                      let segs = sv["segs"] as? [Any]
                else { return nil }
                out.append(MdRender.runs(segs))
            }
            return out
        case "Heading":
            return [MdRender.runs(
                v["segs"] as? [Any] ?? [])]
        default:
            return nil
        }
    }

    /// 转列表的行集（F-06/M-05）：MD 源段落先剥
    /// 前缀取纯内容行，其余按 runs 内换行逐行切分。
    private func listLineRuns(_ b: BlockState)
        -> [[[String: Any]]] {
        if let stripped = stripMdLineRuns(b) {
            return stripped
        }
        return runsSplitByLine(b.runs)
    }

    /// 行 runs 以 \n 连接成单块 runs（转提示取纯
    /// 内容后重组正文用）。
    private func joinedLineRuns(
        _ lines: [[[String: Any]]]) -> [[String: Any]] {
        var out: [[String: Any]] = []
        for (i, lr) in lines.enumerated() {
            if i > 0 { out.append(["text": "\n"]) }
            out += lr
        }
        return out
    }

    /// 列表项升格：把列表项提出为独立段落（原列表按
    /// 前/后项拆成两段，尾段有序编号续接），返回升格
    /// 后的段落状态，供块型命令按顶层口径继续转换。
    private func promoteListItem(list: BlockState,
                                 item: BlockState)
        -> BlockState {
        guard let li = blocks.firstIndex(
                where: { $0 === list }),
              let ii = list.itemStates.firstIndex(
                where: { $0 === item })
        else { return item }
        let before = Array(list.itemStates[..<ii])
        let after = Array(list.itemStates[(ii + 1)...])
        let promoted = BlockState(node: [
            "id": item.id,
            "type": "paragraph",
            "children": BlockState.childrenFrom(
                runs: item.runs),
        ])
        promoted.runs = item.runs
        promoted.text = item.text
        blocks.remove(at: li)
        var insertAt = li
        if !before.isEmpty {
            list.itemStates = before
            list.nodeVersion += 1
            blocks.insert(list, at: insertAt)
            insertAt += 1
        }
        blocks.insert(promoted, at: insertAt)
        insertAt += 1
        if !after.isEmpty {
            var n = list.node
            n["id"] = "b-" + UUID().uuidString
                .prefix(8).lowercased()
            n["children"] = [[String: Any]]()
            if list.type == "numbered-list" {
                var attrs = n["attrs"] as? [String: Any]
                    ?? [:]
                let start0 = attrs["start"] as? Int ?? 1
                attrs["start"] = start0 + before.count + 1
                n["attrs"] = attrs
            }
            let tail = BlockState(node: n)
            tail.itemStates = after
            blocks.insert(tail, at: insertAt)
        }
        return promoted
    }

    /// 行内斜杠命令（Web applyInline 口径）：剥 token 后
    /// 按修正选区包裹；无选区插入占位「文字」并打标，
    /// 光标落其后。link 转链接表单（提交时按选区挂链
    /// 或插入字面链接）。
    private func applyInlineSlash(_ act: String,
                                  on b: BlockState) {
        if act == "link" {
            // F-13 延迟剥离（根治取消丢字）：打开表
            // 单只记账——token 不剥、选区记剥前原坐
            // 标；提交（applyLink）时才剥除并以同一
            // 换算映射选区。取消/Esc 只清会话字段，
            // 原文一字不动（Web openSlashLink 保留
            // 会话、submit 才剥 token 同口径）。
            linkSelStart = slashSelStart
            linkSelLen = slashSelLen
            linkTokenStart = slashTokenStart
            linkTokenLen = slashTokenLen
            linkFormBlockId = b.id
            return
        }
        removeRunRange(b, start: slashTokenStart,
                       len: slashTokenLen)
        var (s, l) = adjustedSel(slashSelStart,
                                 slashSelLen,
                                 tokenStart: slashTokenStart,
                                 tokenLen: slashTokenLen)
        (s, l) = trimmedSel(b, s, l)
        if l > 0 {
            if act == "highlight" {
                insertRun(b, at: s + l, run: ["text": "=="])
                insertRun(b, at: s, run: ["text": "=="])
                pendingCaretOffset = s + l + 2
            } else if act == "mathInline" {
                // 行内公式（原生增强，原版无）：与高亮
                // 同族——$ 是字面文本（编辑态保留字面、
                // 预览经 core has_math_syntax/split_math
                // 切分），不入 runs 标记模型。
                insertRun(b, at: s + l, run: ["text": "$"])
                insertRun(b, at: s, run: ["text": "$"])
                pendingCaretOffset = s + l + 1
            } else {
                markRunRange(b, start: s, len: l, key: act)
                pendingCaretOffset = s + l
            }
        } else {
            let at = slashTokenStart
            if act == "highlight" {
                insertRun(b, at: at, run: ["text": "==文字=="])
                pendingCaretOffset = at + 6
            } else if act == "mathInline" {
                // 无选区口径与高亮一致：字面标记 + 占
                // 位「文字」、光标落其后（既有无选区口
                // 径无「空标记光标居中」先例）。
                insertRun(b, at: at, run: ["text": "$文字$"])
                pendingCaretOffset = at + 4
            } else {
                insertRun(b, at: at,
                          run: ["text": "文字", act: true])
                pendingCaretOffset = at + 2
            }
        }
        focusBlockId = b.id
        focusCaretEnd = false
    }

    /// 斜杠命令执行（Web 分流口径）：行内命令就地标记；
    /// 图片/画廊落占位块 + 尾随空段；其余转块型。触发
    /// 块可在顶层或列表项内（块型命令先升格）。
    func applySlash(_ act: String) {
        guard let bid = slashBlockId else { return }
        var found: BlockState?
        var parentList: BlockState?
        if let b = blocks.first(where: { $0.id == bid }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == bid }) {
                    found = it
                    parentList = l
                    break
                }
            }
        }
        guard let target = found
        else {
            DiagLog.shared.log(.warn,
                "EDIT slash target missing "
                + "\(slashBlockId ?? "?")")
            slashBlockId = nil
            return
        }
        // link 例外：表单在斜杠面板内原地替换列表，
        // 会话保留到表单收口；最近使用也改到提交成功
        // 时记录（Web 口径）。F-13：开表单不压历史、
        // 不落盘——历史在提交时由 applyLink 压栈，
        // 取消路径零副作用（原文不丢字、无幽灵撤销
        // 步）。
        if act != "link" {
            slashBlockId = nil
            SlashCmds.recordRecent(act)
            pushHistory()
        }
        let inlineActs: Set<String> = [
            "bold", "italic", "code", "strikethrough",
            "highlight", "link", "mathInline",
        ]
        if inlineActs.contains(act) {
            applyInlineSlash(act, on: target)
            if act != "link" { scheduleSave() }
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        removeRunRange(target, start: slashTokenStart,
                       len: slashTokenLen)
        // 列表项 × 列表命令 = 整表换型（F-04，Web
        // op_convert Item 臂）：只改父表 type 并清
        // start，项集/序/runs 全保留，不升格拆表；
        // 落点回触发项 token 起点（Web D-11 同位）。
        if let list = parentList,
           act == "bulletList" || act == "numberList" {
            var n = list.node
            n["type"] = act == "bulletList"
                ? "bulleted-list" : "numbered-list"
            if var attrs = n["attrs"] as? [String: Any] {
                attrs.removeValue(forKey: "start")
                n["attrs"] = attrs.isEmpty ? nil : attrs
            }
            list.node = n
            list.nodeVersion += 1
            focusBlockId = target.id
            focusCaretEnd = false
            pendingCaretOffset = min(slashTokenStart,
                                     target.text.count)
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        var b = target
        if let list = parentList {
            b = promoteListItem(list: list, item: target)
        }
        func convert(_ type: String,
                     level: Int? = nil) {
            // children 以当前 runs 重组（token 已剥
            // 离），类型字段走转换单点（清旧设新，
            // E3）；calloutType 不在此写——重转保
            // 留变体、新转入缺省 note（M-04）。
            var n = b.node
            n["children"] = BlockState.childrenFrom(
                runs: b.runs)
            b.node = n
            convertNodeType(b, type: type,
                            level: level ?? 2)
            b.text = b.runs.compactMap {
                $0["text"] as? String
            }.joined()
            b.nodeVersion += 1
        }
        switch act {
        case "heading1": convert("heading", level: 1)
        case "heading2": convert("heading", level: 2)
        case "heading3": convert("heading", level: 3)
        case "paragraph": convert("paragraph")
        case "quote": convert("quote")
        case "todo":
            convert("todo")
            // 尾随空段（M-03）：顶层路径补（Web
            // op_convert Top 臂口径）；列表项升格
            // 路 Web Item 臂不补、同口径不补。
            if parentList == nil {
                ensureTrailingEmptyPara(after: b)
            }
        case "codeBlock": convert("codeBlock")
        case "mathBlock":
            // 公式块（原生增强，原版无）：$$ 围栏包
            // 裹既有正文后走段落转换落盘（MD 公式无
            // 独立块型，段落即其落盘形态）；失焦预览
            // 经 core 切分，独占段成块级公式（md.rs
            // 独占段 Math 分支）。B-01 根治：旧整体
            // 替换 runs 静默弃正文，与其余 23 项转换
            // 保内容通例分叉；改以围栏两行夹住原
            // runs（行内标记随行保留），正文为空时
            // 产出与旧围栏三行逐字同。光标落中行行
            // 首（偏移 3），尾段统一落点不覆盖（已
            // 入下方排除名单）。
            if b.text.isEmpty {
                b.runs = [["text": "$$\n\n$$"]]
            } else {
                b.runs = [["text": "$$\n"]] + b.runs
                    + [["text": "\n$$"]]
            }
            convert("paragraph")
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = 3
        case "callout":
            // M-05：顶层 MD 源段落先剥前缀取纯内
            // 容再转（Web strip 后入 Callout 臂）；
            // 列表项升格路 Web Item 臂不剥、同口
            // 径不剥。转代码块例外不剥——真块型
            // 口径下正文原样入 codeBlock（F-07 定
            // 案：保 runs），与 Web 围栏臂保留原文
            // 同果（D-13）。
            if parentList == nil,
               let lines = stripMdLineRuns(b) {
                b.runs = joinedLineRuns(lines)
            }
            convert("callout")
            // 尾随空段：顶层路径补（Web op_convert
            // 顶层臂 callout 与 todo 同臂，斜杠审计
            // S7）；列表项升格路 Web Item 臂不补、
            // 同口径不补。
            if parentList == nil {
                ensureTrailingEmptyPara(after: b)
            }
        case "divider":
            b.node = ["id": b.id, "type": "divider"]
            b.nodeVersion += 1
            let p = trailingParagraph(after: b)
            focusBlockId = p.id
            focusCaretEnd = false
        case "bulletList", "numberList":
            // 逐行拆项（F-06）：多行文本按行成项
            // （MD 源段落先剥前缀，M-05；行集口径
            // 见 listLineRuns）。本 case 只达顶层源
            // （列表项 × 列表命令已在上方整表换型
            // 早路返回）。
            let lineRuns = listLineRuns(b)
            var items: [BlockState] = []
            for lr in lineRuns {
                let item = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "list-item",
                    "children": BlockState.childrenFrom(
                        runs: lr),
                ])
                item.runs = lr
                item.text = lr.compactMap {
                    $0["text"] as? String
                }.joined()
                items.append(item)
            }
            if items.isEmpty {
                let item = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "list-item",
                    "children": [[String: Any]](),
                ])
                items.append(item)
            }
            b.node = [
                "id": b.id,
                "type": act == "bulletList"
                    ? "bulleted-list" : "numbered-list",
                "children": [],
            ]
            b.itemStates = items
            b.nodeVersion += 1
            // 落点回 token 所在行/行内偏移（token 已
            // 剥离，按剥离后文本计行）；单行时与旧口
            // 径同值。
            let pre = String(b.text.prefix(
                min(slashTokenStart, b.text.count)))
            let caretLine = pre.filter { $0 == "\n" }.count
            let lineOff = pre.split(
                separator: "\n",
                omittingEmptySubsequences: false)
                .last?.count ?? 0
            let ci = items[min(caretLine, items.count - 1)]
            focusBlockId = ci.id
            focusCaretEnd = false
            pendingCaretOffset = min(lineOff, ci.text.count)
        case "image", "gallery":
            if act == "image" {
                b.node = ["id": b.id, "type": "image",
                          "attrs": [String: Any]()]
            } else {
                b.node = ["id": b.id, "type": "gallery",
                          "attrs": ["items":
                            [[String: Any]]()] as [String: Any]]
            }
            b.nodeVersion += 1
            // 尾随已有空段则直接落焦，不重复插（Web
            // next-empty 口径）。
            if let i = blocks.firstIndex(
                where: { $0 === b }),
               i + 1 < blocks.count,
               blocks[i + 1].type == "paragraph",
               blocks[i + 1].text.isEmpty {
                focusBlockId = blocks[i + 1].id
            } else {
                let p = trailingParagraph(after: b)
                focusBlockId = p.id
            }
            focusCaretEnd = false
        case "imgTextCard", "imageTextRow":
            // 占位文案落数据（原版口径），尾随空段承接
            // 焦点（原子卡本身无文本面可落）。
            let ph = act == "imgTextCard"
                ? "点击输入文字" : "点击输入说明文字"
            b.node = ["id": b.id, "type": act, "text": ph]
            b.text = ph
            b.nodeVersion += 1
            let p = trailingParagraph(after: b)
            focusBlockId = p.id
            focusCaretEnd = false
        case "musicCard":
            b.node = ["id": b.id, "type": "musicCard",
                      "status": "input", "url": ""]
            b.nodeVersion += 1
            _ = trailingParagraph(after: b)
            // 焦点落输入胶囊本身（Web 口径）。
            focusMusicId = b.id
        default:
            break
        }
        if act != "divider" && act != "image"
            && act != "gallery" && act != "musicCard"
            && act != "bulletList" && act != "numberList"
            && act != "imgTextCard" && act != "imageTextRow"
            && act != "mathBlock" {
            // 转块型后光标落 token 起点（Web pos 口径）。
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = min(slashTokenStart,
                                     b.text.count)
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT slash \(act) \(b.id)")
    }

    /// 链接表单提交（Web applyLink 口径）：有选区按区
    /// 间挂链；无选区在 token 处插入字面 [链接文字](url)
    /// （URL 括号先转义）。
    @discardableResult
    func applyLink(url: String) -> Bool {
        guard let bid = linkFormBlockId else { return false }
        var found: BlockState?
        if let b = blocks.first(where: { $0.id == bid }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == bid }) {
                    found = it
                    break
                }
            }
        }
        guard let b = found
        else { linkFormBlockId = nil; return false }
        let trimmed = url.trimmingCharacters(
            in: .whitespaces)
        // 校验面（SL-16 随 B-04 批对齐）：Web
        // submit_slash_link 以 URL 解析 + 协议白
        // 名单（http:/https:）判；旧原生仅前缀判，
        // 「http://」空串、内含空白等不可解析形也
        // 放行（判定面更宽）。改解析口径：可解析、
        // scheme 为 http/https、host 非空才过。
        guard let parsed = URL(string: trimmed),
              let scheme = parsed.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = parsed.host, !host.isEmpty
        else { return false }
        linkFormBlockId = nil
        slashBlockId = nil
        SlashCmds.recordRecent("link")
        pushHistory()
        // F-13 提交时剥 token：打开时只记账未剥，
        // 此刻剥除，再以打开同式换算（adjustedSel
        // + trimmedSel，序列与旧即时剥离逐字同）把
        // 快照选区映射到剥后坐标。无选区插入点
        // linkTokenStart 在剥后坐标系同位，不变。
        // 校验不过的提交在上方已 return，token 与
        // 正文俱在、不丢字。
        removeRunRange(b, start: linkTokenStart,
                       len: linkTokenLen)
        var (ls, ll) = adjustedSel(linkSelStart,
                                   linkSelLen,
                                   tokenStart: linkTokenStart,
                                   tokenLen: linkTokenLen)
        (ls, ll) = trimmedSel(b, ls, ll)
        linkSelStart = ls
        linkSelLen = ll
        if linkSelLen > 0 {
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "_link",
                         value: trimmed)
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "underline")
            pendingCaretOffset = linkSelStart + linkSelLen
        } else {
            let esc = trimmed
                .replacingOccurrences(of: "(", with: "%28")
                .replacingOccurrences(of: ")", with: "%29")
            let literal = "[链接文字](\(esc))"
            insertRun(b, at: linkTokenStart,
                      run: ["text": literal])
            pendingCaretOffset = linkTokenStart
                + literal.count
        }
        focusBlockId = b.id
        focusCaretEnd = false
        scheduleSave()
        return true
    }

    /// 标题/Callout 回车（Web 口径）：不拆文本，整段保
    /// 留、其后插空段落并落焦。
    func headingEnter(_ block: BlockState) {
        pushHistory()
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            blocks.insert(p, at: i + 1)
        } else {
            blocks.append(p)
        }
        focusBlockId = p.id
        focusCaretEnd = false
        scheduleSave()
    }

    // ── 卡片解析链（E19，Web cards.rs 口径） ──────
    /// 从任意文本提第一个 http(s) URL；无 scheme 时整段
    /// 须是裸域名形态才补 https://（逐项移植 Web
    /// extract_card_url 的字符集与校验口径）。
    static func extractCardURL(_ candidate: String)
        -> String? {
        let lower = candidate.lowercased()
        if let r = lower.range(of: "http://")
            ?? lower.range(of: "https://") {
            var idx = r.lowerBound
            var end = candidate.endIndex
            let extra = Set<Character>("-@:%._+~#=?&/()")
            while idx < candidate.endIndex {
                let ch = candidate[idx]
                let scalar = ch.unicodeScalars.first?.value
                    ?? 0
                let ok = ch.isLetter || ch.isNumber
                    || extra.contains(ch)
                    || (0x4e00...0x9fa5).contains(scalar)
                if !ok { end = idx; break }
                idx = candidate.index(after: idx)
                end = idx
            }
            let url = String(candidate[r.lowerBound..<end])
            return URL(string: url) != nil ? url : nil
        }
        let t = candidate.trimmingCharacters(
            in: .whitespaces)
        if t.isEmpty
            || t.contains(where: { $0.isWhitespace }) {
            return nil
        }
        let host = t.split(whereSeparator: {
            "/?#".contains($0)
        }).first.map(String.init) ?? t
        let parts = host.components(separatedBy: ".")
        guard parts.count >= 2,
              let tld = parts.last, tld.count >= 2,
              tld.allSatisfy({ $0.isLetter }),
              let name = parts.dropLast().last,
              !name.isEmpty,
              host.allSatisfy({ $0.isLetter || $0.isNumber
                  || $0 == "-" || $0 == "." }) else {
            return nil
        }
        let url = "https://" + t
        return URL(string: url) != nil ? url : nil
    }

    static let musicHosts = ["music.163.com", "163cn.tv",
        "y.qq.com", "i.y.qq.com", "open.spotify.com",
        "music.apple.com"]

    /// 链接元数据（Web fetchLinkMeta：GET Worker /meta）。
    func fetchLinkMeta(_ url: String) async
        -> [String: Any]? {
        let allowed = CharacterSet.alphanumerics.union(
            CharacterSet(charactersIn: "-._~"))
        let enc = url.addingPercentEncoding(
            withAllowedCharacters: allowed) ?? url
        guard let u = URL(string:
            "https://mynote.overtrees.workers.dev/meta"
            + "?url=\(enc)") else { return nil }
        var req = URLRequest(url: u)
        req.timeoutInterval = 10
        guard let (data, resp) = try? await
            URLSession.shared.data(for: req),
              let http = resp as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            return nil
        }
        return (try? JSONSerialization.jsonObject(
            with: data)) as? [String: Any]
    }

    /// 解析一张卡：拉 meta → title 非空 ready、否则
    /// error；竞态守卫 = 回写时 url 仍与发起时一致。
    func startResolveCard(_ block: BlockState) {
        guard let url = block.node["url"] as? String,
              !url.isEmpty else { return }
        Task { @MainActor in
            let meta = await self.fetchLinkMeta(url)
            guard (block.node["url"] as? String) == url
            else { return }
            var n = block.node
            if let meta,
               let t = meta["title"] as? String,
               !t.isEmpty {
                n["meta"] = meta
                n["status"] = "ready"
            } else {
                n["meta"] = NSNull()
                n["status"] = "error"
            }
            block.node = n
            block.nodeVersion += 1
            self.scheduleSave()
            DiagLog.shared.log(.info,
                "CARD resolve \(block.id) -> "
                + (n["status"] as? String ?? ""))
        }
    }

    /// 音乐输入胶囊提交（回车或粘出 URL 时）：提出 URL
    /// 才动作——节点转 loading 走公共解析；解析后光标
    /// 落卡下（下方非文本块则补空段）。
    func submitMusicInput(_ block: BlockState,
                          rawText: String) {
        guard block.type == "musicCard",
              (block.node["status"] as? String) == "input",
              let url = Self.extractCardURL(rawText)
        else { return }
        pushHistory()
        var n = block.node
        n["url"] = url
        n["meta"] = NSNull()
        n["status"] = "loading"
        block.node = n
        block.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "CARD music input resolve \(block.id) <- \(url)")
        startResolveCard(block)
        // 落点：卡下方现成文本块直接用，否则补空段。
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            if i + 1 < blocks.count,
               blocks[i + 1].isText {
                focusBlockId = blocks[i + 1].id
            } else {
                let p = trailingParagraph(after: block)
                focusBlockId = p.id
            }
            focusCaretEnd = false
        }
    }

    /// 粘贴成卡（Web op_paste_card 口径）：当前块留
    /// before 段，卡插其后（音乐域名 → musicCard、其余
    /// → link-card，status=loading 走公共解析），余文与
    /// after 段各成一段落，焦点按 Web 序落位。
    func pasteCard(block: BlockState, url: String,
                   remain: String,
                   beforeRuns: [[String: Any]],
                   afterRuns: [[String: Any]]) {
        guard let i = blocks.firstIndex(
            where: { $0 === block }) else { return }
        pushHistory()
        block.runs = beforeRuns
        block.text = beforeRuns.compactMap {
            $0["text"] as? String
        }.joined()
        block.nodeVersion += 1
        let isMusic = Self.musicHosts.contains {
            url.contains($0)
        }
        let card = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": isMusic ? "musicCard" : "link-card",
            "url": url, "status": "loading",
        ])
        var at = i + 1
        blocks.insert(card, at: at)
        at += 1
        var focus: (String, Bool)?  // (id, 落末尾?)
        let remainT = remain.trimmingCharacters(
            in: .whitespaces)
        if !remainT.isEmpty {
            let p = BlockState(node: [
                "id": "b-" + UUID().uuidString
                    .prefix(8).lowercased(),
                "type": "paragraph",
                "children": [["text": remainT]],
            ])
            p.runs = [["text": remainT]]
            p.text = remainT
            blocks.insert(p, at: at)
            at += 1
            focus = (p.id, true)
        }
        let afterText = afterRuns.compactMap {
            $0["text"] as? String
        }.joined()
        if !afterText.isEmpty {
            let p = BlockState(node: [
                "id": "b-" + UUID().uuidString
                    .prefix(8).lowercased(),
                "type": "paragraph",
                "children": BlockState.childrenFrom(
                    runs: afterRuns),
            ])
            p.runs = afterRuns
            p.text = afterText
            blocks.insert(p, at: at)
            at += 1
            if focus == nil { focus = (p.id, false) }
        }
        if focus == nil {
            let cardIdx = i + 1
            if cardIdx + 1 < blocks.count,
               blocks[cardIdx + 1].isText {
                focus = (blocks[cardIdx + 1].id, false)
            } else {
                let p = trailingParagraph(after: card)
                focus = (p.id, false)
            }
        }
        if let f = focus {
            focusBlockId = f.0
            focusCaretEnd = f.1
        }
        scheduleSave()
        startResolveCard(card)
    }

    /// 粘贴分流（Web paste 口径）：整段是裸 URL、或内嵌
    /// 媒体 URL 时成卡并消费粘贴；其余放行原生粘贴。
    /// before/after 由调用方按当前选区切好。
    func handlePaste(block: BlockState, text: String,
                     beforeRuns: [[String: Any]],
                     afterRuns: [[String: Any]]) -> Bool {
        // 块型守卫（M-02）：codeBlock 内粘贴恒留字
        // 面、不走成卡判定——Web 代码块全路（打字
        // 换行/多行粘贴/斜杠）皆字面口径，成卡会改
        // 写块 children 并在块后插卡、毁代码内容。
        // 返回 false 后上层走 super.paste 原生插入，
        // shouldChange 的 codeBlock 支放行块内换行。
        if block.type == "codeBlock" { return false }
        let trimmed = text.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return false }
        let mediaHosts = Self.musicHosts
            + ["b23.tv", "xiaohongshu.com", "xhslink.com"]
        // 整段裸 URL（无空白、scheme 开头、含域名点）。
        if !trimmed.contains(where: { $0.isWhitespace }),
           trimmed.hasPrefix("http://")
            || trimmed.hasPrefix("https://"),
           let url = Self.extractCardURL(trimmed),
           url == trimmed {
            pasteCard(block: block, url: url, remain: "",
                      beforeRuns: beforeRuns,
                      afterRuns: afterRuns)
            return true
        }
        // 内嵌媒体 URL：提 URL 成卡，余文成段。
        if let url = Self.extractCardURL(trimmed),
           mediaHosts.contains(where: {
               url.contains($0) }) {
            let remain = trimmed.replacingOccurrences(
                of: url, with: "")
            pasteCard(block: block, url: url,
                      remain: remain,
                      beforeRuns: beforeRuns,
                      afterRuns: afterRuns)
            return true
        }
        return false
    }

    /// 列表项段首退格（Web 口径）：空项删项；首项转段落
    /// 移到列表前；其余并入上一项、光标落接合处。
    func mergeListItemBackward(list: BlockState,
                               item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        let li = blocks.firstIndex(where: { $0 === list })
        if idx == 0, let li {
            // T-14/T-15：首项退格按 prev_sibling 分类
            // （Web op_merge 口径），不再一律提出成段。
            if item.text.isEmpty {
                // 空首项：删项、光标向前跳过原子块落
                // 最近文本块末尾；无目标且列表只剩此
                // 项时整表转空段；再无路则无动作。
                if let target = nearestTextBlock(before: li) {
                    pushHistory()
                    list.itemStates.remove(at: 0)
                    if list.itemStates.isEmpty {
                        blocks.remove(at: li)
                    } else {
                        // 首项摘除、存续首项原号不
                        // 变 → start +1（F-05）。
                        shiftListStart(list, by: 1)
                    }
                    focusBlockId = target.id
                    focusCaretEnd = true
                } else if list.itemStates.count == 1 {
                    pushHistory()
                    let p = BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "paragraph",
                        "children": [["text": ""]],
                    ])
                    blocks[li] = p
                    focusBlockId = p.id
                    focusCaretEnd = true
                    scheduleSave()
                    DiagLog.shared.log(.info,
                        "EDIT merge list-item \(item.id) "
                        + "case=whole-list")
                    return
                } else {
                    return
                }
            } else if li > 0, blocks[li - 1].isText,
                      !blocks[li - 1].isStructuralAtomic {
                // 非空首项 + 前为文本块：并入前块末
                // 尾，光标落接合处。结构守卫成员（代码
                // 块）除外——分类单点 isStructuralAtomic，
                // 落下方原子支只选中不并入。
                let prev = blocks[li - 1]
                pushHistory()
                let junction = prev.text.count
                prev.runs = prev.runs + item.runs
                prev.text = prev.text + item.text
                prev.nodeVersion += 1
                list.itemStates.remove(at: 0)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li)
                } else {
                    shiftListStart(list, by: 1)
                }
                focusBlockId = prev.id
                focusCaretEnd = false
                pendingCaretOffset = junction
            } else if li > 0,
                      blocks[li - 1].isStructuralAtomic,
                      !(blocks[li - 1].isList
                        && !blocks[li - 1].itemStates
                            .isEmpty) {
                // F-08：非空首项段首退格撞原子前驱
                // ——Web op_merge 对 Item(li,0) 经
                // classify_top 同归原子支：不删不
                // 提，只把原子块带入选中态（与顶层
                // mergeBlockBackward 原子支同口径；
                // 此前误记「无动作」、实为死键）。分
                // 类 2026-11-28 起经 isStructuralAtomic
                // 单点（原 !isText 直判与之等价域外，
                // 新增代码块同入此支）。
                selectedBlockId = blocks[li - 1].id
                DiagLog.shared.log(.info,
                    "EDIT merge backspace before atomic "
                    + "\(blocks[li - 1].id) selected "
                    + "(kept)")
                return
            } else {
                // 无前块：不删不提、无动作（Web 无
                // prev 同口径）。
                return
            }
            list.nodeVersion += 1
            scheduleSave()
            let mergeCase = item.text.isEmpty
                ? "first-empty" : "first-merge"
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) "
                + "case=\(mergeCase)")
            // 智能前缀尾扫（F-02，Web merge 消息尾）。
            applySmartPrefixIfNeeded()
            return
        }
        pushHistory()
        if item.text.isEmpty {
            list.itemStates.remove(at: idx)
            if list.itemStates.isEmpty {
                let p = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "paragraph",
                    "children": [["text": ""]],
                ])
                if let li = blocks.firstIndex(
                    where: { $0 === list }) {
                    blocks[li] = p
                }
                focusBlockId = p.id
                focusCaretEnd = true
            } else {
                let target = list.itemStates[
                    min(idx, list.itemStates.count - 1)]
                focusBlockId = target.id
                focusCaretEnd = true
            }
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) case=empty")
        } else if idx == 0 {
            // li 缺失的兜底旧路（理论不达）：提出成段。
            list.itemStates.remove(at: idx)
            let p = BlockState(node: [
                "id": item.id,
                "type": "paragraph",
                "children": [["text": item.text]],
            ])
            p.runs = item.runs
            p.text = item.text
            if let li = blocks.firstIndex(
                where: { $0 === list }) {
                blocks.insert(p, at: li)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li + 1)
                } else {
                    shiftListStart(list, by: 1)
                }
            }
            focusBlockId = p.id
            focusCaretEnd = true
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) "
                + "case=promote")
        } else {
            let prev = list.itemStates[idx - 1]
            let junction = prev.text.count
            prev.runs = prev.runs + item.runs
            prev.text = prev.text + item.text
            prev.nodeVersion += 1
            list.itemStates.remove(at: idx)
            focusBlockId = prev.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) case=merge")
        }
        list.nodeVersion += 1
        scheduleSave()
        // 智能前缀尾扫（F-02，Web merge 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// 列表项块末前向删除（B-05，mergeListItem-
    /// Backward 镜像）：非末项在表内处理（空项删
    /// 项落下一项块首、非空并入下一项）；末项按列
    /// 表的下一顶层块分类（文本并入项内、列表取
    /// 其首项、原子块选中、无后块无动作）；空末
    /// 项删项后向后跳过原子块落最近文本块块首，
    /// 无目标且表只剩此项时整表转空段。
    func mergeListItemForward(list: BlockState,
                              item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        let li = blocks.firstIndex(where: { $0 === list })
        if idx < list.itemStates.count - 1 {
            // 表内支（退格项内支镜像）。
            pushHistory()
            if item.text.isEmpty {
                list.itemStates.remove(at: idx)
                let target = list.itemStates[idx]
                focusBlockId = target.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                DiagLog.shared.log(.info,
                    "EDIT merge list-item fwd "
                    + "\(item.id) case=empty")
            } else {
                let next = list.itemStates[idx + 1]
                let junction = item.text.count
                item.runs = item.runs + next.runs
                item.text = item.text + next.text
                item.nodeVersion += 1
                list.itemStates.remove(at: idx + 1)
                focusBlockId = item.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge list-item fwd "
                    + "\(item.id) case=merge")
            }
            list.nodeVersion += 1
            scheduleSave()
            applySmartPrefixIfNeeded()
            return
        }
        // 末项支：须列表在顶层才有「下一块」可考；
        // 嵌套表末项无顶层后继、无动作（退格首项
        // li 缺失兜底同级口径）。
        guard let li else { return }
        if item.text.isEmpty {
            // 空末项（退格空首项镜像）：删项、向后
            // 跳过原子块落最近文本块块首；无目标且
            // 表只剩此项时整表转空段；再无路无动作。
            var diagCase: String?
            if let target = nearestTextBlock(
                after: li) {
                pushHistory()
                list.itemStates.remove(at: idx)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li)
                } else {
                    list.nodeVersion += 1
                }
                focusBlockId = target.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                diagCase = "last-empty"
            } else if list.itemStates.count == 1 {
                pushHistory()
                let p = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "paragraph",
                    "children": [["text": ""]],
                ])
                blocks[li] = p
                focusBlockId = p.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                diagCase = "whole-list"
            }
            guard let diagCase else { return }
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=\(diagCase)")
            applySmartPrefixIfNeeded()
            return
        }
        guard li < blocks.count - 1 else { return }
        let next = blocks[li + 1]
        if next.isText && !next.isStructuralAtomic {
            pushHistory()
            let junction = item.text.count
            item.runs = item.runs + next.runs
            item.text = item.text + next.text
            item.nodeVersion += 1
            blocks.remove(at: li + 1)
            focusBlockId = item.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=last-merge")
        } else if next.isList,
                  let first = next.itemStates.first {
            pushHistory()
            let junction = item.text.count
            item.runs = item.runs + first.runs
            item.text = item.text + first.text
            item.nodeVersion += 1
            next.itemStates.remove(at: 0)
            if next.itemStates.isEmpty {
                blocks.remove(at: li + 1)
            } else {
                shiftListStart(next, by: 1)
            }
            next.nodeVersion += 1
            focusBlockId = item.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=last-list")
        } else {
            // 原子后继（F-08 镜像）：只带入选中态。
            selectedBlockId = next.id
            DiagLog.shared.log(.info,
                "EDIT merge fwd before atomic "
                + "\(next.id) selected (kept)")
            return
        }
        list.nodeVersion += 1
        scheduleSave()
        applySmartPrefixIfNeeded()
    }

    /// 拖拽态单点复位（M-10）：手势取消与行卸载两
    /// 路共用——除跟手量外，拾起骑乘的卡片/块菜单
    /// 一并按 id 清除，防取消后孤儿菜单残留在已复
    /// 位行上（Web 菜单会话随手势终局消亡、无此残
    /// 留面）。原地松手（onDrop → commitDrag）不
    /// 经此路：菜单留待点选是定案设计。
    func clearDragState(for id: String) {
        if draggingId == id {
            draggingId = nil
            dragDy = 0
        }
        if cardMenuBlockId == id {
            cardMenuBlockId = nil
        }
        if blockMenuBlockId == id {
            blockMenuBlockId = nil
        }
    }

    /// 拖拽落点按各块实测高累加（Web 口径；固定步距对
    /// 高块必错位）。行间隙 6 与 BlockRow 排版一致。
    func commitDrag() {
        guard let id = draggingId,
              let from = blocks.firstIndex(where: { $0.id == id })
        else { draggingId = nil; dragDy = 0; return }
        let gap: CGFloat = 6
        var to = from
        if dragDy > 0 {
            var acc: CGFloat = 0
            var j = from
            while j + 1 < blocks.count {
                let h = (blocks[j + 1].height > 0
                    ? blocks[j + 1].height : 40) + gap
                if dragDy > acc + h / 2 {
                    acc += h
                    j += 1
                    to = j
                } else { break }
            }
        } else if dragDy < 0 {
            var acc: CGFloat = 0
            var j = from
            while j - 1 >= 0 {
                let h = (blocks[j - 1].height > 0
                    ? blocks[j - 1].height : 40) + gap
                if -dragDy > acc + h / 2 {
                    acc += h
                    j -= 1
                    to = j
                } else { break }
            }
        }
        // 双栏呈现时落点钳制在来源栏内（跨栏拖拽单列一
        // 步，未做）；单栏时不钳制。M-09：钳制只对
        // independent 成立——flow 分界是内容派生、无
        // 栏界可钳，旧与 independent 共用钳制令 flow
        // 拖拽被隐形栏界截断（Web move_block 无任何
        // 钳制）；与 dragShift 的栏界门同源同改。
        if columnsActive, twoPaneIndependent,
           blocks.count > 1 {
            let b = columnBoundaryIndex
            if from < b {
                to = min(to, b - 1)
            } else {
                to = max(to, b)
            }
        }
        // F-16 拖拽维护 layout 锚：重排前以现 layout
        // 记有效分界数（锚不存在则分界纯由内容决
        // 定、无锚可维护）；independent 锚在位时，
        // 重排后名单按新序以同一分界数切分重写、
        // mode 保留——否则窄屏休眠期跨锚拖拽令名
        // 单与新序脱钩、回宽屏时分界跳位（Web
        // move_block 拖拽维护同口径）。flow 不读不
        // 写 layout 分界，不在此列。
        let anchorMode = layout?["mode"] as? String
            ?? "independent"
        let anchorBoundary = layout.flatMap {
            Self.normalizeBoundary(blocks: blocks,
                                   layout: $0)
        }
        if to != from {
            pushHistory()
            let moved = blocks.remove(at: from)
            blocks.insert(moved, at: to)
            if anchorMode == "independent",
               let ab = anchorBoundary {
                let ids = blocks.map { $0.id }
                layout = ["version": 1,
                          "mode": anchorMode,
                          "left": Array(ids[..<ab]),
                          "right": Array(ids[ab...])]
                DiagLog.shared.log(.info,
                    "EDIT drag anchor maintained "
                    + "boundary=\(ab)")
            }
            scheduleSave()
        }
        draggingId = nil; dragDy = 0
    }

    // ── 单篇导出（Web 口径：MD/HTML/PDF 三路） ──
    private var pdfMaker: PdfMaker?

    private var exportBaseName: String {
        let t = title.trimmingCharacters(in: .whitespaces)
        let bad = CharacterSet(charactersIn: "/:\\?%*|\"<>")
        let cleaned = t.components(separatedBy: bad)
            .joined(separator: "_")
        return cleaned.isEmpty ? Lang.t("editor.untitled") : cleaned
    }

    func exportFile(format: String) -> URL? {
        let content = format == "md"
            ? ExportGen.markdown(title: title, blocks: blocks)
            : ExportGen.html(title: title, blocks: blocks)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "\(exportBaseName).\(format)")
        do {
            try content.write(to: url, atomically: true,
                              encoding: .utf8)
            DiagLog.shared.log(.info,
                "单篇导出 \(format) ok bytes="
                + "\(content.utf8.count) id=\(item.id)")
            return url
        } catch {
            DiagLog.shared.log(.error,
                "单篇导出 \(format) 失败: \(error)")
            return nil
        }
    }

    func exportPDF(completion: @escaping (URL?) -> Void) {
        let html = ExportGen.html(title: title, blocks: blocks)
        let maker = PdfMaker()
        pdfMaker = maker
        maker.make(html: html,
                   fileName: "\(exportBaseName).pdf") {
            [weak self] url in
            self?.pdfMaker = nil
            if url != nil {
                DiagLog.shared.log(.info,
                    "单篇导出 pdf ok id="
                    + "\(self?.item.id ?? "?")")
            } else {
                DiagLog.shared.log(.error,
                    "单篇导出 pdf 失败")
                ErrBadge.shared.addError(Lang.t("errbadge.pdf_failed"))
            }
            completion(url)
        }
    }
}

/// 块拖拽按压引擎（DragPressEngine / DragPressAnchor）
/// 已独立至 MomentDrag.swift（0.9.47 第二轮根治：滚动
/// 视图级单识别器全程所有，旧 DragPickupInstaller 整段
/// 删除、无兼容残留）。

// ── 首页派生（封面/摘要/相对时间/标签，口径同 Web list） ──
extension MemoItem {
    func coverFileId(names: [String: String],
                     types: [String: String])
        -> String? { cover(names: names, types: types).0 }
    func coverURL(names: [String: String],
                  types: [String: String])
        -> String? { cover(names: names, types: types).1 }
    /// 封面（fileId, url）一次探针取齐：卡片同帧
    /// 需要两者时走此口，避免 coverFileId/coverURL
    /// 各跑一趟全树递归探针。
    func coverPair(names: [String: String],
                   types: [String: String])
        -> (String?, String?) {
        cover(names: names, types: types)
    }

    /// 判图（Web att_file_is_image_raw 单一口径）：
    /// 清单 type 非空时以其为准（trim+小写后 image/
    /// 开头即图、非图直接否决，不再看名）；type 缺
    /// 失/空才回落按名判图。type 表经 FFI attach-
    /// mentTypesJson 拉取（J1 契约扩展后补齐，此前
    /// 只出名不出 type 的暂缺已销）。
    static func attIsImage(name: String,
                           type: String?) -> Bool {
        if let t = type?.trimmingCharacters(
            in: .whitespaces), !t.isEmpty {
            return t.lowercased().hasPrefix("image/")
        }
        return attNameIsImage(name)
    }

    /// 按名判图（Web att_file_is_image_raw 的名扩
    /// 展路径）：扩展名取最后一个点后段（无点取全
    /// 名），集合 = png/jpg/jpeg/gif/webp/bmp/
    /// svg/avif/heic/heif。
    static func attNameIsImage(_ name: String) -> Bool {
        let ext: String
        if let dot = name.lastIndex(of: ".") {
            ext = String(name[name.index(after: dot)...])
                .lowercased()
        } else {
            ext = name.lowercased()
        }
        return ["png", "jpg", "jpeg", "gif", "webp",
                "bmp", "svg", "avif", "heic", "heif"]
            .contains(ext)
    }

    /// 封面 URL 白名单（Web safe_image_url /
    /// core inline_html 同规则，AUD-A-01 对齐）：
    /// trim 后 http(s) 直过；data:image/(png|
    /// jpeg|gif|webp|bmp|avif);base64 且载荷非
    /// 空、全为 base64 字符集才过；其余（空串、
    /// file:、非法 data: 等）一律 nil——探针视
    /// 为无命中、继续下探下一候选，不截断。
    static func safeCoverURL(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let url = raw.trimmingCharacters(
            in: .whitespacesAndNewlines)
        let lower = url.lowercased()
        if lower.hasPrefix("http://")
            || lower.hasPrefix("https://") {
            return url
        }
        guard lower.hasPrefix("data:image/")
        else { return nil }
        let rest = lower.dropFirst("data:image/".count)
        guard let sep = rest.range(of: ";base64,")
        else { return nil }
        let ty = rest[..<sep.lowerBound]
        guard ["png", "jpeg", "gif", "webp", "bmp",
               "avif"].contains(ty) else { return nil }
        let b64 = rest[sep.upperBound...]
        guard !b64.isEmpty, b64.allSatisfy({
            $0.isASCII && ($0.isLetter || $0.isNumber
                || $0 == "+" || $0 == "/" || $0 == "=")
        }) else { return nil }
        return url
    }

    private func cover(names: [String: String],
                       types: [String: String])
        -> (String?, String?) {
        func probe(_ nodes: [[String: Any]])
            -> (String?, String?)? {
            for n in nodes {
                let ty = n["type"] as? String ?? ""
                let attrs = n["attrs"] as? [String: Any] ?? [:]
                // URL 口径与 Web cover_in_node 单
                // 口径对齐（AUD-A-01）：image 的
                // URL 过 safeCoverURL 白名单、不
                // 过视为无命中继续下探；imgText-
                // Card/imageTextRow 只取 fileId
                // （Web 无 URL 路，此前同支回退
                // 会派生 Web 不派生的封面）。
                switch ty {
                case "image":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty { return (f, nil) }
                    if let u = MemoItem.safeCoverURL(
                        (attrs["url"] as? String)
                            ?? (attrs["src"] as? String)) {
                        return (nil, u)
                    }
                case "imgTextCard", "imageTextRow":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty { return (f, nil) }
                case "gallery":
                    let items = attrs["items"]
                        as? [[String: Any]] ?? []
                    for it in items {
                        if let f = it["fileId"] as? String,
                           !f.isEmpty { return (f, nil) }
                        if let u = MemoItem.safeCoverURL(
                            it["url"] as? String) {
                            return (nil, u)
                        }
                    }
                case "attachment":
                    if let f = attrs["fileId"] as? String,
                       !f.isEmpty {
                        if attrs["image"] as? Bool ?? false {
                            return (f, nil)
                        }
                        // 清单判图（二轮小差 10）：
                        // 经「添加附件」选入的照片
                        // image 标志为假——名 = 清单
                        // 名优先、节点名兜底（Web
                        // cover_in_node 同序），判图
                        // 走 attIsImage（清单 MIME 优
                        // 先、名扩展兜底）才认封面。
                        let name = names[f]
                            ?? (attrs["name"] as? String)
                            ?? ""
                        if MemoItem.attIsImage(
                            name: name, type: types[f]) {
                            return (f, nil)
                        }
                    }
                default:
                    break
                }
                if let kids = n["children"] as? [[String: Any]],
                   let hit = probe(kids) {
                    return hit
                }
            }
            return nil
        }
        return probe(blocks.map { $0.node }) ?? (nil, nil)
    }

    func hasCover(names: [String: String],
                  types: [String: String]) -> Bool {
        let c = cover(names: names, types: types)
        return c.0 != nil || c.1 != nil
    }

    /// 归组日期：createdAt 优先（Web 口径），解析失败回退
    /// updatedAt——按更新时间归组会让老备忘一编辑就跳组。
    var bucketDate: Date {
        Clock.parseISO(createdAt) ?? updatedDate
    }

    /// 全部段落块各自的首个文本段（Web summarize 的
    /// 取材口径：遍历全部 paragraph、各取首个子节点
    /// 文本、trim 非空才计入）。此前只取首块——首段
    /// 为空/纯标签时摘要与标签整体丢失（线 3 审计）。
    var paraFirstTexts: [String] {
        var out: [String] = []
        for b in blocks where b.type == "paragraph" {
            let kids = b.node["children"] as? [[String: Any]]
                ?? []
            // 取材口径（Web summarize_uncached 逐
            // 字）：只看首个子节点的 text——缺失即
            // 空、该段不计；不向后找有 text 的子节
            // 点、不下钻 link 子节点（二轮小差 7
            // 取材细差，此前两点均与 Web 分叉）。
            let text = kids.first?["text"] as? String ?? ""
            let trimmed = text.trimmingCharacters(
                in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { out.append(trimmed) }
        }
        return out
    }

    var firstParaText: String {
        paraFirstTexts.first ?? ""
    }

    /// 字符级标签扫描（Web scan_tags）：任意位置的 #词，
    /// 标签字符 = 字母数字/_/-/CJK 等 alphanumerics。
    var tags: [String] {
        var out: [String] = []
        var cur = ""
        var inTag = false
        let allowed = CharacterSet.alphanumerics
            .union(CharacterSet(charactersIn: "_-"))
        for ch in paraFirstTexts.joined(separator: " ") {
            if ch == "#" {
                if inTag, !cur.isEmpty, !out.contains(cur) {
                    out.append(cur)
                }
                cur = ""
                inTag = true
            } else if inTag {
                if ch.unicodeScalars.allSatisfy(
                    { allowed.contains($0) }) {
                    cur.append(ch)
                } else {
                    if !cur.isEmpty, !out.contains(cur) {
                        out.append(cur)
                    }
                    cur = ""
                    inTag = false
                }
            }
            if out.count >= 3 { break }
        }
        if inTag, !cur.isEmpty, !out.contains(cur),
           out.count < 3 {
            out.append(cur)
        }
        return out
    }

    /// Web summarize：全部段落首子文本空格拼接 →
    /// strip_markdown 全规则链 → strip_tag_tokens →
    /// 截断（文本卡 80 / 图文卡 60）；段落全空直接
    /// 回退文案，剥后为空回退首个标签名再回退文案。
    /// 规则链为 Web list.rs strip_markdown 的逐条
    /// 移植（二轮小差 7：此前近似实现缺围栏/公式/
    /// 脚注/wiki/上下标五类规则，MD 源段落会露出
    /// 语法原文）；替换顺序与 Web 严格一致。
    func summary(isImage: Bool) -> String {
        if paraFirstTexts.isEmpty {
            return Lang.t("list.no_more_text")
        }
        let joined = paraFirstTexts.joined(separator: " ")
        let stripped = Self.stripTagTokens(
            Self.stripMarkdown(joined))
        if stripped.isEmpty {
            return tags.first ?? Lang.t("list.no_more_text")
        }
        return String(stripped.prefix(isImage ? 60 : 80))
    }

    // ── strip_markdown 移植（Web list.rs）──
    // 匹配结果：(总长, 捕获范围——相对匹配起点的
    // 字符下标对)。
    typealias StripMatch = (len: Int, cap: (Int, Int)?)

    /// 扫描替换骨架（Web scan_replace）：最左、
    /// 非重叠；matcher 失败则原样输出当前字符。
    static func stripScan(
        _ chars: [Character],
        _ matcher: ([Character], Int) -> StripMatch?,
        _ emit: (ArraySlice<Character>?) -> String
    ) -> [Character] {
        var out: [Character] = []
        out.reserveCapacity(chars.count)
        var i = 0
        while i < chars.count {
            if let m = matcher(chars, i) {
                let slice: ArraySlice<Character>?
                if let cap = m.cap {
                    slice = chars[(i + cap.0)..<(i + cap.1)]
                } else {
                    slice = nil
                }
                out.append(contentsOf: emit(slice))
                i += max(m.len, 1)
            } else {
                out.append(chars[i])
                i += 1
            }
        }
        return out
    }

    static func stripEmitCap(
        _ cap: ArraySlice<Character>?) -> String {
        cap.map { String($0) } ?? ""
    }

    static func stripEmitEmpty(
        _ cap: ArraySlice<Character>?) -> String { "" }

    static func stripAt(_ c: [Character], _ i: Int)
        -> Character? {
        i >= 0 && i < c.count ? c[i] : nil
    }

    static func stripStarts(_ c: [Character], _ i: Int,
                            _ lit: String) -> Bool {
        let l = Array(lit)
        guard i >= 0, i + l.count <= c.count else {
            return false
        }
        for k in l.indices where c[i + k] != l[k] {
            return false
        }
        return true
    }

    static func stripEat(_ c: [Character], _ j: Int,
                         _ pred: (Character) -> Bool) -> Int {
        var j = j
        while j < c.count && pred(c[j]) { j += 1 }
        return j
    }

    static func stripIsASCIIAlnum(_ ch: Character) -> Bool {
        guard let v = ch.asciiValue else { return false }
        return (48...57).contains(v) || (65...90).contains(v)
            || (97...122).contains(v)
    }

    static func stripIsASCIIDigit(_ ch: Character) -> Bool {
        guard let v = ch.asciiValue else { return false }
        return (48...57).contains(v)
    }

    /// 脚注定义（仅行首）→ 整段删除。
    static func stripFootnoteDef(_ c: [Character], _ i: Int)
        -> StripMatch? {
        if i > 0 && c[i - 1] != "\n" { return nil }
        guard stripStarts(c, i, "[^") else { return nil }
        let j = stripEat(c, i + 2) { $0 != "]" }
        if j == i + 2 || !stripStarts(c, j, "]:") {
            return nil
        }
        var end = stripEat(c, j + 2) { $0 != "\n" }
        while end < c.count && c[end] == "\n",
              let next = stripAt(c, end + 1),
              next == " " || next == "\t" {
            let line = stripEat(c, end + 1) {
                $0 == " " || $0 == "\t"
            }
            end = stripEat(c, line) { $0 != "\n" }
        }
        return (end - i, nil)
    }

    /// [[甲|乙]] → 乙。
    static func stripWikiPipe(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "[[") else { return nil }
        let g1 = stripEat(c, i + 2) { $0 != "]" && $0 != "|" }
        if g1 == i + 2 || stripAt(c, g1) != "|" {
            return nil
        }
        let g2s = g1 + 1
        let g2 = stripEat(c, g2s) { $0 != "]" }
        if g2 == g2s || !stripStarts(c, g2, "]]") {
            return nil
        }
        return (g2 + 2 - i, (g2s - i, g2 - i))
    }

    /// [[甲]] → 甲。
    static func stripWiki(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "[[") else { return nil }
        let g = stripEat(c, i + 2) { $0 != "]" }
        if g == i + 2 || !stripStarts(c, g, "]]") {
            return nil
        }
        return (g + 2 - i, (2, g - i))
    }

    /// [^注] → 删除。
    static func stripFootnoteRef(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "[^") else { return nil }
        let g = stripEat(c, i + 2) { $0 != "]" }
        if g == i + 2 || stripAt(c, g) != "]" {
            return nil
        }
        return (g + 1 - i, nil)
    }

    /// $$…$$（惰性）→ 内文。
    static func stripMathBlock(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "$$") else { return nil }
        var k = i + 2
        while k < c.count {
            if stripStarts(c, k, "$$") {
                return (k + 2 - i, (2, k - i))
            }
            k += 1
        }
        return nil
    }

    /// ^(…) / ~(…) 括号形上下标 → 内文。
    static func stripParenForm(_ c: [Character], _ i: Int,
                               _ open: String, _ close: String)
        -> StripMatch? {
        guard stripStarts(c, i, open) else { return nil }
        let bs = i + 2
        let be = stripEat(c, bs) {
            $0 != "(" && $0 != ")" && $0 != "\n"
        }
        if be == bs || !stripStarts(c, be, close) {
            return nil
        }
        return (be + 2 - i, (2, be - i))
    }

    /// ^词^ 上标 → 内文（词 = 字母数字与 ,+-）。
    static func stripSup(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripAt(c, i) == "^" else { return nil }
        guard let first = stripAt(c, i + 1),
              stripIsASCIIAlnum(first) else { return nil }
        let be = stripEat(c, i + 2) {
            stripIsASCIIAlnum($0) || $0 == ","
                || $0 == "+" || $0 == "-"
        }
        if stripAt(c, be) != "^" { return nil }
        return (be + 1 - i, (1, be - i))
    }

    /// ==…== 高亮 → 内文。
    static func stripHighlight(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "==") else { return nil }
        let be = stripEat(c, i + 2) { $0 != "=" }
        if be == i + 2 || !stripStarts(c, be, "==") {
            return nil
        }
        return (be + 2 - i, (2, be - i))
    }

    /// ```…``` 围栏 → 占位词（emit 侧给值）。
    static func stripFence(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "```") else { return nil }
        var k = i + 3
        while k < c.count {
            if stripStarts(c, k, "```") {
                return (k + 3 - i, nil)
            }
            k += 1
        }
        return nil
    }

    /// `…` 行内代码 → 内文。
    static func stripCodeSpan(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripAt(c, i) == "`" else { return nil }
        let be = stripEat(c, i + 1) { $0 != "`" }
        if be == i + 1 || stripAt(c, be) != "`" {
            return nil
        }
        return (be + 1 - i, (1, be - i))
    }

    /// ![图注](址) → 图注。
    static func stripImage(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripStarts(c, i, "![") else { return nil }
        let ae = stripEat(c, i + 2) { $0 != "]" }
        if !stripStarts(c, ae, "](") { return nil }
        let ue = stripEat(c, ae + 2) { $0 != ")" }
        if ue == ae + 2 || stripAt(c, ue) != ")" {
            return nil
        }
        return (ue + 1 - i, (2, ae - i))
    }

    /// [文](址) → 文。
    static func stripLink(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard stripAt(c, i) == "[" else { return nil }
        let te = stripEat(c, i + 1) { $0 != "]" }
        if te == i + 1 || !stripStarts(c, te, "](") {
            return nil
        }
        let ue = stripEat(c, te + 2) { $0 != ")" }
        if ue == te + 2 || stripAt(c, ue) != ")" {
            return nil
        }
        return (ue + 1 - i, (1, te - i))
    }

    /// 行首锚点（串首或 \n 本身，替换时原样保留）。
    static func stripLineAnchor(_ c: [Character], _ i: Int)
        -> (alen: Int, body: Int)? {
        if i == 0 { return (0, 0) }
        if c[i] == "\n" { return (1, i + 1) }
        return nil
    }

    /// 行首 #{1,6}+空白 → 锚点。
    static func stripHeading(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard let a = stripLineAnchor(c, i) else {
            return nil
        }
        let hashes = stripEat(c, a.body) { $0 == "#" } - a.body
        if hashes == 0 || hashes > 6 { return nil }
        let after = stripEat(c, a.body + hashes) {
            $0.isWhitespace
        }
        if after == a.body + hashes { return nil }
        return (after - i, (0, a.alen))
    }

    /// 行首 >+可选一空白 → 锚点。
    static func stripQuote(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard let a = stripLineAnchor(c, i) else {
            return nil
        }
        guard stripAt(c, a.body) == ">" else { return nil }
        var end = a.body + 1
        if let ch = stripAt(c, end), ch.isWhitespace {
            end += 1
        }
        return (end - i, (0, a.alen))
    }

    /// 行首 [-*+]+空白 → 锚点。
    static func stripBullet(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard let a = stripLineAnchor(c, i) else {
            return nil
        }
        guard let ch = stripAt(c, a.body),
              ch == "-" || ch == "*" || ch == "+" else {
            return nil
        }
        let after = stripEat(c, a.body + 1) {
            $0.isWhitespace
        }
        if after == a.body + 1 { return nil }
        return (after - i, (0, a.alen))
    }

    /// 行首 数字.+空白 → 锚点。
    static func stripNumbered(_ c: [Character], _ i: Int)
        -> StripMatch? {
        guard let a = stripLineAnchor(c, i) else {
            return nil
        }
        let digits = stripEat(c, a.body) {
            stripIsASCIIDigit($0)
        } - a.body
        if digits == 0
            || stripAt(c, a.body + digits) != "." {
            return nil
        }
        let after = stripEat(c, a.body + digits + 1) {
            $0.isWhitespace
        }
        if after == a.body + digits + 1 { return nil }
        return (after - i, (0, a.alen))
    }

    /// 成对定界符（Web paired）：delim+内文+delim →
    /// 内文，内文不得含 excl 字符。
    static func stripPaired(_ s: String, _ delim: String,
                            _ excl: Character) -> String {
        let d = Array(delim)
        let out = stripScan(Array(s), { c, i in
            guard stripStarts(c, i, delim) else {
                return nil
            }
            let be = stripEat(c, i + d.count) { $0 != excl }
            if be == i + d.count
                || !stripStarts(c, be, delim) {
                return nil
            }
            return (be + d.count - i, (d.count, be - i))
        }, stripEmitCap)
        return String(out)
    }

    /// ~词~ 单波浪下标（Web strip_single_tilde_sub）：
    /// 前一字符不得为 ~，结尾 ~ 后不得紧跟 ~。
    static func stripSingleTildeSub(_ s: String) -> String {
        let chars = Array(s)
        let n = chars.count
        func bodyChar(_ ch: Character) -> Bool {
            stripIsASCIIAlnum(ch) || ch == ","
                || ch == "+" || ch == "-"
        }
        var out: [Character] = []
        var pos = 0
        while pos < n {
            let prefixLen: Int?
            if pos == 0 {
                prefixLen = 0
            } else if chars[pos] != "~" {
                prefixLen = 1
            } else {
                prefixLen = nil
            }
            var matched: (Int, Int, Int)?
            if let pl = prefixLen {
                var j = pos + pl
                if j < n && chars[j] == "~" {
                    j += 1
                    if j < n && stripIsASCIIAlnum(chars[j]) {
                        let start = j
                        while j < n && bodyChar(chars[j]) {
                            j += 1
                        }
                        if j < n && chars[j] == "~",
                           !(j + 1 < n && chars[j + 1] == "~") {
                            matched = (pl, start, j)
                        }
                    }
                }
            }
            if let (pl, start, end) = matched {
                out.append(contentsOf: chars[pos..<(pos + pl)])
                out.append(contentsOf: chars[start..<end])
                pos = end + 1
            } else {
                out.append(chars[pos])
                pos += 1
            }
        }
        return String(out)
    }

    /// Web looksLikeMathExpression。
    static func stripLooksLikeMath(_ expr: String) -> Bool {
        let v = expr.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if v.isEmpty { return false }
        let chars = Array(v)
        func isASCIILetter(_ ch: Character) -> Bool {
            guard let x = ch.asciiValue else { return false }
            return (65...90).contains(x)
                || (97...122).contains(x)
        }
        if chars.count == 1 && isASCIILetter(chars[0]) {
            return true
        }
        for (idx, ch) in chars.enumerated() {
            if ch == "\\", idx + 1 < chars.count,
               isASCIILetter(chars[idx + 1]) {
                return true
            }
            if stripIsASCIIDigit(ch) { return true }
            if "=+-*/^_{}<>".contains(ch) { return true }
            if ch.unicodeScalars.count == 1,
               let sv = ch.unicodeScalars.first?.value,
               (0x03B1...0x03C9).contains(sv)
                || (0x0391...0x03A9).contains(sv) {
                return true
            }
        }
        return false
    }

    /// $…$ 行内公式（Web strip_math_inline）：未
    /// 转义且像公式才剥 $，否则原样保留整段。
    static func stripMathInline(_ s: String) -> String {
        let chars = Array(s)
        let n = chars.count
        var out: [Character] = []
        var i = 0
        while i < n {
            if chars[i] == "$" {
                let be = stripEat(chars, i + 1) {
                    $0 != "$" && $0 != "\n"
                }
                if be > i + 1 && stripAt(chars, be) == "$" {
                    let inner = String(chars[(i + 1)..<be])
                    var backslashes = 0
                    var k = i
                    while k > 0 && chars[k - 1] == "\\" {
                        backslashes += 1
                        k -= 1
                    }
                    if backslashes % 2 == 0
                        && stripLooksLikeMath(inner) {
                        out.append(contentsOf: inner)
                    } else {
                        out.append(contentsOf: chars[i...be])
                    }
                    i = be + 1
                    continue
                }
            }
            out.append(chars[i])
            i += 1
        }
        return String(out)
    }

    static func stripCollapseNewlines(_ s: String) -> String {
        var out: [Character] = []
        var inRun = false
        for ch in s {
            if ch == "\n" {
                if !inRun {
                    out.append(" ")
                    inRun = true
                }
            } else {
                inRun = false
                out.append(ch)
            }
        }
        return String(out)
    }

    static func stripCollapseSpaces(_ s: String) -> String {
        var out: [Character] = []
        var inRun = false
        for ch in s {
            if ch.isWhitespace {
                if !inRun {
                    out.append(" ")
                    inRun = true
                }
            } else {
                inRun = false
                out.append(ch)
            }
        }
        return String(out)
    }

    /// 规则链总装（顺序 = Web strip_markdown）。
    /// 围栏占位词：Web 为全语言硬编码的同词，原生
    /// 走语言包 slash.code_block（五语既有键；zh
    /// 与 Web 逐字一致，其余语言为本地化——Web
    /// 硬编码属未本地化形态，按行为等价更优）。
    static func stripMarkdown(_ text: String) -> String {
        func pass(
            _ s: String,
            _ m: @escaping ([Character], Int) -> StripMatch?,
            _ e: @escaping (ArraySlice<Character>?) -> String
        ) -> String {
            String(stripScan(Array(s), m, e))
        }
        var s = pass(text, stripFootnoteDef, stripEmitEmpty)
        s = pass(s, stripWikiPipe, stripEmitCap)
        s = pass(s, stripWiki, stripEmitCap)
        s = pass(s, stripFootnoteRef, stripEmitEmpty)
        s = pass(s, stripMathBlock, stripEmitCap)
        s = pass(s, { stripParenForm($0, $1, "^(", ")^") },
                 stripEmitCap)
        s = pass(s, stripSup, stripEmitCap)
        s = pass(s, { stripParenForm($0, $1, "~(", ")~") },
                 stripEmitCap)
        s = stripSingleTildeSub(s)
        s = pass(s, stripHighlight, stripEmitCap)
        let fenceText = " " + Lang.t("slash.code_block")
            + " "
        s = pass(s, stripFence) { _ in fenceText }
        s = pass(s, stripCodeSpan, stripEmitCap)
        s = pass(s, stripImage, stripEmitCap)
        s = pass(s, stripLink, stripEmitCap)
        s = pass(s, stripHeading, stripEmitCap)
        s = pass(s, stripQuote, stripEmitCap)
        s = pass(s, stripBullet, stripEmitCap)
        s = pass(s, stripNumbered, stripEmitCap)
        s = stripPaired(s, "**", "*")
        s = stripPaired(s, "__", "_")
        s = stripPaired(s, "*", "*")
        s = stripPaired(s, "_", "_")
        s = stripPaired(s, "~~", "~")
        s = stripMathInline(s)
        s = stripCollapseNewlines(s)
        s = stripCollapseSpaces(s)
        return s.trimmingCharacters(
            in: .whitespacesAndNewlines)
    }

    /// Web strip_tag_tokens：删除全部 #标签词（不
    /// 限已收集标签），标签字符口径与 tags 扫描
    /// 同集（字母数字/_/-）；仅 trim 两端、不再
    /// 折叠空格（Web 同）。
    static func stripTagTokens(_ s: String) -> String {
        let allowed = CharacterSet.alphanumerics
            .union(CharacterSet(charactersIn: "_-"))
        let chars = Array(s)
        var out: [Character] = []
        var i = 0
        while i < chars.count {
            if chars[i] == "#" {
                var j = i + 1
                while j < chars.count,
                      chars[j].unicodeScalars.allSatisfy(
                        { allowed.contains($0) }) {
                    j += 1
                }
                if j > i + 1 {
                    i = j
                    continue
                }
            }
            out.append(chars[i])
            i += 1
        }
        return String(out).trimmingCharacters(
            in: .whitespacesAndNewlines)
    }

    /// Web time_ago 四分支：今天→时刻（经 Fmt.timeOfDay，
    /// 12/24 时制与上午/下午词随 app 内语言）、昨天→
    /// 「昨天」（group.yesterday）、同年→M/D、跨年→Y/M/D。
    var ago: String {
        let d = updatedDate
        let cal = Calendar.current
        if cal.isDateInToday(d) {
            return Fmt.timeOfDay(d)
        }
        if cal.isDateInYesterday(d) {
            return Lang.t("group.yesterday")
        }
        let f = DateFormatter()
        f.locale = Fmt.locale
        if cal.component(.year, from: d)
            == cal.component(.year, from: Date()) {
            f.dateFormat = "M/d"
        } else {
            f.dateFormat = "yyyy/M/d"
        }
        return f.string(from: d)
    }

    /// 图文卡判定（Web has_image）：顶层含图类块或
    /// 图片附件即图文卡，再 ∪ 封面可派生（cover 递
    /// 归命中，含清单判图的附件与嵌套图块）——样式
    /// 门与封面派生同源（二轮小差 10）。
    func hasImageShape(names: [String: String],
                       types: [String: String])
        -> Bool {
        for b in blocks {
            switch b.type {
            case "image", "gallery", "imgTextCard",
                 "imageTextRow":
                return true
            case "attachment":
                let attrs = b.node["attrs"] as? [String: Any]
                if attrs?["image"] as? Bool == true {
                    return true
                }
                // 单文件形：清单名优先、节点名兜底
                // 取名，判图走 attIsImage（清单
                // MIME 优先，与 cover 探针同序）。
                if let f = attrs?["fileId"] as? String,
                   !f.isEmpty {
                    let name = names[f]
                        ?? (attrs?["name"] as? String) ?? ""
                    if MemoItem.attIsImage(
                        name: name, type: types[f]) {
                        return true
                    }
                }
                // items 形（导入文档的聚合附件）：
                // 任一项判图即命中（名 = 清单名优
                // 先、项名兜底；无 fid 项只按名判）。
                let items = attrs?["items"]
                    as? [[String: Any]] ?? []
                for it in items {
                    let fid = it["fileId"] as? String
                    let name = (fid.flatMap { names[$0] })
                        ?? (it["name"] as? String)
                        ?? (it["fileName"] as? String) ?? ""
                    if MemoItem.attIsImage(
                        name: name,
                        type: fid.flatMap { types[$0] }) {
                        return true
                    }
                }
                if !items.isEmpty,
                   let n = attrs?["name"] as? String,
                   MemoItem.attNameIsImage(n) {
                    return true
                }
            default:
                break
            }
        }
        return hasCover(names: names, types: types)
    }
}

// ── 恐龙线稿头像（与 Web icons.rs DINO_PATHS 同一份
// path 数据，viewBox 512，描边 icon-muted/22/圆头） ──
struct DinoView: View {
    var size: CGFloat

    static let paths: [String] = [
        "M 90,460 L 90,170 C 90,110 140,70 210,70 L 380,95 C 440,95 470,130 470,185 C 470,225 450,240 410,245 C 350,250 280,230 210,265 C 190,275 190,295 210,310 C 270,350 350,380 410,360 C 435,350 440,325 410,315",
        "M 160,330 C 180,380 230,440 280,460",
        "M 240,365 C 220,400 240,440 310,460",
        "M 90,460 L 310,460",
        "M 415,135 C 425,140 435,150 435,160",
        "M 230,115 C 260,95 310,120 355,140",
        "M 255,140 C 255,170 290,195 320,185 C 345,175 350,150 335,135",
        "M 290,145 C 290,165 315,165 315,150",
        "M 250,243 L 255,265 L 265,243 M 275,245 L 282,270 L 292,245 M 302,246 L 310,273 L 320,247 M 330,248 L 340,275 L 350,248 M 360,249 L 370,274 L 380,248 M 390,248 L 400,270 L 408,246 M 415,244 L 425,263 L 432,240 M 438,235 L 448,252 L 452,228",
        "M 250,323 L 255,305 L 263,326 M 273,329 L 280,308 L 288,333 M 298,336 L 306,313 L 314,340 M 324,343 L 333,318 L 341,346 M 351,348 L 361,323 L 369,351 M 379,352 L 389,328 L 396,353 M 404,351 L 413,330 L 418,348",
    ]

    /// 极简 SVG path 解析（仅 M/L/C，与 DINO_PATHS 实际
    /// 用到的命令集一致），坐标按 viewBox 512 缩放。
    static func parse(_ d: String, scale s: CGFloat) -> Path {
        var path = Path()
        let tokens = d.replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: { $0 == " " || $0 == "\n" })
            .map(String.init)
        var i = 0
        var cmd = ""
        func num() -> CGFloat {
            defer { i += 1 }
            return (CGFloat(Double(tokens[i]) ?? 0)) * s
        }
        while i < tokens.count {
            if tokens[i].allSatisfy({ $0.isLetter }) {
                cmd = tokens[i]
                i += 1
                if cmd == "M" {
                    let x = num(), y = num()
                    path.move(to: CGPoint(x: x, y: y))
                    cmd = "L"
                }
                continue
            }
            switch cmd {
            case "L":
                let x = num(), y = num()
                path.addLine(to: CGPoint(x: x, y: y))
            case "C":
                let x1 = num(), y1 = num()
                let x2 = num(), y2 = num()
                let x = num(), y = num()
                path.addCurve(
                    to: CGPoint(x: x, y: y),
                    control1: CGPoint(x: x1, y: y1),
                    control2: CGPoint(x: x2, y: y2))
            default:
                i += 1
            }
        }
        return path
    }

    var body: some View {
        let s = size / 512
        ZStack {
            ForEach(0..<Self.paths.count, id: \.self) { i in
                Self.parse(Self.paths[i], scale: s)
                    .stroke(T.iconMuted,
                            style: StrokeStyle(
                                lineWidth: 22 * s,
                                lineCap: .round,
                                lineJoin: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

/// 头像面：玻璃圆 + 恐龙线稿；备忘有自定义头像
/// （avatars 通道，data URL）时整圆贴图（Web 同口径）。
final class AvatarHolder: ObservableObject {
    @Published var custom: UIImage?

    func refresh(memoId: String?, library: Library?) {
        guard let id = memoId, let library else {
            custom = nil
            return
        }
        library.loadAvatar(for: id)
        if let url = library.avatarDataURL(for: id) {
            custom = AvatarView.image(fromDataURL: url)
        } else {
            custom = nil
        }
    }
}

struct AvatarView: View {
    var size: CGFloat
    var memoId: String? = nil
    var library: Library? = nil
    @StateObject private var holder = AvatarHolder()

    // 圆内恐龙构图常数（相对圆径 D，用户
    // 2026-11-28 参考图定案，fix_avatar_dino_
    // position）：恐龙描边外接框在 viewBox
    // 512 口径为 x 79…481（宽 402）/ y 59…471
    // （路径坐标 ± 描边半宽 11）；目标占 D 比
    // 例——描边宽 0.698、左距 0.191、顶距
    // 0.337、底边越圆底 0.052 由圆裁切（下巴/
    // 颈部贴圆下缘）。画布 = 0.698÷402×512 =
    // 0.8891；offsetX = 0.191 − 79×0.698÷402
    // = 0.0538；offsetY = 0.337 − 59×0.698÷
    // 402 = 0.2346。首页/编辑页共用本组件，
    // 常数单点、两处同值同源。
    static let dinoCanvasScale: CGFloat = 0.8891
    static let dinoOffsetX: CGFloat = 0.0538
    static let dinoOffsetY: CGFloat = 0.2346

    static func image(fromDataURL s: String) -> UIImage? {
        guard s.hasPrefix("data:"),
              let comma = s.firstIndex(of: ","),
              s[..<comma].contains("base64") else { return nil }
        let b64 = String(s[s.index(after: comma)...])
        guard let d = Data(base64Encoded: b64) else {
            return nil
        }
        return UIImage(data: d)
    }

    var body: some View {
        Group {
            if let custom = holder.custom {
                Image(uiImage: custom)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                // 回退恐龙：圆框本体（尺寸/glass/
                // 点按）零改动，只按上方构图常数
                // 摆圆内绘图。旧 Web 口径（size−8
                // 底对齐，list.rs:1599-1652）下绘
                // 图顶距仅 0.214D、底悬空 0.071D，
                // 与参考图（顶距 0.337D、底贴圆
                // 下缘裁切）分叉，本批改判；Web
                // 侧未动、分叉登记于报告。
                DinoView(size: size * Self.dinoCanvasScale)
                    .offset(x: size * Self.dinoOffsetX,
                            y: size * Self.dinoOffsetY)
                    .frame(width: size, height: size,
                           alignment: .topLeading)
                    .glassControl(radius: Radius.pill)
            }
        }
        .onAppear {
            holder.refresh(memoId: memoId, library: library)
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: .momentAvatarChanged)) { note in
            if (note.object as? String) == memoId {
                holder.refresh(memoId: memoId,
                               library: library)
            }
        }
    }
}

extension Notification.Name {
    static let momentAvatarChanged =
        Notification.Name("momentAvatarChanged")
}

// ── 列表 ───────────────────────────────────────────
/// 首页滚动探针（fix_home_regressions_0957）：直读
/// 承载滚动视图的 contentOffset + adjustedContent-
/// Inset 得「距顶滚动量」，替代旧基线捕获制（旧制
/// 以 spacerRow 几何首读定基线 firstRowMinY：基线
/// 本应在静止于顶时采，却在启动首帧/导航转场等几
/// 何未定帧被首读毒化——误差 ≥30pt 令 compactP
/// 满格、头像与胶囊整隐且命中关死（关门点 = 满
/// 格点，AUD-A-04 阈值对齐后两事同点），
/// 且基线终生不重采、无任何恢复路径，0.9.57 真机
/// 实报 S2/S3）。本探针量测对象即所需量本身：距
/// 顶量 = max(0, offset.y + inset.top)，静止于顶
/// 恒 0、下拉过冲钳 0，无基线、无捕获窗、无可毒
/// 化状态。探针视图挂根 ZStack 背景（与 Editor-
/// NavProbe 同点位族），入窗后经响应链定位自身宿
/// 主控制器、自其视图向下找到首页子树唯一的滚动
/// 视图（窄屏 List / 宽屏 ScrollView 二选一恒在，
/// 编辑器等其它控制器的滚动视图不在本子树内）并
/// KVO 观察；形态切换换滚动视图时经 updateUIView
/// 与有界重试重找；被编辑器覆盖期间探针离窗自动
///  detach、返回时重挂并直读现值（返回瞬间的紧凑
/// 态由滚动视图真值决定，不靠历史状态）。找不到
/// 时只留待后续重试、scrollOffset 保持 0（页眉恒
/// 展开，无害降级），不猜基线。
/// 改判补注（fix_home_header_vanish，0.9.58 用户
/// 装机复报头像/胶囊仍偶尔不见）：直读本身无误，
/// 但旧出口零消毒——attach 同步首读与 KVO 单帧读
/// 数直达呈现层，滚动视图首帧/重挂瞬间 content-
/// Offset 尚未落到静止值（−inset.top）时首读即假
/// 偏移（inset.top≈59 → 距顶量 ≈59，整隐/命中关
/// 死皆可达），且 15–29 的命中带无 Diag 留痕、无
/// 从下手。本批在探针出口加消毒单点（Scroll-
/// OffsetSanitizer：未落定不发布、静止带跨入命中
/// 门带须两读确认、毛刺废弃记 Diag 行），呈现层
/// compactP 收敛为纯函数 HomeHeaderMath（见下）。
struct HomeScrollProbe: UIViewRepresentable {
    var onScroll: (CGFloat) -> Void

    func makeUIView(context: Context) -> ProbeView {
        let v = ProbeView()
        v.isUserInteractionEnabled = false
        v.onScroll = onScroll
        return v
    }

    func updateUIView(_ v: ProbeView, context: Context) {
        v.onScroll = onScroll
        v.tryAttach()
    }

    final class ProbeView: UIView {
        var onScroll: ((CGFloat) -> Void)?
        private weak var scrollView: UIScrollView?
        private var offsetObs: NSKeyValueObservation?
        private var insetObs: NSKeyValueObservation?
        /// 出口消毒状态机（fix_home_header_vanish）：
        /// 全部原始读数经它才许发布到呈现层。
        private var sanitizer = ScrollOffsetSanitizer()
        /// 入树等待登记（补丁债偿还批一 A-5）：滚动
        /// 视图未入子树时经 ViewTreeWait 等待，达成
        /// 或离窗时注销；非空即等待中（防重复登记）。
        private var treeWait: ViewTreeWait.Token?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window == nil {
                detach()
            } else {
                tryAttach()
            }
        }

        func tryAttach() {
            guard window != nil else { return }
            if let sv = scrollView, sv.window != nil {
                return
            }
            detach()
            guard let root = owningRootView(),
                  let found = Self.findScroll(root) else {
                // 滚动视图尚未落定（形态切换同周期）：
                // 经入树等待共享工具（ViewTreeWait）等
                // 其入树——逐帧复查、到期（1s，与旧
                // 20×0.05 同预算）静默降级（scroll-
                // Offset 保持 0、页眉恒展开，后续
                // update/入窗仍可再驱动本函数）。旧
                // 定时重试已收口（补丁债偿还批一
                // A-5）。
                if treeWait == nil {
                    treeWait = ViewTreeWait.shared.wait(
                        condition: { [weak self] in
                            guard let self,
                                  let root =
                                    self.owningRootView()
                            else { return false }
                            return Self.findScroll(root)
                                != nil
                        },
                        action: { [weak self] in
                            self?.treeWait = nil
                            self?.tryAttach()
                        })
                }
                return
            }
            if let t = treeWait {
                ViewTreeWait.shared.cancel(t)
                treeWait = nil
            }
            scrollView = found
            let report: (UIScrollView) -> Void = {
                [weak self] sv in
                guard let self else { return }
                self.feed(sv)
            }
            offsetObs = found.observe(
                \.contentOffset, options: [.new]) { sv, _ in
                report(sv)
            }
            insetObs = found.observe(
                \.adjustedContentInset, options: [.new]) {
                sv, _ in
                report(sv)
            }
            report(found)
            // 挂载复读（消毒两读确认的第二读来源之一）：
            // 首读若跨入命中门带未获确认，120ms 后以
            // 落定读数复核——落定值仍在带内即确认发
            // 布（真滚动/挂载时已滚动态），已落回静
            // 止带即按毛刺废弃并记行（首帧假偏移）。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.12) {
                [weak self, weak found] in
                guard let self, let found,
                      self.scrollView === found else { return }
                self.feed(found)
            }
            DiagLog.shared.log(.info,
                "APP home scrollprobe attach inset="
                + "\(Int(found.adjustedContentInset.top))")
        }

        /// 原始读数入口（KVO 双观察 + 挂载首读/复读
        /// 共用）：距顶量原始值 = contentOffset.y +
        /// adjustedContentInset.top（钳零在消毒器
        /// 内）；布局未落定（bounds 任一维为 0）不
        /// 发布。发布与毛刺废弃均经消毒器单点裁决。
        private func feed(_ sv: UIScrollView) {
            let raw = sv.contentOffset.y
                + sv.adjustedContentInset.top
            let laidOut = sv.bounds.width > 0
                && sv.bounds.height > 0
            let out = sanitizer.feed(raw: raw,
                                     laidOut: laidOut)
            if let peak = out.discardedPeak {
                DiagLog.shared.log(.info,
                    "APP home scrollprobe spike discarded"
                    + " raw=\(Int(peak)) pub="
                    + "\(Int(sanitizer.published))")
            }
            if let d = out.publish {
                onScroll?(d)
            }
        }

        private func detach() {
            offsetObs?.invalidate()
            offsetObs = nil
            insetObs?.invalidate()
            insetObs = nil
            scrollView = nil
            sanitizer = ScrollOffsetSanitizer()
            if let t = treeWait {
                ViewTreeWait.shared.cancel(t)
                treeWait = nil
            }
        }

        /// 自身宿主控制器的根视图（响应链上行，与
        /// EditorNavProbe 同走法）：搜索域限于本控
        /// 制器子树，编辑器/设置等被 push 的控制器
        /// 各有其根、不入本域。
        private func owningRootView() -> UIView? {
            var r: UIResponder? = self
            while let cur = r {
                if let vc = cur as? UIViewController {
                    return vc.view
                }
                r = cur.next
            }
            return nil
        }

        /// 目标滚动视图选取（fix_home_header_vanish
        /// 硬化）：子树内面积最大者——承载面恒为全
        /// 屏主滚动面，嵌套小滚动面（若日后卡内容
        /// 引入）不得夺目标；全员 bounds 未定（面积
        /// 皆 0）时先序首个胜出（祖先即承载面，与
        /// 旧先序语义同结果）。
        private static func findScroll(_ v: UIView)
            -> UIScrollView? {
            var best: UIScrollView?
            var bestArea: CGFloat = -1
            func visit(_ v: UIView) {
                if let sv = v as? UIScrollView {
                    let a = sv.bounds.width
                        * sv.bounds.height
                    if a > bestArea {
                        bestArea = a
                        best = sv
                    }
                }
                for sub in v.subviews { visit(sub) }
            }
            visit(v)
            return best
        }
    }
}

/// 页眉紧凑进度纯函数（fix_home_header_vanish 收
/// 敛为单源）：硬不变量——距顶量 ≤0 恒 0（静止于
/// 顶页眉恒展开）、≥30 恒 1、其间线性。逐档期望：
/// −10→0、0→0、7.5→0.25、15→0.5、30→1、90→1
/// （纯函数执行实证见 fix_home_header_vanish.md）。
enum HomeHeaderMath {
    static func compactP(forOffset d: CGFloat)
        -> CGFloat {
        min(max(d / 30, 0), 1)
    }

    /// 首组头顶距动态规则（AUD-A-08，用户
    /// 2026-11-28 裁定动态适应，fix_home_
    /// header_gap_adaptive）：组头文字顶与上方
    /// 相邻可见元素底之间的视觉间隔恒等于基准
    /// 节奏，不再由各邻居态各写死一个合成数。
    /// 账面（窄屏 List，首组头邻域占位）：
    /// spacer 占位行 insets 0/0、横幅行 0/6、
    /// notice 行 0/6、新建卡行 3/3、组头行
    /// top=T/bottom 3；间隔 = 紧邻行 bottom
    /// inset + T（行距由 insets 唯一合成——
    /// F30-13 零默认依赖锁；组头 Text 无内
    /// padding、行顶≈文字顶，与既有 28/6 账
    /// 同近似）。基准节奏 28 = Web 组间合成
    /// 定案值（前卡 bottom 3 + 组头 top 25，
    /// 见 groupHeader 账）。旧合成：常态
    /// 3+25=28、横幅/notice 紧邻 6+25=31、
    /// loadFailed 时 spacer 紧邻 0+25=25——
    /// 三态漂移。本式以紧邻行 bottom 为唯一
    /// 输入反推 T：T = max(28 − b, 3)，间隔
    /// = b + T ≥ 28 恒成立（横幅强视觉块在
    /// 位时间隔不低于无横幅态、不贴脸）；
    /// 下限 3 = 本 List 卡行 top inset 同值
    /// （行间最小呼吸），仅当 b > 25 的未
    /// 来邻居出现时触发钳制、现行四邻居均
    /// 不触发。补偿项 22（横幅态）= 28 −
    /// 横幅行自身 bottom 6，逐项可追溯、
    /// 非另加数。量测断言见 verify [57]。
    static let groupRhythm: CGFloat = 28
    static let groupTopFloor: CGFloat = 3
    static func firstGroupTopInset(
        aboveBottomInset b: CGFloat) -> CGFloat {
        max(groupRhythm - b, groupTopFloor)
    }
    static func firstGroupGap(
        aboveBottomInset b: CGFloat) -> CGFloat {
        b + firstGroupTopInset(aboveBottomInset: b)
    }
}

/// 距顶量出口消毒状态机（fix_home_header_vanish）：
/// HomeScrollProbe 的全部原始读数经此单点才许发
/// 布到呈现层。病灶：旧出口零消毒——attach 同步
/// 首读/KVO 单帧读数直达 @Published，滚动视图首
/// 帧/重挂瞬间 contentOffset 未落静止值时的假偏
/// 移（可达 inset.top 全量 ≈59）一帧即整隐页眉，
/// 且无从判读。本状态机三条机制：
/// ① 未落定不发布：布局未定（bounds 任一维 0）
/// 的读数整批丢弃；
/// ② 两读确认：已发布值在静止带（<30，compactP
/// <1、命中门未关）时，单读跨入命中门带（≥30）
/// 只记候选不发布，须下一读（KVO 续报或挂载复
/// 读）仍在带内才确认发布——真滚动的 KVO 序列
/// 稠密、确认只迟一读；孤立毛刺无第二读、随即
/// 被回落读废弃。带内移动与回落发布不设确认
/// （迟滞只加在「关门」方向）；
/// ③ 毛刺留痕：候选被回落读废弃时经 discarded-
/// Peak 报出，由探针记 Diag 行（真机再犯凭导
/// 出定因，不靠抓现行）。
/// 发布死区 0.5（沿旧探针口径）。逐序列期望
/// （发布列，门带 30 口径）：[0,59,0]→{0} +
/// 废弃 59；[0,8,25,60,120]→{8,25,120}；
/// [0,5,10,14,16,20,40]→{5,10,14,16,20}（40
/// 只记候选未确认）；[200,200]→{200}（挂载
/// 复读确认）；[100,0]→{0} + 废弃 100（回落
/// 即时）。序列随 AUD-A-04 门带 15→30 改判
/// 重算；机制实证见 fix_home_header_vanish.md。
struct ScrollOffsetSanitizer {
    /// 命中门带下界：距顶量 ≥30 ⇔ compactP ≥1
    /// ⇔ 头像/胶囊命中关门（呈现后果带）。
    /// 与页眉命中阈值同值联动（AUD-A-04 改判：
    /// 旧值 15 ⇔ p≥0.5 关门、页眉 [0.5,1) 成
    /// 命中死区；阈值对齐 p<1 后关门点即满格
    /// 点，本带随之改判 30，两处勿单独改）。
    static let hitGateBand: CGFloat = 30
    static let deadband: CGFloat = 0.5
    private(set) var published: CGFloat = 0
    private var candidate: CGFloat?

    struct Output {
        var publish: CGFloat?
        var discardedPeak: CGFloat?
    }

    mutating func feed(raw: CGFloat, laidOut: Bool)
        -> Output {
        var out = Output()
        guard laidOut else { return out }
        let d = max(0, raw)
        if d < Self.hitGateBand {
            // 静止带/回落：即时发布；待确认候选被
            // 回落废弃 = 孤立毛刺，报峰值留痕。
            if let peak = candidate {
                candidate = nil
                out.discardedPeak = peak
            }
            if abs(d - published) >= Self.deadband
                || out.discardedPeak != nil {
                published = d
                out.publish = d
            }
            return out
        }
        if published >= Self.hitGateBand {
            // 带内移动：无确认、死区过滤后即时发布。
            if abs(d - published) >= Self.deadband {
                published = d
                out.publish = d
            }
            return out
        }
        // 静止带 → 命中门带跨入：两读确认。
        if candidate != nil {
            candidate = nil
            published = d
            out.publish = d
        } else {
            candidate = d
        }
        return out
    }
}

struct ListView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var weather =
        WeatherService.shared
    // 字体代次观察（fix_home_font_hub_follow）：
    // 首页字号原只剩 SwiftUI 环境 → @ScaledMetric
    // 单通道，根容器嵌套承载下类别变更的送达无
    // 在仓证据（diag_home_system_follow §1 定
    // 性）；改与编辑链同式——观察 FontHub（UIKit
    // 通知直达），epoch 一变整树重演，下方喂点
    // 由 hub 显式 traits 派生、与环境穿透脱钩。
    @ObservedObject private var fontHub = FontHub.shared
    @StateObject private var nav = NavState()
    @StateObject private var groupsCache = GroupsCache()
    /// 首页行帧通道（U5）：行 GeometryReader 回报
    /// （window 坐标），供 home.row 注册面的
    /// frameInWindow 与 P4 home_geometry 探针量
    /// 测；纯存储盒（无 @Published，写不触发重演
    /// 算，与 GroupsCache 同例），键 = memo.id。
    final class RowFrameStore: ObservableObject {
        var frames: [String: CGRect] = [:]
    }
    @StateObject private var rowFrameStore =
        RowFrameStore()
    /// 首页行注册对账盒（fix_home_row_registry）：
    /// home.row 注册/注销改由 syncRowRegistry 按
    /// 呈现行集对账单点管辖，本盒只存已管辖行
    /// 的注册 owner（id → UUID）；纯存储盒（无
    /// @Published，与 RowFrameStore 同例）。旧
    /// 制注册/注销挂在行视图的锚点 update/
    /// dismantle 上——即 List 细胞实现/拆卸时
    /// 机：新建行场景窗内未注册、删行条目残留
    /// 成幽灵行且帧永不清（0.9.64 U5 三景 +
    /// home_geometry 探针实跑实证），故废锚点
    /// 制、注册真值源改回呈现行集本身。
    final class RowRegistryStore: ObservableObject {
        var owners: [String: UUID] = [:]
    }
    @StateObject private var rowRegistryStore =
        RowRegistryStore()
    /// 搜索输入焦点 = 搜索胶囊展开态的单一真相
    /// （Web onblur 收起同构）：胶囊开合只由此派
    /// 生，任何让键盘消失的路径（回车 onSubmit、
    /// 滚动收起、离开首页、清除）都经辞焦收敛到
    /// 同一状态，不再有独立的开合标志可脱钩（旧
    /// searchOpen 标志只有清除钮一个关写者，回车
    /// 辞焦后胶囊永停展开态——用户实报）。
    @FocusState private var searchFocused: Bool

    /// 归组缓存键：归组的全部输入面——memos/manifest
    /// 版本（Library 写点同步 bump）、搜索命中集、语
    /// 言（组标题经语言包解析，切换即失效）。
    struct GroupsKey: Equatable {
        var memos: Int
        var manifest: Int
        var hits: [String]?
        var lang: String
    }

    /// 归组结果缓存（引用盒，跨 ListView 值重构存续；
    /// @StateObject 持有故须 ObservableObject，与
    /// NavState 同例——无 @Published，纯存储盒）。
    final class GroupsCache: ObservableObject {
        var key: GroupsKey?
        var value: [MemoGroup] = []
    }
    // 文字大小跟随系统 Dynamic Type（Web 分级是无系统
    // API 时的替代口径，原生走更优路）。喂点派生
    // （fix_home_font_hub_follow）：全数经 FontFactory
    // .scaledSize 以 FontHub 显式 traits 计算——与
    // @ScaledMetric 共用 UIFontMetrics 同一张缩放
    // 表、类别正确时逐值不变；刷新由上方 fontHub
    // 观察驱动，不再押 SwiftUI 环境穿透嵌套承载。
    private var groupFontSize: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var metaFontSize: CGFloat {
        FontFactory.scaledSize(12, style: .body)
    }
    private var titleFontScale: CGFloat {
        FontFactory.scaledSize(1.0, style: .body)
    }
    private var f44: CGFloat {
        FontFactory.scaledSize(44, style: .largeTitle)
    }
    private var f19: CGFloat {
        FontFactory.scaledSize(19, style: .title3)
    }
    private var f11: CGFloat {
        FontFactory.scaledSize(11, style: .caption2)
    }
    private var f10: CGFloat {
        FontFactory.scaledSize(10, style: .caption2)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革：
    // relativeTo = 被替样式本身，现为派生 style）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
    }
    // 搜索图标专用喂点（feat_home_b_tuning_
    // coverimg）：Web 搜索 SVG 展开 18 / 触发 20
    // （main.rs:190/225 区），SF 此前借 f15/f17
    // 恒小 3（批 6 线 B 候选）——图标自立喂点、
    // 与同胶囊的字段文字（f15）/触发文字解耦，
    // f15/f17 本体不动。
    private var searchIconIn: CGFloat {
        FontFactory.scaledSize(18, style: .subheadline)
    }
    private var searchIconOut: CGFloat {
        FontFactory.scaledSize(20, style: .body)
    }

    final class NavState: ObservableObject {
        @Published var dest: Dest?
        /// 编辑器转场宿主（0.9.50 呈现重构）：新建/打
        /// 开/关联打开三路呈现都经它以 UIKit push 承
        /// 载（见 MomentEditorTransition.swift）；导航
        /// 控制器由 EditorNavProbe 在根视图入窗后登记。
        let editorHost = EditorTransitionHost()
        @Published var query = ""
        /// 搜索胶囊收起来源（Diag 归因，纯记账不发
        /// 布）：程序化辞焦前由发起方写明（submit/
        /// clear/nav），系统侧辞焦（滚动收起等）走
        /// 默认 system；胶囊状态本体不存于此——由
        /// ListView 的 @FocusState 单一派生（见
        /// searchCapsule 与 fix_home_search_layout）。
        var searchCloseSrc = "system"
        @Published var expandedKeys: Set<String> = []
        /// 距顶滚动量（页眉紧凑进度 compactP 的唯一
        /// 输入）：由 HomeScrollProbe 直读承载滚动视
        /// 图的 contentOffset + adjustedContentInset
        /// 写入（fix_home_regressions_0957 替代旧基
        /// 线捕获制——基线字段 firstRowMinY 已退役
        /// 删除，零残留）。
        @Published var scrollOffset: CGFloat = 0
        /// 首页宽屏网格形态（Web 口径自带判定：宽≥768
        /// 或横屏且高≤560，与编辑页宽屏判定不同）。
        @Published var homeWide = false
        @Published var homeCols = 3
        /// 首页容器实测宽（≥1280 页眉同轴约束用，
        /// C-A4；0 = 未量测、页眉回退 20）。
        @Published var homeW: CGFloat = 0
    }

    /// 栈内目的地（0.9.50 起只剩设置）：编辑器呈现已
    /// 移交 EditorTransitionHost 的 UIKit push，旧
    /// .editor 目的地退役删除（零残留）。
    enum Dest: Identifiable {
        case settings
        var id: String { "settings" }
    }

    var visibleMemos: [MemoItem] {
        guard let hits = library.searchHits else {
            return library.memos
        }
        return library.memos.filter { hits.contains($0.id) }
    }

    struct MemoGroup: Identifiable {
        let id: String
        let title: String
        let memos: [MemoItem]
        // 附件清单名表/MIME 表（组装时由 ListView
        // 注入，图文卡判定按清单判图需要：名兜底、
        // MIME 优先）。
        let manifestNames: [String: String]
        let manifestTypes: [String: String]
        // 图/文分区在组装时一次算清（存量属性）：
        // 此前 images/texts 为计算属性，ListView
        // 每次 body 求值对每组各访问两次（sublist
        // 实参 + isEmpty 检查），每次访问都对全组
        // 备忘重跑 hasImageShape（块扫描 + hasCover
        // 全树探针）——单次 body 即 4 趟全库节点遍
        // 历，且新建点按的同一轮更新里正撞上（转
        // 场首帧前的主线程长尾，见 fix_new_note_
        // transition）。分区口径与原计算属性逐项
        // 等价（同谓词、同序）。
        let images: [MemoItem]
        let texts: [MemoItem]

        init(id: String, title: String,
             memos: [MemoItem],
             manifestNames: [String: String],
             manifestTypes: [String: String]) {
            self.id = id
            self.title = title
            self.memos = memos
            self.manifestNames = manifestNames
            self.manifestTypes = manifestTypes
            var imgs: [MemoItem] = []
            var txts: [MemoItem] = []
            for m in memos {
                if m.hasImageShape(names: manifestNames,
                                   types: manifestTypes) {
                    imgs.append(m)
                } else {
                    txts.append(m)
                }
            }
            images = imgs
            texts = txts
        }
    }

    /// 归组（0.9.48 根治 S1 的趟基数）：按输入版本读
    /// 缓存——body 每趟重演算时版本未变直接回缓存，
    /// 不再逐篇重跑日期解析与封面探针；版本一变才
    /// 整组重装一趟（assembleGroups）。旧实现是 body
    /// 内计算属性：转场窗内点按发布与头像缓存发布
    /// 各引爆一趟全库重算（T2/T7，第二轮排查定案）。
    var groups: [MemoGroup] {
        let key = GroupsKey(
            memos: library.memosVersion,
            manifest: library.manifestVersion,
            hits: library.searchHits,
            lang: langStore.code)
        if groupsCache.key == key {
            return groupsCache.value
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        let value = assembleGroups()
        if library.createTraceActive {
            let ms = Int((CFAbsoluteTimeGetCurrent()
                - t0) * 1000)
            library.createTraceListPasses += 1
            library.createTraceListMs += ms
            DiagLog.shared.log(.info,
                "CREATE listpass "
                + "n=\(library.createTraceListPasses) "
                + "ms=\(ms)")
        }
        groupsCache.key = key
        groupsCache.value = value
        return value
    }

    /// 归组按 createdAt（Web 口径）：置顶/今天/昨天/过去
    /// 7天/过去30天/{m}月（同年）/{y}年（跨年）。
    private func assembleGroups() -> [MemoGroup] {
        let pinned = visibleMemos.filter { $0.pinned }
        let rest = visibleMemos.filter { !$0.pinned }
        var out: [MemoGroup] = []
        if !pinned.isEmpty {
            out.append(MemoGroup(
                id: "pinned", title: Lang.t("group.pinned"),
                memos: pinned,
                manifestNames: library.attachmentNames,
                manifestTypes: library.attachmentTypes))
        }
        let cal = Calendar.current
        let now = Date()
        // 归组键与语言无关（组 id / 展开键在语言切换
        // 前后稳定），标题在组装时经语言包解析。
        func bucket(_ d: Date) -> String {
            let days = cal.dateComponents(
                [.day], from: cal.startOfDay(for: d),
                to: cal.startOfDay(for: now)).day ?? 999
            if days <= 0 { return "today" }
            if days == 1 { return "yesterday" }
            // 边界含端点（H1）：Web section_label 与
            // 归档原版两真源同为 diff ≤7 入「过去
            // 7天」、≤30 入「过去30天」；此前 <7/<30
            // 把恰 7/30 天整的备忘错分下一档。
            if days <= 7 { return "week" }
            if days <= 30 { return "month" }
            let y = cal.component(.year, from: d)
            if y == cal.component(.year, from: now) {
                return "m-\(cal.component(.month, from: d))"
            }
            return "y-\(y)"
        }
        func bucketTitle(_ key: String) -> String {
            switch key {
            case "today": return Lang.t("group.today")
            case "yesterday":
                return Lang.t("group.yesterday")
            case "week": return Lang.t("group.week")
            case "month": return Lang.t("group.month")
            default:
                if key.hasPrefix("m-") {
                    return Lang.tf(
                        "group.month_of_year",
                        ["m": String(key.dropFirst(2))])
                }
                return Lang.tf(
                    "group.year",
                    ["y": String(key.dropFirst(2))])
            }
        }
        // 组序 = 扫描遇见序（审计二轮小差 6）：Web
        // build_groups 按标签遇见序成组、归档
        // groupedItems 同口径。rest 沿库序（置顶
        // 在前、其余 updatedAt 倒序）扫描，桶按首
        // 次遇见的先后成序——常态下与时序桶序一
        // 致；编辑旧篇时其 createdAt 桶随扫描位被
        // 顶到前面，与两真源一致。此前固定桶序在
        // 该场景分叉。
        var byBucket: [String: [MemoItem]] = [:]
        var names: [String] = []
        for m in rest {
            let b = bucket(m.bucketDate)
            if byBucket[b] == nil { names.append(b) }
            byBucket[b, default: []].append(m)
        }
        for name in names {
            if let g = byBucket[name], !g.isEmpty {
                out.append(MemoGroup(
                    id: name, title: bucketTitle(name),
                    memos: g,
                    manifestNames: library.attachmentNames,
                    manifestTypes: library.attachmentTypes))
            }
        }
        return out
    }

    // 首页形态对齐 Web 原版：自定义页眉（右上玻璃动作钮 +
    // 34/800 大标题）+ 玻璃搜索胶囊 + 新建卡 + 分组胶囊卡。
    // 滚动/左滑用原生 List（无 Section，梯子定案禁区）。
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                if nav.homeWide {
                    gridHome
                } else {
                List {
                    spacerRow
                    if library.isReadOnly {
                        readonlyBannerRow
                    }
                    if !library.notice.isEmpty {
                        noticeRow
                    }
                    if !library.loadFailed && !library.isReadOnly {
                        newCardRow
                    }
                    ForEach(groups) { group in
                        // 首组头顶距走动态规则（紧邻
                        // 行随横幅/notice/loadFailed
                        // 变，AUD-A-08）；后续组头紧
                        // 邻恒为前组末卡（bottom 3）、
                        // 同式算得 25（见 groupHeader）。
                        groupHeader(
                            group.title,
                            topInset: HomeHeaderMath
                                .firstGroupTopInset(
                                    aboveBottomInset:
                                        group.id
                                            == groups.first?.id
                                        ? firstGroupAboveBottomInset
                                        : 3))
                        sublist(group: group, kind: "img",
                                memos: group.images)
                        if !group.images.isEmpty
                            && !group.texts.isEmpty {
                            // 图/文子列间隔（C-A3，账
                            // 面 2026-11-27 二次核正，
                            // fix_home_regressions_
                            // 0957）：Web 交界逐项 =
                            // .img-card margin-bottom
                            // 0（其在 .swipe-wrapper
                            // 内恒为末子、:last-child
                            // 归零）+ .swipe-wrapper
                            // margin-bottom 6 + .gap-
                            // 16 高 16 = 卡缘到卡缘
                            // 22（base.css:118/191-
                            // 192/205，main.rs gap-16
                            // 插入点）。旧账「margin
                            // 24 + gap 16 = 40」误把
                            // .list-group 的组间
                            // margin-bottom 24 记到
                            // 子列交界上、本行据此定
                            // 高 34——0.9.57 的 insets
                            // 归零只治了默认继承段，
                            // 账面本身多记 18，用户
                            // 装机仍报偏大。原生合成
                            // = 上卡 inset 3 + 本行
                            // 16 + 下卡 inset 3 = 22：
                            // insets 3+3 顶 Web 的
                            // wrapper margin 6（与子
                            // 列内卡间距同值同源），
                            // 本行只补 gap-16 本体
                            // （高度见下改判）。本行
                            // 须显式零
                            // insets：0.9.36 落码时
                            // 漏写，系统默认 insets
                            // 被静默继承（纵向合计
                            // 32），实测合成 72——
                            // 用户 0.9.56 实报（定案
                            // fix_home_card_spacing.
                            // md）。本 List 全行显式
                            // 声明 insets、零默认依
                            // 赖，由 verify F30-13 计
                            // 数锁守；合成值由 F30-14
                            // 锚。改判（用户 2026-
                            // 11-27 真机观感裁定，
                            // fix_home_grid_land-
                            // scape）：卡缘到卡缘
                            // 22 → 12，覆盖 Web
                            // parity 的 22（上账留
                            // 痕不删）；本行高按新
                            // 账反推 = 12 − 3 − 3
                            // = 6。同子列内卡间距
                            // （insets 3+3 = 6）与
                            // 网格 gap 14 不在此裁
                            // 定面、未动。
                            Color.clear
                                .frame(height: 6)
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                        sublist(group: group, kind: "txt",
                                memos: group.texts)
                    }
                    if !visibleMemos.isEmpty {
                        // 列表底部留白（C-A8）：末卡
                        // inset 3 + 本行 17 = 20（Web
                        // .container padding-bottom）。
                        Color.clear
                            .frame(height: 17)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    // 空态就绪门（fix_splash_flash_
                    // sequence）：未 didLoad 时空态不
                    // 可达——加载中与真空库是两件事，
                    // 首帧起只呈页眉与底色，杜绝间隙
                    // 帧露出「空库」假象（宽屏 grid
                    // Empty 同门）。
                    if visibleMemos.isEmpty
                        && library.didLoad {
                        emptyRow
                    }
                }
                // 最小行高归零（fix_home_spacer_
                // minrow）：List 的 defaultMinList-
                // RowHeight（名义 44、随 Dynamic
                // Type 缩放，真机 ≈52.4）会把一切
                // 矮行槽钳到该值——0.9.68 真机实
                // 测（桥 home_geometry 探针 + 用
                // 户截图同组对读）：组内图/文间隔
                // 行设计 6 被钳成 52.47（卡到卡
                // 58.47 ≠ F30-14 账面 12）、组头
                // 行 45.5 被钳成 ≈52.3（跨组
                // 58.33 ≠ 账面 51.5）、底部留白
                // 行 17 被钳成 52.47（末卡下
                // ≈55.5 ≠ C-A8 账面 20）、notice/
                // 横幅行同钳。本 List 全行高均由
                // insets + 内容显式合成（F30-13
                // 零默认依赖），最小行高是唯一未
                // 声明的系统默认——在此单点归
                // 零，全行按设计高落位；锁 verify
                // F30-25，定因与全行对账见
                // docs/reports/fix_home_spacer_
                // minrow.md。
                .environment(\.defaultMinListRowHeight, 0)
                .listStyle(.plain)
                .scrollDismissesKeyboard(.interactively)
                .scrollContentBackground(.hidden)
                }
                header
                if library.pendingDeletion != nil {
                    undoToast
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity,
                               alignment: .bottom)
                }
            }
            // 自检驱动注册（U5）：首页根面——状态
            // 读（搜索/命中/紧凑派生/目的地/空态/
            // 待删）与动作同体（focusSearch =
            // activateSearch 具名入口、setText =
            // 搜索字段 Binding 的 set 同式、行动作
            // 见 home.row）；closeDest 为导航绑定
            // 写（系统返回的等价写面，非业务动作）。
            .background(UITestAnchor(
                providesFrame: false) {
                UITestSurfaceEntry(
                    id: "home.view", kind: "page",
                    instance: "-",
                    actions: [
                        "focusSearch": { _ in
                            activateSearch()
                        },
                        "blurSearch": { _ in
                            nav.searchCloseSrc = "system"
                            searchFocused = false
                        },
                        "submitSearch": { _ in
                            nav.searchCloseSrc = "submit"
                            searchFocused = false
                        },
                        "tapAvatar": { _ in
                            resignSearch()
                            nav.dest = .settings
                        },
                        "closeDest": { _ in
                            nav.dest = nil
                        },
                        "undoDelete": { _ in
                            library.undoDeletion()
                        },
                    ],
                    state: [
                        "query": { nav.query },
                        "searchFocused": {
                            searchFocused
                                ? "true" : "false"
                        },
                        "hitsActive": {
                            library.searchHits != nil
                                ? "true" : "false"
                        },
                        "hitsCount": {
                            library.searchHits.map {
                                "\($0.count)"
                            } ?? ""
                        },
                        "visibleCount": {
                            "\(visibleMemos.count)"
                        },
                        "totalCount": {
                            "\(library.memos.count)"
                        },
                        "compactP": {
                            "\(HomeHeaderMath.compactP(forOffset: nav.scrollOffset))"
                        },
                        "scrollOffset": {
                            "\(nav.scrollOffset)"
                        },
                        "wide": {
                            nav.homeWide
                                ? "true" : "false"
                        },
                        "cols": { "\(nav.homeCols)" },
                        "dest": { nav.dest?.id ?? "" },
                        "avatarShown": { "true" },
                        "emptyShown": {
                            (visibleMemos.isEmpty
                             && library.searchHits != nil)
                                ? "true" : "false"
                        },
                        "emptyLibrary": {
                            library.memos.isEmpty
                                ? "true" : "false"
                        },
                        "pendingDeletionId": {
                            library.pendingDeletion?.id
                                ?? ""
                        },
                        "readOnly": {
                            library.isReadOnly
                                ? "true" : "false"
                        },
                        "noticeShown": {
                            !library.notice.isEmpty
                                ? "true" : "false"
                        },
                    ],
                    setText: { q in
                        nav.query = q
                        library.search(q)
                    })
            })
            // 行注册对账触发（fix_home_row_
            // registry）：在位即对账一次，其后呈
            // 现行集签名一变即对账（签名 = 呈现
            // 行 id/形态/判图串，见 rowSyncSigna-
            // ture）；离场全注销。注册真值不经
            // 行视图生命周期。
            .onAppear { syncRowRegistry() }
            .onChange(of: rowSyncSignature) { _ in
                syncRowRegistry()
            }
            .onDisappear { clearRowRegistry() }
            .animation(.spring(response: 0.28,
                               dampingFraction: 0.86),
                       value: library.pendingDeletion?.id ?? "")
            // 搜索胶囊状态迁移打点（展开/回缩各一
            // 行、回缩带来源）：供桥 diag_tail 复核
            // 「键盘消失 ⇒ 胶囊回缩」的同源关系。
            .onChange(of: searchFocused) { open in
                if open {
                    DiagLog.shared.log(.info,
                        "APP search capsule open")
                } else {
                    DiagLog.shared.log(.info,
                        "APP search capsule close src="
                        + nav.searchCloseSrc)
                    nav.searchCloseSrc = "system"
                }
            }
            // 页眉紧凑态迁移打点（fix_home_regres-
            // sions_0957，与编辑页 dockflip 同式）：
            // 头像/胶囊的可见与命中全由 compactP 决
            // 定，其迁移必须在 Diag 可判读——旧基线
            // 制下紧凑态为何卡死无一行证据。此后判
            // 读：静止于顶应恒为 compact 0；出现
            // compact 1 先看同窗 scrollprobe attach
            // 行与 offset 值再定性。
            .onChange(of: compactP >= 1) { c in
                DiagLog.shared.log(.info,
                    "APP home compact \(c ? 1 : 0) "
                    + "offset=\(Int(nav.scrollOffset))")
            }
            // 静止带边沿打点（fix_home_header_van-
            // ish 补全判读面）：旧打点只有满紧凑
            // 0↔1 一条边，中间带（距顶 1–29、消毒
            // 两读确认区；AUD-A-04 前此带后半段
            // 为命中死区）迁移无任何留痕——用户
            // 复报「偶尔不见」时无从
            // 分型。本行记 compactP 离/入 0 的边
            // 沿（带当时距顶量）：静止于顶应恒无
            // 本行；出现 0->p 先看同窗 scrollprobe
            // spike discarded 行有无再定性（有 =
            // 毛刺已被消毒挡下、呈现异常另有其
            // 因；无且 offset 大 = 真滚动或探针
            // 目标漂移）。
            .onChange(of: compactP == 0) { atTop in
                DiagLog.shared.log(.info,
                    "APP home compactband "
                    + (atTop ? "->0" : "0->p")
                    + " offset=\(Int(nav.scrollOffset))")
            }
            .overlay {
                // 首页宽屏判定量测（Web 口径）：宽≥768
                // 或横屏且高≤560 进网格；列数 ≥1280 四列。
                GeometryReader { geo in
                    Color.clear
                        .onAppear { syncHomeSize(geo.size) }
                        .onChange(of: geo.size) { s in
                            syncHomeSize(s)
                        }
                }
                .allowsHitTesting(false)
            }
            .background(T.bg)
            // 转场宿主的导航控制器登记（0.9.50）：探针
            // 入窗后沿响应链找到本 NavigationStack 的
            // UINavigationController 交给宿主，此后编
            // 辑器呈现由宿主以 UIKit push 承载。
            .background(EditorNavProbe { nc in
                nav.editorHost.attach(navController: nc)
                // 桥导航通道接线（U0 地基，与 attach
                // 同点位、幂等）：桥侧经通道请求开/关
                // 编辑器，走宿主 pushEditor 正规路径；
                // 安全模式下本视图不构建、通道恒未接线。
                BridgeNavigationChannel.shared.wire(
                    host: nav.editorHost,
                    library: library) { item in
                    openLinkedMemo(item)
                }
                // 在席边界辞焦接线（fix_home_regres-
                // sions_0957，与上同点位、幂等覆盖）：
                // 编辑器会话开始（seat 是手指/桥/关联
                // 全部呈现路径的单点）即收敛搜索焦
                // 点——桥路径直调宿主 push、不经首页
                // 各辞焦点，焦点若残存于编辑器之下，
                // 返回时被 SwiftUI 焦点系统重新施加、
                // 首页无点按自弹键盘（S1）。不变量在
                // 会话边界收口，不逐路径补辞焦。
                EditorSeatRegistry.shared.onSeatChange = {
                    seated in
                    if seated { resignSearch(src: "seat") }
                }
            })
            // 首页滚动探针接线（fix_home_regres-
            // sions_0957）：距顶滚动量直读滚动视图
            // 真值写 nav.scrollOffset（compactP 唯
            // 一输入），见 HomeScrollProbe。
            .background(HomeScrollProbe { d in
                noteHomeScrolled(d)
            })
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: Binding(
                get: { nav.dest != nil },
                set: { if !$0 { nav.dest = nil } })) {
                switch nav.dest {
                case .settings:
                    SettingsView(library: library)
                case nil:
                    EmptyView()
                }
            }
            .onAppear {
                Library.markScene(LaunchStep.sceneHome)
                library.markFirstFrame()
                if library.memos.isEmpty { library.load() }
                // S13 guard 点：指令点名天气自动刷新
                // 即跳过（天气块走既有缓存/手动刷新）。
                if OpsDirectives.cached().isDisabled(
                    OpsStep.weatherRefresh) {
                    DiagLog.shared.logOnce(
                        "ops-skip-weather", .info,
                        "OPS skip step="
                        + OpsStep.weatherRefresh)
                } else {
                    WeatherService.shared.refreshIfNeeded()
                }
            }
        }
    }

    /// 首页滚动送达（HomeScrollProbe 出口单点）：
    /// 距顶量喂页眉紧凑派生；同点送状态栏引擎重
    /// 估——带下内容随滚动变（卡片穿行带区），答
    /// 案须跟带下实景（fix_statusbar_band_
    /// content）。
    private func noteHomeScrolled(_ d: CGFloat) {
        nav.scrollOffset = d
        StatusBarEngine.shared.inputChanged()
    }

    private func syncHomeSize(_ s: CGSize) {
        if s.width != nav.homeW { nav.homeW = s.width }
        let wide = s.width >= 768
            || (s.width > s.height && s.height <= 560)
        if wide != nav.homeWide {
            nav.homeWide = wide
            // 形态切换 = 承载滚动视图整体替换：距顶
            // 量归零，新容器由 HomeScrollProbe 重挂
            // 后直读其真值（无基线可重捕，fix_home_
            // regressions_0957）。
            nav.scrollOffset = 0
        }
        let cols = s.width >= 1280 ? 4 : 3
        if cols != nav.homeCols { nav.homeCols = cols }
    }

    /// 离开首页前的搜索辞焦（Web input 失焦即收
    /// 起胶囊的同构点）：打开/新建备忘、进设置都经
    /// 此收敛——辞焦后胶囊由焦点派生自动回缩、查
    /// 询词保留（与 Web 一致）。来源记账供 Diag
    /// 归因（见 body 的 onChange 打点）。src 区分
    /// 调用面：手指路径（新建/打开/头像/紧凑标题）
    /// 用缺省 nav；在席边界（EditorSeatRegistry
    /// onSeatChange 钩子，覆盖桥直调宿主 push 等不
    /// 经手指路径的呈现）用 seat——两面共用同一收
    /// 敛本体，不另立第二套辞焦（fix_home_regres-
    /// sions_0957）。
    private func resignSearch(src: String = "nav") {
        if searchFocused {
            nav.searchCloseSrc = src
            searchFocused = false
        }
    }

    /// 搜索展开具名入口（手指点按与 U5 驱动共用
    /// 同一闭包）：点按到达即记 tap 行——与 body
    /// onChange 的 open/close 行构成三段定位（无
    /// tap = 命中未达；有 tap 无 open = 置焦未立；
    /// 有 open 无 close = 辞焦链断）。置焦的目标
    /// 字段恒在层级（searchCapsule 常驻层），请
    /// 求不因目标缺席被吞（fix_search_tap_dead）。
    private func activateSearch() {
        DiagLog.shared.log(.info,
            "APP search capsule tap")
        searchFocused = true
    }

    /// 新建入口收敛（0.9.50）：四处新建（窄屏空态/新
    /// 建行/宽屏新建卡/宽屏空态）原为同形态五步散写，
    /// 收敛于此——建篇 → 模型 → 落焦意图 → 宿主呈现。
    /// 整个回合包在 disablesAnimations 事务里：新篇入
    /// 列的 List 差分插入不带任何动画，杜绝行插入动
    /// 画与编辑器转场同窗共演（呈现重构定案项）；呈
    /// 现本体经宿主 UIKit push（pushEditor 内记
    /// CREATE dest 戳，时点与旧置位点同回合）。
    private func createAndOpen() {
        // 只读入口守卫（救援完整性批，P2-5）：新建
        // 四路收敛于此，只读态一律拦截 + 提示。
        guard !library.readonlyEntryBlocked("create")
        else { return }
        resignSearch()
        var tx = Transaction(animation: nil)
        tx.disablesAnimations = true
        withTransaction(tx) {
            let item = library.create()
            let ed = EditorModel(item: item, library: library)
            ed.wantsInitialFocus = true
            nav.editorHost.pushEditor(ed, kind: "create") {
                item in openLinkedMemo(item)
            }
        }
    }

    /// 打开既有篇（行/卡点按与右键菜单同路）。
    private func openMemo(_ memo: MemoItem) {
        // 只读入口守卫（救援完整性批，P2-5）：列表
        // 卡/网格卡/搜索结果点按与菜单「打开」全经
        // 此漏斗，只读态一律拦截 + 提示，不进编辑页。
        guard !library.readonlyEntryBlocked("open")
        else { return }
        resignSearch()
        nav.editorHost.pushEditor(
            EditorModel(item: memo, library: library),
            kind: "open") { item in
            openLinkedMemo(item)
        }
    }

    /// 编辑器内关联打开（反链/wiki）：宿主以无动画替
    /// 换栈顶承载（旧同层换 dest 的等价形态）。
    private func openLinkedMemo(_ item: MemoItem) {
        nav.editorHost.replaceTopEditor(
            EditorModel(item: item, library: library)) {
            next in openLinkedMemo(next)
        }
    }

    /// 列表首行占位（悬浮页眉的高度补偿）：纯占
    /// 位行——旧版兼作滚动探针本体（几何首读定基
    /// 线）的职责已随基线制退役移交 HomeScroll-
    /// Probe（fix_home_regressions_0957），本行不
    /// 再带任何量测。
    /// 占位账（2026-11-27 复核，fix_home_search_
    /// layout 线 B）：首卡顶目标 = 头像底（顶距 7
    /// + 头像 72 = 79）+ Web 头像下间距 56（.page-
    /// title 底 padding 10 + .container 顶 padding
    /// 46，base.css:76-88/108）= safe+135；本行
    /// 132 + 首行 top inset 3 = 135。旧值 88 只补
    /// 页眉框 82 + 6，头像下间距被吃掉 44 —— 新建
    /// 卡几乎贴着页眉（用户实报「快顶到顶」）；悬
    /// 浮结构本身是 0.9.23 定案、保留，吃掉的纯间
    /// 距段在此补回。网格态占位行同账、值 135
    /// （网格无首行 inset，见 gridHome 注记）。

    /// 首组头紧邻行 bottom inset（AUD-A-08 动态
    /// 规则的唯一输入）：按 body 行序自组头向上
    /// 穷尽——新建卡在位（条件与 body 字面同
    /// 源）时紧邻恒为新建卡（bottom 3）；否则
    /// notice 行在横幅行之下、紧邻组头（6）；
    /// 再否则横幅行（6）；皆无 = loadFailed
    /// 态占位行紧邻（0）。行 bottom 值与各行
    /// 定义单点同源，verify [57] 由定义处提
    /// 取实测值喂量测断言、不另抄数。
    private var firstGroupAboveBottomInset: CGFloat {
        if !library.loadFailed && !library.isReadOnly {
            return 3
        }
        if !library.notice.isEmpty { return 6 }
        if library.isReadOnly { return 6 }
        return 0
    }

    private var spacerRow: some View {
        Color.clear
            .frame(height: 132)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets())
    }

    private var noticeRow: some View {
        Text(library.notice)
            .font(.system(size: f12))
            .foregroundStyle(T.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: 20,
                                      bottom: 6, trailing: 20))
    }

    /// 只读横幅内容（S4，列表/宽屏共用）：常驻告知
    /// + 回安全模式页出口。退出只读的唯一路径 =
    /// 回页后点「尝试正常启动」（prepareNormalStart
    /// 复位），横幅本身不提供切可写钮（防误触）。
    private var readonlyBannerContent: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .font(.system(size: f11))
                .foregroundStyle(T.warning)
            Text(Lang.t("rescue.readonly_banner"))
                .font(.system(size: f12, weight: .bold))
                .foregroundStyle(T.textMain)
            Spacer(minLength: 0)
            Button(Lang.t("rescue.enter")) {
                library.exitReadOnlyToRescue()
            }
            .font(.system(size: f12, weight: .bold))
            .foregroundStyle(T.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var readonlyBannerRow: some View {
        readonlyBannerContent
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: 20,
                                      bottom: 6, trailing: 20))
    }

    /// 顶部渐变罩：页面底色自上而下渐隐（纯色渐变、
    /// 无材质色差、无硬下边），罩住悬浮页眉下方穿行
    /// 的列表内容与状态栏区——用户要的「渐变模糊」
    /// 观感由胶囊自身玻璃 + 此罩共同承担。
    /// 紧凑进度：scrollY/30（Web 口径）；纯函数单
    /// 源 HomeHeaderMath（fix_home_header_vanish：
    /// 硬不变量与逐档期望见其定义处）。
    private var compactP: CGFloat {
        HomeHeaderMath.compactP(
            forOffset: nav.scrollOffset)
    }

    // 页眉（Web 口径）：左侧 72 头像即标题区（点进设置，
    // 无大文本标题）+ 右侧 66 高两态搜索胶囊；滚动紧凑
    // 时头像渐缩淡出、搜索隐藏、中央出现「此刻」胶囊。
    private var header: some View {
        ZStack {
            HStack(alignment: .top, spacing: 12) {
                Button {
                    resignSearch()
                    nav.dest = .settings
                } label: {
                    AvatarView(size: 72)
                }
                // 头像淡出口径（Web 真值）：区间内只降
                // 至 0.7 + 上移 4，进度满才整隐——此前
                // 全程淡没与小标题浮现叠加成整块顶栏
                // 被「换掉」的硬切感。
                .scaleEffect(1 - 0.45 * compactP,
                             anchor: .leading)
                .offset(y: -4 * compactP)
                .opacity(compactP >= 1
                         ? 0 : 1 - 0.3 * compactP)
                // 命中阈值对齐 Web（AUD-A-04）：
                // 头像/搜索在 p<1 全程可点、紧凑
                // 胶囊 p≥1 接管——旧阈值 0.5 令
                // p∈[0.5,1) 三件皆不可点成死区；
                // Sanitizer 命中门带同步改判 30
                // （两处同值联动，见彼处注）。
                .allowsHitTesting(compactP < 1)
                Spacer()
                searchCapsule
                    .opacity(1 - compactP)
                    .allowsHitTesting(compactP < 1)
                    // 搜索展开/收起交叉淡入（M5）：动
                    // 画值 = 焦点派生展开态（单一真相）。
                    .animation(.easeInOut(duration: 0.2),
                               value: searchFocused)
            }
            // 「此刻」小标题（Web 真值）：进度满才出现
            // （Web 为 visibility 阈值切换），呈现加
            // 180ms 淡入（系统惯例）；此前全程半透明
            // 淡入，玻璃胶囊半透态最显「脏」，是硬切
            // 感知的落点。
            Button {
                resignSearch()
                nav.dest = .settings
            } label: {
                CompactTitle(text: Lang.t("app.title"))
            }
            // 纵向顶对齐（C-A2）：Web 胶囊 fixed top =
            // safe+7 与头像行顶同线；原先在 82 高页眉
            // 框内双轴居中、低约 21–25pt。
            .frame(maxHeight: .infinity, alignment: .top)
            .opacity(compactP >= 1 ? 1 : 0)
            .allowsHitTesting(compactP >= 1)
            .animation(.easeOut(duration: 0.18),
                       value: compactP >= 1)
        }
        // ≥1280 页眉同轴（C-A4，Web W-4 定案）：横内
        // 距 = (W−1240)/2 与网格容器边框盒同轴；未满
        // 或未量测时 20（1280 时恰 20、无缝衔接）。
        .padding(.horizontal, nav.homeW >= 1280
            ? (nav.homeW - 1240) / 2 : 20)
        .padding(.top, 7)
        .frame(height: 82)
    }

    /// 搜索胶囊二态（展开 ⟺ 搜索字段持焦，单一真
    /// 相派生）：展开态 = Web .glass-search-panel
    /// （overlay 档、高 66、padding 0/14、gap 8、
    /// 图标随正文色）；回车经 onSubmit 辞焦收起、
    /// 查询词保留续滤（Web onblur 同口径）；清除
    /// 钮为原生增强（清词 + 辞焦同收）。
    /// 结构（fix_search_tap_dead 根治）：常驻层
    /// （字段恒在层级）+ 触发层（收起态真 Button
    /// 覆盖）——分支条件不得是焦点本身：点按同
    /// 事务置焦并条件插入字段时，焦点请求因目标
    /// 缺席被吞、FocusState 回滚、分支随之塌回，
    /// 点按净效果为零（0.9.56 真机实报；与标题
    /// 胶囊 0.9.54 已 proven 的同型故障同构，其
    /// 根治同为字段常驻）。常驻层字段宽由焦点派
    /// 生（0↔140），层命中与焦点同源（收起不可
    /// 命中、展开才可命中）。
    private var searchCapsule: some View {
        ZStack(alignment: .leading) {
            // 常驻层（展开面）：字段恒在层级，置焦
            // 请求永远有活目标。
            HStack(spacing: 0) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: searchIconIn,
                                  weight: .medium))
                    .foregroundStyle(T.textMain)
                    .padding(.trailing, 8)
                TextField(Lang.t("search.placeholder"),
                          text: Binding(
                    get: { nav.query },
                    set: { nav.query = $0
                           library.search($0) }))
                    .font(.system(size: f15))
                    .frame(width: searchFocused ? 140 : 0,
                           height: 40)
                    .focused($searchFocused)
                    .onSubmit {
                        nav.searchCloseSrc = "submit"
                        searchFocused = false
                    }
                    .accessibilityHidden(!searchFocused)
                if !nav.query.isEmpty {
                    Button {
                        nav.query = ""
                        library.search("")
                        nav.searchCloseSrc = "clear"
                        searchFocused = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(T.textSecondary)
                    }
                    .padding(.leading, 8)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 66)
            .overlayCard(radius: Radius.pill)
            .opacity(searchFocused ? 1 : 0)
            .allowsHitTesting(searchFocused)
            // 触发层（收起面）：点按走具名入口
            // activateSearch（手指与驱动共用同一
            // 闭包），字段不在此分支内。
            if !searchFocused {
                Button {
                    activateSearch()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: searchIconOut,
                                          weight: .medium))
                        Text(Lang.t("search.trigger"))
                            .font(.system(size: groupFontSize))
                            .tracking(-0.1)
                            .foregroundStyle(T.glassLabel)
                    }
                    .foregroundStyle(T.textSecondary)
                    .padding(.horizontal, 18)
                    .frame(height: 66)
                    .glassControl(radius: Radius.pill)
                }
                .buttonStyle(CardPressStyle())
                .transition(.opacity)
            }
        }
    }

    /// 组内子列（先图后文）：>2 折叠——首卡 meta 带
    /// 「▼ 展开 N 条」、展开后末卡带「▲ 收起」（Web 口径）。
    /// 子列折叠派生单点（fix_home_row_registry）：
    /// shown/ folded 的唯一出处——List 子列、网
    /// 格子列与行注册对账（shownRows）三方同
    /// 消费，杜绝「渲染一套、注册一套」的分叉
    /// （旧制注册随行视图走、与折叠派生无关，
    /// 是行面与模型脱钩的一半根源）。
    private func shownInSublist(
        group: MemoGroup, kind: String,
        memos: [MemoItem]
    ) -> (shown: [MemoItem], folded: Bool) {
        let key = "\(group.id)-\(kind)"
        let expanded = nav.expandedKeys.contains(key)
        let folded = memos.count > 2 && !expanded
        return (folded ? Array(memos.prefix(1))
            : memos, folded)
    }

    /// 呈现行集：与 body 渲染逐项同序同集（组
    /// 序 → 组内图子列 → 文子列，折叠经
    /// shownInSublist 同点收窄）；注册对账的唯
    /// 一真值源。
    private var shownRows: [(memo: MemoItem,
                             isImage: Bool,
                             form: String)] {
        let form = nav.homeWide ? "grid" : "list"
        var out: [(MemoItem, Bool, String)] = []
        for group in groups {
            for m in shownInSublist(
                group: group, kind: "img",
                memos: group.images).shown {
                out.append((m, true, form))
            }
            for m in shownInSublist(
                group: group, kind: "txt",
                memos: group.texts).shown {
                out.append((m, false, form))
            }
        }
        return out
    }

    /// 对账签名：呈现行集的 id/形态/判图串——
    /// 集变、形态切换（宽窄）、判图迁移（图↔
    /// 文子列）任一发生即变；标题/置顶/封面变
    /// 化不入签名（状态闭包现查模型，不靠重注
    /// 册保鲜）。
    private var rowSyncSignature: String {
        shownRows.map {
            "\($0.memo.id)|\($0.form)|"
                + "\($0.isImage ? 1 : 0)"
        }.joined(separator: ",")
    }

    /// 行面状态/动作的模型现查（注册条目闭包
    /// 恒经此读活值，不吃注册时刻的备忘快照）。
    private func liveMemo(_ id: String)
        -> MemoItem? {
        library.memos.first { $0.id == id }
    }

    /// home.row 条目构造单点（fix_home_row_
    /// registry）：动作与左滑菜单/网格菜单同
    /// 体（resignSearch + 模型单点、open 经
    /// openMemo 漏斗），与旧锚点条目逐项等
    /// 价，唯状态/动作改经 liveMemo 现查、
    /// frameInWindow 仍读行帧通道。
    private func makeRowEntry(
        _ row: (memo: MemoItem, isImage: Bool,
                form: String)
    ) -> UITestSurfaceEntry {
        let id = row.memo.id
        var state: [String: () -> String] = [
            "form": { row.form },
            "isImage": {
                liveMemo(id).map {
                    $0.hasImageShape(
                        names: library.attachmentNames,
                        types: library.attachmentTypes)
                        ? "true" : "false"
                } ?? ""
            },
            "pinned": {
                liveMemo(id).map {
                    $0.pinned ? "true" : "false"
                } ?? ""
            },
            "title": { liveMemo(id)?.title ?? "" },
            "coverFileId": {
                liveMemo(id).map {
                    $0.coverPair(
                        names: library.attachmentNames,
                        types: library.attachmentTypes).0
                        ?? ""
                } ?? ""
            },
        ]
        if row.form == "list" {
            // 行卡圆角派生回读（HOM-17）：与旧
            // 列表行条目同键同值（Radius.cardL）。
            state["radius"] = { "\(Radius.cardL)" }
        }
        return UITestSurfaceEntry(
            id: "home.row", kind: "row",
            instance: id,
            frameInWindow: {
                rowFrameStore.frames[id]
            },
            actions: [
                "pin": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    resignSearch()
                    library.togglePin(m)
                },
                "delete": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    resignSearch()
                    library.softRemove(m)
                },
                "open": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    openMemo(m)
                },
            ],
            state: state)
    }

    /// 单行注销（注册与帧同点收口）：条目摘除
    /// 的同一笔把行帧清掉——帧不再有独立于注
    /// 册面的寿命（旧制帧永不清是幽灵行带帧
    /// 污染 home_geometry 量测的直接通道）。
    private func unregisterRow(_ id: String) {
        if let owner =
            rowRegistryStore.owners[id] {
            UITestRegistry.shared.unregister(
                owner: owner)
            rowRegistryStore.owners[id] = nil
        }
        rowFrameStore.frames[id] = nil
    }

    /// 注册对账（fix_home_row_registry 单点）：
    /// 管辖集与呈现行集对齐——集外注销（连
    /// 帧）、集内以稳定 owner 重注册（条目闭
    /// 包保鲜）；增减非空记一行结果侧 Diag。
    private func syncRowRegistry() {
        let shown = shownRows
        let want = Set(shown.map { $0.memo.id })
        var added = 0
        var removed = 0
        for id in Array(rowRegistryStore
            .owners.keys) where !want.contains(id) {
            unregisterRow(id)
            removed += 1
        }
        for row in shown {
            if rowRegistryStore
                .owners[row.memo.id] == nil {
                rowRegistryStore
                    .owners[row.memo.id] = UUID()
                added += 1
            }
            UITestRegistry.shared.register(
                makeRowEntry(row),
                owner: rowRegistryStore
                    .owners[row.memo.id]!)
        }
        if added > 0 || removed > 0 {
            DiagLog.shared.log(.info,
                "APP home rows sync "
                + "+\(added) -\(removed) "
                + "n=\(shown.count)")
        }
    }

    /// 离场全注销（ListView 退出层级时行面不
    /// 留跨场残影）。
    private func clearRowRegistry() {
        for id in Array(rowRegistryStore
            .owners.keys) {
            unregisterRow(id)
        }
    }

    @ViewBuilder
    private func sublist(group: MemoGroup, kind: String,
                         memos: [MemoItem]) -> some View {
        let key = "\(group.id)-\(kind)"
        let (shown, folded) = shownInSublist(
            group: group, kind: kind, memos: memos)
        ForEach(shown) { memo in
            memoRow(memo,
                    isImage: kind == "img",
                    expandHint: folded && memo.id == shown.first?.id
                        ? (memos.count, {
                            nav.expandedKeys.insert(key)
                            DiagLog.shared.log(.info,
                                "APP row expand tap \(key)")
                        }) : nil,
                    collapseHint: !folded && memos.count > 2
                        && memo.id == shown.last?.id
                        ? { nav.expandedKeys.remove(key)
                            DiagLog.shared.log(.info,
                                "APP row collapse tap \(key)") }
                        : nil)
        }
    }

    private var undoToast: some View {
        // 全宽条（C-A1，Web .backup-toast）：左右 16、
        // 底 = safe + 16（根 ZStack 底即 safe 底）、
        // radius 28 overlay 档、padding 14/16、gap 10、
        // 删除图标 19、文字 14/500、撤销钮 14/600 带
        // padding 6/10。此前居中胶囊无图标为自创形态。
        HStack(spacing: 10) {
            Image(systemName: "trash")
                .font(.system(size: f19))
                .foregroundStyle(T.textMain)
            Text(Lang.t("list.deleted_toast"))
                .font(.system(size: groupFontSize,
                              weight: .regular))
                .foregroundStyle(T.textMain)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            Button(Lang.t("action.undo")) {
                library.undoDeletion()
            }
                .font(.system(size: groupFontSize,
                              weight: .bold))
                .foregroundStyle(T.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .buttonStyle(CardPressStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .overlayCard(radius: Radius.panel)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        // 进场（Web 口径）：220ms 弹簧上滑 + 淡入。
        .transition(.move(edge: .bottom)
            .combined(with: .opacity))
    }

    // ── 首页宽屏网格（Web 口径）──────────────────
    /// 网格形态：ScrollView + 组块纵排（3/4 列、gap
    /// 14、容器上限 1240 居中、左右 24；框序 = 内距
    /// 先于框——1240 含内距、内容宽 1192，与 Web
    /// border-box 同账，框缘与页眉收轴同为
    /// (W−1240)/2，审计 L-1）；方卡 aspect 1/1、
    /// radius 26；折叠组首卡叠卡呈现。左滑不可用，
    /// 长按菜单补删除/置顶。
    ///
    /// 结构定案（fix_home_grid_landscape）：全跨
    /// 元素（横幅/公告/组标题/空状态）一律在
    /// LazyVGrid **之外**的纵排里、组内卡片各自
    /// 成网格连续流排。缘由：Web .section-header
    /// 以 grid-column: 1 / -1 全跨（base.css:
    /// 390-401），而 SwiftUI 的跨列修饰 gridCell-
    /// Columns 是 eager Grid 的 API、LazyVGrid
    /// 无列跨越语义、修饰被静默忽略——旧结构把
    /// 标题放进网格并挂该修饰，0.9.58 真机上标
    /// 题退化为普通单元格：折叠组每组恰出「标
    /// 题+图+文」三件凑满一行、标题逐组对齐成
    /// 第一列、卡恒不满 3 列（1180 三列同病、
    /// 1366 四列更散）。纵排与 Web display:
    /// contents 的单网格流在组边界处等价（组头
    /// 在 Web 同样强制换行、卡不在组间混排）；
    /// 纵向间隙按单网格行距 14 逐段合成（组头
    /// 底 −6 与段距 14 合成距首卡 8、组头顶距
    /// = 段距 14 + 头内顶距 8 = 22，与 Web 行
    /// 距 + padding-top 同账）。
    private var gridHome: some View {
        ScrollView {
            VStack(spacing: 0) {
                // 顶占位与窄屏同账不同值：不变量 =
                // 首卡顶 = 头像底 79 + Web 间距 56
                // = 135；窄屏有首行 top inset 3 故
                // 占位 132，网格无行 inset 故占位
                // 135（见 fix_home_search_layout）。
                // 纯占位行（旧兼作基线探针的量测已
                // 随基线制退役移交 HomeScrollProbe，
                // fix_home_regressions_0957）。
                Color.clear
                    .frame(height: 135)
                VStack(spacing: 14) {
                    if library.isReadOnly {
                        readonlyBannerContent
                    }
                    if !library.notice.isEmpty {
                        Text(library.notice)
                            .font(.system(size: f12))
                            .foregroundStyle(T.textSecondary)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                    }
                    if !library.loadFailed && !library.isReadOnly {
                        LazyVGrid(columns: gridColumns,
                                  spacing: 14) {
                            newCardSquare
                        }
                    }
                    ForEach(groups) { group in
                        VStack(spacing: 14) {
                            // 网格组头（Web .container
                            // .section-header：13/600、
                            // 色 --glass-label-color、
                            // letter-spacing .02em、
                            // padding 8/2/0、margin-
                            // bottom −6 → 与段距 14 合
                            // 成距首卡 8，base.css:
                            // 390-401）。此前色用 text-
                            // Secondary、无负底距 →
                            // 合成 14（B9 登记项）。
                            Text(group.title)
                                .font(.system(size: f13, weight: .bold))
                                .foregroundStyle(T.glassLabel)
                                .tracking(0.3)
                                // 大写呈现对齐 Web 网格
                                // 组头 text-transform
                                // （AUD-A-05；与窄屏
                                // groupHeader 同口径）。
                                .textCase(.uppercase)
                                .frame(maxWidth: .infinity,
                                       alignment: .leading)
                                .padding(.top, 8)
                                .padding(.leading, 2)
                                .padding(.bottom, -6)
                            LazyVGrid(columns: gridColumns,
                                      spacing: 14) {
                                gridSublist(group: group,
                                            kind: "img",
                                            memos: group.images)
                                gridSublist(group: group,
                                            kind: "txt",
                                            memos: group.texts)
                            }
                        }
                    }
                    if visibleMemos.isEmpty
                        && library.didLoad {
                        gridEmpty
                    }
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: 1240)
                .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 14),
              count: nav.homeCols)
    }

    @ViewBuilder
    private func gridSublist(group: MemoGroup, kind: String,
                             memos: [MemoItem]) -> some View {
        let key = "\(group.id)-\(kind)"
        let (shown, folded) = shownInSublist(
            group: group, kind: kind, memos: memos)
        ForEach(shown) { memo in
            squareCard(
                memo,
                isImage: kind == "img",
                stacked: folded,
                total: memos.count,
                expand: folded
                    ? { nav.expandedKeys.insert(key)
                        DiagLog.shared.log(.info,
                            "APP row expand tap \(key)") } : nil,
                collapse: (!folded && memos.count > 2
                    && memo.id == shown.last?.id)
                    ? { nav.expandedKeys.remove(key)
                        DiagLog.shared.log(.info,
                            "APP row collapse tap \(key)") } : nil)
        }
    }

    private var gridEmpty: some View {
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
                return ("exclamationmark.triangle",
                        Lang.t("empty.load_error_title"),
                        Lang.t("empty.load_error_sub"),
                        Lang.t("empty.retry"),
                        { library.retryLoad() })
            }
            if library.searchHits != nil {
                return ("magnifyingglass",
                        Lang.tf("empty.search_title",
                                ["q": nav.query]),
                        Lang.t("empty.search_sub"),
                        Lang.t("empty.clear_search"), {
                            nav.query = ""
                            library.search("")
                        })
            }
            return ("note.text",
                    Lang.t("empty.library_title"),
                    Lang.t("list.empty_tip"),
                    Lang.t("empty.new_memo"), {
                        createAndOpen()
                    })
        }()
        return VStack(spacing: 8) {
            Image(systemName: state.icon)
                .font(.system(size: f44))
                .foregroundStyle(
                    T.textSecondary.opacity(0.55))
            Text(state.title)
                .font(.system(size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(state.desc)
                .font(.system(size: f13))
                .lineSpacing(7)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: 280)
                .multilineTextAlignment(.center)
            Button {
                state.run()
            } label: {
                Text(state.action)
                    .font(.system(size: groupFontSize,
                                  weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 9)
                    .background(T.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
        }
        .padding(.vertical, 56)
    }

    private var newCardSquare: some View {
        Button {
            createAndOpen()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text(Lang.t("list.new_note"))
                    .font(.system(size: f16, weight: .bold))
                    .foregroundStyle(T.textSecondary)
                Text("\(Lang.t("list.now"))\u{00A0}\u{00A0}"
                     + "\(Lang.t("list.new_note_sub"))")
                    .font(.system(size: f12))
                    .foregroundStyle(T.glassLabel)
                Spacer(minLength: 0)
                if let w = weather.now {
                    // 天气底部整行（C-A5，Web 宽屏规则）：
                    // 温度左、城况右、同行两端分布；原
                    // 右下两行堆叠为自创形态。
                    HStack {
                        Text("\(w.temp)°")
                            .font(.system(size: f16, weight: .bold))
                            .foregroundStyle(T.textMain)
                        Spacer()
                        Text([w.city, w.text]
                            .filter { !$0.isEmpty }
                            .joined(separator: " "))
                            .font(.system(size: f12))
                            .foregroundStyle(T.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .topLeading)
            .glassCard(radius: Radius.grid)
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(CardPressStyle())
    }

    /// 方卡（Web 宽屏口径）：aspect 1/1、radius 26、
    /// 内边距 14；折叠组首卡带两层幽灵叠卡、整卡点按
    /// 展开；长按菜单补网格无左滑的删除/置顶。
    private func squareCard(
        _ memo: MemoItem, isImage: Bool,
        stacked: Bool, total: Int,
        expand: (() -> Void)?, collapse: (() -> Void)?
    ) -> some View {
        ZStack {
            if stacked {
                RoundedRectangle(cornerRadius: Radius.grid)
                    .fill(T.contentBg)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.grid)
                            .stroke(T.borderSoft,
                                    lineWidth: 0.5)
                    }
                    .scaleEffect(0.94)
                    .offset(y: 7)
                    .opacity(0.68)
                RoundedRectangle(cornerRadius: Radius.grid)
                    .fill(T.contentBg)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.grid)
                            .stroke(T.borderSoft,
                                    lineWidth: 0.5)
                    }
                    .scaleEffect(0.97)
                    .offset(y: 4)
                    .opacity(0.86)
            }
            Group {
                // 图文分类由 gridSublist 的 kind 下传
                // （组分区同一次判定），卡内不再重探。
                if isImage {
                    squareImageCard(memo, expand: expand,
                                    collapse: collapse,
                                    total: total)
                } else {
                    squareTextCard(memo, total: total,
                                   expand: expand,
                                   collapse: collapse)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .contentShape(Rectangle())
            .onTapGesture {
                if let expand {
                    expand()
                } else {
                    openMemo(memo)
                }
            }
            .contextMenu {
                Button {
                    openMemo(memo)
                } label: {
                    Label(Lang.t("list.open"),
                          systemImage: "pencil")
                }
                Button {
                    resignSearch()
                    library.togglePin(memo)
                } label: {
                    Label(memo.pinned
                          ? Lang.t("action.unpin")
                          : Lang.t("action.pin"),
                          systemImage: memo.pinned
                            ? "pin.slash" : "pin")
                }
                Button(role: .destructive) {
                    // 网格菜单同辞焦（AUD-A-07）。
                    resignSearch()
                    library.softRemove(memo)
                } label: {
                    Label(Lang.t("action.delete"),
                          systemImage: "trash")
                }
            }
        }
        // 行帧通道（U5）：只报帧；home.row 注
        // 册已收口 syncRowRegistry 对账单点
        // （fix_home_row_registry），行视图不
        // 再自带注册锚点。
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    rowFrameStore.frames[memo.id] =
                        geo.frame(in: .global)
                }
                .onChange(of: geo.frame(
                    in: .global)) { f in
                    rowFrameStore.frames[memo.id] = f
                }
        })
    }

    private func squareTextCard(
        _ memo: MemoItem, total: Int,
        expand: (() -> Void)?, collapse: (() -> Void)?
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 6) {
                if memo.pinned {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 7, height: 7)
                        .padding(.top, 7)
                }
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .item-title
                    // 口径，feat_home_b_tuning_
                    // coverimg 定案）：经工厂单点
                    // 字重两档改判（2026-11-29）：
                    // 原真 650 退役、标题归粗体。
                    .font(FontFactory.font(
                        size: f16,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(3)
                    .lineSpacing(5.6)
            }
            squareTags(memo, small: false)
            Spacer(minLength: 0)
            // meta 行：文案 + 折叠/收起药丸同行（钮
            // 在行右端，与窄屏 metaRow 同构）。
            HStack(alignment: .bottom, spacing: 6) {
                Text("\(memo.ago)  \(memo.summary(isImage: false))")
                    .font(.system(size: f12))
                    .foregroundStyle(T.glassLabel)
                    .lineLimit(3)
                    .lineSpacing(5.4)
                if expand != nil || collapse != nil {
                    Spacer(minLength: 8)
                    squareFoldPill(expand: expand,
                                   collapse: collapse,
                                   total: total)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity,
               alignment: .topLeading)
        .glassCard(radius: Radius.grid)
    }

    private func squareImageCard(
        _ memo: MemoItem, expand: (() -> Void)?,
        collapse: (() -> Void)?, total: Int
    ) -> some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                let pair = memo.coverPair(
                    names: library.attachmentNames,
                    types: library.attachmentTypes)
                ItemImageView(
                    fileId: pair.0,
                    urlString: pair.1,
                    library: library,
                    glassFace: true,
                    anchorScope: "cover")
                    .frame(width: geo.size.width,
                           height: geo.size.height)
            }
            .frame(maxHeight: .infinity)
            // 图区子面按位取角（贴顶只圆上角、与文
            // 区交界直角，内角规矩）。
            .clipShape(CornerRect(tl: Radius.grid,
                                  tr: Radius.grid))
            VStack(alignment: .leading, spacing: 3) {
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .img-text
                    // .t 口径，同 squareTextCard
                    // 注，走工厂单点）。
                    .font(FontFactory.font(
                        size: f13,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(1)
                squareTags(memo, small: true)
                // meta 行：文案 + 折叠药丸同行（小差
                // 9，此前收起钮是 meta 行外的独立行
                // 纯文字、纵位差一行）。药丸与文本
                // 方卡同走 squareFoldPill 单点（AUD-
                // A-06：此前图文卡只有收起支、内联
                // 自绘同视觉一份，折叠态缺展开药丸
                // 「展开 · 共 N 条」——Web 两卡渲染
                // 同一 MemoRow、药丸无分类差）。
                HStack(spacing: 6) {
                    Text("\(memo.ago) · \(memo.summary(isImage: true))")
                        .font(.system(size: f12))
                        .foregroundStyle(T.glassLabel)
                        .lineLimit(1)
                    if expand != nil || collapse != nil {
                        Spacer(minLength: 8)
                        squareFoldPill(expand: expand,
                                       collapse: collapse,
                                       total: total)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            // 文区高改内容驱动下限（DT 韧性类 B，
            // impl_dt_home_resilience R-2）：默认
            // 档内容 ≈76.5（题 17 + 标签 18 + meta
            // 15.6 + 间距 6 + 内距 20）< 78、min-
            // Height 托底恒 78 逐值不变；AX 档题/
            // 标签/meta 随字生长、文区随之长高，
            // 图区（maxHeight .infinity）相应让位
            // ——旧定高 78 在 AX5 内容 ≈175 必溢
            // 出裁字。整卡 aspect 1/1 与列表交界
            // 账（22/16）均不经此帧、不受影响。
            .frame(minHeight: 78)
        }
        .glassCard(radius: Radius.grid)
        .clipShape(RoundedRectangle(cornerRadius: Radius.grid))
    }

    /// 方卡标签行（Web 口径）：只显前 2 个 + 多余计数；
    /// 文本卡 11 号、图文卡 10 号。
    private func squareTags(_ memo: MemoItem,
                            small: Bool) -> some View {
        HStack(spacing: small ? 4 : 6) {
            ForEach(memo.tags.prefix(2), id: \.self) { tag in
                // chip 本体与行卡同 .glass-tag 口
                // 径（accent 蓝字 + control 底边）；
                // 高：方卡 font 11 / line-height 20、
                // 图文方卡 font 10 / line-height 18
                // （base.css:474-495、546-556）。
                // 此前灰字无边、高 ≈18.2/14（B2）。
                // 高以 minHeight 承载（DT 韧性类
                // B，impl_dt_home_resilience R-1）：
                // Web 的 20/18 是行高本体——默认
                // 档文字行高小于此值、minHeight
                // 托底恒 20/18 逐值不变；AX 档随
                // 字生长，不再被 glassControl
                // 纵向裁字（旧定高在 AX5 行高
                // ≈42/47 下必裁）。
                Text("#\(tag)")
                    .font(.system(size: small ? f10 : f11))
                    .foregroundStyle(T.glassLabelAccent)
                    .lineLimit(1)
                    .padding(.horizontal, small ? 6 : 7)
                    .frame(minHeight: small ? 18 : 20)
                    .glassControl(radius: Radius.pill)
            }
            if memo.tags.count > 2 {
                Text("+\(memo.tags.count - 2)")
                    .font(.system(size: small ? f10 : f11))
                    .foregroundStyle(T.glassLabelAccent)
                    .lineLimit(1)
                    .padding(.horizontal, small ? 6 : 7)
                    .frame(minHeight: small ? 18 : 20)
                    .glassControl(radius: Radius.pill)
            }
        }
    }

    /// 方卡折叠/收起钮（小差 9）：与窄屏同为 meta
    /// 行内 .expand-btn 玻璃药丸（11 号、padding
    /// 4/10、radius 14、glass-label 色）——Web 网
    /// 格与窄屏渲染同一 MemoRow 组件、同一钮；
    /// 此前原生为独立行 12 号 accent 纯文字（C-A6
    /// 当时以「网格无同名对应物」排除，经查排除
    /// 前提不成立）。
    @ViewBuilder
    private func squareFoldPill(
        expand: (() -> Void)?, collapse: (() -> Void)?,
        total: Int
    ) -> some View {
        if let expand {
            Button(Lang.tf("list.expand_n",
                           ["n": "\(total)"])) { expand() }
                .font(.system(size: f11))
                .foregroundStyle(T.glassLabel)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .glassControl(radius: Radius.controlS)
                .buttonStyle(.plain)
        } else if let collapse {
            Button(Lang.t("list.collapse")) { collapse() }
                .font(.system(size: f11))
                .foregroundStyle(T.glassLabel)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .glassControl(radius: Radius.controlS)
                .buttonStyle(.plain)
        }
    }

    private var newCardRow: some View {
        Button {
            createAndOpen()
        } label: {
            // 横距合成（二轮微差）：左列与天气文案的
            // 最小间距 = spacing 6 ×2（Spacer 两侧）
            // + 天气块 leading 12 = 24，与 Web
            // .list-item gap 12 + 天气 padding-left
            // 12 同值；此前 spacing 10 合成 ≈32。
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(Lang.t("list.new_note"))
                        .font(.system(size: f16, weight: .bold))
                        .foregroundStyle(T.textSecondary)
                    Text("\(Lang.t("list.now"))\u{00A0}\u{00A0}"
                         + "\(Lang.t("list.new_note_sub"))")
                        .font(.system(size: f12))
                        // 副行在 .item-meta 内，同 H4
                        // 走 glass-label 色。
                        .foregroundStyle(T.glassLabel)
                }
                Spacer(minLength: 0)
                // 天气块（Web 口径）：有数才渲染、缺数
                // 整块不出现（无占位无报错）。
                if let w = weather.now {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(w.temp)°")
                            // 温度字重 650（Web
                            // .weather-temp 口径，
                            // 走工厂单点；同卡新建
                            // 标题 Web 本为 600、
                            // 两档改判后同归粗体）。
                            .font(FontFactory.font(
                                size: f16,
                                weight: .bold))
                            .tracking(-0.5)
                            .foregroundStyle(T.textMain)
                        Text([w.city, w.text]
                            .filter { !$0.isEmpty }
                            .joined(separator: " "))
                            .font(.system(size: f12))
                            .foregroundStyle(T.textSecondary)
                    }
                    .padding(.leading, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .glassCard()
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 3, leading: 16,
                                  bottom: 3, trailing: 16))
    }

    private func groupHeader(_ title: String,
                             topInset: CGFloat) -> some View {
        Text(title)
            .font(.system(size: groupFontSize,
                          weight: .bold))
            .foregroundStyle(T.textSecondary)
            // 字距与大写（Web .section-header：
            // letter-spacing 0.3 + text-transform
            // uppercase，editor.css:139-146；设置页
            // SectionHeader 已同口径，首页组头此前
            // 漏设——B6 登记项）。
            .tracking(0.3)
            .textCase(.uppercase)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            // 组间合成距对齐 Web 28/6：Web = 前组
            // .list-group margin-bottom 24 + 组头
            // padding-top 4（:first-child——组头恒
            // 为组包裹首子）→ 文字上 28；文字下 =
            // padding-bottom 6。原生合成 = 前卡
            // bottom inset 3 + 本行 top 25 = 28；
            // 本行 bottom 3 + 首卡 top inset 3 =
            // 6。此前 24/6 合成 27/9（B6 登记项）。
            // top 自 AUD-A-08 起形参化：恒经
            // HomeHeaderMath.firstGroupTopInset
            // 按紧邻行 bottom 反推（卡邻居 3 →
            // 25 本账不变；首组头紧邻随横幅/
            // notice/loadFailed 变、间隔恒 28，
            // fix_home_header_gap_adaptive）。
            .listRowInsets(EdgeInsets(top: topInset, leading: 20,
                                      bottom: 3, trailing: 16))
    }

    @ViewBuilder
    private func memoRow(
        _ memo: MemoItem,
        isImage: Bool,
        expandHint: (Int, () -> Void)? = nil,
        collapseHint: (() -> Void)? = nil
    ) -> some View {
        // 整卡点按走手势而非 Button 包裹：折叠提示钮在
        // meta 行内需要独立命中，Button 嵌套会吞掉它。
        // 图文分类由 sublist 的 kind 下传（与组分区同
        // 一次判定、同谓词同清单），行内不再重探
        // hasImageShape（每行省一趟块扫描/封面探针）。
        Group {
            if isImage {
                VStack(spacing: 0) {
                    GeometryReader { geo in
                        let pair = memo.coverPair(
                            names: library.attachmentNames,
                            types: library.attachmentTypes)
                        ItemImageView(
                            fileId: pair.0,
                            urlString: pair.1,
                            library: library,
                            glassFace: true,
                            anchorScope: "cover")
                            .frame(width: geo.size.width,
                                   height: geo.size.height)
                    }
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .clipped()
                    VStack(alignment: .leading, spacing: 3) {
                        titleRow(memo, size: 15,
                                 isImage: true)
                        metaRow(memo, isImage: true,
                                expandHint: expandHint,
                                collapseHint: collapseHint)
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                }
                .glassCard()
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    titleRow(memo, size: 16)
                    metaRow(memo, isImage: false,
                            expandHint: expandHint,
                            collapseHint: collapseHint)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .glassCard()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            // 折叠态整卡点按 = 展开（H2，Web
            // render_sub 折叠分支：首卡 on_open 被
            // 替换为展开动作）；展开态/普通卡才打开
            // 编辑器。与网格 squareCard 同语义；meta
            // 行药丸是另一条展开路径，两边并存。
            if let hint = expandHint {
                hint.1()
            } else {
                openMemo(memo)
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 3, leading: 16,
                                  bottom: 3, trailing: 16))
        .swipeActions(edge: .trailing,
                      allowsFullSwipe: false) {
            Button(role: .destructive) {
                // 列表动作先辞焦（AUD-A-07：搜索
                // 激活态下左滑删除/置顶后焦点与键
                // 盘残留，与点按打开的辞焦口径齐）。
                resignSearch()
                library.softRemove(memo)
            } label: {
                Label(Lang.t("action.delete"),
                      systemImage: "trash")
            }
            .tint(T.danger)
            Button {
                resignSearch()
                library.togglePin(memo)
            } label: {
                Label(memo.pinned
                      ? Lang.t("action.unpin")
                      : Lang.t("action.pin"),
                      systemImage: memo.pinned
                        ? "pin.slash" : "pin")
            }
            .tint(.orange)
        }
        // 行帧通道（U5）：window 坐标帧回报（纯存
        // 储盒、不触发重演算），供 home.row 面与
        // P4 探针量测。
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    rowFrameStore.frames[memo.id] =
                        geo.frame(in: .global)
                }
                .onChange(of: geo.frame(
                    in: .global)) { f in
                    rowFrameStore.frames[memo.id] = f
                }
        })
        // home.row 注册已收口 syncRowRegistry
        // 对账单点（fix_home_row_registry）：
        // 条目由对账按呈现行集构造（makeRow-
        // Entry，动作与左滑菜单同体、状态现
        // 查），行视图只留上方帧通道、不再自
        // 带注册锚点。
    }

    private func titleRow(_ memo: MemoItem,
                          size: CGFloat,
                          isImage: Bool = false) -> some View {
        // 标题上限口径（审计二轮更正 C-A7）：Web
        // .item-title-text 的 max-width 60% 以其包含
        // 块 .item-title-main 为基数；title-main 与
        // .item-tag-list 各 flex:1（basis 0）——有
        // 标签时两区各占半行，文本卡标题上限 =
        // 60% × 半行 ≈ 30% 行宽；无标签时 tag-list
        // 不渲染、main 独占整行、上限 60% 行宽。
        // 图文卡 .img-card-title-text 无 max-width，
        // 占满 title-main 全宽。此前恒按 0.6×整行：
        // 有标签时长标题多显约一倍、图文卡截断偏早。
        GeometryReader { geo in
            let w = geo.size.width
            let hasTags = !memo.tags.isEmpty
            // title-main 宽：有标签半行、无标签整行。
            let mainW = hasTags ? w * 0.5 : w
            let titleCap = isImage ? mainW : mainW * 0.6
            HStack(spacing: 6) {
                if memo.pinned {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 6, height: 6)
                }
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .item-
                    // title / .img-text .t 口径，
                    // 窄屏两卡共用本行；走工厂单
                    // 点，feat_home_b_tuning_
                    // coverimg 定案）。
                    .font(FontFactory.font(
                        size: size * titleFontScale,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(1)
                    .frame(maxWidth: titleCap,
                           alignment: .leading)
                Spacer(minLength: 4)
                if hasTags {
                    // 标签区：flex:1 半行封顶、右对
                    // 齐；chip 间距 4（.item-tag-list
                    // gap，二轮微差）。
                    HStack(spacing: 4) {
                        ForEach(memo.tags.prefix(3),
                                id: \.self) { tag in
                            // chip 本体（Web .glass-
                            // tag + 行卡内联度量：accent
                            // 蓝字、control 底 + 边、
                            // font 10 / line-height 18 /
                            // padding 0/5，base.css:354-
                            // 358、list.rs:1164-1172）。
                            // 此前灰字、无边、高 ≈16
                            // （B2 登记项）。高以 min-
                            // Height 18 承载（DT 韧性
                            // 类 B，impl_dt_home_resi-
                            // lience R-1）：18 是 Web
                            // 行高本体、默认档托底逐值
                            // 不变，AX 档随字生长不裁；
                            // 行盒 20×titleFontScale
                            // 同步缩放、恒容得下。
                            Text("#\(tag)")
                                .font(.system(size: f10))
                                .foregroundStyle(
                                    T.glassLabelAccent)
                                .lineLimit(1)
                                .padding(.horizontal, 5)
                                .frame(minHeight: 18)
                                .glassControl(radius: Radius.pill)
                        }
                    }
                    .frame(maxWidth: w * 0.5,
                           alignment: .trailing)
                    .clipped()
                }
            }
            // 行高随标题缩放同步（二轮微差）：标题字
            // 号经 titleFontScale 随 Dynamic Type 放
            // 大，行盒同步 20×scale，防大字号档挤压。
            .frame(height: 20 * titleFontScale)
        }
        .frame(height: 20 * titleFontScale)
    }

    /// meta 行（Web 口径）：文本卡「{ago}␣␣{摘要}」双空
    /// 格同段截断；图文卡「{ago} · {摘要}」；折叠提示附尾。
    private func metaRow(
        _ memo: MemoItem, isImage: Bool,
        expandHint: (Int, () -> Void)?,
        collapseHint: (() -> Void)?
    ) -> some View {
        HStack(spacing: 6) {
            Text(isImage
                 ? "\(memo.ago) · \(memo.summary(isImage: true))"
                 : "\(memo.ago)  \(memo.summary(isImage: false))")
                .lineLimit(1)
            if expandHint != nil || collapseHint != nil {
                Spacer(minLength: 8)
            }
            // 展开/收起钮（C-A6，Web .expand-btn）：恒
            // 居 meta 行右端、glass-control 药丸（11 号、
            // padding 4/10、radius 14、glass-label 色）。
            if let hint = expandHint {
                Button(Lang.tf("list.expand_n",
                               ["n": "\(hint.0)"])) {
                    hint.1()
                }
                    .font(.system(size: f11))
                    .foregroundStyle(T.glassLabel)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .glassControl(radius: Radius.controlS)
                    .buttonStyle(.plain)
            }
            if let collapse = collapseHint {
                Button(Lang.t("list.collapse")) { collapse() }
                    .font(.system(size: f11))
                    .foregroundStyle(T.glassLabel)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .glassControl(radius: Radius.controlS)
                    .buttonStyle(.plain)
            }
        }
        .font(.system(size: metaFontSize))
        // meta 色（H4）：Web .item-meta 由 base.css
        // 后部组规则定为 --glass-label-color（覆盖
        // 同文件先行的 --text-secondary 声明，归档
        // 同构）——此前误用 T.textSecondary，深色下
        // 差最显（#98989D vs #D1D1D6）。
        .foregroundStyle(T.glassLabel)
    }

    /// 空状态三态（Web EmptyState 口径：44 图标 @55% +
    /// 标题 + 说明 + accent 胶囊动作钮）。
    @ViewBuilder
    private var emptyRow: some View {
        let state: (icon: String, title: String, desc: String,
                    action: String, run: () -> Void) = {
            if library.loadFailed {
                return ("exclamationmark.triangle",
                        Lang.t("empty.load_error_title"),
                        Lang.t("empty.load_error_sub"),
                        Lang.t("empty.retry"),
                        { library.retryLoad() })
            }
            if library.searchHits != nil {
                return ("magnifyingglass",
                        Lang.tf("empty.search_title",
                                ["q": nav.query]),
                        Lang.t("empty.search_sub"),
                        Lang.t("empty.clear_search"), {
                            nav.query = ""
                            library.search("")
                        })
            }
            return ("note.text",
                    Lang.t("empty.library_title"),
                    Lang.t("list.empty_tip"),
                    Lang.t("empty.new_memo"), {
                        createAndOpen()
                    })
        }()
        VStack(spacing: 8) {
            Image(systemName: state.icon)
                .font(.system(size: f44))
                .foregroundStyle(T.textSecondary.opacity(0.55))
            Text(state.title)
                .font(.system(size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(state.desc)
                .font(.system(size: f13))
                // 说明度量（Web .empty-state p：
                // 13 / line-height 1.55 / max-width
                // 280，editor.css:137；与 gridEmpty
                // 同值——B8 登记项，此前窄屏独缺）。
                .lineSpacing(7)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: 280)
                .multilineTextAlignment(.center)
            Button(state.action) { state.run() }
                .font(.system(size: groupFontSize,
                              weight: .bold))
                .foregroundStyle(T.onAccent)
                // 动作钮度量（Web：padding 9/22、
                // margin-top 10，editor.css:138；
                // 与 gridEmpty 同值，B8 登记项）。
                .padding(.horizontal, 22)
                .padding(.vertical, 9)
                .background(T.accent, in: Capsule())
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity)
        // 纵内距 56（Web .empty-state padding
        // 56/24，editor.css:132；B8 登记项）。
        .padding(.vertical, 56)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        // 显式零 insets（同 C-A3 分隔行教训：
        // 未声明即继承系统默认 insets，纵 56
        // 的账面值被静默放大——fix_home_
        // card_spacing.md，F30-13 计数锁守）。
        .listRowInsets(EdgeInsets())
    }
}

@main
struct MomentApp: App {
    // BGTask 注册（权限批矩阵 #21/#23）：须在启动
    // 完成前注册，App.init 是本应用最早的注册点；
    // 调度提交同在此（进后台时由桥生命周期观察
    // 再续提）。
    init() {
        MomentLiveOps.registerBackgroundTasks()
        MomentLiveOps.scheduleBackgroundTasks()
    }

    // 语言 store 先于 Library 声明：其 init 的存量
    // 判据须赶在 Library.load 开库建 moment.db 之前
    // （判据本体见 LangStore.hasExistingState）。
    @StateObject private var langStore = LangStore.shared
    @StateObject private var library = Library()
    /// 应用委托（fix_splash_flash_sequence）：仅
    /// 方向掩码一件职责——开屏方向锁 SB-8 的决定
    /// 面（LaunchOrientationGate），挂载在此。
    @UIApplicationDelegateAdaptor(MomentAppDelegate.self)
    private var appDelegate
    /// 开屏时序状态（fix_splash_flash_sequence）：
    /// 根持有、启动层与铬面探针同消费（状态机本
    /// 体在 MomentSplashHost）。
    @StateObject private var splashState = SplashState()
    @Environment(\.scenePhase) private var scenePhase

    /// 状态栏底层面对齐（impl_statusbar_native_
    /// adaptation）：按当前根状态把引擎底层置为
    /// rescue（安全模式）/ splash（开屏在位）/
    /// root（首页与设置族），与根 ZStack 的分流
    /// 与开屏挂载条件同口径。
    private func refreshStatusBarBase() {
        let surface: StatusBarSurface = library.bootIsSafe
            ? .rescue
            : (SplashOverlayView.resourcesReady
                && !splashState.exited ? .splash : .root)
        StatusBarEngine.shared.setBase(surface)
    }

    var body: some Scene {
        WindowGroup {
            // 状态栏根容器（impl_statusbar_native_
            // adaptation）：全应用唯一状态栏回答
            // 者，内嵌原根视图整体（分流/开屏层/
            // 铬面探针逐项原样）；初始底层与
            // refreshStatusBarBase 同口径。
            StatusBarRootContainer(
                initialSurface: library.bootIsSafe
                    ? .rescue
                    : (SplashOverlayView.resourcesReady
                        ? .splash : .root)) {
            ZStack {
                // S2 分流：安全模式先渲染 RescueView、
                // 不构建 ListView（判定已在 Library
                // .init 完成）；开屏宿主只在正常模式
                // 挂载（安全模式 didLoad 不置真、挂了
                // 会永久盖住救援页）。
                if library.bootIsSafe {
                    RescueView(library: library)
                } else {
                    ListView(library: library)
                }
                // 错误徽章挂根（G8）：全应用可见。
                ErrBadgeOverlay()
                // 开屏层（fix_splash_flash_sequence）：
                // 单承载——开屏是根层级内的一层、随
                // 根首帧同帧在位（无呈现接缝）；挂载
                // 条件与旧呈现器同口径（正常模式 &&
                // 资源就绪），安全模式不挂（挂了会盖
                // 住救援页）。
                if !library.bootIsSafe
                    && SplashOverlayView.resourcesReady {
                    SplashLaunchLayer(library: library,
                                      state: splashState)
                }
                // 看门狗浮条（S8）：挂在开屏之上——挂
                // 死时开屏正驻留，浮条必须压得住它。
                // 底 16 为前提式自答（fix_safearea_
                // census）：根 ZStack 底即 safe 底、
                // 实际底距 = safe + 16（与首页撤销
                // 条 C-A1 同前提，SA78-5 锁此前提
                // 形态——本 ZStack 不得整体忽略安
                // 全区，否则浮条沉入小横条区）。
                if library.watchdogFired
                    && !library.bootIsSafe {
                    WatchdogBar(library: library)
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity,
                               alignment: .bottom)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                        .transition(.opacity)
                }
            }
            // 启动铬面探针（fix_splash_flash_
            // sequence）：根挂载、零尺寸不参与命中
            // ——窗口底色（开屏同源色 → 退出后根页
            // 底色）与方向门送达的单点（Moment
            // SplashHost 的 LaunchChromeProbe）。
            .background {
                LaunchChromeProbe(library: library,
                                  state: splashState)
            }
            .environmentObject(langStore)
            .onChange(of: library.didLoad) { ready in
                // 应用晚到就绪：浮条自撤（S8）。
                if ready { library.dismissWatchdog() }
            }
            // 状态栏底层报告点（impl_statusbar_
            // native_adaptation）：开屏退出完成 /
            // 安全模式分流变化时把引擎底层对齐当
            // 前根面；承载面（editor/image）在其
            // 上成栈、不经此点。
            .onAppear { refreshStatusBarBase() }
            .onChange(of: splashState.exited) { _ in
                refreshStatusBarBase()
            }
            .onChange(of: library.bootIsSafe) { _ in
                refreshStatusBarBase()
            }
            }
            // 满幅钉子（fix_statusbar_root_
            // fullbleed）：根容器必须忽略安全区
            // 满幅承载——不挂此修饰时框架把
            // representable 收进安全区矩形，内嵌
            // 内容树（开屏满幅层/首页）整体被钳
            // 在安全区内、上下带区露底（0.9.67
            // 装机实报白带定因）。
            .ignoresSafeArea()
        }
            .onChange(of: scenePhase) { phase in
                // G2 哨兵收尾：退后台=正常收尾清哨兵，
                // 回前台续上——只有前台进程终止留痕。
                if phase == .background {
                    // E4/F-18 编辑冲刷：清哨兵前先经在
                    // 席注册表把在席编辑器的防抖保存立即
                    // 冲刷（saveNow 走现行保存单点，不另
                    // 起保存路）——后台被系统回收也不丢
                    // 最后 <0.6s 编辑（Web pagehide 保
                    // 险丝的等价物）。标题草稿不在模型
                    // 内、不被连带 commit，维持「手势返
                    // 回才 commit」的现口径（审计待裁项
                    // 8 的建议口径）。
                    if let mid = EditorSeatRegistry.shared
                        .currentMemoId,
                       EditorSeatRegistry.shared.saveNow() {
                        DiagLog.shared.log(.info,
                            "EDIT flush src=background "
                            + "memo=\(mid)")
                    }
                    Library.launchSuspend()
                } else if phase == .active {
                    Library.launchResume()
                }
            }
    }
}
import SwiftUI
import UIKit
import Foundation

struct NativeMomentSplash: View, Animatable {
    @Environment(\.colorScheme) private var colorScheme
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Group {
            if colorScheme == .dark {
                NativeSplashCanvas(artwork: .dark, progress: progress)
            } else {
                NativeSplashCanvas(artwork: .light, progress: progress)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colorScheme == .dark
            ? Color(red: 31.0 / 255, green: 31.0 / 255, blue: 33.0 / 255)
            : Color(red: 35.0 / 255, green: 121.0 / 255, blue: 220.0 / 255))
    }
}

private struct NativeSplashCanvas: View {
    private static let sourceWidth: CGFloat = 1179
    private static let sourceHeight: CGFloat = 2556
    private static let logoCenter = CGPoint(x: 589.5, y: 1113.5)
    private static let taglineCenter = CGPoint(x: 589, y: 1640)

    let artwork: NativeSplashArtwork
    let progress: CGFloat

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let scale = max(size.width / Self.sourceWidth, size.height / Self.sourceHeight)
            let isPad = UIDevice.current.userInterfaceIdiom == .pad
            let foregroundScale = isPad ? min(scale, min(0.72, size.width / 1200)) : scale
            let artboardWidth = Self.sourceWidth * scale
            let artboardHeight = Self.sourceHeight * scale
            let offsetX = (size.width - artboardWidth) / 2
            let offsetY = (size.height - artboardHeight) / 2
            let amount = NativeSplashMotion.value(for: progress)
            let logoCenter = CGPoint(
                x: isPad ? size.width / 2 : offsetX + Self.logoCenter.x * scale,
                y: isPad ? size.height * 0.35 : offsetY + Self.logoCenter.y * scale
            )
            let taglineCenter = CGPoint(
                x: isPad ? size.width / 2 : offsetX + Self.taglineCenter.x * scale,
                y: isPad ? size.height * 0.69 : offsetY + Self.taglineCenter.y * scale
            )

            Canvas { context, canvasSize in
                let canvasScale = max(canvasSize.width / Self.sourceWidth, canvasSize.height / Self.sourceHeight)
                let canvasWidth = Self.sourceWidth * canvasScale
                let canvasHeight = Self.sourceHeight * canvasScale
                var backgroundContext = context
                backgroundContext.translateBy(x: (canvasSize.width - canvasWidth) / 2, y: (canvasSize.height - canvasHeight) / 2)
                backgroundContext.scaleBy(x: canvasScale, y: canvasScale)
                backgroundContext.fill(
                    Path(CGRect(x: 0, y: 0, width: Self.sourceWidth, height: Self.sourceHeight)),
                    with: artwork.background.shading
                )

                let logoScale = foregroundScale * (1 + 0.035 * amount)
                var logoContext = context
                logoContext.translateBy(
                    x: logoCenter.x - Self.logoCenter.x * logoScale,
                    y: logoCenter.y - Self.logoCenter.y * logoScale
                )
                logoContext.scaleBy(x: logoScale, y: logoScale)
                logoContext.fill(artwork.logo.base, with: artwork.logo.gradient.shading)
                var logoInterior = logoContext
                logoInterior.clip(to: artwork.logo.base)
                for detail in artwork.logo.details {
                    logoInterior.fill(detail.path, with: .color(.white.opacity(detail.opacity)))
                }

                let taglineScale = foregroundScale
                let taglineOffsetY = -0.009 * Self.sourceHeight * foregroundScale * amount
                var taglineContext = context
                taglineContext.translateBy(
                    x: taglineCenter.x - Self.taglineCenter.x * taglineScale,
                    y: taglineCenter.y - Self.taglineCenter.y * taglineScale + taglineOffsetY
                )
                taglineContext.scaleBy(x: taglineScale, y: taglineScale)
                taglineContext.fill(artwork.tagline.path, with: .color(artwork.tagline.color))
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
    }
}

private struct NativeSplashArtwork {
    // 绘制三件（NativeSplashGradient/Logo/
    // Tagline）与本类型均为文件私有：消费方只有
    // 同文件的 NativeSplashCanvas。（沿革：二轮
    // 曾为状态栏带区采样把背景渐变数值表跨文件
    // 公开、本类型随之去 private；采样去除后数
    // 值表整表退役、可见性复原，remove_
    // statusbar_sampling。）
    let background: NativeSplashGradient
    let logo: NativeSplashLogo
    let tagline: NativeSplashTagline

    static let light = load(theme: "light")
    static let dark = load(theme: "dark")

    private static func load(theme: String) -> NativeSplashArtwork {
        guard
            let url = Bundle.main.url(forResource: "MomentSplash-\(theme)-vector", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let resource = try? JSONDecoder().decode(NativeSplashVectorResource.self, from: data)
        else {
            // 降级呈现（AUD-E-01 根治）：旧口径解码
            // 失败即陷阱退出——开屏资源损坏 = 启动
            // 期必闪退、且发生在救援壳拦不住的呈现
            // 面。现降级为根色底 + 空图元（见
            // degraded），Diag 记行留证，永不 trap。
            DiagLog.shared.log(.error,
                "SPLASH artwork decode failed theme=\(theme)")
            return degraded(theme: theme)
        }

        let logoDetails = resource.logo.decoration.map { detail in
            NativeSplashLogoDetail(
                path: NativeSVGPath.parse(detail.d).applying(detail.transform.affineTransform),
                opacity: detail.opacity
            )
        }
        return NativeSplashArtwork(
            background: NativeSplashGradient(resource.background),
            logo: NativeSplashLogo(
                base: NativeSVGPath.parse(resource.logo.basePath),
                gradient: NativeSplashGradient(resource.logo.gradient),
                details: logoDetails
            ),
            tagline: NativeSplashTagline(
                path: NativeSVGPath.parse(resource.tagline.d).applying(resource.tagline.transform.affineTransform),
                color: Color(hex: resource.tagline.fill)
            )
        )
    }

    /// 解码失败降级件（AUD-E-01）：背景 = 主题根
    /// 色（T.bg 同值：浅 #F2F2F7 / 深 #000000）
    /// 双同色 stop 线性渐变；logo 与 tagline 为
    /// 空 Path（不绘制）——开屏只剩根色面，胜过
    /// 启动闪退。
    private static func degraded(theme: String)
        -> NativeSplashArtwork {
        let gradient = NativeSplashGradient(
            solid: theme == "dark"
                ? Color.black
                : Color(hex: "#F2F2F7"))
        return NativeSplashArtwork(
            background: gradient,
            logo: NativeSplashLogo(
                base: Path(), gradient: gradient,
                details: []),
            tagline: NativeSplashTagline(
                path: Path(), color: Color.clear))
    }
}

/// 开屏带中心色（状态栏数据自答输入，impl_
/// statusbar_native_adaptation）：开屏渐变的停
/// 点是与画布同源的数据——带中心点在渐变轴上
/// 的投影色由停点分量表现算，数据层可答，不走
/// 像素采样（用户方案：像素只保底数据层答不了
/// 的面）。变换与 NativeSplashCanvas 同式（max
/// 填充 + 居中，源画布 1179×2556 与画布同值）。
/// 带高未落定（横屏带高 0 等）/ 尺寸无效 / 降
/// 级件无停点表时回 nil，引擎回落垫层平色。
enum SplashBandData {
    static func centerColor(dark: Bool,
                            viewSize: CGSize,
                            bandH: CGFloat) -> UIColor? {
        guard bandH > 0, viewSize.width > 0,
              viewSize.height > 0 else { return nil }
        let g = (dark ? NativeSplashArtwork.dark
            : NativeSplashArtwork.light).background
        let stops = g.stopComponents
        guard stops.count >= 2 else { return nil }
        let scale = max(viewSize.width / 1179,
                        viewSize.height / 2556)
        guard scale > 0 else { return nil }
        let originX = (viewSize.width - 1179 * scale) / 2
        let originY = (viewSize.height - 2556 * scale) / 2
        // 带中心（视图坐标）→ 画布坐标。
        let p = CGPoint(
            x: (viewSize.width / 2 - originX) / scale,
            y: (bandH / 2 - originY) / scale)
        let axis = CGPoint(x: g.end.x - g.start.x,
                           y: g.end.y - g.start.y)
        let len2 = axis.x * axis.x + axis.y * axis.y
        guard len2 > 0 else { return nil }
        var t = Double(((p.x - g.start.x) * axis.x
            + (p.y - g.start.y) * axis.y) / len2)
        t = min(max(t, 0), 1)
        let sorted = stops.sorted { $0.offset < $1.offset }
        var lo = sorted[0]
        var hi = sorted[sorted.count - 1]
        if t <= lo.offset {
            hi = lo
        } else if t < hi.offset {
            for i in 1..<sorted.count
            where t <= sorted[i].offset {
                lo = sorted[i - 1]
                hi = sorted[i]
                break
            }
        } else {
            lo = hi
        }
        let span = hi.offset - lo.offset
        let f = span > 0
            ? CGFloat((t - lo.offset) / span) : 0
        return UIColor(
            red: lo.r + (hi.r - lo.r) * f,
            green: lo.g + (hi.g - lo.g) * f,
            blue: lo.b + (hi.b - lo.b) * f,
            alpha: lo.a + (hi.a - lo.a) * f)
    }
}

private struct NativeSplashVectorResource: Decodable {
    struct ViewBox: Decodable {
        let x: Double
        let y: Double
        let width: Double
        let height: Double
    }

    let source: String
    let viewBox: ViewBox
    let background: NativeSplashGradientResource
    let logo: NativeSplashLogoResource
    let tagline: NativeSplashPathResource
}

private struct NativeSplashGradientResource: Decodable {
    struct Stop: Decodable {
        let offset: Double
        let color: String
        let opacity: Double
    }

    let start: [Double]
    let end: [Double]
    let stops: [Stop]
}

private struct NativeSplashLogoResource: Decodable {
    struct Detail: Decodable {
        let d: String
        let fill: String
        let opacity: Double
        let transform: [Double]
    }

    let bounds: [String: Double]
    let gradient: NativeSplashGradientResource
    let basePath: String
    let decoration: [Detail]
}

private struct NativeSplashPathResource: Decodable {
    let d: String
    let fill: String
    let opacity: Double
    let transform: [Double]
}

private struct NativeSplashGradient {
    let start: CGPoint
    let end: CGPoint
    let stops: [Gradient.Stop]
    /// 停点分量表（与 stops 同源同解析）：供状态
    /// 栏开屏带数据自答按投影插值取色（Splash
    /// BandData），绘制面仍走 stops 本体，两面
    /// 不漂移。降级单色件无资源停点 → 空表，
    /// SplashBandData 据此回 nil 走平色回落。
    let stopComponents: [(offset: Double, r: CGFloat,
                          g: CGFloat, b: CGFloat,
                          a: CGFloat)]

    init(_ resource: NativeSplashGradientResource) {
        // 下标守卫（AUD-E-01）：start/end 不足两元
        // 素时回退对角 (0,0)/(1,1)，不裸下标
        // trap；stops 为空回退透明双 stop，防空
        // Gradient 绘制异常。
        start = resource.start.count >= 2
            ? CGPoint(x: resource.start[0],
                      y: resource.start[1])
            : CGPoint(x: 0, y: 0)
        end = resource.end.count >= 2
            ? CGPoint(x: resource.end[0],
                      y: resource.end[1])
            : CGPoint(x: 1, y: 1)
        stops = resource.stops.isEmpty
            ? [Gradient.Stop(color: .clear, location: 0),
               Gradient.Stop(color: .clear, location: 1)]
            : resource.stops.map { stop in
                Gradient.Stop(
                    color: Color(hex: stop.color)
                        .opacity(stop.opacity),
                    location: CGFloat(stop.offset))
            }
        stopComponents = resource.stops.isEmpty
            ? []
            : resource.stops.map { stop in
                let rgb = T.rgbOf(stop.color) ?? (0, 0, 0)
                return (offset: stop.offset, r: rgb.0,
                        g: rgb.1, b: rgb.2,
                        a: CGFloat(stop.opacity))
            }
    }

    /// 单色渐变（开屏降级件专用，AUD-E-01）。
    init(solid color: Color) {
        start = CGPoint(x: 0, y: 0)
        end = CGPoint(x: 1, y: 1)
        stops = [Gradient.Stop(color: color, location: 0),
                 Gradient.Stop(color: color, location: 1)]
        stopComponents = []
    }

    var shading: GraphicsContext.Shading {
        .linearGradient(Gradient(stops: stops), startPoint: start, endPoint: end)
    }
}

private struct NativeSplashLogoDetail {
    let path: Path
    let opacity: Double
}

private struct NativeSplashLogo {
    let base: Path
    let gradient: NativeSplashGradient
    let details: [NativeSplashLogoDetail]
}

private struct NativeSplashTagline {
    let path: Path
    let color: Color
}

private extension Color {
    init(hex: String) {
        let raw = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        let value = UInt64(raw, radix: 16) ?? 0xFFFFFF
        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: 1
        )
    }
}

private enum NativeSVGPath {
    private static let tokenRegex = try! NSRegularExpression(
        pattern: "[-+]?(?:\\d*\\.\\d+|\\d+\\.?\\d*)(?:[eE][-+]?\\d+)?|[A-Za-z]"
    )

    static func parse(_ data: String) -> Path {
        let nsData = data as NSString
        let matches = tokenRegex.matches(in: data, range: NSRange(location: 0, length: nsData.length))
        let tokens = matches.map { nsData.substring(with: $0.range) }
        var path = Path()
        var index = 0
        var command: Character?
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var previousCubicControl: CGPoint?
        var previousQuadraticControl: CGPoint?
        var previousCommand: Character?

        func isCommand(_ token: String) -> Bool {
            token.count == 1 && token.first?.isLetter == true && token.first?.isNumber == false
        }
        func hasNumbers(_ count: Int) -> Bool {
            guard index + count <= tokens.count else { return false }
            return (0..<count).allSatisfy { !isCommand(tokens[index + $0]) }
        }
        func number() -> CGFloat {
            defer { index += 1 }
            return CGFloat(Double(tokens[index]) ?? 0)
        }
        func point(relative: Bool) -> CGPoint {
            let x = number()
            let y = number()
            return relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
        }
        func reflected(_ control: CGPoint?) -> CGPoint {
            guard let control else { return current }
            return CGPoint(x: 2 * current.x - control.x, y: 2 * current.y - control.y)
        }

        while index < tokens.count {
            if isCommand(tokens[index]) {
                command = tokens[index].first
                index += 1
                if command == "Z" || command == "z" {
                    path.closeSubpath()
                    current = subpathStart
                    previousCubicControl = nil
                    previousQuadraticControl = nil
                    previousCommand = command
                    command = nil
                    continue
                }
            }
            guard let active = command else { continue }
            let relative = active.isLowercase
            switch active.uppercased() {
            case "M":
                guard hasNumbers(2) else { command = nil; continue }
                let destination = point(relative: relative)
                path.move(to: destination)
                current = destination
                subpathStart = destination
                previousCubicControl = nil
                previousQuadraticControl = nil
                previousCommand = active
                command = relative ? "l" : "L"
            case "L":
                guard hasNumbers(2) else { command = nil; continue }
                let destination = point(relative: relative)
                path.addLine(to: destination)
                current = destination
                previousCubicControl = nil
                previousQuadraticControl = nil
                previousCommand = active
            case "H":
                guard hasNumbers(1) else { command = nil; continue }
                let x = number()
                current = CGPoint(x: relative ? current.x + x : x, y: current.y)
                path.addLine(to: current)
                previousCubicControl = nil
                previousQuadraticControl = nil
                previousCommand = active
            case "V":
                guard hasNumbers(1) else { command = nil; continue }
                let y = number()
                current = CGPoint(x: current.x, y: relative ? current.y + y : y)
                path.addLine(to: current)
                previousCubicControl = nil
                previousQuadraticControl = nil
                previousCommand = active
            case "C":
                guard hasNumbers(6) else { command = nil; continue }
                let c1 = point(relative: relative)
                let c2 = point(relative: relative)
                let destination = point(relative: relative)
                path.addCurve(to: destination, control1: c1, control2: c2)
                current = destination
                previousCubicControl = c2
                previousQuadraticControl = nil
                previousCommand = active
            case "S":
                guard hasNumbers(4) else { command = nil; continue }
                let prior = previousCommand?.uppercased()
                let c1 = (prior == "C" || prior == "S") ? reflected(previousCubicControl) : current
                let c2 = point(relative: relative)
                let destination = point(relative: relative)
                path.addCurve(to: destination, control1: c1, control2: c2)
                current = destination
                previousCubicControl = c2
                previousQuadraticControl = nil
                previousCommand = active
            case "Q":
                guard hasNumbers(4) else { command = nil; continue }
                let control = point(relative: relative)
                let destination = point(relative: relative)
                path.addQuadCurve(to: destination, control: control)
                current = destination
                previousQuadraticControl = control
                previousCubicControl = nil
                previousCommand = active
            case "T":
                guard hasNumbers(2) else { command = nil; continue }
                let prior = previousCommand?.uppercased()
                let control = (prior == "Q" || prior == "T") ? reflected(previousQuadraticControl) : current
                let destination = point(relative: relative)
                path.addQuadCurve(to: destination, control: control)
                current = destination
                previousQuadraticControl = control
                previousCubicControl = nil
                previousCommand = active
            default:
                command = nil
            }
        }
        return path
    }
}

private enum NativeSplashMotion {
    static func value(for progress: CGFloat) -> CGFloat {
        let clamped = min(max(progress, 0), 1)
        let peak: CGFloat = 0.46
        if clamped <= peak {
            return cubicBezierEase(clamped / peak)
        }
        return 1 - cubicBezierEase((clamped - peak) / (1 - peak))
    }

    private static func cubicBezierEase(_ input: CGFloat) -> CGFloat {
        let x = min(max(input, 0), 1)
        var lower: CGFloat = 0
        var upper: CGFloat = 1
        var t = x

        for _ in 0..<16 {
            let inverse = 1 - t
            let sampleX = 3 * inverse * inverse * t * 0.4
                + 3 * inverse * t * t * 0.2
                + t * t * t
            if abs(sampleX - x) < 0.00001 { break }
            if sampleX < x {
                lower = t
            } else {
                upper = t
            }
            t = (lower + upper) / 2
        }

        let inverse = 1 - t
        return 3 * inverse * t * t + t * t * t
    }
}

private extension Array where Element == Double {
    var affineTransform: CGAffineTransform {
        guard count == 6 else { return .identity }
        return CGAffineTransform(a: self[0], b: self[1], c: self[2], d: self[3], tx: self[4], ty: self[5])
    }
}

struct NativeFailureSplashIcon: View {
    let colorScheme: ColorScheme

    private static let sourceSize: CGFloat = 1024

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / Self.sourceSize
            var canvas = context
            canvas.translateBy(
                x: (size.width - Self.sourceSize * scale) / 2,
                y: (size.height - Self.sourceSize * scale) / 2
            )
            canvas.scaleBy(x: scale, y: scale)

            let isDark = colorScheme == .dark
            let bounds = CGRect(x: 0, y: 0, width: Self.sourceSize, height: Self.sourceSize)
            if isDark {
                canvas.fill(
                    Path(bounds),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: Color(hex: "#2A2A2C"), location: 0),
                            .init(color: Color(hex: "#222225"), location: 0.56),
                            .init(color: Color(hex: "#131316"), location: 1)
                        ]),
                        startPoint: CGPoint(x: 130, y: 0),
                        endPoint: CGPoint(x: 920, y: 1024)
                    )
                )
                canvas.fill(
                    Path(bounds),
                    with: .radialGradient(
                        Gradient(stops: [
                            .init(color: Color.white.opacity(0.075), location: 0),
                            .init(color: Color.white.opacity(0.025), location: 0.48),
                            .init(color: Color.clear, location: 1)
                        ]),
                        center: CGPoint(x: 486, y: 770),
                        startRadius: 0,
                        endRadius: 380
                    )
                )
            } else {
                canvas.fill(
                    Path(bounds),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: Color(hex: "#39B7FC"), location: 0),
                            .init(color: Color(hex: "#248EF2"), location: 0.52),
                            .init(color: Color(hex: "#0870E8"), location: 1)
                        ]),
                        startPoint: CGPoint(x: 0, y: 140),
                        endPoint: CGPoint(x: 1024, y: 884)
                    )
                )
                canvas.fill(
                    Path(bounds),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: Color.clear, location: 0),
                            .init(color: Color.black.opacity(0.055), location: 0.58),
                            .init(color: Color.black.opacity(0.16), location: 1)
                        ]),
                        startPoint: CGPoint(x: 500, y: 0),
                        endPoint: CGPoint(x: 500, y: 1024)
                    )
                )
                canvas.fill(
                    Path(bounds),
                    with: .radialGradient(
                        Gradient(stops: [
                            .init(color: Color.white.opacity(0.18), location: 0),
                            .init(color: Color.white.opacity(0.07), location: 0.38),
                            .init(color: Color.clear, location: 1)
                        ]),
                        center: CGPoint(x: 494, y: 778),
                        startRadius: 0,
                        endRadius: 360
                    )
                )
            }

            let fullTrail = Self.makeTrail()
            canvas.stroke(
                fullTrail,
                with: .color(Color.white.opacity(isDark ? 0.06 : 0.07)),
                style: StrokeStyle(lineWidth: 42, lineCap: .round, lineJoin: .round)
            )

            let upperTail = Self.makeUpperTail()
            canvas.stroke(
                upperTail,
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: Color.white.opacity(0.005), location: 0),
                        .init(color: Color.white.opacity(isDark ? 0.07 : 0.055), location: 0.52),
                        .init(color: Color.white.opacity(isDark ? 0.42 : 0.36), location: 1)
                    ]),
                    startPoint: CGPoint(x: 110, y: 570),
                    endPoint: CGPoint(x: 520, y: 428)
                ),
                style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round)
            )

            let mainSweep = Self.makeMainSweep()
            canvas.stroke(
                mainSweep,
                with: .color(Color.white.opacity(isDark ? 0.18 : 0.15)),
                style: StrokeStyle(lineWidth: 27, lineCap: .round, lineJoin: .round)
            )
            canvas.stroke(
                mainSweep,
                with: .color(Color.white.opacity(isDark ? 0.95 : 0.89)),
                style: StrokeStyle(lineWidth: 15, lineCap: .round, lineJoin: .round)
            )

            let lowerBend = Self.makeLowerBend()
            canvas.stroke(
                lowerBend,
                with: .color(Color.white.opacity(isDark ? 0.20 : 0.16)),
                style: StrokeStyle(lineWidth: 38, lineCap: .round, lineJoin: .round)
            )
            canvas.stroke(
                lowerBend,
                with: .color(Color.white.opacity(isDark ? 0.98 : 0.94)),
                style: StrokeStyle(lineWidth: 27, lineCap: .round, lineJoin: .round)
            )

            let lowerTail = Self.makeLowerTail()
            canvas.stroke(
                lowerTail,
                with: .color(Color.white.opacity(isDark ? 0.08 : 0.06)),
                style: StrokeStyle(lineWidth: 29, lineCap: .round, lineJoin: .round)
            )
            canvas.stroke(
                lowerTail,
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: Color.white.opacity(isDark ? 0.92 : 0.86), location: 0),
                        .init(color: Color.white.opacity(isDark ? 0.82 : 0.77), location: 0.48),
                        .init(color: Color.white.opacity(0.32), location: 1)
                    ]),
                    startPoint: CGPoint(x: 554, y: 864),
                    endPoint: CGPoint(x: 928, y: 780)
                ),
                style: StrokeStyle(lineWidth: 13, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 90, height: 90)
        .clipShape(RoundedRectangle(cornerRadius: Radius.panelS, style: .continuous))
        .accessibilityLabel(Lang.t("app.splash_icon_aria"))
    }

    private static func makeTrail() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 110, y: 570))
        path.addCurve(to: CGPoint(x: 520, y: 428), control1: CGPoint(x: 252, y: 468), control2: CGPoint(x: 402, y: 414))
        path.addCurve(to: CGPoint(x: 680, y: 452), control1: CGPoint(x: 610, y: 420), control2: CGPoint(x: 665, y: 414))
        path.addCurve(to: CGPoint(x: 600, y: 562), control1: CGPoint(x: 698, y: 485), control2: CGPoint(x: 657, y: 521))
        path.addCurve(to: CGPoint(x: 436, y: 700), control1: CGPoint(x: 548, y: 603), control2: CGPoint(x: 482, y: 651))
        path.addCurve(to: CGPoint(x: 410, y: 796), control1: CGPoint(x: 400, y: 741), control2: CGPoint(x: 392, y: 774))
        path.addCurve(to: CGPoint(x: 560, y: 865), control1: CGPoint(x: 421, y: 844), control2: CGPoint(x: 485, y: 865))
        path.addCurve(to: CGPoint(x: 928, y: 780), control1: CGPoint(x: 692, y: 872), control2: CGPoint(x: 834, y: 824))
        return path
    }

    private static func makeUpperTail() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 110, y: 570))
        path.addCurve(to: CGPoint(x: 520, y: 428), control1: CGPoint(x: 252, y: 468), control2: CGPoint(x: 402, y: 414))
        return path
    }

    private static func makeMainSweep() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 520, y: 428))
        path.addCurve(to: CGPoint(x: 680, y: 452), control1: CGPoint(x: 610, y: 420), control2: CGPoint(x: 665, y: 414))
        path.addCurve(to: CGPoint(x: 600, y: 562), control1: CGPoint(x: 698, y: 485), control2: CGPoint(x: 657, y: 521))
        path.addCurve(to: CGPoint(x: 436, y: 700), control1: CGPoint(x: 548, y: 603), control2: CGPoint(x: 482, y: 651))
        path.addCurve(to: CGPoint(x: 410, y: 796), control1: CGPoint(x: 400, y: 741), control2: CGPoint(x: 392, y: 774))
        return path
    }

    private static func makeLowerBend() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 410, y: 796))
        path.addCurve(to: CGPoint(x: 560, y: 865), control1: CGPoint(x: 421, y: 844), control2: CGPoint(x: 485, y: 865))
        return path
    }

    private static func makeLowerTail() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 554, y: 864))
        path.addCurve(to: CGPoint(x: 928, y: 780), control1: CGPoint(x: 692, y: 872), control2: CGPoint(x: 834, y: 824))
        return path
    }
}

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
    /// 任意时刻的同形 ISO 串（种子相对时间戳生成用，
    /// 与 isoNow 共用共享 formatter 与锁）。
    static func iso(_ date: Date) -> String {
        isoLock.lock()
        defer { isoLock.unlock() }
        return isoFull.string(from: date)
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

/// 自检注册属主盒（fix_image_item_face_
/// registry）：ItemImageView 的 image.item
/// 注册属主——稳定 UUID 随视图身份存续
/// （@StateObject 托管；@State 宏在本工
/// 具链缺失、不可用）。注册表按属主认领/
/// 注销，本盒使「注册与注销必为同一属主」
/// 不依赖视图结构体值身份。
final class FaceOwnerBox: ObservableObject {
    let id = UUID()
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
    /// 注册面触发面（fix_image_item_face_
    /// registry）：注册/注销不再押 .back-
    /// ground 的 UITestAnchor（UIViewRepre-
    /// sentable 的 updateUIView/dismantle
    /// 是 UIKit 细胞生命周期——本面嵌在
    /// LazyVGrid 细胞 + GeometryReader 最
    /// 深处，0.9.71/0.9.74 两代构建三景采
    /// 样恒 missing；同型缺陷 home.row 已
    /// 于 fix_home_row_registry 定案：真值
    /// 押细胞实现/拆卸即缺陷）。改由视图自
    /// 身 SwiftUI 生命周期驱动：onAppear
    /// 注册（与 loader.load 同钩、同位）、
    /// onDisappear 注销、源键 onChange 重
    /// 注册——「条目在位 ⇔ 本视图在席」由
    /// 构造保证；属主盒（@StateObject 托
    /// 管，@State 宏缺失口径）稳定 UUID，
    /// 状态闭包恒读本视图 loader 现值。注
    /// 册/注销各记一行 Diag（UITEST face
    /// image.item …），采样断层复跑可判。
    /// 结构由 verify [114] IF114 锁。
    @StateObject private var faceOwnerBox =
        FaceOwnerBox()

    /// 注册实例键（地标域组合，单点）：裸
    /// 键 = fid ?? url ?? "none"，带域 =
    /// 域 + ":" + 裸键（BF87-1 口径不变）。
    private var faceInstance: String {
        anchorScope.isEmpty
            ? (fileId ?? urlString ?? "none")
            : anchorScope + ":"
                + (fileId ?? urlString ?? "none")
    }

    /// 注册本面（生命周期单点）：条目状态
    /// 闭包捕获本视图 loader（@StateObject
    /// 稳定身份），读时恒现值——注册只需
    /// 在位、内容永不陈旧。
    private func registerFace() {
        UITestRegistry.shared.register(
            UITestSurfaceEntry(
                id: "image.item", kind: "image",
                instance: faceInstance,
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
                ]),
            owner: faceOwnerBox.id)
        DiagLog.shared.log(.info,
            "UITEST face image.item register "
            + "instance=\(faceInstance)")
    }

    /// 注销本面（只认属主，注册表语义防误
    /// 摘他面条目）。
    private func unregisterFace() {
        UITestRegistry.shared.unregister(
            owner: faceOwnerBox.id)
        DiagLog.shared.log(.info,
            "UITEST face image.item unregister "
            + "instance=\(faceInstance)")
    }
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
                        ? Icons.photoBadgeExclamationmark
                        : Icons.photo)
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
            // 注册面同钩在位（fix_image_item_
            // face_registry）：视图在席即注册，
            // 与加载触发同点——条目缺失从此只
            // 剩「视图从未在席」一义。
            registerFace()
        }
        // 源键变化重呈 loader（fix_image_card_
        // load）：gallery 换图/删项移位后瓦随项走
        // 靠此钩 + 闸门键控，旧图不再按位留守。
        // 注册面同钩重注册（实例键随源键走，
        // 注册表按属主移键、旧键不留残）。
        .onChange(of: fileId) { _ in
            loader.load(fileId: fileId,
                        urlString: urlString,
                        library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
            registerFace()
        }
        .onChange(of: urlString) { _ in
            loader.load(fileId: fileId,
                        urlString: urlString,
                        library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
            registerFace()
        }
        // 离席注销（fix_image_item_face_
        // registry）：与 onAppear 注册成对，
        // 不留跨场残影（锚点 dismantle 时机
        // 无保证的前科见文件头注册面注）。
        .onDisappear {
            unregisterFace()
        }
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
                    Image(systemName: Icons.photoBadgePlus)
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
                        .font(FontFactory.font(size: f15, weight: .regular))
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
                    Image(systemName: Icons.photoBadgeExclamationmark)
                    Text(Lang.t("media.image_unavailable"))
                        .font(FontFactory.font(size: f15, weight: .regular))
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

/// 块拖拽按压引擎（DragPressEngine / DragPressAnchor）
/// 已独立至 MomentDrag.swift（0.9.47 第二轮根治：滚动
/// 视图级单识别器全程所有，旧 DragPickupInstaller 整段
/// 删除、无兼容残留）。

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
                    // 看门狗前台计时（fix_image_
                    // first_entry_flash）：挂起期
                    // 不计入挂死窗、回前台重布防，
                    // 与哨兵停/续同点。
                    library.watchdogSceneSuspended()
                } else if phase == .active {
                    Library.launchResume()
                    library.watchdogSceneResumed()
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

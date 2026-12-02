// 图像视图族（上帝文件拆分 B16 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。ZoomableImageView +
// ItemImageView（image.item 注册面）+ MediaEmptyState
// （媒体空态组合单点）+ ImageBlockView +
// 选图器族（pickerFileName/PhotoPicker/
// MultiPhotoPicker）整段迁出。
import Combine
import Foundation
import SwiftUI
import UIKit
import PhotosUI
import UniformTypeIdentifiers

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
    /// 首页封面面声明（fix_cover_bucket）：仅
    /// 首页两封面调用点（列表卡/网格方卡，均
    /// anchorScope "cover"）传 true——本面解码
    /// 走封面专用桶 + 独立池（faceMaxPixel 派
    /// 生），编辑浏览永不逐出、回首页同步直达
    /// （IMG present via=cover）。余调用点恒
    /// false、桶与池逐值不变。
    var coverFace: Bool = false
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

    /// 本面解码桶（fix_cover_bucket 单点派
    /// 生）：封面面 = coverMaxPixel、余面 =
    /// blockMaxPixel；三处 load 触发点恒经
    /// 本派生、无第二口径。
    private var faceMaxPixel: CGFloat {
        coverFace
            ? MediaDecode.coverMaxPixel
            : MediaDecode.blockMaxPixel
    }

    /// 本面解码池身份（fix_adjudicate_0993_
    /// cells 格二）：与 faceMaxPixel 同点派
    /// 生——双桶同值（2048）后桶值不再具分
    /// 池判别性，池归属由本 lane 显式声明、
    /// 随 load 贯穿解码管线；三处 load 触发
    /// 点恒经本派生、无第二口径。
    private var faceLane: MediaDecode.Lane {
        coverFace ? .cover : .standard
    }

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
                    "via": { loader.resolvedVia },
                    "sync": {
                        loader.syncDirect
                            ? "true" : "false"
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
                        maxPixel: faceMaxPixel,
                        lane: faceLane)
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
                        maxPixel: faceMaxPixel,
                        lane: faceLane)
            registerFace()
        }
        .onChange(of: urlString) { _ in
            loader.load(fileId: fileId,
                        urlString: urlString,
                        library: library,
                        maxPixel: faceMaxPixel,
                        lane: faceLane)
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

/// 媒体空态组合单点（fix_image_empty_state_
/// overlap）：图片类卡块「真空态」（无源可加图）
/// 的图标 + 状态文案只此一处构成——纵向成组
/// （图标在上、文案在下，间距 = 媒体几何令牌
/// MediaGeom.gap）、组级同引 T.textSecondary，
/// 调用面只供图标/字号/文案/各自 opacity。
/// 退役的构成：图文卡图区旧形态把图标放占位
/// 面的 .overlay 居中、文案作 ZStack 直子级
/// 居中——双层各自独立居中、中心恒重合，图标
/// 压在文案正中糊成一团（用户 2026-11-30 截
/// 图实报）；图文行图半旧形态只有图标单层、
/// 无文案，与卡形态构成不一致（2026-11-29
/// 门禁裁定的统一空态文案在行形态缺位）。本
/// 组件使「同位重叠」在构成上不可能：组内元
/// 素由栈布局纵向排开、无第二条居中通道。断
/// 言由 verify [153] EO153 锁（构成单点 + 非
/// 同位机制 + 消费面计数）。
struct MediaEmptyState: View {
    let icon: String
    let iconSize: CGFloat
    var iconOpacity: Double = 1
    let text: String
    let textSize: CGFloat
    var textOpacity: Double = 1

    var body: some View {
        VStack(spacing: MediaGeom.gap) {
            Image(systemName: icon)
                .font(FontFactory.font(
                    size: iconSize, weight: .regular))
                .opacity(iconOpacity)
            Text(text)
                .font(FontFactory.font(
                    size: textSize, weight: .regular))
                .opacity(textOpacity)
        }
        .foregroundStyle(T.textSecondary)
    }
}

struct ImageBlockView: View {
    @ObservedObject var block: BlockState
    @ObservedObject var editor: EditorModel
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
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
                    "via": { loader.resolvedVia },
                    "sync": {
                        loader.syncDirect
                            ? "true" : "false"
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

// ── 编辑页背景合成族（feat_bg_image_option 方案 A 立、
// fix_bg_bottom_band_5 整面重构收官）──
// 备忘背景的三级合成单点：根/颜色底恒在最下（占
// 位与回落），图在位时强制铺满压其上；图面自
// feat_bg_blur_adaptive_veil 起为模糊图 + 自适
// 应面纱（固定面纱退役）。呈现优先级派生只此一处：
// 图 > 色 > 默认；首页卡面不消费（与颜色背景现
// 行口径一致）。合成本体自本批起为 UIKit 层
// （MemoBackgroundLayerView）——SwiftUI 托管根
// 的安全区协商连续两轮落空（树内出血底缘只达约
// 8pt / Form B 托管根照片仍止于 825.7pt，量测
// 逐值相同）后，帧与铺满改由 UIKit 构造钉死、
// 值应用改命令式单点，见 docs/reports/fix_bg_
// bottom_band_5.md。本族寄居图片视图族文件（呈
// 现面本体是图层加载/合成，与 ItemImageView 同
// 族；独立成文件须动构建 61 遍接线与计数锁全
// 集，本批不值当，寄居为有意取舍、报告已记）。

/// 编辑页根背景层（UIKit 本体，消费点唯一 = 承
/// 载宿主 EditorHostingController 的背景专层）：
/// 三级合成与旧 SwiftUI 形态逐项等价——底 =
/// T.memoBgUI(bgColor) 动态色（无色回根背景、
/// 随外观自动重解），图在位时模糊派生物以
/// UIImageView 强制铺满压其上、面纱为其上均
/// 匀色层（色源 T.bgUI 根背景 + BgVeilPolicy
/// 派生 alpha）；加载期底色占位、失败回底色。
///
/// 本体下沉 UIKit 的定因（fix_bg_bottom_band_
/// 5）：SwiftUI 托管根的安全区协商连续两轮落
/// 空——树内 .background 形态与 Form B 托管根
/// 形态下照片下缘量测逐值相同（止于 825.7pt、
/// 底带 26.3pt 独存），而 UIHostingController
/// 向托管内容传播安全区、托管内 ignoresSafe-
/// Area 不能推翻其底部应用（官方口径 safe-
/// AreaRegions 才是开关、外部实证同型短缺约
/// 21pt）。本层把四件事改成构造级保证：帧 =
/// 本视图 bounds（宿主 layoutSubviews 钉死、
/// 子层帧在自身 layoutSubviews 恒 = bounds）、
/// 铺满 = BgFillPolicy 三态（够高图等比填充
/// 逐值不变；不够高图只纵向拉伸补足、横向构
/// 图不动；极端短缺改延展带——本体等比居中
/// 不变形、缺口由图缘条带拉伸 + 追加模糊延
/// 展、交界羽化渐变掩码交叉淡化，见 BgEx-
/// tendPolicy；等比放大裁切经用户否掉不作
/// 回退；落定记 BGFILL 判读行、交界自然度
/// 由宿主 BGSEAM 剖面判读）、值应用 = apply 命令
/// 式单点（宿主以模型现值同步调用、不经任何
/// 视图重建）、判读 = 宿主对本层渲染条带自
/// 量测（BGBAND）。
///
/// 值应用语义：apply 幂等——(color, fid) 与已
/// 应用值相同且图已落定或加载在途时为空转，
/// 宿主可在订阅/出现/布局任一时机重复同步而
/// 不重演派生；fid 变更即新铸加载器（与旧
/// SwiftUI 形态 .id(fid) 重建同语义），旧图不
/// 串、旧派生回程以代次守卫弃置。淡入沿
/// BG164：缓存直达不淡、异步落定 0.25s 淡入
/// （图与面纱同动）。外观切换：底色为动态
/// UIColor 自动重解、面纱 alpha 在 trait 变
/// 更时按已落定亮度重算（不重派生图）。
final class MemoBackgroundLayerView: UIView {
    /// 已应用的两值（宿主判读面：带区自量测的
    /// 期望面与 BGAPPLY 分账读此）。
    private(set) var appliedColor: String?
    private(set) var appliedFid: String?
    /// 视觉派生物已落定（图面在位）。
    var hasVisual: Bool { visual != nil }

    /// 延展交界（层本地 y、本体上/下缘）：extend
    /// 态且条带在位时在位——宿主 BGSEAM 剖面判
    /// 读的采样锚；其余状态 nil（不判读）。
    var extendJunctions: [CGFloat]? {
        guard fillDecision.mode == .extend,
              extendReady, let visual,
              bounds.width > 0, bounds.height > 0
        else { return nil }
        let g = BgExtendGeometry.resolve(
            imageSize: visual.image.size,
            frameSize: bounds.size,
            feather: CGFloat(
                BgExtendPolicy.featherPt))
        return [g.bodyRect.minY, g.bodyRect.maxY]
    }

    /// 自检探针读面（fix_bg_transition_
    /// flash）：帧采样器（场景 bg_transi-
    /// tion_flash）与落定判据的只读面——填
    /// 充形态/条带就绪/图面 alpha/逐点亮
    /// 度，全为派生读、不写状态。
    var probeFillMode: String {
        switch fillDecision.mode {
        case .fill: return "fill"
        case .stretch: return "stretch"
        case .extend: return "extend"
        }
    }

    var probeExtendReady: Bool { extendReady }

    var probeImageAlpha: Double {
        Double(imageView.alpha)
    }

    /// 渲染层逐点亮度（StatusBarPixel.
    /// layerPoint 同口径、读渲染层实景）：
    /// y 为层本地坐标（带区判读取上带中
    /// 点、本体判读取层心）；读不到回 -1。
    /// 亮度为 sRGB 加权近似（判读阈值两
    /// 侧裕量足，不作色度量测用）。
    func probeLuminance(y: CGFloat) -> Double {
        guard bounds.width > 0, bounds.height > 0,
              let c = StatusBarPixel.layerPoint(
                layer: layer,
                point: CGPoint(
                    x: bounds.width / 2, y: y))
        else { return -1 }
        var r: CGFloat = 0, g: CGFloat = 0
        var b: CGFloat = 0, a: CGFloat = 0
        guard c.getRed(&r, green: &g, blue: &b,
                       alpha: &a) else { return -1 }
        return 0.2126 * Double(r)
            + 0.7152 * Double(g)
            + 0.0722 * Double(b)
    }

    private let imageView = UIImageView()
    private let extendTopView = UIImageView()
    private let extendBottomView = UIImageView()
    private let extendTopMask = CAGradientLayer()
    private let extendBottomMask = CAGradientLayer()
    private let veilView = UIView()
    private var visual: MediaDecode.BgVisual?
    /// 当前填充判定（BgFillPolicy 派生、布局/
    /// 落定两处刷新；BGFILL 判读读此）。
    private var fillDecision = BgFillPolicy
        .Decision(mode: .fill, verticalFactor: 1)
    /// 延展条带已装入（extend 态呈现完整的标
    /// 记：本体与两带同在位才判读交界）。
    private var extendReady = false
    private var loader: BgVisualLoader?
    private var loaderSink: AnyCancellable?
    private var generation = 0
    /// 当前视觉/加载器所绑的 fid（层的工作同一
    /// 性）：apply 的分流只认它——成对值记忆账
    /// （旧「已应用」标记 + (色, fid) 成对账）曾把迟到
    /// 一拍的旧值同步判成「已应用」而吞掉新值，
    /// fix_bg_apply_instant 整组退役。
    private var boundFid: String?
    /// 在飞重建的触发源（落定 BGAPPLY 行沿触发
    /// 源记账：变更那一刻链走没走通以此判）。
    private var pendingTrig = "initial"
    /// 异步路起点（fix_bg_first_entry_flash）：
    /// apply 进异步派生时置位、落定记 BGTIME
    /// settle 行后清零——「apply → 图面落定」
    /// 的间隔即旧形态转场首帧空态的时长，逐
    /// 次实测入账（缓存路不经此点、恒零窗口）。
    private var applyStartAt: CFAbsoluteTime = 0
    /// 落定钩子（宿主接带区自量测调度）：图落
    /// 定 / 回落色面 / 外观变更后各触发一次。
    var onSettled: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        isUserInteractionEnabled = false
        clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        // 延展层（extend 态专用、恒居本体之下）：
        // 内容 = 图缘条带拉伸装入（帧由几何单
        // 点给、见 layoutContent），交界羽化靠
        // 渐变掩码（alpha 在重叠区线性渐变）；
        // 掩码先建、内容落定后装。
        for v in [extendTopView, extendBottomView] {
            v.contentMode = .scaleToFill
            v.clipsToBounds = true
            v.isHidden = true
            addSubview(v)
        }
        extendTopView.layer.mask = extendTopMask
        extendBottomView.layer.mask = extendBottomMask
        veilView.isHidden = true
        addSubview(imageView)
        addSubview(veilView)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layoutContent()
    }

    /// 内容布局单点（布局/落定共用）：强制铺
    /// 满的帧钉点——面纱帧恒 = 本层 bounds
    /// （本层帧由宿主钉 = 承载 bounds，见
    /// EditorHostingController），图面帧按填
    /// 充三态：fill/stretch 帧 = bounds（fill
    /// 等比填充、够高图与旧形态逐值同；
    /// stretch 在帧 = bounds 下横向恰为等宽
    /// 映射、只纵向拉伸补高）；extend 本体帧
    /// = BgExtendGeometry 的等比居中 body-
    /// Rect（帧宽高比与源图恒等 = 几何不变
    /// 形），两延展带帧 = 含羽化重叠的 band-
    /// Rect、掩码渐变随交界几何在此对齐。无
    /// 视觉派生物时图面回占位形（帧 =
    /// bounds、无图、延展隐）。
    private func layoutContent() {
        veilView.frame = bounds
        guard let visual else {
            imageView.frame = bounds
            setExtendVisible(false)
            return
        }
        let d = BgFillPolicy.resolve(
            imageSize: visual.image.size,
            frameSize: bounds.size)
        fillDecision = d
        switch d.mode {
        case .fill:
            imageView.frame = bounds
            imageView.contentMode = .scaleAspectFill
            setExtendVisible(false)
        case .stretch:
            imageView.frame = bounds
            imageView.contentMode = .scaleToFill
            setExtendVisible(false)
        case .extend:
            let g = BgExtendGeometry.resolve(
                imageSize: visual.image.size,
                frameSize: bounds.size,
                feather: CGFloat(
                    BgExtendPolicy.featherPt))
            imageView.frame = g.bodyRect
            imageView.contentMode = .scaleToFill
            extendTopView.frame = g.topBandRect
            extendBottomView.frame = g.bottomBandRect
            alignExtendMasks(geometry: g)
            setExtendVisible(extendReady)
        }
    }

    /// 延展掩码对齐：渐变在本视图本地坐标——
    /// 上带 alpha 自带顶恒 1、至交界（body-
    /// Rect.minY）起线性渐变、到交界 + 羽化
    /// 宽处归 0；下带镜像（带顶 0、羽化宽内
    /// 渐变至 1、其后恒 1）。线性渐变下复合
    /// 剖面的单步阶跃 ≤ 两场亮度差 / 羽化宽
    /// （BgExtendPolicy.compositeStepBound
    /// 的构造依据）；掩码更新关隐式动画防布
    /// 局期抖动。
    private func alignExtendMasks(
        geometry g: BgExtendGeometry.Result) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let feather = CGFloat(BgExtendPolicy.featherPt)
        let topH = g.topBandRect.height
        extendTopMask.frame = extendTopView.bounds
        if topH > 0 {
            let seam = g.bodyRect.minY / topH
            let end = min(1, (g.bodyRect.minY
                + feather) / topH)
            extendTopMask.locations = [
                0, NSNumber(value: Double(seam)),
                NSNumber(value: Double(end))]
            extendTopMask.colors = [
                UIColor(white: 1, alpha: 1).cgColor,
                UIColor(white: 1, alpha: 1).cgColor,
                UIColor(white: 1, alpha: 0).cgColor]
        }
        let botH = g.bottomBandRect.height
        extendBottomMask.frame = extendBottomView.bounds
        if botH > 0 {
            let end = min(1, feather / botH)
            extendBottomMask.locations = [
                0, NSNumber(value: Double(end)), 1]
            extendBottomMask.colors = [
                UIColor(white: 1, alpha: 0).cgColor,
                UIColor(white: 1, alpha: 1).cgColor,
                UIColor(white: 1, alpha: 1).cgColor]
        }
        CATransaction.commit()
    }

    private func setExtendVisible(_ on: Bool) {
        extendTopView.isHidden = !on
        extendBottomView.isHidden = !on
    }

    /// 填充判读行（落定单点记）：三态各一行
    /// ——fill 恒定行；stretch 记倍率；extend
    /// 记名义倍率 + extreme=1（极端档处置 =
    /// 用户 (c) 案延展带、本体不再直拉；交界
    /// 自然度另由宿主 BGSEAM 剖面判读）。
    private func logFill(fid: String) {
        switch fillDecision.mode {
        case .fill:
            DiagLog.shared.log(.info,
                "BGFILL fid=\(fid) mode=fill")
        case .stretch:
            DiagLog.shared.log(.info,
                "BGFILL fid=\(fid) mode=stretch"
                + " fy=" + String(format: "%.2f",
                    fillDecision.verticalFactor))
        case .extend:
            DiagLog.shared.log(.info,
                "BGFILL fid=\(fid) mode=extend"
                + " fy=" + String(format: "%.2f",
                    fillDecision.verticalFactor)
                + " extreme=1")
        }
    }

    /// 值应用单点（命令式）：以宿主传入的现值同
    /// 步背景两值。本层无值记忆（fix_bg_apply_
    /// instant）：每次调用按入参全量重申静态面
    /// （底色/读数），图面分流只认工作同一性
    /// boundFid——同 fid 视觉在位即真值在屏、在
    /// 飞等其落定；异 fid 整组重建。每次调用各
    /// 记一行 BGAPPLY 全账（trig 触发源 + 应用
    /// 的 fid/色值 + via 派生来源）——新值的应
    /// 用不靠重进页面、装机后桥读 Diag 即判变
    /// 更那一刻链走没走通；异步落定沿触发源另
    /// 记一行 via=async（落定时刻）。
    func apply(color: String?, fid: String?,
               library: Library, source: String) {
        backgroundColor = T.memoBgUI(color)
        appliedColor = color
        appliedFid = fid
        let hex = color ?? "-"
        guard let fid else {
            // 无图面：视觉族确有绑定才整组回收；
            // 纯色面每次重申底色即全量应用。
            if boundFid != nil || loader != nil
                || visual != nil {
                generation += 1
                boundFid = nil
                loader = nil
                loaderSink = nil
                visual = nil
                extendReady = false
                imageView.image = nil
                veilView.isHidden = true
                layoutContent()
            }
            DiagLog.shared.log(.info,
                "BGAPPLY trig=\(source) fid=-"
                + " color=" + hex + " via="
                + (color == nil ? "default" : "color"))
            onSettled?()
            return
        }
        if fid == boundFid {
            DiagLog.shared.log(.info,
                "BGAPPLY trig=\(source)"
                + " fid=\(fid) color=" + hex
                + " via="
                + (visual != nil ? "settled"
                                  : "inflight"))
            return
        }
        // 异 fid：整组重建（代际 +1、旧面即撤）。
        generation += 1
        boundFid = fid
        pendingTrig = source
        extendReady = false
        let key = ImageSourceKey(fileId: fid,
                                 urlString: nil)
        if let hit = MediaDecode.cachedBgVisual(
            for: key) {
            loader = nil
            loaderSink = nil
            visual = hit
            imageView.image = hit.image
            presentSettled(fid: fid, fade: false)
            DiagLog.shared.log(.info,
                "BGAPPLY trig=\(source)"
                + " fid=\(fid) color=" + hex
                + " via=cache")
            return
        }
        // 异步派生：每 fid 新铸加载器（派生管线
        // 本体 BgVisualLoader/MediaDecode 零改
        // 动——原图汇合/模糊/采样/缓存全沿既有
        // 单点），落定以代次守卫防旧 fid 回覆。
        applyStartAt = CFAbsoluteTimeGetCurrent()
        visual = nil
        imageView.image = nil
        imageView.alpha = 0
        veilView.isHidden = true
        layoutContent()
        let gen = generation
        let fresh = BgVisualLoader()
        loader = fresh
        loaderSink = fresh.$visual.sink {
            [weak self] v in
            guard let self, let v else { return }
            guard self.generation == gen else {
                // 旧代弃置决策行（audit_diag_
                // decision_coverage）：换 fid 后
                // 旧派生落定被代次守卫丢弃此前
                // 静默，背景不换时无从对因。
                DiagLog.shared.log(.info,
                    "BGAPPLY stale drop fid=\(fid)"
                    + " gen=\(gen)"
                    + " cur=\(self.generation)")
                return
            }
            self.visual = v
            self.imageView.image = v.image
            self.presentSettled(fid: fid, fade: true)
            DiagLog.shared.log(.info,
                "BGAPPLY trig="
                + "\(self.pendingTrig)"
                + " fid=\(fid) color="
                + (self.appliedColor ?? "-")
                + " via=async")
            if self.applyStartAt > 0 {
                let settleMs = Int(
                    (CFAbsoluteTimeGetCurrent()
                        - self.applyStartAt) * 1000)
                DiagLog.shared.log(.info,
                    "BGTIME settle fid=\(fid) "
                    + "ms=\(settleMs)")
                self.applyStartAt = 0
            }
        }
        veilView.alpha = 0
        extendTopView.alpha = 0
        extendBottomView.alpha = 0
        fresh.load(fileId: fid, library: library)
    }

    /// 落定呈现收口（cache/async 两路共用）：
    /// 布局、面纱、判读行先行；非 extend 态按
    /// fade 直达/淡入（沿 BG164：缓存直达不
    /// 淡、异步落定 0.25s 淡入、图与面纱同
    /// 动）；extend 态转 prepareExtend——条
    /// 带在位后本体与两带同淡，不在条带缺位
    /// 时先亮本体（半成品构图不呈现）。
    private func presentSettled(fid: String,
                                fade: Bool) {
        layoutContent()
        refreshVeil()
        logFill(fid: fid)
        if fillDecision.mode == .extend {
            prepareExtend(fid: fid, fade: fade)
            return
        }
        if fade {
            UIView.animate(withDuration: 0.25) {
                self.imageView.alpha = 1
                self.veilView.alpha = 1
            }
        } else {
            imageView.alpha = 1
            veilView.alpha = 1
        }
        onSettled?()
    }

    /// 延展条带备妥（extend 态落定支）：同
    /// 步备妥后装入——派生源恒为已落定视觉
    /// 派生物（裁切 + 同源追加模糊、纯 CPU
    /// 无 IO），备妥点即落定点：缓存探针/同
    /// 步派生同出 MediaDecode.extendStrips
    /// 单点（其内先查条带缓存），派生失败
    /// （裁不出）以整幅视觉图兜底装带（带面
    /// 仍是图内容、系统底色不露，羽化照
    /// 旧），装入后与本体同淡、落定钩子再
    /// 触发（宿主 BGBAND/BGSEAM 在条带在
    /// 位后才判读）。
    ///
    /// 同步化的定因（fix_bg_transition_
    /// flash）：旧形态条带走后台异步派生 —
    /// —缓存路（视觉命中、重复打开的常态）
    /// 下本体 alpha 从未压过，条带回主线程
    /// 装入前屏幕是「本体居中 + 上下缺口露
    /// 底色」的半幅呈现，与本层「延展未就
    /// 位整幅不呈现」的口径相悖，且窗口恰
    /// 落在开篇过渡的首帧附近（真机实报
    /// 10–20ms 苍白闪）。备妥改同步后任一
    /// 路径下本体与两带同帧在位，窗口按构
    /// 造不存在；异步代次状态（extendReq-
    /// uestedGen 与分发/回装两支）整组退役。
    private func prepareExtend(fid: String,
                               fade: Bool) {
        guard let visual else { return }
        let key = ImageSourceKey(fileId: fid,
                                 urlString: nil)
        let strips = MediaDecode.extendStrips(
            for: key, visual: visual)
        mountExtend(top: strips?.top
                        ?? visual.image,
                    bottom: strips?.bottom
                        ?? visual.image,
                    fade: fade)
    }

    /// 延展装入单点：图装两带、就绪标记置位、
    /// 重布局显形、与本体/面纱同淡（或直达）。
    private func mountExtend(top: UIImage,
                             bottom: UIImage,
                             fade: Bool) {
        extendTopView.image = top
        extendBottomView.image = bottom
        extendReady = true
        layoutContent()
        if fade {
            UIView.animate(withDuration: 0.25) {
                self.imageView.alpha = 1
                self.veilView.alpha = 1
                self.extendTopView.alpha = 1
                self.extendBottomView.alpha = 1
            }
        } else {
            imageView.alpha = 1
            veilView.alpha = 1
            extendTopView.alpha = 1
            extendBottomView.alpha = 1
        }
        onSettled?()
    }

    /// 面纱重算（外观/落定共用）：alpha 由已落
    /// 定亮度经 BgVeilPolicy 按当前外观派生、
    /// 色源恒 T.bgUI（与 SwiftUI 令牌 T.bg 同
    /// 值单源）；无派生物时面纱恒隐。
    private func refreshVeil() {
        guard let visual else {
            veilView.isHidden = true
            return
        }
        let dark = traitCollection
            .userInterfaceStyle == .dark
        let a = BgVeilPolicy.veilAlpha(
            luminance: visual.luminance, dark: dark)
        veilView.backgroundColor = T.bgUI
            .withAlphaComponent(CGFloat(a))
        veilView.isHidden = false
    }

    override func traitCollectionDidChange(
        _ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        guard traitCollection.userInterfaceStyle
            != previous?.userInterfaceStyle
        else { return }
        // 底色是动态 UIColor（系统按新外观自动
        // 重解）；面纱 alpha 按新外观账重算。
        refreshVeil()
        onSettled?()
    }
}

/// 背景图预览层（底表当前图预览专用）：现行解
/// 码管线降采样加载（背景桶 MediaDecode.
/// backgroundMaxPixel——顺带预热全幅视觉派生
/// 的原图缓存），成图淡入；加载失败/未成图时
/// 透明，不另设占位面。可见性由 loader.image
/// 是否在位在 body 内直派生（fix_bg_image_
/// not_applied）：旧形态经 BgFadeState +
/// onChange(of: loader.image) 中介翻转——全
/// 幅面同形态首会话不达（见下视觉层注），本
/// 面一并收口对齐 ItemImageView 的直派生形
/// 态，中介整组退役；淡入走 .animation
/// (value:) 挂在位布尔——缓存直达首帧即在
/// 位不淡、异步成图 0.25s 淡入（沿 BG164
/// 语义）。
struct MemoBgImageLayer: View {
    let fileId: String
    var library: Library
    @StateObject private var loader = ImageLoader()

    var body: some View {
        ZStack {
            if let img = loader.image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .opacity(loader.image == nil ? 0 : 1)
        .animation(.easeIn(duration: 0.25),
                   value: loader.image != nil)
        .onAppear {
            loader.load(
                fileId: fileId, urlString: nil,
                library: library,
                maxPixel: MediaDecode.backgroundMaxPixel)
        }
    }
}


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
            + "instance=\(faceInstance) src=media")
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
                        .foregroundStyle(T.textSecondary)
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
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        // 深色可辨性（2026-12-28）：次级灰再压
        // 0.3–0.5 alpha 压最差合成底仅 1.5–2.4，
        // 深色升至 0.85 下限（Web 图库/图文空态
        // 深色去稀释同账）；浅色档位不变。
        let floor = scheme == .dark ? 0.85 : 0
        VStack(spacing: MediaGeom.gap) {
            Image(systemName: icon)
                .font(FontFactory.font(
                    size: iconSize, weight: .regular))
                .opacity(max(iconOpacity, floor))
            Text(text)
                .font(FontFactory.font(
                    size: textSize, weight: .regular))
                .opacity(max(textOpacity, floor))
        }
        .foregroundStyle(T.textSecondary)
    }
}

struct ImageBlockView: View {
    @ObservedObject var block: BlockState
    @ObservedObject var editor: EditorModel
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    /// 双栏窄屏媒体限高（nil 现行 668 contain）。
    @Environment(\.dualNarrowMediaCap)
    private var mediaCap: CGFloat?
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
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(24)
                .contentCard(radius: Radius.cardL)
                .background {
                    if lifted {
                        LiftFrame(faceRadius: Radius.cardL)
                    }
                }
                // 一次性手势提示触发点（impl_
                // image_gesture_hint，审计
                // P-09）：空图态且非卡编辑态时
                // 报到；裁决在 GestureHint-
                // Center 单点。
                .gestureHintTrigger(
                    .imageCard,
                    enabled: !editor.isCardEditing(
                        block.id))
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
                // 双栏窄屏限高档（mediaCap 在位）：
                // fill 栏宽原比例居中裁切高钳
                // 220，清晰度/解码不动、点按全屏
                // 看全图；nil 档现行 fit 668 不变。
                AnimImageView(
                    image: img,
                    mode: mediaCap == nil
                        ? .scaleAspectFit
                        : .scaleAspectFill,
                    fitMaxHeight: 668,
                    fillCapHeight: mediaCap)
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
                .foregroundStyle(T.textSecondary)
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
        .imageFaceA11y(editor.faceA11yLabel(block))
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
    var onPickVideo: ((URL, String) -> Void)? = nil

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
                    // 回调内先拷贝到自有临时文件
                    // （系统临时 URL 回调后回收），
                    // 不整文件读入内存；入店走编辑
                    // 模型异步管线（占位先行）。
                    guard let url else { return }
                    let dst = FileManager.default
                        .temporaryDirectory
                        .appendingPathComponent(
                            "attach-\(UUID().uuidString)-\(name)")
                    do {
                        try FileManager.default.copyItem(
                            at: url, to: dst)
                    } catch {
                        DiagLog.shared.log(.error,
                            "ATTACH video fetch copy failed: \(error) src=media")
                        return
                    }
                    DispatchQueue.main.async {
                        onPickVideo(dst, name)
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




/// 文档选择器 UIKit 桥（fix_attach_picker_video
/// _async）：整替 SwiftUI .fileImporter——单选
/// 配置无圆标 + confirmationDialog 退场竞态吞
/// 点按（真机实报点文件无反应）。多选形态圆标
/// 勾选、asCopy 拷贝入沙盒（回调 URL 自有、
/// 无安全域时序），与 PhotoPicker 同构。
struct DocumentPicker: UIViewControllerRepresentable {
    var types: [UTType]
    var multi = true
    var onPick: ([URL]) -> Void
    var onCancel: () -> Void = {}

    func makeUIViewController(context: Context)
        -> UIDocumentPickerViewController {
        let vc = UIDocumentPickerViewController(
            forOpeningContentTypes: types, asCopy: true)
        vc.allowsMultipleSelection = multi
        vc.delegate = context.coordinator
        DiagLog.shared.log(.info,
            "ATTACH picker present multi=\(multi ? 1 : 0)")
        return vc
    }
    func updateUIViewController(
        _ vc: UIDocumentPickerViewController,
        context: Context) {}
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    final class Coordinator: NSObject,
        UIDocumentPickerDelegate {
        var parent: DocumentPicker
        init(_ p: DocumentPicker) { parent = p }
        func documentPicker(
            _ c: UIDocumentPickerViewController,
            didPickDocumentsAt urls: [URL]) {
            DiagLog.shared.log(.info,
                "ATTACH picker pick count=\(urls.count)")
            parent.onPick(urls)
        }
        func documentPickerWasCancelled(
            _ c: UIDocumentPickerViewController) {
            DiagLog.shared.log(.info,
                "ATTACH picker cancel")
            parent.onCancel()
        }
    }
}

/// 附件异步导入任务（占位先行）：选中即入编辑
/// 模型 pending 队列呈占位面，拷贝/入店/封面
/// 全后台，主线程只翻状态；pending 不落盘
/// （被杀无死块），完成原位换真块。
final class AttachImportJob: ObservableObject,
    Identifiable {
    let id = UUID().uuidString
    let name: String
    let size: Int
    let isVideo: Bool
    var sourceURL: URL
    @Published var stage = "importing"
    @Published var progress: Double? = nil
    @Published var failed = false
    @Published var poster: UIImage? = nil
    @Published var aspect: CGFloat = 16 / 9
    var cancelled = false
    init(url: URL, name: String, size: Int,
         isVideo: Bool) {
        sourceURL = url; self.name = name
        self.size = size; self.isVideo = isVideo
    }
}

/// 导入占位面：视频同尺寸面 + 封面/进度环 +
/// 文件名体积 + 取消；失败转重试/移除面。
struct AttachImportPlaceholder: View {
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject var job: AttachImportJob
    var onCancel: () -> Void
    var onRetry: () -> Void
    var body: some View {
        RoundedRectangle(cornerRadius: Radius.cardS)
            .fill(T.contentBg)
            .aspectRatio(job.isVideo ? job.aspect : 4,
                         contentMode: .fit)
            .overlay {
                if let poster = job.poster {
                    Image(uiImage: poster)
                        .resizable().scaledToFill()
                        .clipped()
                }
            }
            .overlay {
                VStack(spacing: 6) {
                    if job.failed {
                        Text(Lang.t("attach.import_failed"))
                        HStack(spacing: 16) {
                            Button(Lang.t("media.retry"),
                                   action: onRetry)
                            Button(Lang.t("action.cancel"),
                                   action: onCancel)
                        }
                    } else {
                        if let p = job.progress {
                            ProgressView(value: p)
                                .frame(width: 160)
                            Text("\(Int(p * 100))%")
                        } else {
                            ProgressView()
                        }
                        Text("\(job.name) · \(job.size) B")
                            .lineLimit(1)
                        Button(Lang.t("action.cancel"),
                               action: onCancel)
                    }
                }
                .font(.footnote)
                .foregroundStyle(T.textSecondary)
                .padding(12)
            }
            .clipShape(RoundedRectangle(
                cornerRadius: Radius.cardS))
            .padding(.vertical, 4)
    }
}

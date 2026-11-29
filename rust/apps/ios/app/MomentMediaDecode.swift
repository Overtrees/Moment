// 媒体解码族（上帝文件拆分 B6 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。MediaDecode（解码
// 管线/共享缓存/帧时长）+ AnimImageView（块内
// 动图承载）+ ImageLoader（身份键控加载）+
// imgToneHex（自检读面色调）整段迁出。
import Foundation
import SwiftUI
import UIKit
import ImageIO

// ── 图片块：fileId 走 FFI 附件字节，URL 走网络 ──────
/// 媒体解码管线单点（审计批 3 收口：AUD-E-04/
/// D-06/D-07）：解码、共享缓存、帧时长三件在
/// 此一处，ImageLoader.publish 是唯一调用方
/// （SVG 嗅探分流在其前）。旧 decodeImage 自
/// 由函数（全尺寸逐帧、帧时长只读 GIF 字典、
/// 无缓存——同图在列表/编辑/图片页多面各自全
/// 尺寸重解）整体替换为本处，不留旧路。
// APNG 属性字典键：本工具链 SDK 的
// CGImageProperties.h 缺 kCGImageProperty-
// APNGDictionary 本体的 extern 声明（其
// DelayTime/UnclampedDelayTime 等子键都在、
// 唯字典键被漏）——按 Apple 文档常量值
// "{APNG}" 自备同名同值定义，运行时
// ImageIO 回的帧属性字典即以此串为键。
// SDK 补齐该声明后删本节、改回系统常量。
private let kCGImagePropertyAPNGDictionary: CFString =
    "{APNG}" as CFString

enum MediaDecode {
    /// 块内呈现面降采样上限（纯核心口径的
    /// CGFloat 面，MediaDecodePolicy 单点）。
    static var blockMaxPixel: CGFloat {
        CGFloat(MediaDecodePolicy.blockMaxPixel)
    }

    /// 共享解码缓存：键 = 源键 + 尺寸桶（同源
    /// 不同桶各存一份——图片页全尺寸与块内降
    /// 采样不互覆）；附件字节按 id 写一次读多
    /// 次、内容不可变，故键不含内容哈希。cost
    /// 按解码后像素估算，总量上限护内存。
    private static let cache:
        NSCache<NSString, UIImage> = {
            let c = NSCache<NSString, UIImage>()
            c.totalCostLimit = 96 * 1024 * 1024
            return c
        }()

    private static func cacheKey(
        _ key: ImageSourceKey, maxPixel: CGFloat?
    ) -> NSString {
        let src = key.fileId
            ?? key.urlString ?? "none"
        let bucket = maxPixel.map { Int($0) } ?? 0
        return "\(src)|\(bucket)" as NSString
    }

    /// 在途解码合流（fix_image_first_entry_
    /// flash）：同键解码只许一份在途——封面与
    /// 编辑器面（或预取与面自身加载）同图相遇
    /// 时旧形态各读各解、解码双付；现后到者在
    /// NSCondition 上等先行者落缓存后直读。解
    /// 码本体在锁外跑（不堵异键）；先行者失败
    /// （未存）时等待者醒来见缓存仍空、自任解
    /// 码以自身数据重试，失败语义与旧单路一致。
    private static let decodeGate = NSCondition()
    private static var decodeInFlight:
        Set<NSString> = []

    /// 汇合点：缓存命中直出（data 不再解码）；
    /// 未命中解码后存入（失败不存——失败行由
    /// loader 沿旧口径记）。同键在途时合流等
    /// 待（见 decodeInFlight 注）。
    static func image(for key: ImageSourceKey,
                      data: Data,
                      maxPixel: CGFloat?) -> UIImage? {
        let ck = cacheKey(key, maxPixel: maxPixel)
        decodeGate.lock()
        while true {
            if let hit = cache.object(forKey: ck) {
                decodeGate.unlock()
                return hit
            }
            if !decodeInFlight.contains(ck) {
                decodeInFlight.insert(ck)
                break
            }
            decodeGate.wait()
        }
        decodeGate.unlock()
        let img = decode(data, maxPixel: maxPixel)
        decodeGate.lock()
        if let img {
            let cost = Int(img.size.width
                * img.size.height
                * img.scale * img.scale * 4)
            cache.setObject(img, forKey: ck,
                            cost: cost)
        }
        decodeInFlight.remove(ck)
        decodeGate.broadcast()
        decodeGate.unlock()
        return img
    }

    /// 缓存只读探针（fix_card_edit_image_transi-
    /// tions）：不取数、不解码——loader 在发异步
    /// 加载前先探，命中即同步直达发布（选图回程
    /// 的图在写入时已预热本缓存，加图/换图首帧
    /// 即图面、无占位空窗）。未命中恒走旧异步路，
    /// 进入路径的加载决策不经本探针改判（与进入
    /// 首帧骨架线的分工界）。
    static func cachedImage(
        for key: ImageSourceKey, maxPixel: CGFloat?
    ) -> UIImage? {
        cache.object(forKey: cacheKey(key,
                                      maxPixel: maxPixel))
    }

    /// 选图回程预热（同上批）：附件写入成功后以
    /// 刚到手的内存字节在后台解码入块内桶——字
    /// 节本就在手边，不等呈现层再经存储读回 +
    /// 解码的异步全程。SVG 不走本管线（loader
    /// 汇合点自有光栅路），嗅探命中直接跳过；解
    /// 码失败不入缓存（沿 image(for:) 失败不存
    /// 口径），呈现层自会走常规路并记失败行。
    static func prime(fileId: String, data: Data) {
        if isSvgData(data) { return }
        let key = ImageSourceKey(fileId: fileId,
                                 urlString: nil)
        if cachedImage(for: key,
                       maxPixel: blockMaxPixel) != nil {
            return
        }
        DispatchQueue.global(qos: .userInitiated)
            .async {
                _ = image(for: key, data: data,
                          maxPixel: blockMaxPixel)
            }
    }

    /// 开篇预解码（fix_image_first_entry_
    /// flash）：编辑器打开单点（EditorModel.
    /// init）把本篇全部附件图 fid 呈来，后台
    /// 逐个读字节 + 解码入块内桶——各图面
    /// onAppear 时同步探针即命中，首入不闪骨
    /// 架（旧形态只有封面 fid 被首页封面顺带
    /// 预热、且须封面解码先落；篇内其余图首
    /// 入恒冷解码、占位面全程可见）。已缓存
    /// 跳过（探针只读、廉价）；SVG 不在此解
    /// （呈现层自有光栅路，与 prime 同口径）；
    /// 读空/解码失败静默跳过（呈现层自会走常
    /// 规路并记失败行）。与面自身加载同键相
    /// 遇由 image(for:) 在途合流只解一份。
    static func prefetch(fileIds: [String],
                         library: Library) {
        let pending = Set(fileIds).filter {
            cachedImage(for: ImageSourceKey(
                fileId: $0, urlString: nil),
                        maxPixel: blockMaxPixel) == nil
        }
        guard !pending.isEmpty else { return }
        DiagLog.shared.log(.info,
            "IMG prefetch n=\(pending.count)")
        DispatchQueue.global(qos: .userInitiated)
            .async {
                for fid in pending {
                    let key = ImageSourceKey(
                        fileId: fid, urlString: nil)
                    if cachedImage(
                        for: key,
                        maxPixel: blockMaxPixel) != nil {
                        continue
                    }
                    let data = library
                        .attachmentData(fid)
                    guard !data.isEmpty,
                          !isSvgData(data)
                    else { continue }
                    _ = image(for: key, data: data,
                              maxPixel: blockMaxPixel)
                }
            }
    }

    /// 解码产物回存（SVG 光栅路专用）：光栅产
    /// 物不经 image(for:data:) 汇合点，旧形态
    /// 永不入缓存、每次进入重走 WKWebView 光
    /// 栅（数百 ms 级、骨架必闪）；回存后与位图
    /// 同享探查直达。只在成功时调（失败不存、
    /// 沿 publish 既有口径）。
    static func store(_ img: UIImage,
                      for key: ImageSourceKey,
                      maxPixel: CGFloat?) {
        let cost = Int(img.size.width
            * img.size.height
            * img.scale * img.scale * 4)
        cache.setObject(img, forKey: cacheKey(
            key, maxPixel: maxPixel), cost: cost)
    }

    /// 解码本体（用户 2026-11-26 裁定补 GIF 播
    /// 放的逐帧路在此延续）：多帧逐帧组
    /// animatedImage、单帧常规路；带 maxPixel
    /// 时逐帧/单帧均走 ImageIO 缩略图路（解码
    /// 即降采样，不先全尺寸解码再缩——AUD-
    /// E-04/D-06 的护栏本体）。
    static func decode(_ data: Data,
                       maxPixel: CGFloat?) -> UIImage? {
        guard let src = CGImageSourceCreateWithData(
            data as CFData, nil)
        else { return UIImage(data: data) }
        let count = CGImageSourceGetCount(src)
        guard count > 1 else {
            return stillImage(src, data: data,
                              maxPixel: maxPixel)
        }
        var frames: [UIImage] = []
        var total: TimeInterval = 0
        for i in 0..<count {
            guard let cg = frameImage(
                src, index: i, maxPixel: maxPixel)
            else { continue }
            frames.append(UIImage(cgImage: cg))
            total += frameDelay(
                CGImageSourceCopyPropertiesAtIndex(
                    src, i, nil) as? [String: Any])
        }
        guard frames.count > 1 else {
            return stillImage(src, data: data,
                              maxPixel: maxPixel)
        }
        return UIImage.animatedImage(with: frames,
                                     duration: total)
    }

    private static func frameImage(
        _ src: CGImageSource, index: Int,
        maxPixel: CGFloat?) -> CGImage? {
        if let maxPixel,
           let cg = thumbnail(src, index: index,
                              maxPixel: maxPixel) {
            return cg
        }
        return CGImageSourceCreateImageAtIndex(
            src, index, nil)
    }

    private static func stillImage(
        _ src: CGImageSource, data: Data,
        maxPixel: CGFloat?) -> UIImage? {
        if let maxPixel,
           let cg = thumbnail(src, index: 0,
                              maxPixel: maxPixel) {
            return UIImage(cgImage: cg)
        }
        return UIImage(data: data)
    }

    private static func thumbnail(
        _ src: CGImageSource, index: Int,
        maxPixel: CGFloat) -> CGImage? {
        let opts: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways:
                true,
            kCGImageSourceCreateThumbnailWithTransform:
                true,
            kCGImageSourceThumbnailMaxPixelSize:
                maxPixel,
            kCGImageSourceShouldCacheImmediately:
                true,
        ]
        return CGImageSourceCreateThumbnailAtIndex(
            src, index, opts as CFDictionary)
    }

    /// 帧时长取数面：GIF/APNG/WebP 三字典的
    /// unclamped → clamped 原值依次呈纯核心
    /// 裁定（AUD-D-07：旧实现只读 GIF 字典，
    /// APNG/动态 WebP 恒缺省 0.1 的口子在此
    /// 收口；裁定规则在 MediaFrameTiming）。
    private static func frameDelay(
        _ props: [String: Any]?) -> TimeInterval {
        guard let props else {
            return MediaFrameTiming.defaultDelay
        }
        func pick(_ dictKey: CFString,
                  _ unclamped: CFString,
                  _ clamped: CFString) -> [Double?] {
            guard let d = props[dictKey as String]
                as? [String: Any] else { return [] }
            return [d[unclamped as String] as? Double,
                    d[clamped as String] as? Double]
        }
        let candidates =
            pick(kCGImagePropertyGIFDictionary,
                 kCGImagePropertyGIFUnclampedDelayTime,
                 kCGImagePropertyGIFDelayTime)
            + pick(kCGImagePropertyAPNGDictionary,
                   kCGImagePropertyAPNGUnclampedDelayTime,
                   kCGImagePropertyAPNGDelayTime)
            + pick(kCGImagePropertyWebPDictionary,
                   kCGImagePropertyWebPUnclampedDelayTime,
                   kCGImagePropertyWebPDelayTime)
        return MediaFrameTiming.resolve(
            candidates: candidates)
    }
}

/// 块内动图承载（AUD-D-01 根治）：SwiftUI
/// Image 只呈首帧——管线组好的 animated-
/// Image 到呈现面被弃，块内 GIF 恒静
/// 止（与 Web <img> 全面播分叉）。块内各面
/// （图块/gallery 瓦/图文卡/MD 图/附件图/首
/// 页封面）的图片本体统一走本承载：UIImage-
/// View 驱动逐帧；布局语义按 mode 复刻原
/// SwiftUI 口径——fill = 提议尺寸直填（单维
/// 缺失按图比例补、全缺回自然尺寸），fit =
/// 自然比例 contain、不放大（可选高上限）。
/// 非交互：点按/长按手势恒挂容器面，与旧
/// Image 的被动角色一致，不吞手势。
struct AnimImageView: UIViewRepresentable {
    let image: UIImage
    var mode: UIView.ContentMode = .scaleAspectFill
    /// fit 口径的附加高钳（图块 668、MD 图
    /// nil = 只受提议高与自然高约束）。
    var fitMaxHeight: CGFloat? = nil

    func makeUIView(context: Context) -> UIImageView {
        let iv = UIImageView(image: image)
        iv.contentMode = mode
        iv.clipsToBounds = true
        iv.isUserInteractionEnabled = false
        return iv
    }

    func updateUIView(_ iv: UIImageView,
                      context: Context) {
        if iv.image !== image {
            // 换面交叉淡化（fix_card_edit_image_
            // transitions）：本承载是块内各图面的
            // 唯一换图点——旧图已在面时换新图走
            // UIView 交叉淡化（0.2 easeInOut，
            // 沿徽章/toast 一族的既有动效值），
            // 不再硬切；首图上面（旧图为 nil）与
            // 动画被事务禁用时直换（进入路径的首
            // 帧呈现不经本路改判）。
            if iv.image != nil,
               !context.transaction.disablesAnimations {
                UIView.transition(
                    with: iv, duration: 0.2,
                    options: [.transitionCrossDissolve,
                              .curveEaseInOut]) {
                    iv.image = image
                }
            } else {
                iv.image = image
            }
        }
        iv.contentMode = mode
    }

    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView: UIImageView,
                      context: Context) -> CGSize? {
        let nat = image.size
        guard nat.width > 0, nat.height > 0
        else { return .zero }
        switch mode {
        case .scaleAspectFit:
            var limitW = nat.width
            if let w = proposal.width {
                limitW = min(limitW, w)
            }
            var limitH = fitMaxHeight ?? .infinity
            if let h = proposal.height {
                limitH = min(limitH, h)
            }
            let scale = min(1, limitW / nat.width,
                            limitH / nat.height)
            return CGSize(width: nat.width * scale,
                          height: nat.height * scale)
        default:
            switch (proposal.width, proposal.height) {
            case let (w?, h?):
                return CGSize(width: w, height: h)
            case let (w?, nil):
                return CGSize(
                    width: w,
                    height: w * nat.height / nat.width)
            case let (nil, h?):
                return CGSize(
                    width: h * nat.width / nat.height,
                    height: h)
            case (nil, nil):
                return nat
            }
        }
    }
}

final class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    @Published var failed = false
    // 身份键控闸门（fix_image_card_load）：取代旧
    // started 一次性闩锁——源键未变才跳过、键变
    // 即复位重载（决策纯核心在 MomentImageLoad
    // .swift，本类只执行与发布）。loadSerial 为
    // 代际号：键变后旧键在途结果回主线程时已过
    // 期、deliver 单点弃之，防换图后旧图回闪。
    private var gate = ImageLoadGate()
    private var loadSerial = 0
    /// 本轮加载的降采样上限（审计批 3）：块内
    /// 面呈 MediaDecode.blockMaxPixel、图片页
    /// 不传（nil = 全尺寸）；与 serial 同拍更
    /// 新、publish 汇合点消费，作解码与缓存的
    /// 尺寸桶。
    private var activeMaxPixel: CGFloat?
    /// 本轮冷载计时（fix_image_first_entry_
    /// flash 度量补齐）：load 起点（调用线程
    /// 记）+ 解码段耗时（publish 后台量、deliver
    /// 消费）+ 字节数——首载完成行 IMG load ok
    /// 的数据源。旧形态首载全程无完成行、命中
    /// 只有进程级 logOnce 一行，逐面 hit/miss/
    /// 间隔在真机日志上无从判读（0.9.75 实证
    /// 缺口）。与 activeMaxPixel 同模式：随
    /// serial 同拍更新、代际守卫保消费侧不串。
    private var loadStartAt: CFAbsoluteTime = 0
    private var loadWasStart = false
    private var decodeMs = -1
    private var loadBytes = 0
    /// 本轮图是否经解码缓存同步直达发布（fix_
    /// image_card_skeleton_flash）：注册面 via-
    /// Cache 键读此值作机制判读（重进备忘首帧
    /// 即图面的证据面，不靠时序猜）。
    private(set) var viaCache = false

    func load(block: BlockState, library: Library,
              maxPixel: CGFloat? = nil) {
        load(fileId: block.fileId, urlString: block.imageURL,
             library: library, maxPixel: maxPixel)
    }

    func load(fileId: String?, urlString: String?,
              library: Library,
              maxPixel: CGFloat? = nil) {
        let decision = gate.offer(fileId: fileId,
                                  urlString: urlString)
        if decision == .skip { return }
        loadSerial += 1
        let serial = loadSerial
        activeMaxPixel = maxPixel
        loadStartAt = CFAbsoluteTimeGetCurrent()
        loadWasStart = decision == .start
        decodeMs = -1
        loadBytes = 0
        let key = gate.currentKey
            ?? ImageSourceKey(fileId: fileId,
                              urlString: urlString)
        if decision == .reload {
            // 换图不断画（fix_card_edit_image_
            // transitions）：已发布图保留至新图
            // 就绪、由 deliver 单点替换——旧形态
            // 在此先清图，呈现面在新图异步到达
            // 前落占位/塌高，是编辑态换图闪白与
            // 高度跳变的源头。失败态先复位：重载
            // 期呈现回加载态而非旧失败面。
            failed = false
            if key.hasSource {
                DiagLog.shared.log(.info,
                    "IMG reload \(key.diagTag)")
            }
        }
        // 解码缓存同步直达（fix_image_card_
        // skeleton_flash 根治点 + fix_card_edit_
        // image_transitions 选图回程）：源键已
        // 有解码产物（同进程此前任一面载过、或
        // 选图回程由写入侧 MediaDecode.prime 预
        // 热）时在 load 调用内同步发布、整段跳
        // 过异步取数——onAppear/onChange 触发
        // 点与首帧同拍，占位/骨架零可见帧。未
        // 命中才走下方既有异步路（冷载/远端/
        // 缺失语义全不变）。
        viaCache = false
        if key.hasSource,
           let hit = MediaDecode.cachedImage(
            for: key, maxPixel: maxPixel) {
            image = hit
            failed = false
            viaCache = true
            DiagLog.shared.logOnce(
                "img:cachehit", .info,
                "IMG cachehit（解码缓存同步直达，"
                + "首帧即图面）")
            // 逐面命中行（fix_image_first_entry_
            // flash 度量补齐）：进程级 logOnce 只
            // 证「有过命中」、不证哪面命中——逐
            // fid 进程内首行补齐判读面（key 为有
            // 界 id、沿 logOnce 模板纪律）。
            DiagLog.shared.logOnce(
                "img:hit:" + key.diagTag, .info,
                "IMG hit \(key.diagTag)")
            if decision == .reload {
                DiagLog.shared.log(.info,
                    "IMG reload cache \(key.diagTag)")
            }
            return
        }
        if let fid = fileId {
            DispatchQueue.global(qos: .userInitiated).async {
                let data = library.attachmentData(fid)
                self.publish(
                    data: data,
                    failNote: "图片加载失败 fid=\(fid) "
                        + "bytes=\(data.count)",
                    serial: serial, key: key,
                    isReload: decision == .reload)
            }
        } else if let s = urlString, let url = URL(string: s) {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                self.publish(
                    data: data,
                    failNote: "图片加载失败 url="
                        + "\(url.host ?? "?")",
                    serial: serial, key: key,
                    isReload: decision == .reload)
            }.resume()
        } else {
            failed = true
            // nil 源（占位块无图源）进程级首行留
            // 痕：旧形态此分支无行、本症在日志上
            // 无从判读（diag_image_card_load §2）。
            DiagLog.shared.logOnce(
                "img:nosource", .info,
                "IMG load nosource（占位块无图源）")
        }
    }

    /// 解码汇合点（P2-7 根治，定案 fix_svg_image_
    /// page.md）：fileId/URL 两路数据在此单点收
    /// 口——内容嗅探命中 SVG 走 SvgRasterizer 光
    /// 栅化异步路（ImageIO 对 SVG 无解码、恒失
    /// 败的死路在此改道），未命中走 MediaDecode
    /// 管线汇合（缓存/降采样/逐帧，审计批 3 收
    /// 口；旧 decodeImage 直调已整体退役）。发
    /// 布与失败行沿用既有形态，SVG 失败行加
    /// fmt=svg 标记与光栅图失败分开判读。
    private func publish(data: Data?, failNote: String,
                         serial: Int, key: ImageSourceKey,
                         isReload: Bool) {
        guard let data else {
            deliver(nil, isSvg: false, failNote: failNote,
                    serial: serial, key: key,
                    isReload: isReload)
            return
        }
        loadBytes = data.count
        if isSvgData(data) {
            SvgRasterizer.shared.rasterize(data: data) {
                [weak self] img in
                // 光栅产物回存解码缓存（fix_image_
                // card_skeleton_flash）：与位图同
                // 享 load 同步探查，重进不再重走
                // WKWebView 光栅。失败（nil）不存。
                if let self, let img {
                    MediaDecode.store(
                        img, for: key,
                        maxPixel: self.activeMaxPixel)
                }
                self?.deliver(img, isSvg: true,
                              failNote: failNote,
                              serial: serial, key: key,
                              isReload: isReload)
            }
        } else {
            // 解码段计时（fix_image_first_entry_
            // flash 度量补齐）：含在途合流等待——
            // 等待本身即合流生效的证据，与总耗时
            // 并读可分「解码慢」与「排队慢」。
            let decT0 = CFAbsoluteTimeGetCurrent()
            let img = MediaDecode.image(
                for: key, data: data,
                maxPixel: activeMaxPixel)
            decodeMs = Int(
                (CFAbsoluteTimeGetCurrent() - decT0)
                * 1000)
            deliver(img,
                    isSvg: false,
                    failNote: failNote,
                    serial: serial, key: key,
                    isReload: isReload)
        }
    }

    private func deliver(_ img: UIImage?, isSvg: Bool,
                         failNote: String,
                         serial: Int, key: ImageSourceKey,
                         isReload: Bool) {
        let work = {
            // 代际守卫（主线程单点）：呈新键后旧
            // 键的在途结果（含 SVG 异步光栅路）到
            // 此已过期，直接弃、不覆新图不记行。
            guard serial == self.loadSerial else { return }
            self.image = img
            self.failed = img == nil
            if img != nil, isReload {
                DiagLog.shared.log(.info,
                    "IMG reload ok \(key.diagTag)")
            }
            // 首载完成行（fix_image_first_entry_
            // flash 度量补齐）：旧形态只有重载记
            // 完成行、首载成功全程无行——逐面
            // register→ready 间隔（注册行 ts 与
            // 本行 ts 对读）与冷载耗时自此可证。
            if img != nil, self.loadWasStart {
                let ms = Int(
                    (CFAbsoluteTimeGetCurrent()
                     - self.loadStartAt) * 1000)
                DiagLog.shared.log(.info,
                    "IMG load ok \(key.diagTag) "
                    + "ms=\(ms) dec=\(self.decodeMs) "
                    + "bytes=\(self.loadBytes)")
            }
            // 加载失败结果侧记行（批 C）：附件缺
            // 失/坏图不再只有空白占位无痕。
            if img == nil {
                // 同文去重（G7/G8）：列表滚动可批
                // 量失败，改投 logErrorOnce 只留首
                // 行、不进徽章防冲掉真错误。
                DiagLog.shared.logErrorOnce(
                    failNote + (isSvg ? " fmt=svg" : ""))
            }
        }
        if Thread.isMainThread { work() }
        else { DispatchQueue.main.async(execute: work) }
    }
}

/// 自检读面用图主色调（fix_image_card_load 两景
/// 的图身份判读）：1x1 绘制取平均色 hex——小图
/// 精确、大图近似，场景只用小夹具纯色图。
func imgToneHex(_ img: UIImage?) -> String {
    guard let img, let cg = img.cgImage else { return "" }
    var px: [UInt8] = [0, 0, 0, 0]
    let ctx = CGContext(
        data: &px, width: 1, height: 1,
        bitsPerComponent: 8, bytesPerRow: 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo
            .premultipliedLast.rawValue)
    guard let ctx else { return "" }
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: 1,
                            height: 1))
    return String(format: "%02x%02x%02x",
                  px[0], px[1], px[2])
}

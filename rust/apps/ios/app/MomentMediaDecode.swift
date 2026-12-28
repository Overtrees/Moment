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
import CoreImage
import Combine
import CryptoKit

// ── 图片块：fileId 走 FFI 附件字节，URL 走网络 ──────
// ── 媒体调度契约（feat_media_scheduling 立，
// 用户 2026-12-01 裁：什么情况读什么、读哪
// 里、写哪里，调度从根处理好，不再逐面打补
// 丁）── 全应用图片呈现只认本契约，条文与实
// 现同置本文件、由 verify [205] MS205 锁：
// ① 呈现同步可达：呈现中与即将呈现（滚动/
//    转场窗内）的图必须在挂载拍同步可达——
//    探针序恒为 驻留(pin) → 所属 lane 池 →
//    异步路（磁盘派生 → 原始解码 / 网络）；
//    驻留先于呈现、只由容器对账点的呈现集
//    呈报驱动（首页 = syncRowRegistry、编
//    辑器 = 开篇整篇集），消费面不私自登记
//    驻留、不私设缓存。
// ② 解码单点：一切位图解析只经本处（image
//    (for:)/diskImage/store/bgVisual/
//    avatarImage）；消费方禁直解（UIImage
//    (data:)/CGImageSource/AsyncImage 零容
//    忍，选图写回的转码属写入路径、不在此
//    列）；SVG 光栅为唯一旁路、产物经 store
//    回本处入账。
// ③ 落点唯一：解码产物落点按 lane/桶唯一
//    定义——块桶 → standard 池 + 派生盘
//    （仅 fid）；封面桶 → cover 池 + 派生
//    盘；背景原图 → standard 池背景桶、派
//    生物 → bgCache、条带 → extCache；全
//    尺寸（图片页）→ standard 池 0 桶、不
//    落盘；头像 → avatar 池。失效单点 =
//    prime（同 id 重写全层同摘）。
// ④ 逐出有账：每层内存逐出/落层必有 Diag
//    行（IMG cache/cover/bg/bgext/avatar
//    evict、IMG pin drop、IMG thumb
//    trim）；逐出只许把呈现降级到磁盘派生
//    层，不许在呈现帧内同步解码。
// ⑤ 预取有界：预取只跟呈现集走（编辑器 =
//    文档序整篇集、首页 = 呈现集），并发
//    ≤4、与面加载经在途合流只解一份、恒不
//    在主线程解码。
// ⑥ 呈现帧禁同步解码：挂载路同步段只探针
//    （pin/池），未命中恒异步——「闪」的机
//    制定义即某面在呈现窗内落异步路，调度
//    的职责是让呈现集恒不落（①⑤兑现）。
// 例外面（有意、理由在案）：图片页全尺寸冷
// 开走原始路 + 自有加载态（独立页口径、非
// 卡面闪，见报告调度地图）；视频走 AVPlayer
// 流式、无静帧解码面；bundle 资产（图标/
// 恐龙线稿）为编译期资源、不入调度。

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

/// 解码缓存逐出计数（fix_editor_image_face_
/// refactor 度量补齐）：NSCache 逐出此前无声
/// ——「同 fid 跨开篇重复 load」在 0.9.76 真
/// 机实证时只能靠 load 行反推、逐出本身无
/// 行。现经 delegate 计数、每 32 次记一行汇
/// 总（逐出可成批、逐条记行会冲 Diag 环）。
final class DecodeCacheEvictWatcher:
    NSObject, NSCacheDelegate {
    /// 记行面（池身份）：共享池沿用历史行面
    /// 「IMG cache evict」、封面池「IMG cover
    /// evict」（fix_cover_bucket 分账）——记行
    /// 以完整字面闭包注入（行面字面恒在
    /// DiagLog 调用段内、普查锚口径，0.9.91
    /// 组版对账改判自前缀参数化形态）。
    private let logEvict: (Int) -> Void
    private let lock = NSLock()
    private var evictions = 0

    init(logEvict: @escaping (Int) -> Void = { n in
        DiagLog.shared.log(.info,
            "IMG cache evict total=\(n)")
    }) {
        self.logEvict = logEvict
    }

    func cache(_ cache: NSCache<AnyObject,
               AnyObject>,
               willEvictObject obj: Any) {
        lock.lock()
        evictions += 1
        let n = evictions
        lock.unlock()
        if n % 32 == 0 {
            logEvict(n)
        }
    }
}

enum MediaDecode {
    /// 块内呈现面降采样上限（纯核心口径的
    /// CGFloat 面，MediaDecodePolicy 单点）。
    static var blockMaxPixel: CGFloat {
        CGFloat(MediaDecodePolicy.blockMaxPixel)
    }
    /// 首页封面呈现面降采样上限（同上单点派生，
    /// 定桶账见 MediaDecodePolicy.coverMaxPixel）。
    static var coverMaxPixel: CGFloat {
        CGFloat(MediaDecodePolicy.coverMaxPixel)
    }
    /// 背景图呈现面降采样上限（同上单点派生）。
    static var backgroundMaxPixel: CGFloat {
        CGFloat(MediaDecodePolicy.backgroundMaxPixel)
    }
    /// 背景模糊半径（BgVeilPolicy 单点派生）。
    static var backgroundBlurRadius: CGFloat {
        CGFloat(BgVeilPolicy.blurRadius)
    }

    /// 共享解码缓存：键 = 源键 + 尺寸桶（同源
    /// 不同桶各存一份——图片页全尺寸与块内降
    /// 采样不互覆）；附件字节按 id 写一次读多
    /// 次、内容不可变，故键不含内容哈希。cost
    /// 按解码后像素估算，总量上限护内存。
    private static let evictWatcher =
        DecodeCacheEvictWatcher()

    static let cache:
        NSCache<NSString, UIImage> = {
            let c = NSCache<NSString, UIImage>()
            c.totalCostLimit = 96 * 1024 * 1024
            c.delegate = evictWatcher
            return c
        }()

    /// 首页封面专用解码池（fix_cover_bucket）：
    /// 与块图共享池隔离——编辑器浏览大图篇的解
    /// 码洪流只逐出块图池，封面解码驻留不受扰，
    /// 回首页封面恒同步直达（IMG present via=
    /// cover）。定容 96MB：2048 桶单封面成本
    /// 4:3 ≤12.6MB / 16:9 ≤9.4MB / 方图 ≤16.8MB
    /// （最坏值），方图口径可驻 ≈6 张、4:3 ≈8
    /// 张，覆盖首页一屏封面工作集（列表 3–4
    /// 卡、网格 ≤12 格图卡子集）+ 滚动缓冲——
    /// 与原 1664 桶 64MB 定容的驻留张数逐值等
    /// 价（成本比 (2048/1664)² ≈ 1.51、64 ×
    /// 1.51 ≈ 96.9 → 96MB，算式见报告 §0）；
    /// 池内逐出回落同桶盘上派生图异步重解码
    /// （毫秒级），逐出计数经同一 watcher 家
    /// 族记行（IMG cover evict）。
    private static let coverEvictWatcher =
        DecodeCacheEvictWatcher(logEvict: { n in
            DiagLog.shared.log(.info,
                "IMG cover evict total=\(n)")
        })

    static let coverCache:
        NSCache<NSString, UIImage> = {
            let c = NSCache<NSString, UIImage>()
            c.totalCostLimit = 96 * 1024 * 1024
            c.delegate = coverEvictWatcher
            return c
        }()

    /// 解码池身份（fix_adjudicate_0993_cells
    /// 格二改判）：池归属由消费面显式声明
    /// （封面面 .cover、余面 .standard），不
    /// 再由桶值推断——fix_cover_bucket 当年
    /// 以「桶值等于封面桶值」分池，而
    /// 用户定档后块桶与封面桶同为 2048（清晰
    /// 度平价），判据恒真：全部 2048 流量实
    /// 际共用封面池一口 96MB、共享池恒空，
    /// 「独立池隔离编辑洪流」从未生效（真机
    /// 逐出账全记 IMG cover evict、IMG cache
    /// evict 恒 0 为旁证；cover_bucket 步 3
    /// 探针恒饱和于共池容量 8/12 即其直接后
    /// 果）。桶值自此只管降采样尺寸，池身份
    /// 走本枚举贯穿解码管线（loader 以面身份
    /// 传入、探针按 lane 读对应池）。
    enum Lane {
        case standard, cover
    }

    /// 池路由单点：lane → 池。各消费点以局部
    /// `let cache = laneCache(lane:)` 影子接
    /// 入，读写字面与单池时代逐字不变。
    static func laneCache(
        lane: Lane
    ) -> NSCache<NSString, UIImage> {
        lane == .cover ? coverCache : cache
    }

    static func cacheKey(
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
    static let decodeGate = NSCondition()
    static var decodeInFlight:
        Set<NSString> = []

    /// 汇合点：缓存命中直出（data 不再解码）；
    /// 未命中解码后存入（失败不存——失败行由
    /// loader 沿旧口径记）。同键在途时合流等
    /// 待（见 decodeInFlight 注）。
    static func image(for key: ImageSourceKey,
                      data: Data,
                      maxPixel: CGFloat?,
                      lane: Lane = .standard)
        -> UIImage? {
        // 内容世代令牌入场捕获（feat_media_
        // scheduling_4dim）：落存点校验——合
        // 流等待/解码期间若该源已失效（换字
        // 节/换库），本轮解码的是失效前读入
        // 的旧字节，图仍回给在途调用方（其
        // 发布另有键/串守卫），但不得回存任
        // 何层覆新真值。
        let token = generationToken(for: key)
        let ck = cacheKey(key, maxPixel: maxPixel)
        // 池路由影子（laneCache 单点）：池身份
        // 由 lane 显式声明（格二改判——桶值双
        // 桶同值后不再具分池判别性），下行
        // cache 字面恒指本 lane 所属池。
        let cache = laneCache(lane: lane)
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
        // 首帧光栅前移（286 阳台笔记滚动长帧定
        // 因：SCROLLPERF peakWork=2.9ms 而长帧
        // 621ms/10 帧，长帧不在主线程桶内——
        // 2048 桶图首次上屏的解码/纹理上传落在
        // CA 提交残差）。解码汇合点在后台线程
        // preparingForDisplay 强制完成位图准备，
        // 主线程 deliver 只剩换图；动图跳过。
        let decoded = decode(data, maxPixel: maxPixel)
        let img = ScrollPerfBuckets.measure(
            "imgPrepare") {
            decoded?.images == nil
                ? decoded?.preparingForDisplay()
                    ?? decoded
                : decoded
        }
        decodeGate.lock()
        // 世代校验（feat_media_scheduling_
        // 4dim）：失效后到达的旧字节解码弃存
        // （池/驻留/派生盘三落点同守），图本
        // 身仍回调用方（见入场令牌注释）。
        if let img,
           generationIsCurrent(token, for: key) {
            let cost = Int(img.size.width
                * img.size.height
                * img.scale * img.scale * 4)
            cache.setObject(img, forKey: ck,
                            cost: cost)
            notePinned(cacheKey: ck, image: img,
                       cost: cost)
            // 派生图落盘（fix_editor_image_
            // face_refactor）：解码成果同步呈
            // 磁盘派生层——内存缓存成本上限
            // 96MB 装不下整篇真实图集（16 图
            // × 约 12.6MB ≈ 200MB），跨开篇/
            // 跨进程留存只能押磁盘。写点在此
            // 汇合点（面加载/预取/prime 三路
            // 同经）；URL 源不落（远端内容可
            // 变、键无不可变保证）、全尺寸桶
            // 不落（maxPixel nil、图片页口径
            // 自持）；动图在写点内自跳（见
            // MediaThumbStore.write）。
            if let fid = key.fileId, let maxPixel {
                MediaThumbStore.write(
                    image: img, fid: fid,
                    bucket: Int(maxPixel))
            }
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
        for key: ImageSourceKey, maxPixel: CGFloat?,
        lane: Lane = .standard
    ) -> UIImage? {
        probeImage(for: key, maxPixel: maxPixel,
                   lane: lane)?.image
    }

    /// 探针命中层（fix_img_skeleton_audit 立、
    /// fix_cover_bucket 扩）：pin = 会话驻留层、
    /// cache = 共享解码池、cover = 封面专用池。
    /// loader 的 IMG present via 判读面由此派生。
    enum ProbeLane {
        case pin, cache, cover
    }

    /// 两层探针（fix_img_skeleton_audit）：会
    /// 话驻留层先行、所属解码池次之——命中
    /// 来源随图返回（loader 记 IMG present 的
    /// via 判读面）。驻留命中 = 在席篇整集保
    /// 证（不随共享缓存逐出漂移）；缓存命中 =
    /// 跨篇漫游的尽力驻留。未命中恒走异步路
    /// （与旧探针分工不变）。池读按 lane 单
    /// 池（格二改判）：探针只读本 lane 所属
    /// 池、命中层即池身份——旧形态按桶值先
    /// 读封面池，块探针会把封面池中的块解码
    /// 误报 .cover（双桶同值后两池实为一
    /// 池、层判读无判别性）；现 lane 不对的
    /// 池零咨询，路由回潮（写落他池）时本
    /// lane 探针如实 miss、场景随之红。
    static func probeImage(
        for key: ImageSourceKey, maxPixel: CGFloat?,
        lane: Lane = .standard
    ) -> (image: UIImage, lane: ProbeLane)? {
        let ck = cacheKey(key, maxPixel: maxPixel)
        pinLock.lock()
        let pinned = pinImages[ck]
        pinLock.unlock()
        if let pinned { return (pinned, .pin) }
        let cache = laneCache(lane: lane)
        if let hit = cache.object(forKey: ck) {
            return (hit,
                    lane == .cover ? .cover : .cache)
        }
        return nil
    }

    /// 池直读探针（fix_adjudicate_0994_cells
    /// 格二）：只读 lane 所属池、不经会话驻
    /// 留层——池驻留判读专用面。probeImage
    /// 的 pin 先行是 loader 的 via 语义（会
    /// 话驻留 = 面直达的最强保证、pin 命中
    /// 即同步直达），但池隔离判读问的是另一
    /// 件事：「图是否还住在本 lane 的池里」。
    /// 封面键与 pin 键同串（同 fid、块/封面
    /// 桶同值 2048），编辑会话在位期间 pin
    /// 恒先行命中、池态被遮蔽——0.9.94 装机
    /// cover 步 3 实证：封面池驻留被读成
    /// pin（池内实驻 + pin 并存）。两问两
    /// 面：via 归 probeImage、池驻留归本探
    /// 针；pin 并存态由场景另经 probeImage
    /// 读 pin 先行结果报告，不互相替代。
    static func probePoolImage(
        for key: ImageSourceKey, maxPixel: CGFloat?,
        lane: Lane
    ) -> (image: UIImage, lane: ProbeLane)? {
        let ck = cacheKey(key, maxPixel: maxPixel)
        if let hit = laneCache(lane: lane)
            .object(forKey: ck) {
            return (hit,
                    lane == .cover ? .cover : .cache)
        }
        return nil
    }


    /// 场景专用整表逐出（EDT-62 扩相）：构
    /// 造「内存冷、磁盘热」的跨开篇条件——
    /// 真机内存逐出（成本上限/内存压力）不
    /// 可由场景调度，本钩子供场景复现该条
    /// 件；呈现/加载路径永不调用。
    static func evictAllDecoded() {
        cache.removeAllObjects()
        // 头像池同清（feat_media_
        // scheduling）：同属内存层、条件构
        // 造义一致。
        avatarCache.removeAllObjects()
        // 封面池同清（fix_cover_bucket）：本钩子
        // 的条件构造义 = 内存层全冷，封面池同属
        // 内存层（场景负对照/冷态构造同点收口）。
        coverCache.removeAllObjects()
        // 驻留图同清（fix_img_skeleton_
        // audit）：本钩子的条件构造义 = 内存
        // 层全冷，驻留层同属内存层；兴趣登记
        // 是会话事实、不在此清（会话自有
        // begin/end 收口）。
        pinLock.lock()
        pinImages.removeAll()
        pinCostByKey.removeAll()
        pinTotalCost = 0
        pinLock.unlock()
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

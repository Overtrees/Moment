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
private final class DecodeCacheEvictWatcher:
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

    private static let cache:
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

    private static let coverCache:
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
    private static func laneCache(
        lane: Lane
    ) -> NSCache<NSString, UIImage> {
        lane == .cover ? coverCache : cache
    }

    private static func cacheKey(
        _ key: ImageSourceKey, maxPixel: CGFloat?
    ) -> NSString {
        let src = key.fileId
            ?? key.urlString ?? "none"
        let bucket = maxPixel.map { Int($0) } ?? 0
        return "\(src)|\(bucket)" as NSString
    }

    // ── 会话驻留层（fix_img_skeleton_audit）──
    /// 定因：共享解码缓存 96MB 成本上限装不下
    /// 一篇图篇的整集（12–16 fid × 2048 桶单图
    /// ≤12.6MB ≈ 150–200MB），NSCache 逐出无驻
    /// 留保证——真机实证两篇交替浏览 4.5 分钟
    /// 逐出 160 次、重进同篇预热集反复全冷，行
    /// 首帧只认内存命中（fix_image_card_
    /// skeleton_flash 的同步探针）于是整篇闪占
    /// 位。Web 的等价面（MEDIA_URL_CACHE）是进
    /// 程级无上限映射、已解析图重挂载恒同步直
    /// 达——原生解码位图不敢无上限强持（单图
    /// 12.6MB），等价下限改由「在席篇整集驻留」
    /// 兑现：编辑器会话在位期间（EditorModel
    /// init 登记本篇 fid 集、deinit 注销），该
    /// 集任一 fid 的块桶解码产物除入共享缓存
    /// 外另入本层强持，探针（probeImage）先查
    /// 本层——会话内任一面（图块/画廊瓦/图文
    /// 卡，含滚动中惰性物化的瓦）挂载即同步命
    /// 中、骨架零帧，与 Web 同步种子同效。边
    /// 界：① 只登记块桶键（图片页全尺寸桶不
    /// 入、口径自持）；② 成本封顶 MediaDecode-
    /// Policy.pinCostLimit，超限 fid 不驻留、
    /// 走既有层并记 IMG pin cap；③ 内存警告
    /// 即整层落（兴趣登记保留、后续解析自动
    /// 回填，退回磁盘层口径不假直达）；④ 同
    /// id 重写经 prime 同点摘除（与共享缓存同
    /// 步失效）。
    private static let pinLock = NSLock()
    private static var pinImages:
        [NSString: UIImage] = [:]
    private static var pinCostByKey:
        [NSString: Int] = [:]
    private static var pinTotalCost = 0
    /// 会话兴趣登记：会话令牌 → 其 fid 的块桶
    /// 键集；键的属主集（多会话可同键，如关联
    /// 替换重叠窗）决定驻留图随最后属主注销才
    /// 摘。
    private static var pinInterest:
        [ObjectIdentifier: Set<NSString>] = [:]
    private static var pinOwners:
        [NSString: Set<ObjectIdentifier>] = [:]
    private static var pinObserverDone = false
    /// 驻留等待者（面加载挂点）：兴趣内 fid 的
    /// 预热解析尚在途时，面加载不另起磁盘读、
    /// 挂在此等同一份解析落定（见 pinWait）。
    private static var pinWaiters:
        [NSString: [(UIImage?) -> Void]] = [:]
    /// 本轮预热已收口的键（成败都算）：等待
    /// 挂点据此分「在途」（挂等）与「已收口」
    /// （立即回落自有路），防预热已完后新挂
    /// 等待永不落定。随新会话 begin 清除。
    private static var pinSettled:
        Set<NSString> = []

    /// 会话开始（驻留兴趣登记单点，调度契约
    /// ①）：呈报方把源键集与呈现桶呈来——编
    /// 辑器开篇呈整篇 fid 集（块桶）、首页呈
    /// 呈现集封面源键（封面桶，fid 与 URL 同
    /// 列，feat_media_scheduling 泛化：旧形
    /// 只收 fid、URL 封面无驻留兑现者、同型
    /// 闪面留洞）；登记后共享缓存已驻留的同
    /// 键图即时收编入驻留层（否则其驻留仍随
    /// 共享缓存逐出漂移、整集保证留洞）；其
    /// 余图随 prefetch/面加载的解析汇合点回
    /// 填（见 notePinned）。
    static func pinSessionBegin(
        token: ObjectIdentifier,
        sources: [ImageSourceKey],
        maxPixel: CGFloat) {
        let keys = Set(sources.map {
            cacheKey($0, maxPixel: maxPixel)
        })
        pinLock.lock()
        pinInterest[token] = keys
        for k in keys {
            pinOwners[k, default: []].insert(token)
            pinSettled.remove(k)
        }
        pinLock.unlock()
        for k in keys {
            // 收编源 = 两池按 standard 优先序
            // （lane 路由单点）：旧形态直读共享
            // 池变量——lane 改判前块解码实际落
            // 封面池，此读恒落空、收编从未发生
            // （格二定罪面之一）；现 standard
            // 单点字面保留（AJ194-2 锁面），扩
            // cover 池兜底——驻留键不含 lane、
            // 同 fid 同桶（双桶同值 2048）的既
            // 有解码可能由封面面产出落封面池
            // （首页封面驻留登记 fix_create_
            // transition_flicker 后为常态），收
            // 编只问同键图在否、不问产出面。
            if let img = laneCache(lane: .standard)
                .object(forKey: k)
                ?? laneCache(lane: .cover)
                    .object(forKey: k) {
                let cost = Int(img.size.width
                    * img.size.height
                    * img.scale * img.scale * 4)
                notePinned(cacheKey: k, image: img,
                           cost: cost)
            }
        }
        installPinObserver()
        DiagLog.shared.log(.info,
            "IMG pin begin n=\(keys.count)")
    }

    /// 会话结束（EditorModel.deinit 单点）：
    /// 摘本会话兴趣；无属主残留的键其驻留图
    /// 即摘（成本回账）。
    static func pinSessionEnd(
        token: ObjectIdentifier) {
        pinLock.lock()
        let keys = pinInterest.removeValue(
            forKey: token) ?? []
        for k in keys {
            pinOwners[k]?.remove(token)
            if pinOwners[k]?.isEmpty == true {
                pinOwners.removeValue(forKey: k)
                if let c = pinCostByKey
                    .removeValue(forKey: k) {
                    pinTotalCost -= c
                }
                pinImages.removeValue(forKey: k)
            }
        }
        let held = pinImages.count
        let mb = pinTotalCost / (1024 * 1024)
        pinLock.unlock()
        DiagLog.shared.log(.info,
            "IMG pin end held=\(held) "
            + "costMB=\(mb)")
    }

    /// 首页呈现封面驻留属主（fix_create_
    /// transition_flicker）：呈现集封面以本
    /// 令牌常驻登记——首页是根视图、其呈现
    /// 集即长期兴趣，与编辑器会话令牌并存
    /// （同键多属主语义不变、最后属主注销
    /// 才摘驻留图）。
    private static let homePinOwner =
        NSObject()
    /// 现行首页呈现封面源键集（有序去重、
    /// 与上次比对后才动登记）：只在主线程
    /// 读写（唯一调用面 = ListView 呈现行
    /// 集对账，入口自带主线程收敛）。
    private static var homePinSources:
        [ImageSourceKey] = []

    /// 首页呈现封面驻留更新（fix_create_
    /// transition_flicker）：呈现行集对账单
    /// 点（ListView.syncRowRegistry）在集变
    /// 时把呈现图卡的封面 fid 集呈来——集未
    /// 变恒空转；集变则旧登记整集注销、新集
    /// 登记 + 预热（与编辑器会话同序 begin →
    /// prefetch，prefetch 收口 pinSettle 保
    /// 证面加载挂等有界）。驻留使封面面在任
    /// 何重挂载（转场窗内细胞重挂、返回重
    /// 挂）恒探针先行命中同步直达（via=
    /// pin），不再押解码池的尽力驻留——
    /// NSCache 逐出无声（每 32 次才记一行）
    /// 且真机实证同 fid 封面屡次 via=disk
    /// 异步呈图（0.9.97 用户实报新建过渡闪
    /// 的呈图断点）。URL 封面同入（feat_
    /// media_scheduling 泛化）：旧形以「驻
    /// 留键由 fid 构成、远端无本地解析路」
    /// 把 URL 封面留在契约外——其呈现连续
    /// 性只押解码池尽力驻留，与 fid 封面同
    /// 型闪面；现驻留键改源键（fid/URL 同
    /// 构）、预热经 prefetch 源键形的网络
    /// 支取数解码回填，URL 封面重挂载同恒
    /// via=pin。URL 内容可变性沿 loader 既
    /// 有口径（键不含内容哈希、进程内驻留
    /// 与解码缓存同寿命），不另立失效面。
    static func updateHomeCoverPins(
        sources: [ImageSourceKey],
        library: Library) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                updateHomeCoverPins(
                    sources: sources,
                    library: library)
            }
            return
        }
        var seen = Set<NSString>()
        let orderedSources = sources.filter {
            seen.insert(cacheKey(
                $0, maxPixel: coverMaxPixel))
                .inserted
        }
        guard orderedSources != homePinSources
        else { return }
        let token = ObjectIdentifier(homePinOwner)
        if !homePinSources.isEmpty {
            pinSessionEnd(token: token)
        }
        homePinSources = orderedSources
        DiagLog.shared.log(.info,
            "IMG homepin set n=\(orderedSources.count)")
        if !orderedSources.isEmpty {
            pinSessionBegin(
                token: token,
                sources: orderedSources,
                maxPixel: coverMaxPixel)
            prefetch(sources: orderedSources,
                     maxPixel: coverMaxPixel,
                     library: library)
        }
    }

    /// 解析回填（解码/磁盘/光栅三汇合点共用）：
    /// 键在任一在席会话兴趣内才驻留；成本超
    /// 限跳过（该 fid 退回共享缓存口径）。回
    /// 填即唤醒该键的驻留等待者（锁外唤醒，
    /// 等待回调可再入本层 API）。
    private static func notePinned(
        cacheKey ck: NSString, image: UIImage,
        cost: Int) {
        pinLock.lock()
        guard pinOwners[ck] != nil,
              pinImages[ck] == nil else {
            pinLock.unlock()
            return
        }
        if pinTotalCost + cost
            > Int(MediaDecodePolicy
                .pinCostLimit) {
            pinLock.unlock()
            DiagLog.shared.logOnce(
                "img:pincap:\(ck)", .info,
                "IMG pin cap key=\(ck)")
            return
        }
        pinImages[ck] = image
        pinCostByKey[ck] = cost
        pinTotalCost += cost
        let waiters = pinWaiters.removeValue(
            forKey: ck) ?? []
        pinLock.unlock()
        for w in waiters { w(image) }
    }

    /// 键是否「兴趣在位且预热未收口」（面加
    /// 载的挂等门）：已收编/已出图的不经此门
    /// （探针先行命中），已收口的不挂等（预
    /// 热已完、无后续解析会来）。
    static func pinPending(
        for key: ImageSourceKey,
        maxPixel: CGFloat?) -> Bool {
        let ck = cacheKey(key, maxPixel: maxPixel)
        pinLock.lock()
        defer { pinLock.unlock() }
        return pinOwners[ck] != nil
            && !pinSettled.contains(ck)
            && pinImages[ck] == nil
    }

    /// 挂驻留等待：键已出图即同步回图；已收
    /// 口即同步回 nil（调用方回落自有异步
    /// 路）；在途则登记，落定（notePinned 回
    /// 填或 pinSettle 收口）唤醒恰一次。
    static func pinWait(
        for key: ImageSourceKey,
        maxPixel: CGFloat?,
        completion: @escaping (UIImage?) -> Void) {
        let ck = cacheKey(key, maxPixel: maxPixel)
        pinLock.lock()
        if let img = pinImages[ck] {
            pinLock.unlock()
            completion(img)
            return
        }
        if pinSettled.contains(ck) {
            pinLock.unlock()
            completion(nil)
            return
        }
        pinWaiters[ck, default: []]
            .append(completion)
        pinLock.unlock()
    }

    /// 预热收口（prefetch 完成单点）：整集标
    /// 落定并唤醒残余等待者（已回填的给图、
    /// 未回填的给 nil 回落）——保证挂等有界
    /// （预热一完必落定）。源键形（feat_
    /// media_scheduling）：收口键由呈报方源
    /// 键 + 其呈现桶构成，与登记/挂等同键。
    static func pinSettle(
        sources: [ImageSourceKey],
        maxPixel: CGFloat) {
        var fire: [(UIImage?) -> Void] = []
        var imgs: [UIImage?] = []
        pinLock.lock()
        for src in sources {
            let ck = cacheKey(src,
                              maxPixel: maxPixel)
            pinSettled.insert(ck)
            let ws = pinWaiters.removeValue(
                forKey: ck) ?? []
            for w in ws {
                fire.append(w)
                imgs.append(pinImages[ck])
            }
        }
        pinLock.unlock()
        for (i, w) in fire.enumerated() {
            w(imgs[i])
        }
    }

    /// 单键摘除（prime 同 id 重写失效点）：图
    /// 与成本摘除、兴趣登记不动（新内容解析
    /// 后自动回填）。
    private static func pinRemove(
        cacheKey ck: NSString) {
        pinLock.lock()
        if let c = pinCostByKey.removeValue(
            forKey: ck) {
            pinTotalCost -= c
        }
        pinImages.removeValue(forKey: ck)
        pinLock.unlock()
    }

    /// 内存警告整层落（驻留是加速面、非正确
    /// 性面：落层后各面退回共享缓存/磁盘层口
    /// 径，兴趣登记保留、后续解析自动回填）。
    private static func installPinObserver() {
        pinLock.lock()
        let done = pinObserverDone
        if !done { pinObserverDone = true }
        pinLock.unlock()
        guard !done else { return }
        NotificationCenter.default.addObserver(
            forName: UIApplication
                .didReceiveMemoryWarningNotification,
            object: nil, queue: nil) { _ in
            pinLock.lock()
            let n = pinImages.count
            pinImages.removeAll()
            pinCostByKey.removeAll()
            pinTotalCost = 0
            pinLock.unlock()
            if n > 0 {
                DiagLog.shared.log(.info,
                    "IMG pin drop reason=memory "
                    + "n=\(n)")
            }
        }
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
        let img = decode(data, maxPixel: maxPixel)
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

    /// 背景视觉派生物（feat_bg_blur_adaptive_
    /// veil）：模糊成图 + 其采样亮度——自适应
    /// 面纱的全部输入。一次派生、按 fid + 半
    /// 径键入 bgCache，合成面零重算（滚动/重
    /// 开/外观切换都不再模糊、不再采样）。
    struct BgVisual {
        let image: UIImage
        let luminance: Double
    }

    private final class BgVisualBox: NSObject {
        let visual: BgVisual
        init(_ visual: BgVisual) {
            self.visual = visual
        }
    }

    /// 背景派生物逐出记账（feat_media_
    /// scheduling，调度契约 ④）：bgCache/
    /// extCache 此前无 delegate、逐出无声
    /// ——与解码双池同族收口，每 32 次记一
    /// 行（IMG bg evict / IMG bgext
    /// evict，DC181 media 锚已登记）。
    private static let bgEvictWatcher =
        DecodeCacheEvictWatcher(logEvict: { n in
            DiagLog.shared.log(.info,
                "IMG bg evict total=\(n)")
        })

    private static let extEvictWatcher =
        DecodeCacheEvictWatcher(logEvict: { n in
            DiagLog.shared.log(.info,
                "IMG bgext evict total=\(n)")
        })

    private static let bgCache:
        NSCache<NSString, BgVisualBox> = {
            let c = NSCache<NSString, BgVisualBox>()
            // 上限随解码桶 4096 改判（fix_bg_
            // bottom_band_5）：单张派生物成本
            // 4096×3072×4 ≈ 50MB，48MB 旧限会
            // 让大图派生物入缓存即被逐。
            c.totalCostLimit = 80 * 1024 * 1024
            c.delegate = bgEvictWatcher
            return c
        }()

    private static func bgKey(
        _ key: ImageSourceKey) -> NSString {
        let src = key.fileId
            ?? key.urlString ?? "none"
        let tag = "\(src)|bg|r"
            + "\(Int(BgVeilPolicy.blurRadius))"
        return tag as NSString
    }

    /// 派生物只读探针（loader 异步前先探、命
    /// 中同步直达——与 cachedImage 同分工）。
    static func cachedBgVisual(
        for key: ImageSourceKey) -> BgVisual? {
        bgCache.object(forKey: bgKey(key))?.visual
    }

    /// 派生单点：原图（背景桶解码图）→ 模糊图
    /// + 采样亮度，入 bgCache 后返回。同键在
    /// 途合流沿 decodeGate 机制（与 image(for:)
    /// 同形：后到者等先行者落缓存后直读）。
    /// 模糊失败回原图成派生（面纱自适应仍在、
    /// 可读性不裸奔）；采样失败回中档亮度
    /// 0.5（映射中段、两外观都不过激）。落定
    /// 即记 BGVEIL 行（logOnce 每 fid + 半径
    /// 一次：亮度/半径/两外观 alpha 全量——
    /// 装机调参依据）。
    static func bgVisual(for key: ImageSourceKey,
                         plain: UIImage) -> BgVisual {
        // 内容世代令牌（feat_media_scheduling_
        // 4dim）：派生耗时（模糊）期间源已失效
        // 时弃存——旧派生不得回填覆新真值；派
        // 生值本身仍回调用方（其串守卫另判）。
        let token = generationToken(for: key)
        let bk = bgKey(key)
        decodeGate.lock()
        while true {
            if let hit = bgCache.object(
                forKey: bk) {
                decodeGate.unlock()
                return hit.visual
            }
            if !decodeInFlight.contains(bk) {
                decodeInFlight.insert(bk)
                break
            }
            decodeGate.wait()
        }
        decodeGate.unlock()
        let effR = effectiveBlurRadius(for: plain)
        let shown = blurredImage(plain, radius: effR)
            ?? plain
        let lum = StatusBarPixel
            .imageLuminance(shown) ?? 0.5
        let visual = BgVisual(image: shown,
                              luminance: lum)
        decodeGate.lock()
        if generationIsCurrent(token, for: key) {
            let cost = Int(shown.size.width
                * shown.size.height
                * shown.scale * shown.scale * 4)
            bgCache.setObject(BgVisualBox(visual),
                              forKey: bk, cost: cost)
        }
        decodeInFlight.remove(bk)
        decodeGate.broadcast()
        decodeGate.unlock()
        DiagLog.shared.logOnce(
            "bgveil-\(key.diagTag)"
            + "-r\(Int(BgVeilPolicy.blurRadius))",
            .info,
            "BGVEIL lum="
            + String(format: "%.3f", lum)
            + " r=\(Int(effR.rounded()))"
            + " aL=" + String(format: "%.2f",
                BgVeilPolicy.veilAlpha(
                    luminance: lum, dark: false))
            + " aD=" + String(format: "%.2f",
                BgVeilPolicy.veilAlpha(
                    luminance: lum, dark: true))
            + " \(key.diagTag)")
        return visual
    }

    /// 同 id 重写失效（prime 回程调用）：附件
    /// 内容已换、旧派生物先摘（与内存原图摘除
    /// 同点收口）。
    static func removeBgVisual(
        for key: ImageSourceKey) {
        bgCache.removeObject(forKey: bgKey(key))
        extCache.removeObject(
            forKey: extKey(key))
    }

    /// 延展带条带对（fix_bg_extreme_blur_
    /// band）：极端短缺（BgFillPolicy.extend）
    /// 时缺口的填充源——上带取视觉派生物的
    /// 上缘内容、下带取下缘内容，各自拉伸 +
    /// 追加模糊后由背景层装入延展层（交界羽
    /// 化在层侧掩码，见 MemoBackgroundLayer-
    /// View）。与视觉派生物分缓存（键 fid|ext、
    /// 只在极端档被请求，不占 bgCache 账）。
    struct BgExtendStrips {
        let top: UIImage
        let bottom: UIImage
    }

    private final class BgExtendBox: NSObject {
        let strips: BgExtendStrips
        init(_ strips: BgExtendStrips) {
            self.strips = strips
        }
    }

    private static let extCache:
        NSCache<NSString, BgExtendBox> = {
            let c = NSCache<NSString, BgExtendBox>()
            c.totalCostLimit = 32 * 1024 * 1024
            c.delegate = extEvictWatcher
            return c
        }()

    private static func extKey(
        _ key: ImageSourceKey) -> NSString {
        let src = key.fileId
            ?? key.urlString ?? "none"
        return "\(src)|ext" as NSString
    }

    /// 条带只读探针（与 cachedBgVisual 同分
    /// 工：命中同步直达、未命中走派生）。
    static func cachedExtendStrips(
        for key: ImageSourceKey) -> BgExtendStrips? {
        extCache.object(forKey: extKey(key))?.strips
    }

    /// 条带派生单点：源恒为已落定的视觉派生
    /// 物（已按 BgVeilPolicy 锚定模糊）——上/
    /// 下缘各裁 stripFraction 高的条带，再经
    /// 同一高斯单点（blurredImage）以有效半
    /// 径 × extraBlurRatio 追加模糊（与全图
    /// 模糊同锚同源、非第二套语言；追加模糊
    /// 失败回条带本身）。延展带本性模糊、不
    /// 计清晰度账；本体采样密度由视觉派生物
    /// 本身保证（解码桶 4096 口径不变）。裁
    /// 不出（无 cgImage / 尺寸退化）回 nil，
    /// 消费方以整图兜底装带（仍为图面覆盖、
    /// 系统底色不露）。
    static func extendStrips(
        for key: ImageSourceKey,
        visual: BgVisual) -> BgExtendStrips? {
        // 内容世代令牌（feat_media_scheduling_
        // 4dim）：源视觉物由调用方持有——失效后
        // 到达的调用其源已是旧派生，条带弃存
        // （值仍回调用方、其串守卫另判）。
        let token = generationToken(for: key)
        let ek = extKey(key)
        if let hit = extCache.object(forKey: ek) {
            return hit.strips
        }
        guard let cg = visual.image.cgImage,
              cg.width >= 1, cg.height >= 2
        else { return nil }
        let stripH = max(1, Int((Double(cg.height)
            * BgExtendPolicy.stripFraction)
            .rounded()))
        guard let topCg = cg.cropping(to: CGRect(
                x: 0, y: 0, width: cg.width,
                height: stripH)),
              let botCg = cg.cropping(to: CGRect(
                x: 0, y: cg.height - stripH,
                width: cg.width, height: stripH))
        else { return nil }
        let scale = visual.image.scale
        let extraR = effectiveBlurRadius(
            for: visual.image)
            * CGFloat(BgExtendPolicy.extraBlurRatio)
        func finish(_ part: CGImage) -> UIImage {
            let img = UIImage(cgImage: part,
                              scale: scale,
                              orientation: .up)
            return blurredImage(img, radius: extraR)
                ?? img
        }
        let strips = BgExtendStrips(top: finish(topCg),
                                    bottom: finish(botCg))
        if generationIsCurrent(token, for: key) {
            let cost = cg.width * stripH * 4 * 2
            extCache.setObject(BgExtendBox(strips),
                               forKey: ek, cost: cost)
        }
        return strips
    }

    /// 高斯模糊单点（CoreImage）：钳边防透边
    /// （clampedToExtent 后按原 extent 裁回）。
    /// 只处理 .up 图（解码缩略图恒经方向变换、
    /// 即此形态）；非 .up 回 nil、由调用方回
    /// 原图（模糊是增强、方向正确性优先；亮
    /// 度采样与方向无关、不受影响）。
    private static let ciContext = CIContext(
        options: [.useSoftwareRenderer: false])

    /// 有效模糊半径（fix_bg_bottom_band_5）：
    /// 锚半径（BgVeilPolicy.blurRadius @ 参考
    /// 长边 2800）按解码图实际长边缩放——渲染
    /// 柔化量不随解码桶（现行 4096）漂移、与
    /// 0.9.85 定档等价。
    static func effectiveBlurRadius(
        for image: UIImage) -> CGFloat {
        let longSide = Double(
            max(image.size.width, image.size.height)
            * image.scale)
        guard longSide > 0 else {
            return backgroundBlurRadius
        }
        return backgroundBlurRadius * CGFloat(
            longSide / BgVeilPolicy
                .blurReferenceLongSide)
    }

    private static func blurredImage(
        _ image: UIImage, radius: CGFloat)
        -> UIImage? {
        guard image.imageOrientation == .up,
              let cg = image.cgImage
        else { return nil }
        let ci = CIImage(cgImage: cg)
        guard let filter = CIFilter(
            name: "CIGaussianBlur")
        else { return nil }
        filter.setValue(ci.clampedToExtent(),
                        forKey: kCIInputImageKey)
        filter.setValue(radius,
                        forKey: kCIInputRadiusKey)
        guard let out = filter.outputImage,
              let ocg = ciContext.createCGImage(
                out, from: ci.extent)
        else { return nil }
        return UIImage(cgImage: ocg,
                       scale: image.scale,
                       orientation: .up)
    }

    // ── 失效通道与内容世代（feat_media_
    // scheduling_4dim：调度四维保障层——实
    // 时性/准确性/完整性/可靠性）──
    /// 背景（用户 2026-12-01 17:36/17:37
    /// 裁）：调度提速不得以数据四维为代价，
    /// 且「数据已变、呈现未跟上或呈错」同类
    /// 异常全数纳入。本节立两件一般机制（与
    /// 调度契约六条同置、由 verify [207]
    /// MD207 锁）：
    /// ① 单一失效通道：一切内容真值变更只
    ///    经本节两点广播——per-fid 的
    ///    invalidate(fid:)（写入重写/定删回
    ///    收）与整库的 invalidateAllMedia
    ///    （导入/快照恢复换库）；通道内同完
    ///    成四件事：全层摘除（双池全桶/pin/
    ///    背景派生/延展带/派生盘）、世代推
    ///    进、Diag 记行、通知广播。消费面不
    ///    私自失效、不私设版本判据。
    /// ② 内容世代：解码汇合点（image(for:)/
    ///    diskImage/store/bgVisual/extend-
    ///    Strips）入场捕获世代令牌、落存点
    ///    校验——失效后到达的旧字节解码不得
    ///    回存任何层（防「在飞旧解码覆新真
    ///    值」的竞态串图，天气线 W-T1 世代
    ///    守卫同型口径）；已挂载 loader 经通
    ///    知以闸门 forceReload 同键重载收
    ///    敛，不靠重进页面。
    /// 键本身仍不含内容哈希（附件按 id 写、
    /// 哈希每读必付不成比例）——真值新鲜度
    /// 由「变更必经失效通道」的纪律 + 世代
    /// 守卫构造保证，不变量见 [207]。

    /// 内容变更广播名（userInfo["fid"] 在
    /// 位 = 单 fid 失效、缺位 = 整库失效）：
    /// ImageLoader 订阅落点在本文件 loader
    /// 节，广播源恒为本节两失效点。
    static let contentChangedNotification =
        Notification.Name("MomentMediaContentChanged")

    private static let generationLock = NSLock()
    /// 整库世代：换库（导入/恢复）时推进，
    /// 一次作废全部源（含 URL）的在飞旧解码
    /// 落存资格。
    private static var globalGeneration = 0
    /// per-fid 世代：该 fid 每次失效推进；
    /// 与全局世代合成令牌（任一变即旧令牌
    /// 失效）。
    private static var fidGenerations:
        [String: Int] = [:]

    /// 世代令牌（解码汇合点入场捕获、落存
    /// 点校验的凭据；值类型、锁外可携）。
    struct GenerationToken: Equatable {
        let global: Int
        let fid: Int
    }

    static func generationToken(
        for key: ImageSourceKey) -> GenerationToken {
        generationLock.lock()
        defer { generationLock.unlock() }
        return GenerationToken(
            global: globalGeneration,
            fid: key.fileId.flatMap {
                fidGenerations[$0]
            } ?? 0)
    }

    private static func generationIsCurrent(
        _ token: GenerationToken,
        for key: ImageSourceKey) -> Bool {
        generationToken(for: key) == token
    }

    private static func bumpFidGeneration(
        _ fid: String) -> Int {
        generationLock.lock()
        defer { generationLock.unlock() }
        let v = (fidGenerations[fid] ?? 0) + 1
        fidGenerations[fid] = v
        return v
    }

    /// per-fid 失效单点（失效通道之一）：该
    /// fid 的全部解码产物同摘——共享池三桶
    /// （全尺寸 0/块 2048/背景 4096）、封面
    /// 池、驻留层（块/封面两桶键）、背景派
    /// 生 + 延展带、派生盘全桶；世代推进 +
    /// 记行 + 广播同点完成。调用方恒为既有
    /// 漏斗：prime（同 id 重写）、定删回收
    /// 收口（removeMemoWithReclaim 的回收
    /// id 集——字节已被 storage 回收、呈现
    /// 层不得再供）。旧形态 prime 只摘块桶
    /// 一桶：全尺寸（图片页）与背景原图两桶
    /// 残留旧解码、同 fid 换字节后两面呈旧
    /// 图（本线门一实证缺口），在此收口。
    static func invalidate(fid: String) {
        let key = ImageSourceKey(fileId: fid,
                                 urlString: nil)
        let gen = bumpFidGeneration(fid)
        cache.removeObject(forKey: cacheKey(
            key, maxPixel: nil))
        cache.removeObject(forKey: cacheKey(
            key, maxPixel: blockMaxPixel))
        cache.removeObject(forKey: cacheKey(
            key, maxPixel: backgroundMaxPixel))
        // 驻留层同摘：块/封面两桶键同摘（现
        // 行两桶同值 2048、键串恒等，逐桶字
        // 面摘除防定桶分叉后留洞）。
        pinRemove(cacheKey: cacheKey(
            key, maxPixel: blockMaxPixel))
        pinRemove(cacheKey: cacheKey(
            key, maxPixel: coverMaxPixel))
        // 背景派生物同摘：旧模糊图/旧亮度不
        // 得残留供新背景。
        removeBgVisual(for: key)
        // 封面池同摘：旧封面解码不得以封面
        // 池身份继续供首页。
        coverCache.removeObject(forKey: cacheKey(
            key, maxPixel: coverMaxPixel))
        MediaThumbStore.remove(fid: fid)
        DiagLog.shared.log(.info,
            "IMG invalidate fid=\(fid) gen=\(gen)")
        NotificationCenter.default.post(
            name: contentChangedNotification,
            object: nil, userInfo: ["fid": fid])
    }

    /// 整库失效单点（失效通道之二）：导入/
    /// 快照恢复的 validate-then-swap 成功
    /// 点调用——旧库全部解码产物整层作废
    /// （双池/驻留图/背景派生/延展带/头像
    /// 池/派生盘全量），全局世代推进使在飞
    /// 旧库解码一律不得落存，广播（无 fid =
    /// 全源）令已挂载面同键重载向新库收
    /// 敛。旧形态换库只重载备忘镜像、媒体
    /// 层全留：新库同 fid 不同字节时各面直
    /// 接呈旧库图（串图，本线门一实证缺
    /// 口），在此收口。驻留兴趣登记与已收
    /// 口标记保留（会话事实、属主未变）：
    /// 只摘图——各面重载的新解码经
    /// notePinned 自动回填，pinPending 因
    /// 已收口恒假、面走自有异步路不悬挂。
    static func invalidateAllMedia(
        reason: String) {
        generationLock.lock()
        globalGeneration += 1
        let gen = globalGeneration
        fidGenerations.removeAll()
        generationLock.unlock()
        cache.removeAllObjects()
        coverCache.removeAllObjects()
        bgCache.removeAllObjects()
        extCache.removeAllObjects()
        avatarCache.removeAllObjects()
        pinLock.lock()
        pinImages.removeAll()
        pinCostByKey.removeAll()
        pinTotalCost = 0
        pinLock.unlock()
        MediaThumbStore.removeAll()
        DiagLog.shared.log(.info,
            "IMG invalidate all reason=\(reason) "
            + "gen=\(gen)")
        NotificationCenter.default.post(
            name: contentChangedNotification,
            object: nil, userInfo: [:])
    }

    /// 选图回程预热（同上批）：附件写入成功后以
    /// 刚到手的内存字节在后台解码入块内桶——字
    /// 节本就在手边，不等呈现层再经存储读回 +
    /// 解码的异步全程。SVG 不走本管线（loader
    /// 汇合点自有光栅路），嗅探命中直接跳过；解
    /// 码失败不入缓存（沿 image(for:) 失败不存
    /// 口径），呈现层自会走常规路并记失败行。
    static func prime(fileId: String, data: Data) {
        let key = ImageSourceKey(fileId: fileId,
                                 urlString: nil)
        // 同 id 重写失效（fix_editor_image_
        // face_refactor 立、feat_media_
        // scheduling_4dim 收敛）：prime 是附
        // 件写入单点（Library.putAttachment）
        // 的回程——同 id 再次写入即内容已
        // 换，失效经 invalidate 单点全层同摘
        // + 世代推进 + 广播（已挂载面同键重
        // 载收敛），再按新字节预热。新 id 时
        // 失效各摘皆空转；SVG 新字节不走本
        // 管线（呈现层自有光栅路），失效仍
        // 先行。
        invalidate(fid: fileId)
        if isSvgData(data) { return }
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
        // 文档序去重（fix_editor_image_face_
        // refactor）：旧形态 Set 去重后迭代序
        // 不定、首屏图与篇尾图同权；现保序去
        // 重，派发序 = 文档序（编辑器纵列自上
        // 而下、文档序即首屏序）。
        var seen = Set<String>()
        let ordered = fileIds.filter {
            seen.insert($0).inserted
        }
        let pending = ordered.filter {
            cachedImage(for: ImageSourceKey(
                fileId: $0, urlString: nil),
                        maxPixel: blockMaxPixel) == nil
        }
        guard !pending.isEmpty else { return }
        DiagLog.shared.log(.info,
            "IMG prefetch n=\(pending.count)")
        // 有界并发解析（同上批）：旧形态单块
        // 串行全篇——16 图 × 单图 66–309ms
        // 串成数秒，首屏图排队尾、与面自身加
        // 载同等慢（0.9.76 真机时序账：首图
        // ready 滞后 SCROLL open 约 100ms、
        // 末图约 270ms，闪窗即此段）。现逐
        // fid 独立派发、信号量钳 4 并发；解
        // 析三级：内存探针 → 磁盘派生直读 →
        // 原始字节解码（写盘钩子在 image
        // (for:) 内）。面自身加载同键相遇仍
        // 由 image(for:) 在途合流只解一份。
        // 完成行补齐（旧形态预取无完成行、
        // 全程耗时在日志上不可判读）。
        let gate = DispatchSemaphore(value: 4)
        let group = DispatchGroup()
        let counter = PrefetchCounter()
        for fid in pending {
            group.enter()
            DispatchQueue.global(qos: .userInitiated)
                .async {
                    gate.wait()
                    defer {
                        gate.signal()
                        group.leave()
                    }
                    let key = ImageSourceKey(
                        fileId: fid, urlString: nil)
                    if cachedImage(
                        for: key,
                        maxPixel: blockMaxPixel) != nil {
                        counter.hit()
                        return
                    }
                    if diskImage(
                        for: key,
                        maxPixel: blockMaxPixel) != nil {
                        counter.hit()
                        return
                    }
                    let data = library
                        .attachmentData(fid)
                    guard !data.isEmpty,
                          !isSvgData(data)
                    else { return }
                    if image(for: key, data: data,
                             maxPixel: blockMaxPixel)
                        != nil {
                        counter.hit()
                    }
                }
        }
        group.notify(
            queue: DispatchQueue.global(
                qos: .utility)) {
            // 驻留收口（fix_img_skeleton_
            // audit）：整集（含当初已驻留、未
            // 入 pending 的）标落定、残余等待
            // 者在此必落定——挂等有界单点。
            pinSettle(sources: ordered.map {
                ImageSourceKey(fileId: $0,
                               urlString: nil)
            }, maxPixel: blockMaxPixel)
            DiagLog.shared.log(.info,
                "IMG prefetch done "
                + "n=\(counter.value)/"
                + "\(pending.count)")
        }
    }

    /// 呈现集预热·源键形（feat_media_
    /// scheduling，调度契约 ⑤）：与 fid 形
    /// 同序同界（呈现集序去重、探针已直达
    /// 者不入 pending、信号量钳 4 并发）——
    /// fid 源走既有三级解析（探针 → 磁盘派
    /// 生 → 原始字节解码）；URL 源走网络取
    /// 数 → 解码汇合点（入池与驻留回填同在
    /// 解码汇合点内、与面加载同键相遇经在
    /// 途合流只解一份；SVG 同 fid 口径跳
    /// 过、归呈现层光栅路）。收口单点
    /// settle：pending 为空也标落定（登记
    /// 后池/驻留态可能已被他路兑现，等待
    /// 者不许悬挂）。
    static func prefetch(sources: [ImageSourceKey],
                         maxPixel: CGFloat,
                         library: Library) {
        var seen = Set<NSString>()
        let ordered = sources.filter {
            seen.insert(cacheKey(
                $0, maxPixel: maxPixel)).inserted
        }
        let settle = {
            pinSettle(sources: ordered,
                      maxPixel: maxPixel)
        }
        let pending = ordered.filter {
            cachedImage(for: $0,
                        maxPixel: maxPixel) == nil
        }
        guard !pending.isEmpty else {
            settle()
            return
        }
        DiagLog.shared.log(.info,
            "IMG prefetch n=\(pending.count)")
        let gate = DispatchSemaphore(value: 4)
        let group = DispatchGroup()
        let counter = PrefetchCounter()
        for src in pending {
            group.enter()
            DispatchQueue.global(qos: .userInitiated)
                .async {
                    gate.wait()
                    defer {
                        gate.signal()
                        group.leave()
                    }
                    if cachedImage(
                        for: src,
                        maxPixel: maxPixel) != nil {
                        counter.hit()
                        return
                    }
                    if let fid = src.fileId {
                        if diskImage(
                            for: src,
                            maxPixel: maxPixel) != nil {
                            counter.hit()
                            return
                        }
                        let data = library
                            .attachmentData(fid)
                        guard !data.isEmpty,
                              !isSvgData(data)
                        else { return }
                        if image(for: src, data: data,
                                 maxPixel: maxPixel)
                            != nil {
                            counter.hit()
                        }
                    } else if let s = src.urlString,
                              let url = URL(
                                string: s) {
                        var fetched: Data?
                        let sem = DispatchSemaphore(
                            value: 0)
                        URLSession.shared.dataTask(
                            with: url) { data, _, _ in
                            fetched = data
                            sem.signal()
                        }.resume()
                        sem.wait()
                        guard let data = fetched,
                              !data.isEmpty,
                              !isSvgData(data)
                        else { return }
                        if image(for: src, data: data,
                                 maxPixel: maxPixel)
                            != nil {
                            counter.hit()
                        }
                    }
                }
        }
        group.notify(
            queue: DispatchQueue.global(
                qos: .utility)) {
            settle()
            DiagLog.shared.log(.info,
                "IMG prefetch done "
                + "n=\(counter.value)/"
                + "\(pending.count)")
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
                      maxPixel: CGFloat?,
                      lane: Lane = .standard,
                      token: GenerationToken) {
        // 世代校验（feat_media_scheduling_
        // 4dim）：光栅化耗时期间源已失效则弃
        // 存——旧字节光栅产物不得回存覆新真
        // 值（池/驻留/派生盘三落点同守）。
        guard generationIsCurrent(token, for: key)
        else { return }
        let cost = Int(img.size.width
            * img.size.height
            * img.scale * img.scale * 4)
        let ck = cacheKey(key,
                          maxPixel: maxPixel)
        // 池路由影子（laneCache 单点）：回存入
        // 本 lane 所属池。
        let cache = laneCache(lane: lane)
        cache.setObject(img, forKey: ck,
                        cost: cost)
        notePinned(cacheKey: ck, image: img,
                   cost: cost)
        // SVG 光栅产物同享派生落盘（fix_
        // editor_image_face_refactor）：光栅
        // 一趟数百 ms、跨开篇重走即闪——落
        // 盘后与位图同经 diskImage 直读（写
        // 点口径与 image(for:) 同：仅 fid +
        // 降采样桶）。
        if let fid = key.fileId, let maxPixel {
            MediaThumbStore.write(
                image: img, fid: fid,
                bucket: Int(maxPixel))
        }
    }

    /// 磁盘派生解析点（fix_editor_image_face_
    /// refactor）：内存探针未命中后的第二级
    /// ——读派生 JPEG（已降采样桶尺寸、数百
    /// KB）强制解码并回填内存缓存，替代原始
    /// 字节（2.3–4.4MB）经 FFI 读回 + 12MP
    /// 缩略解码全程（0.9.76 实测单图总耗时
    /// 66–309ms、其中解码段外为 FFI 读与排
    /// 队）。仅 fid + 降采样桶（URL 源内容可
    /// 变不落盘、全尺寸桶口径自持）；未命中
    /// 返回 nil、调用方走原始路（落盘钩子在
    /// 解码汇合点，原始路走完即有派生图）。
    /// 命中记行 IMG disk hit（逐 fid、与
    /// load ok 对读可判来源）。
    static func diskImage(
        for key: ImageSourceKey,
        maxPixel: CGFloat?,
        lane: Lane = .standard
    ) -> (image: UIImage, bytes: Int, ms: Int)? {
        guard let fid = key.fileId,
              let maxPixel else { return nil }
        // 内容世代令牌（feat_media_scheduling_
        // 4dim）：读盘期间源已失效（派生盘已
        // 被失效通道摘除、本读得的是摘除前开
        // 始的旧派生）则整读作废回 nil——调用
        // 方落原始路读现行字节，不呈旧派生、
        // 不回填覆新真值。
        let token = generationToken(for: key)
        let t0 = CFAbsoluteTimeGetCurrent()
        guard let got = MediaThumbStore.read(
            fid: fid, bucket: Int(maxPixel))
        else { return nil }
        guard generationIsCurrent(token, for: key)
        else { return nil }
        let ms = Int((CFAbsoluteTimeGetCurrent()
            - t0) * 1000)
        let cost = Int(got.image.size.width
            * got.image.size.height
            * got.image.scale * got.image.scale
            * 4)
        let ck = cacheKey(key,
                          maxPixel: maxPixel)
        // 池路由影子（laneCache 单点）：派生图
        // 回填入本 lane 所属池。
        let cache = laneCache(lane: lane)
        cache.setObject(
            got.image,
            forKey: ck,
            cost: cost)
        notePinned(cacheKey: ck, image: got.image,
                   cost: cost)
        DiagLog.shared.log(.info,
            "IMG disk hit \(key.diagTag) "
            + "ms=\(ms)")
        return (got.image, got.bytes, ms)
    }

    // ── 头像调度（feat_media_scheduling，
    // 调度契约 ②③④）──
    /// 头像池：头像数据以 data URL 存于
    /// avatars 通道、内容按备忘 id 写一次
    /// （同 id 重写经 setAvatar 换串、键随
    /// 串变自失效）；旧形态消费方（Avatar-
    /// Holder）以 UIImage(data:) 全尺寸直
    /// 解、每 holder 各解一份、无共享缓存
    /// ——选图转码不缩放、数据可达 12MP
    /// 级，全尺寸解码落在 refresh 同步路
    /// 上。现收口本处：键 = data URL 的
    /// SHA256（串即内容、键不含备忘正
    /// 文）、解码经本处解码本体按头像桶
    /// （MediaDecodePolicy.avatarMaxPixel，
    /// 呈现 ≤72pt 圆、余量约 2.8 倍、视觉
    /// 逐值无差）、产物入本池（16MB 帽、
    /// 逐出记账 IMG avatar evict）。
    private static let avatarEvictWatcher =
        DecodeCacheEvictWatcher(logEvict: { n in
            DiagLog.shared.log(.info,
                "IMG avatar evict total=\(n)")
        })

    private static let avatarCache:
        NSCache<NSString, UIImage> = {
            let c = NSCache<NSString, UIImage>()
            c.totalCostLimit = 16 * 1024 * 1024
            c.delegate = avatarEvictWatcher
            return c
        }()

    /// 头像解码单点：data URL → 头像桶解码
    /// 图；池命中同步直出、未命中解码后入
    /// 池（失败不存、回 nil 与旧形态同语
    /// 义——消费方回落默认恐龙面）。
    static func avatarImage(
        fromDataURL s: String) -> UIImage? {
        guard s.hasPrefix("data:"),
              let comma = s.firstIndex(of: ","),
              s[..<comma].contains("base64")
        else { return nil }
        let digest = SHA256.hash(
            data: Data(s.utf8))
        let ck = digest.map {
            String(format: "%02x", $0)
        }.joined() as NSString
        if let hit = avatarCache.object(
            forKey: ck) {
            return hit
        }
        let b64 = String(
            s[s.index(after: comma)...])
        guard let data = Data(
                base64Encoded: b64),
              let img = decode(
                data,
                maxPixel: CGFloat(
                    MediaDecodePolicy
                        .avatarMaxPixel))
        else { return nil }
        let cost = Int(img.size.width
            * img.size.height
            * img.scale * img.scale * 4)
        avatarCache.setObject(img, forKey: ck,
                              cost: cost)
        return img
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

/// 预取完成计数（线程安全小盒）：并发解析
/// 各 fid 自报命中，group 收口行读总数。
private final class PrefetchCounter {
    private let lock = NSLock()
    private var n = 0

    func hit() {
        lock.lock()
        n += 1
        lock.unlock()
    }

    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return n
    }
}

// ── 派生图磁盘层（fix_editor_image_face_
// refactor）──
// 解码缓存的第二层：块内桶（2048）解码产物
// 以 JPEG 落 Library/Caches/MediaThumbs，
// 键 = fid + 桶。立层理由（0.9.76 真机定
// 因）：内存 NSCache 成本上限 96MB，而一篇
// 16 图真实备忘的解码集约 200MB（单图 2048
// 桶成本约 12.6MB）——整篇留存物理上不可
// 能，逐出后跨开篇恒冷解码（同 fid 21:47
// load ok、21:50/21:51 两次开篇各重 load
// 一遍）；进程重启更全冷。派生图把「重解」
// 换成「读数百 KB JPEG 直解」（含回填内存
// 缓存），跨开篇与跨进程同享。
// 边界：① 派生图是可再生缓存——定位在
// Library/Caches（系统存储压力可清、救援
// 「清除缓存」清单本就含 Library/Caches 全
// 域、自动失效）；应用备份 ZIP 只经存储层
// 导出附件原图、从不读文件系统 Caches，派
// 生图不入备份包。② fid 内容不可变（附件
// 按 id 写一次，存储层无同 id 改写路）为
// 键前提；唯一写入单点 putAttachment 的回
// 程 prime 已先摘旧派生（见 MediaDecode
// .prime），同 id 重写不供旧图。③ 动图不
// 落盘：派生是静态 JPEG、落盘会把动图钉
// 成首帧——动图恒走原始解码路。④ 总量上
// 限 512MB、LRU 按修改时刻（命中回读时刷
// 新）淘汰，写后在写队列内顺手收口。
enum MediaThumbStore {

    /// 总量上限（字节）：真实库 52MB 级附件
    /// 的派生集远在此下，帽只防异常膨胀。
    static let byteCap: Int64 = 512 * 1024 * 1024

    private static let queue =
        DispatchQueue(label: "moment.thumbstore",
                      qos: .utility)

    /// 失效纪元（fix_media_convergence_
    /// surface）：派生盘内容的真值世代——
    /// remove(fid:) 同步推进该 fid 纪元、
    /// removeAll 同步推进全局纪元；write 在
    /// 调用段捕获纪元快照、队列执行段比对，
    /// 不一致即弃写。物理摘除改同步生效（见
    /// remove 注）解决「读抢先于删」；纪元守
    /// 卫补另一条竞态：失效前已入队的 write
    /// 任务在失效后才执行、不得把旧字节派生
    /// 写回已摘净的盘面。纪元只在此单点推进
    /// （verify [209] MC209 普查锁）。
    private static let epochLock = NSLock()
    private static var fidEpochs:
        [String: Int] = [:]
    private static var allEpoch = 0

    private static func epochSnapshot(
        fid: String) -> (all: Int, fid: Int) {
        epochLock.lock()
        defer { epochLock.unlock() }
        return (allEpoch, fidEpochs[fid] ?? 0)
    }

    private static let dirURL: URL? = {
        guard let caches = FileManager.default
            .urls(for: .cachesDirectory,
                  in: .userDomainMask).first
        else { return nil }
        let dir = caches.appendingPathComponent(
            "MediaThumbs", isDirectory: true)
        try? FileManager.default.createDirectory(
            at: dir, withIntermediateDirectories: true)
        return dir
    }()

    /// fid 文件名安全形（id 本为 UUID 族字
    /// 符、防御性替换其余字符防路径逃逸）。
    private static func safeName(_ fid: String)
        -> String {
        fid.unicodeScalars.map { scalar in
            CharacterSet.alphanumerics
                .contains(scalar)
                || scalar == "-" || scalar == "_"
                ? String(scalar) : "_"
        }.joined()
    }

    static func fileURL(fid: String, bucket: Int)
        -> URL? {
        dirURL?.appendingPathComponent(
            "\(safeName(fid))__\(bucket).jpg")
    }

    static func exists(fid: String, bucket: Int)
        -> Bool {
        guard let url = fileURL(fid: fid,
                                bucket: bucket)
        else { return false }
        return FileManager.default.fileExists(
            atPath: url.path)
    }

    /// 读派生图并强制解码（后台线程调用）：
    /// 派生图已是桶尺寸、直解码即全成本，
    /// 不再走缩略路。命中顺手刷新修改时刻
    /// （LRU 依据）。失败（无文件/坏文件）
    /// 返回 nil、调用方走原始路。
    static func read(fid: String, bucket: Int)
        -> (image: UIImage, bytes: Int)? {
        guard let url = fileURL(fid: fid,
                                bucket: bucket),
              let data = try? Data(contentsOf: url),
              !data.isEmpty,
              let src = CGImageSourceCreateWithData(
                data as CFData, nil),
              let cg = CGImageSourceCreateImageAtIndex(
                src, 0,
                [kCGImageSourceShouldCacheImmediately:
                    true] as CFDictionary)
        else { return nil }
        try? FileManager.default.setAttributes(
            [.modificationDate: Date()],
            ofItemAtPath: url.path)
        return (UIImage(cgImage: cg), data.count)
    }

    /// 写派生图（异步、写队列）：已在不重
    /// 写（同键同图——内容变更必经失效通
    /// 道摘除 + 纪元推进，失效前入队的本写
    /// 在执行段比对纪元不过即弃写，见纪元
    /// 注）；JPEG 0.82 与桶尺寸下单图数百
    /// KB。写成记行（逐 fid logOnce、界
    /// id 有界）并顺手总量收口。
    static func write(image: UIImage, fid: String,
                      bucket: Int) {
        // 动图不落盘（文件头边界 ③）。
        guard image.images == nil else { return }
        guard let url = fileURL(fid: fid,
                                bucket: bucket)
        else { return }
        // 失效纪元快照（调用段同步捕获）：执
        // 行段比对——捕获后该 fid（或整库）已
        // 失效则本图为失效前字节的派生、弃写
        // （见纪元注；新字节的解码落存会以新
        // 纪元重新入队写入）。
        let epoch = epochSnapshot(fid: fid)
        queue.async {
            let now = epochSnapshot(fid: fid)
            guard now.all == epoch.all,
                  now.fid == epoch.fid
            else { return }
            let fm = FileManager.default
            guard !fm.fileExists(atPath: url.path)
            else { return }
            guard let jpg = image.jpegData(
                compressionQuality: 0.82)
            else { return }
            do {
                try jpg.write(to: url,
                              options: .atomic)
                DiagLog.shared.logOnce(
                    "img:thumbwrite:" + fid, .info,
                    "IMG thumb write fid=\(fid) "
                    + "bytes=\(jpg.count)")
                trimLocked()
            } catch {
                // 写失败静默：派生层是加速面、
                // 非正确性面，原始路恒在。
            }
        }
    }

    /// 摘除某 fid 全部桶派生图（prime 同 id
    /// 重写失效的执行点；**同步生效**、写队
    /// 列同步段）。旧形态 queue.async 只排队
    /// 待删即返回：失效广播后已挂载面同键重
    /// 演的 diskImage 同步直读抢先于 utility
    /// 队列的删除任务、读到未删的旧派生——
    /// 其世代守卫只防「读期间再失效」，本案
    /// 失效在读前已完成、盘面物理滞后于世代
    /// 号无从察觉；旧派生被 diskImage 回填进
    /// 刚摘净的内存池/驻留层后，prime 的新字
    /// 节在解码汇合点命中缓存旧图直接返回、
    /// 永不解码入池——同 fid 换字节后已挂载
    /// 面永久呈旧图（0.9.98 装机判读两轮逐
    /// 字实证，fix_media_convergence_
    /// surface 定因）。现删除段在写队列同步
    /// 段内执行（与在途 write 任务串行、无
    /// 竞态），返回时盘面已净、与世代推进同
    /// 点成真；纪元推进同点完成（失效前入
    /// 队的 write 执行时比对不过、自动弃
    /// 写）。调用面恒为删除漏斗与失效通道、
    /// 非滚动路径，同步成本 = 一次目录枚举
    /// + 个位数 unlink。
    static func remove(fid: String) {
        epochLock.lock()
        fidEpochs[fid, default: 0] += 1
        epochLock.unlock()
        queue.sync {
            guard let dir = dirURL else { return }
            let prefix = safeName(fid) + "__"
            let names = (try? FileManager.default
                .contentsOfDirectory(
                    atPath: dir.path)) ?? []
            for name in names
            where name.hasPrefix(prefix) {
                try? FileManager.default.removeItem(
                    at: dir.appendingPathComponent(
                        name))
            }
        }
    }

    /// 启动对账（feat_orphan_reclamation）：
    /// 派生图文件名 = <safeName(fid)>__<桶>.jpg
    /// ——fid 段不在活附件集内的文件即残留（导
    /// 入换库后旧库 fid、回收通知漏网者），在
    /// 本队列内逐个删并记账。纯派生层：判据只
    /// 是「活集外」，删错至多亏一次重派生，不
    /// 触原件字节。名形不合（无 __ 分隔/桶非数
    /// 字）的文件不属本店、不动。
    static func reconcile(liveFids: Set<String>) {
        queue.async {
            guard let dir = dirURL else { return }
            let live = Set(liveFids.map(safeName))
            let names = (try? FileManager.default
                .contentsOfDirectory(
                    atPath: dir.path)) ?? []
            var n = 0
            var freed: Int64 = 0
            for name in names {
                guard name.hasSuffix(".jpg") else {
                    continue
                }
                let stem = name.dropLast(4)
                guard let sep = stem.range(
                    of: "__", options: .backwards),
                      Int(stem[sep.upperBound...]) != nil
                else { continue }
                let fidPart = String(stem[..<sep.lowerBound])
                if live.contains(fidPart) { continue }
                let url = dir.appendingPathComponent(name)
                let size = ((try? FileManager.default
                    .attributesOfItem(
                        atPath: url.path))?[.size]
                    as? NSNumber)?.int64Value ?? 0
                if (try? FileManager.default
                    .removeItem(at: url)) != nil {
                    n += 1
                    freed += size
                }
            }
            if n > 0 {
                DiagLog.shared.log(.info,
                    "IMG thumb reconcile n=\(n)"
                    + " freed=\(freed)")
            }
        }
    }

    /// 摘除全部派生图（feat_media_scheduling_
    /// 4dim 整库失效的派生盘腿）：换库后旧库
    /// 派生一张不留——与内存层整清同点（
    /// MediaDecode.invalidateAllMedia 调用）；
    /// **同步生效**、写队列同步段（与 remove
    /// (fid:) 同口径，fix_media_convergence_
    /// surface：异步待删窗内已挂载面重演会
    /// 直读到旧库派生、与同 fid 换字节同型
    /// 不收敛）；全局纪元同点推进，失效前
    /// 入队的 write 一律弃写。
    static func removeAll() {
        epochLock.lock()
        allEpoch += 1
        epochLock.unlock()
        queue.sync {
            guard let dir = dirURL else { return }
            let names = (try? FileManager.default
                .contentsOfDirectory(
                    atPath: dir.path)) ?? []
            for name in names {
                try? FileManager.default.removeItem(
                    at: dir.appendingPathComponent(
                        name))
            }
        }
    }

    /// 总量收口（写队列内调用）：超帽时按
    /// 修改时刻自旧删至帽下 90%，记一行。
    private static func trimLocked() {
        guard let dir = dirURL else { return }
        let keys: [URLResourceKey] = [
            .fileSizeKey, .contentModificationDateKey,
        ]
        guard let items = try? FileManager.default
            .contentsOfDirectory(
                at: dir,
                includingPropertiesForKeys: keys)
        else { return }
        var total: Int64 = 0
        var files: [(url: URL, size: Int64,
                      mtime: Date)] = []
        for u in items {
            let v = try? u.resourceValues(
                forKeys: Set(keys))
            let size = Int64(v?.fileSize ?? 0)
            total += size
            files.append((
                u, size,
                v?.contentModificationDate
                    ?? .distantPast))
        }
        guard total > byteCap else { return }
        var freed: Int64 = 0
        var n = 0
        for f in files.sorted(by: {
            $0.mtime < $1.mtime
        }) {
            if total - freed <= byteCap * 9 / 10 {
                break
            }
            if (try? FileManager.default
                .removeItem(at: f.url)) != nil {
                freed += f.size
                n += 1
            }
        }
        if n > 0 {
            DiagLog.shared.log(.info,
                "IMG thumb trim n=\(n) "
                + "freed=\(freed)")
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
    /// 本轮加载的解码池身份（格二改判）：与
    /// activeMaxPixel 同拍更新——桶值定降采样
    /// 尺寸、lane 定池归属，两者正交；封面面
    /// 经 load 入口显式传 .cover、余面缺省
    /// .standard。publish/diskImage 汇合点消
    /// 费本值，单 loader 实例的全部解析同 lane。
    private var activeLane: MediaDecode.Lane =
        .standard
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
    /// 本轮出图的解析层（fix_img_skeleton_
    /// audit 呈现判读面）：pin（会话驻留）/
    /// cache（共享解码缓存）/ disk（磁盘派生
    /// 层）/ raw（附件原始解码）/ url（远端）/
    /// svg（光栅路）/ none（未出图）。注册面
    /// via 键 + IMG present 行同读此值——「挂
    /// 载→出图」的层与耗时自此逐面可判，不
    /// 再靠 evict/load 行反推。
    private(set) var resolvedVia = "none"
    /// 本轮是否在 load 调用内同步出图（同步
    /// 直达 = 占位零可见帧的机制键，注册面
    /// sync 键读此）。
    private(set) var syncDirect = false
    /// 内容失效收敛（feat_media_scheduling_
    /// 4dim，失效通道的消费端）：MediaDecode
    /// 失效广播到达时，已挂载面凭上次 load
    /// 的库与参数（activeMaxPixel/activeLane
    /// 同存）同键重载收敛——同 fid 换字节/
    /// 删图/换库后不靠重进页面。lastLibrary
    /// 每 load 更新（skip 早退前赋值、保订
    /// 阅侧恒有现行库可重演）。
    private var lastLibrary: Library?
    private var contentObserver: NSObjectProtocol?

    init() {
        contentObserver = NotificationCenter
            .default.addObserver(
                forName: MediaDecode
                    .contentChangedNotification,
                object: nil, queue: nil
            ) { [weak self] note in
                guard let self else { return }
                let fid = note.userInfo?["fid"]
                    as? String
                let work = {
                    guard let cur = self.gate
                            .currentKey,
                          cur.hasSource,
                          let lib = self.lastLibrary
                    else { return }
                    // 单 fid 广播只收敛同 fid 面；
                    // 无 fid（整库）全源收敛。
                    if let fid, cur.fileId != fid {
                        return
                    }
                    self.gate.forceReload()
                    self.load(
                        fileId: cur.fileId,
                        urlString: cur.urlString,
                        library: lib,
                        maxPixel: self.activeMaxPixel,
                        lane: self.activeLane)
                }
                if Thread.isMainThread { work() }
                else {
                    DispatchQueue.main.async(
                        execute: work)
                }
            }
    }

    deinit {
        if let contentObserver {
            NotificationCenter.default
                .removeObserver(contentObserver)
        }
    }

    func load(block: BlockState, library: Library,
              maxPixel: CGFloat? = nil) {
        load(fileId: block.fileId, urlString: block.imageURL,
             library: library, maxPixel: maxPixel)
    }

    /// 失败重试（audit_perf_data_20261130 D-8）：
    /// 闸门复位 + 失败态先落后重走 load 本体
    /// （缓存/磁盘派生/原始路次序全不变）。消
    /// 费面限失败面的显式点按（图片页），不在
    /// onAppear/滚动路径自动触发。maxPixel 无
    /// 默认值、调用点显式给（MD64-4 的 load 双
    /// 入口默认 nil 计数锁不因此扩面）。
    func retry(fileId: String?, urlString: String?,
               library: Library,
               maxPixel: CGFloat?,
               lane: MediaDecode.Lane = .standard) {
        DiagLog.shared.log(.info,
            "IMG retry "
            + "\(gate.currentKey?.diagTag ?? "none")")
        gate.resetForRetry()
        failed = false
        load(fileId: fileId, urlString: urlString,
             library: library, maxPixel: maxPixel,
             lane: lane)
    }

    func load(fileId: String?, urlString: String?,
              library: Library,
              maxPixel: CGFloat? = nil,
              lane: MediaDecode.Lane = .standard) {
        // 失效收敛的重演凭据先行更新（skip 早
        // 退亦然——见类头 lastLibrary 注）。
        lastLibrary = library
        let decision = gate.offer(fileId: fileId,
                                  urlString: urlString)
        if decision == .skip { return }
        loadSerial += 1
        let serial = loadSerial
        activeMaxPixel = maxPixel
        activeLane = lane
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
        syncDirect = false
        resolvedVia = "none"
        if key.hasSource,
           let probe = MediaDecode.probeImage(
            for: key, maxPixel: maxPixel,
            lane: lane) {
            image = probe.image
            failed = false
            viaCache = true
            syncDirect = true
            // 命中层判读面（fix_cover_bucket 扩
            // cover）：pin = 会话驻留、cache = 共
            // 享池、cover = 封面专用池。
            switch probe.lane {
            case .pin: resolvedVia = "pin"
            case .cache: resolvedVia = "cache"
            case .cover: resolvedVia = "cover"
            }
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
            // 呈现判读行（fix_img_skeleton_
            // audit）：同步直达 = 挂载同拍出图、
            // 占位零帧，ms 恒 0、sync 恒 1；与
            // deliver 侧异步行同式，逐面成对判
            // 读（哪层供图、等了多久）。
            DiagLog.shared.log(.info,
                "IMG present \(key.diagTag) "
                + "via=\(resolvedVia) ms=0 sync=1")
            if decision == .reload {
                DiagLog.shared.log(.info,
                    "IMG reload cache \(key.diagTag)")
            }
            return
        }
        // 驻留挂等（统一门，feat_media_
        // scheduling，调度契约 ①）：源键在
        // 任一驻留兴趣内且预热未收口时，不
        // 另起磁盘读/网络取数——挂驻留落
        // 定、与预热共用同一份解析。旧形只
        // 挂 fid 支：URL 面（首页 URL 封
        // 面、卡内 URL 图）即便已被呈报进
        // 驻留集，挂载时仍自起网络路、与预
        // 热双付且出图不经驻留层。现 fid/
        // URL 同门：进场首批面与预热同拍起
        // 跑的竞态收敛为确定性——出图恒经
        // 驻留层（via=pin）；预热收口未回
        // 填（解析失败）才回落自有异步路。
        if key.hasSource,
           MediaDecode.pinPending(
            for: key, maxPixel: maxPixel) {
            MediaDecode.pinWait(
                for: key, maxPixel: maxPixel
            ) { [weak self] img in
                guard let self else { return }
                if let img {
                    self.decodeMs = 0
                    self.loadBytes = 0
                    self.deliver(
                        img, isSvg: false,
                        failNote: "图片加载失败 "
                            + "\(key.diagTag) "
                            + "bytes=0",
                        serial: serial, key: key,
                        isReload: decision
                            == .reload,
                        via: "pin")
                } else {
                    self.startAsync(
                        key: key, library: library,
                        maxPixel: maxPixel,
                        lane: lane,
                        serial: serial,
                        decision: decision)
                }
            }
            return
        }
        startAsync(key: key, library: library,
                   maxPixel: maxPixel, lane: lane,
                   serial: serial,
                   decision: decision)
    }

    /// 异步解析分发（load 本体与驻留挂等回
    /// 落共用单点）：fid 走磁盘派生先行支、
    /// URL 走网络支、无源落失败态——三支
    /// 语义与旧 load 内联形态逐项不变。
    private func startAsync(
        key: ImageSourceKey, library: Library,
        maxPixel: CGFloat?,
        lane: MediaDecode.Lane, serial: Int,
        decision: ImageLoadDecision) {
        if let fid = key.fileId {
            startAsyncFid(fid, library: library,
                          maxPixel: maxPixel,
                          lane: lane,
                          serial: serial, key: key,
                          decision: decision)
        } else if let s = key.urlString,
                  let url = URL(string: s) {
            URLSession.shared.dataTask(
                with: url) { data, _, _ in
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
    /// 附件 fid 异步解析路（load 的 fid 支本
    /// 体、驻留挂等回落支共用单点）：磁盘派生
    /// 先行（fix_editor_image_face_refactor）
    /// ——内存探针未命中时先读派生图（数百 KB
    /// JPEG 直解、回填内存缓存），命中即
    /// deliver，免原始字节 FFI 读回（2.3–
    /// 4.4MB）+ 全尺寸缩略解码全程；未命中走
    /// 原始路（publish 嗅探/解码/失败语义全
    /// 不变，解码汇合点自带落盘钩子、下次即
    /// 有派生图）。
    private func startAsyncFid(
        _ fid: String, library: Library,
        maxPixel: CGFloat?,
        lane: MediaDecode.Lane, serial: Int,
        key: ImageSourceKey,
        decision: ImageLoadDecision) {
        DispatchQueue.global(qos: .userInitiated).async {
            if let disk = MediaDecode.diskImage(
                for: key, maxPixel: maxPixel,
                lane: lane) {
                self.decodeMs = disk.ms
                self.loadBytes = disk.bytes
                self.deliver(
                    disk.image, isSvg: false,
                    failNote: "图片加载失败 "
                        + "fid=\(fid) bytes=0",
                    serial: serial, key: key,
                    isReload: decision == .reload,
                    via: "disk")
                return
            }
            let data = library.attachmentData(fid)
            self.publish(
                data: data,
                failNote: "图片加载失败 fid=\(fid) "
                    + "bytes=\(data.count)",
                serial: serial, key: key,
                isReload: decision == .reload)
        }
    }

    private func publish(data: Data?, failNote: String,
                         serial: Int, key: ImageSourceKey,
                         isReload: Bool) {
        guard let data else {
            deliver(nil, isSvg: false, failNote: failNote,
                    serial: serial, key: key,
                    isReload: isReload,
                    via: key.fileId != nil
                        ? "raw" : "url")
            return
        }
        loadBytes = data.count
        if isSvgData(data) {
            // 世代令牌先行捕获（feat_media_
            // scheduling_4dim）：光栅异步耗时期
            // 间源失效时，回存点凭令牌弃存旧产
            // 物（store 内校验）。
            let token = MediaDecode.generationToken(
                for: key)
            SvgRasterizer.shared.rasterize(data: data) {
                [weak self] img in
                // 光栅产物回存解码缓存（fix_image_
                // card_skeleton_flash）：与位图同
                // 享 load 同步探查，重进不再重走
                // WKWebView 光栅。失败（nil）不存。
                if let self, let img {
                    MediaDecode.store(
                        img, for: key,
                        maxPixel: self.activeMaxPixel,
                        lane: self.activeLane,
                        token: token)
                }
                self?.deliver(img, isSvg: true,
                              failNote: failNote,
                              serial: serial, key: key,
                              isReload: isReload,
                              via: "svg")
            }
        } else {
            // 解码段计时（fix_image_first_entry_
            // flash 度量补齐）：含在途合流等待——
            // 等待本身即合流生效的证据，与总耗时
            // 并读可分「解码慢」与「排队慢」。
            let decT0 = CFAbsoluteTimeGetCurrent()
            let img = MediaDecode.image(
                for: key, data: data,
                maxPixel: activeMaxPixel,
                lane: activeLane)
            decodeMs = Int(
                (CFAbsoluteTimeGetCurrent() - decT0)
                * 1000)
            deliver(img,
                    isSvg: false,
                    failNote: failNote,
                    serial: serial, key: key,
                    isReload: isReload,
                    via: key.fileId != nil
                        ? "raw" : "url")
        }
    }

    private func deliver(_ img: UIImage?, isSvg: Bool,
                         failNote: String,
                         serial: Int, key: ImageSourceKey,
                         isReload: Bool,
                         via: String) {
        let work = {
            // imgMain 桶（fix_home_scroll_perf 量
            // 测）：图片送达在主线程的占用（赋值 +
            // 触发的视图更新同步段）入桶。
            let deliverT0 = CFAbsoluteTimeGetCurrent()
            defer {
                ScrollPerfBuckets.add(
                    "imgMain",
                    seconds: CFAbsoluteTimeGetCurrent()
                        - deliverT0)
            }
            // 代际守卫（主线程单点）：呈新键后旧
            // 键的在途结果（含 SVG 异步光栅路）到
            // 此已过期，直接弃、不覆新图不记行。
            guard serial == self.loadSerial else { return }
            self.image = img
            self.failed = img == nil
            // 解析层落账（fix_img_skeleton_
            // audit）：只在代际守卫内写——过期结
            // 果不污染现行轮的判读面。
            self.resolvedVia = via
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
                // 呈现判读行（fix_img_skeleton_
                // audit）：异步出图的层与总耗时
                // ——占位可见窗 ≈ ms（挂载同拍起
                // 算），与同步路的 ms=0 sync=1 行
                // 成对，逐面判「闪没闪、等哪层」。
                DiagLog.shared.log(.info,
                    "IMG present \(key.diagTag) "
                    + "via=\(via) ms=\(ms) sync=0")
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

/// 背景视觉加载器（feat_bg_blur_adaptive_
/// veil）：全幅背景层专用——不自备取图管线，
/// 是 ImageLoader 单汇合点的下游派生者：原图
/// 获取（缓存探针/磁盘派生/附件解码/SVG 嗅探
/// 分流/回存/代际守卫）全在既有 ImageLoader
/// 内（恒背景桶），本类只订阅其发布、把成图
/// 呈 MediaDecode.bgVisual 派生为视觉产物再
/// 发布。派生物探针命中则同步直达（首帧即成
/// 图、不淡入——视图侧可见性由 visual 在位直
/// 派生）；原图加载失败则 visual 恒缺位（底
/// 色透出，与旧背景层失败语义一致）。实例随
/// fid 以 .id 重建、load 只呈一次。
final class BgVisualLoader: ObservableObject {
    @Published var visual: MediaDecode.BgVisual?
    private let plain = ImageLoader()
    private var sink: AnyCancellable?
    private var failSink: AnyCancellable?
    private var activeKey: ImageSourceKey?
    /// 冷载分段计时（fix_bg_first_entry_flash）：
    /// load 起点 / 原图到达点 / 派生落定点——
    /// BGTIME 行的数据源（plain 段 = 附件读 +
    /// 解码或磁盘派生直解；derive 段 = 模糊 +
    /// 亮度采样 + 两次跨队回主）。首入闪空的
    /// 窗口时长自此逐段可读、不靠估。
    private var loadStartAt: CFAbsoluteTime = 0
    private var plainAt: CFAbsoluteTime = 0
    /// 就绪收口（fix_bg_first_entry_flash）：
    /// loadAndSettle 的等待者——派生落定回
    /// visual、原图失败回 nil，只回一次、恒
    /// 主线程。呈现门（EditorTransitionHost
    /// 背景就绪门）据此把冷派生前移到转场之
    /// 前；背景层自身的 $visual 订阅路不变。
    private var settleWaiters:
        [(MediaDecode.BgVisual?) -> Void] = []
    private var settleFired = false

    init() {
        sink = plain.$image.sink {
            [weak self] img in
            guard let self, let img,
                  let key = self.activeKey
            else { return }
            self.plainAt = CFAbsoluteTimeGetCurrent()
            DispatchQueue.global(qos: .userInitiated)
                .async { [weak self] in
                    let v = MediaDecode.bgVisual(
                        for: key, plain: img)
                    DispatchQueue.main.async {
                        guard let self else { return }
                        self.visual = v
                        self.logTiming(visual: v)
                        self.fireSettle(v)
                    }
                }
        }
        failSink = plain.$failed.sink {
            [weak self] f in
            guard let self, f,
                  self.activeKey != nil
            else { return }
            self.logTiming(visual: nil)
            self.fireSettle(nil)
        }
    }

    /// 分段计时行（落定/失败各一行）：total =
    /// 异步窗口全长（旧形态下即转场首帧的空
    /// 态时长）；命中缓存的 total=0 行在 load
    /// 探针处记（见 load）。
    private func logTiming(
        visual v: MediaDecode.BgVisual?) {
        guard let key = activeKey, loadStartAt > 0
        else { return }
        let now = CFAbsoluteTimeGetCurrent()
        let total = Int((now - loadStartAt) * 1000)
        if v != nil {
            let plainMs = plainAt > 0
                ? Int((plainAt - loadStartAt) * 1000)
                : -1
            let deriveMs = plainAt > 0
                ? Int((now - plainAt) * 1000)
                : -1
            DiagLog.shared.log(.info,
                "BGTIME \(key.diagTag) "
                + "plain=\(plainMs) "
                + "derive=\(deriveMs) "
                + "total=\(total)")
        } else {
            DiagLog.shared.log(.info,
                "BGTIME \(key.diagTag) failed=1 "
                + "total=\(total)")
        }
    }

    private func fireSettle(
        _ v: MediaDecode.BgVisual?) {
        let work = { [self] in
            guard !settleFired else { return }
            settleFired = true
            let waiters = settleWaiters
            settleWaiters = []
            for w in waiters { w(v) }
        }
        if Thread.isMainThread { work() }
        else {
            DispatchQueue.main.async(execute: work)
        }
    }

    func load(fileId: String, library: Library) {
        let key = ImageSourceKey(fileId: fileId,
                                 urlString: nil)
        activeKey = key
        loadStartAt = CFAbsoluteTimeGetCurrent()
        plainAt = 0
        if let hit = MediaDecode.cachedBgVisual(
            for: key) {
            visual = hit
            DiagLog.shared.log(.info,
                "BGTIME \(key.diagTag) total=0 "
                + "via=cache")
            return
        }
        plain.load(fileId: fileId, urlString: nil,
                   library: library,
                   maxPixel: MediaDecode
                       .backgroundMaxPixel)
    }

    /// 就绪收口入口（呈现门的消费点）：与 load
    /// 同管线起载，派生落定回 visual、原图失
    /// 败回 nil；缓存命中在 load 内同步置
    /// visual、本入口即刻收口。completion 恒
    /// 主线程、只回一次。
    func loadAndSettle(
        fileId: String, library: Library,
        completion: @escaping
            (MediaDecode.BgVisual?) -> Void) {
        if settleFired {
            completion(visual)
            return
        }
        settleWaiters.append(completion)
        load(fileId: fileId, library: library)
        if let visual {
            fireSettle(visual)
        }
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

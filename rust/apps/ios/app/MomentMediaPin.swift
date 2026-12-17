// MomentMediaPin.swift：MediaDecode 作用域拆分（会话驻留层）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentMediaDecode.swift 迁出，核心与解码本体留在原文件。
import Foundation
import UIKit

extension MediaDecode {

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
    static let pinLock = NSLock()
    static var pinImages:
        [NSString: UIImage] = [:]
    static var pinCostByKey:
        [NSString: Int] = [:]
    static var pinTotalCost = 0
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
    static func notePinned(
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
    static func pinRemove(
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
                    + "n=\(n) src=media")
            }
        }
    }

}
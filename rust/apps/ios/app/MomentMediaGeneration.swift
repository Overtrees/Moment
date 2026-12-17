// MomentMediaGeneration.swift：MediaDecode 作用域拆分（失效通道与内容世代）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentMediaDecode.swift 迁出，核心与解码本体留在原文件。
import Foundation

extension MediaDecode {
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

    static func generationIsCurrent(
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
            "IMG invalidate fid=\(fid) gen=\(gen) src=media")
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
            + "gen=\(gen) src=media")
        NotificationCenter.default.post(
            name: contentChangedNotification,
            object: nil, userInfo: [:])
    }

}
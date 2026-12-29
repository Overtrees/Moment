// MomentMediaPrefetch.swift：MediaDecode 作用域拆分（预热/预取与回存）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentMediaDecode.swift 迁出，核心与解码本体留在原文件。
import Foundation
import UIKit

extension MediaDecode {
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
        DiagLog.shared.log(.trace,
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
            DiagLog.shared.log(.trace,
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
        DiagLog.shared.log(.trace,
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
            DiagLog.shared.log(.trace,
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
        // SVG 光栅产物 preparing 同账（289）：
        // 与原始/磁盘路同 preparingForDisplay。
        let prepared = ScrollPerfBuckets.measure(
            "imgDiskPrepare") {
            img.images == nil
                ? img.preparingForDisplay() ?? img
                : img
        }
        let cost = Int(prepared.size.width
            * prepared.size.height
            * prepared.scale * prepared.scale * 4)
        let ck = cacheKey(key,
                          maxPixel: maxPixel)
        // 池路由影子（laneCache 单点）：回存入
        // 本 lane 所属池。
        let cache = laneCache(lane: lane)
        cache.setObject(prepared, forKey: ck,
                        cost: cost)
        notePinned(cacheKey: ck, image: prepared,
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
        // 首帧光栅前移同账（289）：磁盘派生路
        // 与原始解码路同 preparingForDisplay，
        // 纹理上传不落上屏帧残差；入判别桶。
        let prepared = ScrollPerfBuckets.measure(
            "imgDiskPrepare") {
            got.image.images == nil
                ? got.image.preparingForDisplay()
                    ?? got.image
                : got.image
        }
        let ms = Int((CFAbsoluteTimeGetCurrent()
            - t0) * 1000)
        let cost = Int(prepared.size.width
            * prepared.size.height
            * prepared.scale * prepared.scale
            * 4)
        let ck = cacheKey(key,
                          maxPixel: maxPixel)
        // 池路由影子（laneCache 单点）：派生图
        // 回填入本 lane 所属池。
        let cache = laneCache(lane: lane)
        cache.setObject(
            prepared,
            forKey: ck,
            cost: cost)
        notePinned(cacheKey: ck, image: prepared,
                   cost: cost)
        DiagLog.shared.log(.trace,
            "IMG disk hit \(key.diagTag) "
            + "ms=\(ms)")
        return (prepared, got.bytes, ms)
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

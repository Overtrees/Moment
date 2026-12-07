// MomentMediaThumbStore.swift：派生图磁盘层（自 MomentMediaDecode.swift 拆分）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentMediaDecode.swift 迁出，解码管线留在原文件。
import Foundation
import UIKit
import ImageIO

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
                DiagLog.shared.log(.trace,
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
            DiagLog.shared.log(.trace,
                "IMG thumb trim n=\(n) "
                + "freed=\(freed)")
        }
    }
}

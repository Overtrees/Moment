// MomentMediaAvatar.swift：MediaDecode 作用域拆分（头像调度）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentMediaDecode.swift 迁出，核心与解码本体留在原文件。
import Foundation
import UIKit
import CryptoKit

extension MediaDecode {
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

    static let avatarCache:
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

}
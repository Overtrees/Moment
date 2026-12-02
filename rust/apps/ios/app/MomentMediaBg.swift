// MomentMediaBg.swift：MediaDecode 作用域拆分（背景派生层）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentMediaDecode.swift 迁出，核心与解码本体留在原文件。
import Foundation
import UIKit
import CoreImage

extension MediaDecode {
    /// 背景视觉派生物（feat_bg_blur_adaptive_
    /// veil）：模糊成图 + 其采样亮度——自适应
    /// 面纱的全部输入。一次派生、按 fid + 半
    /// 径键入 bgCache，合成面零重算（滚动/重
    /// 开/外观切换都不再模糊、不再采样）。
    struct BgVisual {
        let image: UIImage
        let luminance: Double
    }

    final class BgVisualBox: NSObject {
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

    static let bgCache:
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

    final class BgExtendBox: NSObject {
        let strips: BgExtendStrips
        init(_ strips: BgExtendStrips) {
            self.strips = strips
        }
    }

    static let extCache:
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

}
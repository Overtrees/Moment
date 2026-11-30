import UIKit
import AVFoundation

// ── 状态栏像素采样器（impl_statusbar_native_
// adaptation；带区条带 fix_statusbar_band_
// content）────────────────────────────────────
// 像素读实际渲染、只喂判定引擎：图片页经覆盖
// 门读带中心一个点；带下可为滚动媒体内容的面
// （root/editor）读内容图层在带区内的条带平均
// （bandStrip）——带下实景已非页面底色时，数据
// 色不再是实际亮度，答案须由带下内容驱动（用
// 户口径 2026-11-28 18:22；与数据优先定案的边
// 界对账见 fix_statusbar_band_content §一）。
// 本文件是全仓唯一的像素读取面，采样器按介质
// 分工：
//   · 图片：CGImage 1×1 裁剪（同步、低开销）；
//   · 图层/渐变：CALayer.render(in:) 离屏渲染读
//     目标点所在像素；
//   · 带区条带：CALayer.render(in:) 离屏渲染内
//     容图层的带区条带（48×8 平均）；
//   · 视频：AVPlayerItemVideoOutput 取当前帧中
//     心像素。
// 红线：严禁整屏截图——本文件不出现 drawHierarchy
// / snapshotView / UIWindow 引用（verify [53]
// SB-12 锁）；采样对象恒为应用内容图层自身——
// 系统状态栏不在应用图层树内（系统窗口绘制），
// 渲染本树天然不含状态栏字形，无自反馈。采样
// 结果只喂判定引擎，不扩散回数据面。
//
// 结果语义（fix_statusbar_sampling_integrity，
// 对照壳 App 采样翻车案 L1/L2）：采样不许静默
// 失败——imagePoint 回三态结果（实测 / 未覆盖
// / 未就绪 / 失败+原因码），引擎按态消费、Diag
// 读数按态分账；旧「失败一律回 nil、与未覆盖
// 不可区分」的形态退役（SB-18 锁）。

/// 采样失败原因码（引擎 Diag 读数 px=failed:<码>
/// 直用 rawValue，分账「没取到」的具体形态）。
enum StatusBarPixelFailure: String {
    /// 图无 CGImage（SVG 等矢量图 / 未解码出栅格）。
    case noRaster = "noraster"
    /// 显示面尺寸退化（宽或高 < 1 像素）。
    case degenerate = "degenerate"
    /// 1×1 裁剪或回读上下文失败。
    case crop = "crop"
    /// 采样点像素全透明，无色可读。
    case transparent = "transparent"
}

/// 采样结果（引擎消费面）：实测值 / 未覆盖（点
/// 不在图面可见内容上——带下实景非图，数据色
/// 即真值、非失败）/ 未就绪（图或视图未备好，
/// 引擎暂缓判定）/ 失败（带原因码，引擎兜底且
/// 读数写明）。
enum StatusBarPixelOutcome {
    case measured(UIColor)
    case notCovered
    case notReady
    case failed(StatusBarPixelFailure)
}

enum StatusBarPixel {

    /// 图片点采样：pointInImageView 为图视图本地
    /// 坐标（点）。图视图帧与图自然尺寸同构（本
    /// 应用图片页口径），按 image.scale 换算到显
    /// 示像素面，再按 imageOrientation 的 EXIF 方
    /// 向映射回原始像素面，cropping 1×1 取色。
    /// 点落在图外回 .notCovered、图无 CGImage 等
    /// 取色失败回 .failed（原因码），不回含糊的
    /// 空值。动图取首帧（UIImage.cgImage 口径），
    /// 带区判定以首帧色调为准。
    static func imagePoint(image: UIImage,
                           pointInImageView: CGPoint)
        -> StatusBarPixelOutcome {
        guard let cg = image.cgImage
        else { return .failed(.noRaster) }
        let dispW = image.size.width * image.scale
        let dispH = image.size.height * image.scale
        guard dispW >= 1, dispH >= 1
        else { return .failed(.degenerate) }
        let dx = pointInImageView.x * image.scale
        let dy = pointInImageView.y * image.scale
        guard dx >= 0, dy >= 0, dx < dispW, dy < dispH
        else { return .notCovered }
        // 显示面归一化坐标 → 原始像素面归一化坐标
        // （EXIF 方向标准映射，两面均为 y 向下）。
        let u = Double(dx / dispW)
        let v = Double(dy / dispH)
        let ru: Double
        let rv: Double
        switch image.imageOrientation {
        case .up:            (ru, rv) = (u, v)
        case .down:          (ru, rv) = (1 - u, 1 - v)
        case .left:          (ru, rv) = (1 - v, u)
        case .right:         (ru, rv) = (v, 1 - u)
        case .upMirrored:    (ru, rv) = (1 - u, v)
        case .downMirrored:  (ru, rv) = (u, 1 - v)
        case .leftMirrored:  (ru, rv) = (v, u)
        case .rightMirrored: (ru, rv) = (1 - v, 1 - u)
        @unknown default:    (ru, rv) = (u, v)
        }
        let rx = min(max(Int(ru * Double(cg.width)), 0),
                     cg.width - 1)
        let ry = min(max(Int(rv * Double(cg.height)), 0),
                     cg.height - 1)
        guard let crop = cg.cropping(
            to: CGRect(x: rx, y: ry, width: 1, height: 1))
        else { return .failed(.crop) }
        return readSinglePixel(cg: crop)
    }

    /// 带区条带采样：layer 在状态栏带区（其本地
    /// 坐标顶部 bandH 高、全宽）内的实际渲染 →
    /// 48×8 位图平均色。透明像素不计覆盖（带下在
    /// 该处非本图层内容）；有效覆盖 < 半幅回
    /// .notCovered、成色回 .measured（覆盖像素的
    /// alpha 加权平均色）、尺寸退化回 .failed
    /// (.degenerate)、上下文失败回 .failed(.crop)。
    static func bandStrip(layer: CALayer, bandH: CGFloat)
        -> StatusBarPixelOutcome {
        // sbSample 桶（fix_home_scroll_perf 量
        // 测）：一次带采样全程（离屏渲染 + 像素
        // 归约）的主线程占用入桶——只量不改，采
        // 样语义与节流口径逐字不动。
        let sampleT0 = CFAbsoluteTimeGetCurrent()
        defer {
            ScrollPerfBuckets.add(
                "sbSample",
                seconds: CFAbsoluteTimeGetCurrent()
                    - sampleT0)
        }
        let w = layer.bounds.width
        guard w >= 1, bandH >= 1
        else { return .failed(.degenerate) }
        let cols = 48
        let rows = 8
        let px = UnsafeMutablePointer<UInt8>
            .allocate(capacity: cols * rows * 4)
        defer { px.deallocate() }
        px.initialize(repeating: 0,
                      count: cols * rows * 4)
        guard let ctx = CGContext(
            data: px, width: cols, height: rows,
            bitsPerComponent: 8, bytesPerRow: cols * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return .failed(.crop) }
        // 图层本地坐标（点、y 向下）→ 位图坐标：先
        // 做与系统画布同式的 y 翻转，再按带区压缩
        // ——带区（y ∈ [0, bandH]、全宽）恰铺满位
        // 图，带外内容被上下文裁掉。平均与行序无
        // 关，只认映射进位图的区域即带区本身。
        ctx.translateBy(x: 0, y: CGFloat(rows))
        ctx.scaleBy(x: CGFloat(cols) / w,
                    y: -CGFloat(rows) / bandH)
        layer.render(in: ctx)
        var alphaSum: CGFloat = 0
        var sr: CGFloat = 0
        var sg: CGFloat = 0
        var sb: CGFloat = 0
        for i in 0 ..< cols * rows {
            let a = CGFloat(px[i * 4 + 3]) / 255
            guard a > 0 else { continue }
            alphaSum += a
            sr += CGFloat(px[i * 4]) / 255
            sg += CGFloat(px[i * 4 + 1]) / 255
            sb += CGFloat(px[i * 4 + 2]) / 255
        }
        guard alphaSum * 2 >= CGFloat(cols * rows)
        else { return .notCovered }
        return .measured(UIColor(
            red: sr / alphaSum, green: sg / alphaSum,
            blue: sb / alphaSum, alpha: 1))
    }

    /// 条带读数（bottomStrip 的回读面）：平均色
    /// （去预乘、alpha 加权）、逐通道极差（均匀
    /// 度指纹：纯色带极差≈0）、有效覆盖比。
    struct StripRead {
        var mean: UIColor
        var spread: Int
        var coverage: Double
    }

    /// 底部条带采样（fix_bg_bottom_band_5 的背
    /// 景自量测面）：layer 本地坐标底部 stripH
    /// 高、全宽的实际渲染 → 48×8 位图读数。与
    /// bandStrip 同一「小位图下采样」口径与同
    /// 一变换骨架（y 翻转 + 带区压缩），仅多一
    /// 步层内预平移：先把采样窗由顶部条带平移
    /// 到底部条带（层坐标 −(H−stripH)），其余
    /// 映射逐式同 bandStrip——平均/极差与行序
    /// 无关、只认映射进位图的区域即底部条带本
    /// 身。透明像素不计覆盖；有效覆盖 < 半幅 /
    /// 尺寸退化 / 上下文失败回 nil（消费方按未
    /// 读到分账、不冒充已覆盖）。
    static func bottomStrip(layer: CALayer,
                            stripH: CGFloat)
        -> StripRead? {
        let w = layer.bounds.width
        let h = layer.bounds.height
        guard w >= 1, h >= 1, stripH >= 1,
              stripH <= h
        else { return nil }
        let cols = 48
        let rows = 8
        let px = UnsafeMutablePointer<UInt8>
            .allocate(capacity: cols * rows * 4)
        defer { px.deallocate() }
        px.initialize(repeating: 0,
                      count: cols * rows * 4)
        guard let ctx = CGContext(
            data: px, width: cols, height: rows,
            bitsPerComponent: 8, bytesPerRow: cols * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return nil }
        ctx.translateBy(x: 0, y: CGFloat(rows))
        ctx.scaleBy(x: CGFloat(cols) / w,
                    y: -CGFloat(rows) / stripH)
        ctx.translateBy(x: 0, y: -(h - stripH))
        layer.render(in: ctx)
        var alphaSum: CGFloat = 0
        var sr: CGFloat = 0
        var sg: CGFloat = 0
        var sb: CGFloat = 0
        var lo: [CGFloat] = [1, 1, 1]
        var hi: [CGFloat] = [0, 0, 0]
        for i in 0 ..< cols * rows {
            let a = CGFloat(px[i * 4 + 3]) / 255
            guard a > 0 else { continue }
            alphaSum += a
            let ch = [CGFloat(px[i * 4]) / 255 / a,
                      CGFloat(px[i * 4 + 1]) / 255 / a,
                      CGFloat(px[i * 4 + 2]) / 255 / a]
            sr += CGFloat(px[i * 4]) / 255
            sg += CGFloat(px[i * 4 + 1]) / 255
            sb += CGFloat(px[i * 4 + 2]) / 255
            for c in 0 ..< 3 {
                lo[c] = min(lo[c], ch[c])
                hi[c] = max(hi[c], ch[c])
            }
        }
        guard alphaSum * 2 >= CGFloat(cols * rows)
        else { return nil }
        let spread = (0 ..< 3).map {
            Int(((hi[$0] - lo[$0]) * 255).rounded())
        }.max() ?? 0
        return StripRead(
            mean: UIColor(red: sr / alphaSum,
                          green: sg / alphaSum,
                          blue: sb / alphaSum, alpha: 1),
            spread: spread,
            coverage: Double(alphaSum)
                / Double(cols * rows))
    }

    /// 纵向亮度剖面（fix_bg_extreme_blur_band
    /// 的交界自然度判读面）：layer 本地坐标
    /// [y0, y0+height] × 全宽的实际渲染 → 逐
    /// pt 行的 alpha 加权平均相对亮度（与
    /// imageLuminance 同一 sRGB 线性化曲线 +
    /// Rec.709 权重）。与 bottomStrip 同一变
    /// 换骨架（y 翻转 + 窗口压缩 + 层内预平
    /// 移），位图 32 列 × round(height) 行
    /// （行数钳 [8, 200]、一行 = 1pt）。行序
    /// 可能与层坐标正反——消费方只判相邻行
    /// 阶跃（正反不变），不认方向。任一行有
    /// 效覆盖 < 半幅回 nil（该行无从判读、
    /// 整面按未读到分账）。
    static func verticalProfile(layer: CALayer,
                                y0: CGFloat,
                                height: CGFloat)
        -> [Double]? {
        let w = layer.bounds.width
        let h = layer.bounds.height
        guard w >= 1, h >= 1, height >= 1,
              y0 >= 0, y0 + height <= h
        else { return nil }
        let cols = 32
        let rows = min(200, max(8,
            Int(height.rounded())))
        let px = UnsafeMutablePointer<UInt8>
            .allocate(capacity: cols * rows * 4)
        defer { px.deallocate() }
        px.initialize(repeating: 0,
                      count: cols * rows * 4)
        guard let ctx = CGContext(
            data: px, width: cols, height: rows,
            bitsPerComponent: 8, bytesPerRow: cols * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return nil }
        ctx.translateBy(x: 0, y: CGFloat(rows))
        ctx.scaleBy(x: CGFloat(cols) / w,
                    y: -CGFloat(rows) / height)
        ctx.translateBy(x: 0, y: -y0)
        layer.render(in: ctx)
        func lin(_ c: Double) -> Double {
            c <= 0.03928 ? c / 12.92
                : pow((c + 0.055) / 1.055, 2.4)
        }
        var profile: [Double] = []
        profile.reserveCapacity(rows)
        for row in 0 ..< rows {
            var alphaSum = 0.0
            var lumSum = 0.0
            for col in 0 ..< cols {
                let i = (row * cols + col) * 4
                let a = Double(px[i + 3]) / 255
                guard a > 0 else { continue }
                let r = Double(px[i]) / 255 / a
                let g = Double(px[i + 1]) / 255 / a
                let b = Double(px[i + 2]) / 255 / a
                alphaSum += a
                lumSum += a * (0.2126 * lin(r)
                    + 0.7152 * lin(g)
                    + 0.0722 * lin(b))
            }
            guard alphaSum * 2 >= Double(cols)
            else { return nil }
            profile.append(lumSum / alphaSum)
        }
        return profile
    }

    /// 整图平均亮度（feat_bg_blur_adaptive_
    /// veil 的背景图采样面）：与 bandStrip 同
    /// 一「小位图下采样平均」口径——整图绘进
    /// 长边 ≤48 的位图、逐像素去预乘后按
    /// StatusBarEngine.luminance 同一 sRGB
    /// 线性化曲线 + Rec.709 权重求相对亮度、
    /// alpha 加权（全透明像素不计）；有效覆
    /// 盖 < 半幅或绘制失败回 nil（消费方自有
    /// 兜底档）。平均与行序无关、不做 y 翻转。
    static func imageLuminance(_ image: UIImage)
        -> Double? {
        guard let cg = image.cgImage,
              cg.width >= 1, cg.height >= 1
        else { return nil }
        let fit = min(48.0 / Double(cg.width),
                      48.0 / Double(cg.height))
        let cols = max(1, Int((Double(cg.width)
            * fit).rounded()))
        let rows = max(1, Int((Double(cg.height)
            * fit).rounded()))
        let px = UnsafeMutablePointer<UInt8>
            .allocate(capacity: cols * rows * 4)
        defer { px.deallocate() }
        px.initialize(repeating: 0,
                      count: cols * rows * 4)
        guard let ctx = CGContext(
            data: px, width: cols, height: rows,
            bitsPerComponent: 8, bytesPerRow: cols * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return nil }
        ctx.draw(cg, in: CGRect(x: 0, y: 0,
                                width: CGFloat(cols),
                                height: CGFloat(rows)))
        func lin(_ c: Double) -> Double {
            c <= 0.03928 ? c / 12.92
                : pow((c + 0.055) / 1.055, 2.4)
        }
        var alphaSum = 0.0
        var lumSum = 0.0
        for i in 0 ..< cols * rows {
            let a = Double(px[i * 4 + 3]) / 255
            guard a > 0 else { continue }
            let r = Double(px[i * 4]) / 255 / a
            let g = Double(px[i * 4 + 1]) / 255 / a
            let b = Double(px[i * 4 + 2]) / 255 / a
            alphaSum += a
            lumSum += a * (0.2126 * lin(r)
                + 0.7152 * lin(g)
                + 0.0722 * lin(b))
        }
        guard alphaSum * 2 >= Double(cols * rows)
        else { return nil }
        return lumSum / alphaSum
    }

    /// 图层点采样：把 layer 在 point（layer 本地
    /// 坐标）处的内容离屏渲染进 1×1 上下文，读该
    /// 点所在像素。只渲染目标 layer 子树，不是整
    /// 屏抓取——状态栏本身不在任何应用 layer 内，
    /// 无自反馈之虞。
    static func layerPoint(layer: CALayer,
                           point: CGPoint) -> UIColor? {
        let px = UnsafeMutablePointer<UInt8>
            .allocate(capacity: 4)
        defer { px.deallocate() }
        px.initialize(repeating: 0, count: 4)
        guard let ctx = CGContext(
            data: px, width: 1, height: 1,
            bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return nil }
        ctx.translateBy(x: -floor(point.x),
                        y: -floor(point.y))
        layer.render(in: ctx)
        return readPremultiplied(px)
    }

    /// 视频帧采样：自 AVPlayerItemVideoOutput 取
    /// time 时刻的当前帧，读帧中心像素。像素缓冲
    /// 口径为 32BGRA（输出属性由消费方按此请求，
    /// 本采样器只读不建）。无新帧/格式不符回 nil。
    static func videoCenter(
        output: AVPlayerItemVideoOutput,
        time: CMTime) -> UIColor? {
        guard let pb = output.copyPixelBuffer(
            forItemTime: time, itemTimeForDisplay: nil)
        else { return nil }
        guard CVPixelBufferGetPixelFormatType(pb)
                == kCVPixelFormatType_32BGRA
        else { return nil }
        CVPixelBufferLockBaseAddress(pb, .readOnly)
        defer {
            CVPixelBufferUnlockBaseAddress(pb, .readOnly)
        }
        guard let base = CVPixelBufferGetBaseAddress(pb)
        else { return nil }
        let w = CVPixelBufferGetWidth(pb)
        let h = CVPixelBufferGetHeight(pb)
        let bpr = CVPixelBufferGetBytesPerRow(pb)
        guard w > 0, h > 0 else { return nil }
        let p = base.advanced(by: (h / 2) * bpr + (w / 2) * 4)
            .assumingMemoryBound(to: UInt8.self)
        return UIColor(red: CGFloat(p[2]) / 255,
                       green: CGFloat(p[1]) / 255,
                       blue: CGFloat(p[0]) / 255,
                       alpha: 1)
    }

    /// 1×1 CGImage 读像素（经 1×1 上下文回读，
    /// 裁剪图本身即 1×1、无重采样）：上下文失败
    /// 与全透明像素分开报码，不合并成含糊空值。
    private static func readSinglePixel(cg: CGImage)
        -> StatusBarPixelOutcome {
        let px = UnsafeMutablePointer<UInt8>
            .allocate(capacity: 4)
        defer { px.deallocate() }
        px.initialize(repeating: 0, count: 4)
        guard let ctx = CGContext(
            data: px, width: 1, height: 1,
            bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return .failed(.crop) }
        ctx.draw(cg, in: CGRect(x: 0, y: 0,
                                 width: 1, height: 1))
        guard let color = readPremultiplied(px)
        else { return .failed(.transparent) }
        return .measured(color)
    }

    /// 预乘 RGBA 字节 → 非预乘 UIColor（a=0 无色
    /// 可读，回 nil）。
    private static func readPremultiplied(
        _ px: UnsafeMutablePointer<UInt8>) -> UIColor? {
        let a = CGFloat(px[3]) / 255
        guard a > 0 else { return nil }
        return UIColor(red: CGFloat(px[0]) / 255 / a,
                       green: CGFloat(px[1]) / 255 / a,
                       blue: CGFloat(px[2]) / 255 / a,
                       alpha: 1)
    }
}

/// 带区条带采样器（持有式，根容器在位期间存
/// 续）：对内容图层的带区条带采样做节流与缓存
/// ——滚动高频重估下 40ms 内同几何复用上次结果
/// （与引擎去抖 48ms 同量级，渲染开销不随滚动
/// 帧率放大）；带高/层宽变化即重采。节流窗是
/// 采样层内部量、非手感参数（手感四值仍单源
/// 于引擎 StatusBarParams）。缓存键含外观
/// （style）：旧形态只以几何为键，外观切换后
/// 40ms 内会把旧外观的采样结果喂给新外观的
/// 评估——外观入键后构造上不可复用（fix_
/// statusbar_appearance_toggle）。
final class StatusBarBandSampler {
    private var cached: StatusBarPixelOutcome?
    private var cachedAt: CFAbsoluteTime = 0
    private var cachedBandH: CGFloat = 0
    private var cachedWidth: CGFloat = 0
    private var cachedStyle: UIUserInterfaceStyle
        = .unspecified
    private let minInterval: TimeInterval = 0.04

    func sample(layer: CALayer, bandH: CGFloat,
                style: UIUserInterfaceStyle)
        -> StatusBarPixelOutcome {
        let width = layer.bounds.width
        let now = CFAbsoluteTimeGetCurrent()
        if let cached,
           cachedBandH == bandH, cachedWidth == width,
           cachedStyle == style,
           now - cachedAt < minInterval {
            return cached
        }
        let out = StatusBarPixel.bandStrip(
            layer: layer, bandH: bandH)
        cached = out
        cachedAt = now
        cachedBandH = bandH
        cachedWidth = width
        cachedStyle = style
        return out
    }
}

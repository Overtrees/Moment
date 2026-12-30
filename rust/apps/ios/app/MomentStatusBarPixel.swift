import UIKit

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
//     容图层的带区条带（48×8 平均）。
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
    /// 带下身份已知（身份门证明带下图层不可能
    /// 把判定推过阈值）：零采样，引擎以数据色
    /// 判定——非兜底、非未覆盖（fix_ios_
    /// scroll_jank_press_state 续修）。
    case knownData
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
        // 渲染认带内剪枝（fix_statusbar_band_
        // prune，256 真机定案）：旧 layer.render
        // 整树离屏——位图虽小，遍历/重采样/背板
        // 成本认全树（编辑页一万五千字单次
        // 57–114ms、每帧采样帧 p95 92–127ms，
        // 不采样会话 p95 20.8）。整替为只走与带
        // 相交的子树、逐层只绘自身面（底色/
        // contents/渐变/形状/文本/边框），带外
        // 子树整枝剪掉，成本认带内层数不认全树。
        ctx.translateBy(x: 0, y: CGFloat(rows))
        ctx.scaleBy(x: CGFloat(cols) / w,
                    y: -CGFloat(rows) / bandH)
        let band = CGRect(
            x: layer.bounds.origin.x,
            y: layer.bounds.origin.y,
            width: w, height: bandH)
        renderBand(ctx: ctx, layer: layer,
                   toRoot: .identity, opacity: 1,
                   band: band)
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

/// 媒体面带区几何（E 线数据优先支登记源共
/// 用）：媒体视图窗坐标帧与带区（窗顶 bandH
/// 高、全宽）的相交覆盖比 + 相交中心在视图
/// 本地坐标的点。只读登记视图自身几何，不
/// 遍历图层树；祖先裁剪/alpha 不复刻（登记
/// 限制，覆盖比为上界、合成只更偏媒体色）。
enum StatusBarMediaGeometry {
    static func bandHit(
        view: UIView, bandH: CGFloat)
        -> (coverage: CGFloat, local: CGPoint)? {
        guard let win = view.window,
              !view.isHidden, view.alpha > 0.02,
              bandH >= 1, win.bounds.width >= 1
        else { return nil }
        let frame = view.convert(view.bounds, to: win)
        let band = CGRect(x: 0, y: 0,
                          width: win.bounds.width,
                          height: bandH)
        let inter = frame.intersection(band)
        guard !inter.isNull,
              inter.width >= 1, inter.height >= 1
        else { return nil }
        let coverage = inter.width * inter.height
            / (band.width * band.height)
        let center = CGPoint(x: inter.midX,
                             y: inter.midY)
        return (min(coverage, 1),
                view.convert(center, from: win))
    }

    /// 图体本地点 → 图面坐标（imagePoint 入
    /// 参口径：image.size 坐标面）：按
    /// contentMode 显示矩形映射（fill/fit 居
    /// 中等比、scaleToFill 直映射、余认居中
    /// 原尺寸）；点落显示矩形外回 nil。
    static func imageCoord(
        local: CGPoint, bounds: CGRect,
        imageSize: CGSize,
        mode: UIView.ContentMode) -> CGPoint? {
        guard bounds.width >= 1, bounds.height >= 1,
              imageSize.width >= 1,
              imageSize.height >= 1 else { return nil }
        let rect: CGRect
        switch mode {
        case .scaleAspectFill, .scaleAspectFit:
            let s = mode == .scaleAspectFill
                ? max(bounds.width / imageSize.width,
                      bounds.height / imageSize.height)
                : min(bounds.width / imageSize.width,
                      bounds.height / imageSize.height)
            let w = imageSize.width * s
            let h = imageSize.height * s
            rect = CGRect(
                x: bounds.midX - w / 2,
                y: bounds.midY - h / 2,
                width: w, height: h)
        case .scaleToFill:
            rect = bounds
        default:
            rect = CGRect(
                x: bounds.midX - imageSize.width / 2,
                y: bounds.midY - imageSize.height / 2,
                width: imageSize.width,
                height: imageSize.height)
        }
        guard rect.contains(local) else { return nil }
        return CGPoint(
            x: (local.x - rect.minX) / rect.width
                * imageSize.width,
            y: (local.y - rect.minY) / rect.height
                * imageSize.height)
    }
}

/// 带区条带采样器（持有式，根容器在位期间存
/// 续）：带下身份门 + 条带采样缓存。
///
/// 身份门（fix_ios_scroll_jank_press_state
/// 续修，用户 2026-12-11「效果不是打折？」）：
/// 旧形态滚动每帧评估、条带 layer.render 全
/// 层树离屏采样以 40ms 缓存仍 25 次/秒（实测
/// 单次均值约 3ms、max 24–27ms 程序化口径、
/// 真手指 max 168ms，audit_dev_dimensions_
/// 20261203）；节流评估至 4 次/秒虽降成本却
/// 使翻转检出最坏延迟 +约 250ms，属打折退
/// 役。根治改判采样必要性本身：评估仍每帧即
/// 时，采样前先走带下图层身份判定——只遍历
/// 与带区相交的子树（不相交子树整枝剪掉），
/// 累计「可能把带明度推过阈值」的图层权重
/// （不透明媒体/视频/未知 contents、跨阈值纯
/// 色/渐变/形状填充、跨阈值位图覆盖；同侧纯
/// 色与文本字形覆盖按界计），权重上界推不
/// 过阈值即证明数据判定 = 带下判定，零采样
/// 回 knownData；媒体/未知入带权重越界当帧
/// 走原条带采样（40ms 缓存不变）。翻转检出
/// 时延恒为原去抖/驻留/淡变，滚动期主线程
/// 采样成本只在媒体真在带下时发生。
///
/// 缓存键含外观（style）：外观切换后 40ms 内
/// 不复用旧外观采样（fix_statusbar_
/// appearance_toggle）。节流窗是采样层内部
/// 量、非手感参数（手感四值单源于引擎）。
final class StatusBarBandSampler {
    private var cached: StatusBarPixelOutcome?
    private var cachedAt: CFAbsoluteTime = 0
    private var cachedBandH: CGFloat = 0
    private var cachedWidth: CGFloat = 0
    private var cachedStyle: UIUserInterfaceStyle
        = .unspecified
    private let minInterval: TimeInterval = 0.04
    /// 身份门判定翻转记账（known↔sample 转换
    /// 记一行，逐帧同判不记——Diag 决策账）。
    private var lastGateKnown: Bool?

    func sample(layer: CALayer, bandH: CGFloat,
                style: UIUserInterfaceStyle,
                dataLuminance: CGFloat? = nil,
                flipThreshold: CGFloat = 0)
        -> StatusBarPixelOutcome {
        if let dataLuminance, flipThreshold > 0 {
            let gate = bandGate(
                layer: layer, bandH: bandH,
                dataLum: dataLuminance,
                threshold: flipThreshold)
            if lastGateKnown != gate.known {
                lastGateKnown = gate.known
                let wText = String(
                    format: "%.3f", gate.weight)
                // 门决策行升 info 导出可见（256
                // 定案时 trace 级真机日志零行、责
                // 任面不可分）：只记 known↔sample
                // 翻转，锁 L1 状态栏判定决策
                // （零采样 vs 采样及主因权重）。
                DiagLog.shared.log(.info,
                    "STATUSBAR band gate="
                    + (gate.known ? "known" : "sample")
                    + " w=\(wText)"
                    + " reason=\(gate.reason)"
                    + " src=statusbar")
            }
            if gate.known { return .knownData }
        }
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

    // ── 带下身份门 ────────────────────────────
    // 权重口径：每个可能跨阈值的图层按其带内
    // 面积比 × alpha × 有效不透明度计权（位图
    // 按跨阈值格覆盖计），权重和 W 为带明度被
    // 未知内容改写的上界份额；带明度必落在
    // [(1−W)·data, (1−W)·data+W]，区间不跨阈
    // 值即已知。重叠图层重复计权只使上界更保
    // 守（更易采样），不产生误判已知。

    private func bandGate(layer: CALayer,
                          bandH: CGFloat,
                          dataLum: CGFloat,
                          threshold: CGFloat)
        -> (known: Bool, weight: CGFloat,
            reason: String) {
        let band = CGRect(x: layer.bounds.origin.x,
                          y: layer.bounds.origin.y,
                          width: layer.bounds.width,
                          height: bandH)
        let bandArea = max(band.width * band.height, 1)
        var weight: CGFloat = 0
        var topW: CGFloat = 0
        var reason = "none"
        // 未知几何（sublayerTransform/三维
        // transform）不再硬否决整门（fix_
        // statusbar_band_prune，256 真机定案：
        // 编辑页滚动 sbSample≈sbEval 全额、单
        // 次 57–114ms——旧 hard 路径任一相交
        // 祖先 sublayerTransform 非恒等或任一
        // 子层三维 transform（哪怕子层不在带
        // 内）即恒采样，known 在玻璃页眉/宿主
        // 层树下不可达）。未知几何改按其带内
        // 覆盖面积上界计权：覆盖推不过阈值即
        // 已知，推得过才采样——与媒体/未知
        // contents 同一权重口径，无第二机制。
        func addW(_ w: CGFloat, _ why: String) {
            guard w > 0 else { return }
            weight += w
            if w > topW { topW = w; reason = why }
        }
        func crossing(_ lum: CGFloat) -> Bool {
            (lum > threshold) != (dataLum > threshold)
        }
        func visit(_ l: CALayer,
                   _ toRoot: CGAffineTransform,
                   _ effOpacity: CGFloat) {
            let opacity = effOpacity * CGFloat(l.opacity)
            if l.isHidden || opacity < 0.02 { return }
            let frame = l.bounds.applying(toRoot)
            var reach = frame
            if l.shadowOpacity > 0.01 {
                let m = min(l.shadowRadius
                    + abs(l.shadowOffset.width)
                    + abs(l.shadowOffset.height), 40)
                reach = frame.insetBy(dx: -m, dy: -m)
            }
            if !CATransform3DIsIdentity(
                l.sublayerTransform) {
                // 子层可被投影出本层帧：到达面扩
                // 一倍认，带外整枝剪枝不漏投影入
                // 带的子层（权重在下按带内面积计）。
                reach = reach.insetBy(
                    dx: -frame.width / 2,
                    dy: -frame.height / 2)
            }
            guard reach.intersects(band) else { return }
            let inter = frame.intersection(band)
            let areaFrac = inter.isNull ? 0
                : inter.width * inter.height / bandArea
            if areaFrac > 0 {
                let cls = NSStringFromClass(type(of: l))
                if cls.contains("PlayerLayer") {
                    addW(areaFrac * opacity, "video")
                }
                if let bg = l.backgroundColor,
                   bg.alpha > 0.03,
                   let lum = Self.cgLuminance(bg),
                   crossing(lum) {
                    addW(areaFrac * bg.alpha * opacity,
                         "solid")
                }
                if let grad = l as? CAGradientLayer {
                    let stops = (grad.colors as? [CGColor])
                        ?? []
                    if stops.isEmpty
                        || stops.contains(where: {
                            Self.cgLuminance($0)
                                .map(crossing) ?? true
                        }) {
                        addW(areaFrac * opacity,
                             "gradient")
                    }
                }
                if let shape = l as? CAShapeLayer,
                   let fill = shape.fillColor,
                   fill.alpha > 0.03,
                   let lum = Self.cgLuminance(fill),
                   crossing(lum) {
                    addW(areaFrac * fill.alpha * opacity,
                         "shape")
                }
                if let contents = l.contents {
                    if CFGetTypeID(contents as CFTypeRef)
                        == CGImage.typeID {
                        let cg = contents as! CGImage
                        let opaque: Bool
                        switch cg.alphaInfo {
                        case .none, .noneSkipFirst,
                             .noneSkipLast:
                            opaque = true
                        default:
                            opaque = false
                        }
                        if opaque {
                            // 媒体面：带内局部色与整图
                            // 平均可异侧，不做平均豁免。
                            addW(areaFrac * opacity,
                                 "media")
                        } else if areaFrac > 0.02 {
                            // 绘制位图（文本/矢量栅格）：
                            // 按跨阈值格覆盖计权，字形
                            // 覆盖小恒推不过阈值。
                            // 带内切片行段（层帧内相对
                            // 位置）：只计切片实际覆盖，
                            // 长文本块不因整块字形误触。
                            let y0 = frame.height > 0
                                ? (inter.minY - frame.minY)
                                    / frame.height : 0
                            let y1 = frame.height > 0
                                ? (inter.maxY - frame.minY)
                                    / frame.height : 1
                            let cw = Self.bitmapCrossing(
                                cg, threshold: threshold,
                                dataLum: dataLum,
                                sliceY0: y0, sliceY1: y1)
                            addW(areaFrac * opacity * cw,
                                "bitmap")
                        }
                    } else {
                        addW(areaFrac * opacity,
                             "contents")
                    }
                }
            }
            guard let subs = l.sublayers,
                  !subs.isEmpty else { return }
            if !CATransform3DIsIdentity(
                l.sublayerTransform) {
                // 子层几何被 sublayerTransform 重
                // 排：未知覆盖上界认到达面带内面
                // 积，子层仍按恒等近似遍历计权
                // （重复计权只更保守）。
                let ri = reach.intersection(band)
                if !ri.isNull {
                    addW(ri.width * ri.height
                         / bandArea * opacity,
                         "sublayerTransform")
                }
            }
            for sub in subs {
                guard let m = Self.affine(
                    of: sub.transform) else {
                    // 三维子层：仿射近似帧扩一倍认
                    // 覆盖上界；近似帧不达带即整枝
                    // 无关（旧口径不在带内也硬否决
                    // 整门，恒采样根源之一）。
                    let approx = Self.approxFrame(
                        of: sub, toRoot: toRoot)
                    let reach3d = approx.insetBy(
                        dx: -approx.width / 2,
                        dy: -approx.height / 2)
                    let inter3d = reach3d
                        .intersection(band)
                    if !inter3d.isNull {
                        addW(inter3d.width
                             * inter3d.height
                             / bandArea * opacity
                             * CGFloat(sub.opacity),
                             "transform3d")
                    }
                    continue
                }
                let anchor = CGPoint(
                    x: sub.bounds.origin.x
                        + sub.anchorPoint.x
                            * sub.bounds.width,
                    y: sub.bounds.origin.y
                        + sub.anchorPoint.y
                            * sub.bounds.height)
                let local = CGAffineTransform(
                    translationX: -anchor.x,
                    y: -anchor.y)
                    .concatenating(m)
                    .concatenating(CGAffineTransform(
                        translationX: sub.position.x,
                        y: sub.position.y))
                visit(sub, local.concatenating(toRoot),
                      opacity)
            }
        }
        visit(layer, .identity, 1)
        let w = min(weight, 1)
        if abs(dataLum - threshold) < 0.03 {
            return (false, w, "nearThreshold")
        }
        let lo = (1 - w) * dataLum
        let hi = lo + w
        let known = dataLum > threshold
            ? lo > threshold : hi <= threshold
        return (known, w, reason)
    }

    /// 三维子层仿射近似帧（身份门覆盖上界
    /// 面）：transform 仿射分量 + position/
    /// anchor 同 visit 几何口径，透视差由调
    /// 用方扩面容纳。
    private static func approxFrame(
        of sub: CALayer,
        toRoot: CGAffineTransform) -> CGRect {
        let t = sub.transform
        let m = CGAffineTransform(
            a: t.m11, b: t.m12, c: t.m21,
            d: t.m22, tx: t.m41, ty: t.m42)
        let anchor = CGPoint(
            x: sub.bounds.origin.x
                + sub.anchorPoint.x
                    * sub.bounds.width,
            y: sub.bounds.origin.y
                + sub.anchorPoint.y
                    * sub.bounds.height)
        let local = CGAffineTransform(
            translationX: -anchor.x, y: -anchor.y)
            .concatenating(m)
            .concatenating(CGAffineTransform(
                translationX: sub.position.x,
                y: sub.position.y))
        return sub.bounds.applying(
            local.concatenating(toRoot))
    }

    /// CATransform3D 的仿射面；含透视/三维分量
    /// 回 nil（身份门按未知覆盖权重计，见
    /// bandGate transform3d 权重）。
    private static func affine(of t: CATransform3D)
        -> CGAffineTransform? {
        let eps: CGFloat = 0.0001
        guard abs(t.m13) < eps, abs(t.m14) < eps,
              abs(t.m23) < eps, abs(t.m24) < eps,
              abs(t.m31) < eps, abs(t.m32) < eps,
              abs(t.m34) < eps,
              abs(t.m33 - 1) < eps,
              abs(t.m44 - 1) < eps
        else { return nil }
        return CGAffineTransform(
            a: t.m11, b: t.m12, c: t.m21, d: t.m22,
            tx: t.m41, ty: t.m42)
    }

    /// CGColor 相对明度（与引擎同一 sRGB 线性
    /// 化曲线；非 RGB/灰度色回 nil 按未知计）。
    private static func cgLuminance(_ c: CGColor)
        -> CGFloat? {
        func lin(_ v: CGFloat) -> CGFloat {
            v <= 0.03928 ? v / 12.92
                : pow((v + 0.055) / 1.055, 2.4)
        }
        let comps = c.components ?? []
        switch c.colorSpace?.model {
        case .rgb where comps.count >= 3:
            return 0.2126 * lin(comps[0])
                + 0.7152 * lin(comps[1])
                + 0.0722 * lin(comps[2])
        case .monochrome where comps.count >= 1:
            return lin(comps[0])
        default:
            return nil
        }
    }

    /// 绘制位图跨阈值覆盖：下采样 8×8 格，只
    /// 计带内切片行段，逐格 alpha 加权明度判
    /// 侧，跨侧格 alpha 份额和即权重因子
    /// （0–1）。回读失败回 1 保守。
    private static func bitmapCrossing(
        _ cg: CGImage, threshold: CGFloat,
        dataLum: CGFloat, sliceY0: CGFloat,
        sliceY1: CGFloat) -> CGFloat {
        let cols = 8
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
        else { return 1 }
        ctx.draw(cg, in: CGRect(x: 0, y: 0,
                                width: CGFloat(cols),
                                height: CGFloat(rows)))
        func lin(_ v: CGFloat) -> CGFloat {
            v <= 0.03928 ? v / 12.92
                : pow((v + 0.055) / 1.055, 2.4)
        }
        // 切片行段（上下各扩一行容 contents
        // Gravity 映射近似）：只计带内实际行。
        // 行序正反不认（同 bandStrip 口径）：切片
        // 行段与镜像行段取并集，保守不漏。
        let s0 = max(0, Int(sliceY0 * CGFloat(rows)) - 1)
        let s1 = min(rows - 1,
                     Int(sliceY1 * CGFloat(rows)) + 1)
        let r0 = min(s0, rows - 1 - s1)
        let r1 = max(s1, rows - 1 - s0)
        guard r1 >= r0 else { return 1 }
        var cross: CGFloat = 0
        for row in r0 ... r1 {
        for col in 0 ..< cols {
            let i = row * cols + col
            let a = CGFloat(px[i * 4 + 3]) / 255
            guard a > 0 else { continue }
            let lum = 0.2126
                * lin(CGFloat(px[i * 4]) / 255 / a)
                + 0.7152
                * lin(CGFloat(px[i * 4 + 1]) / 255 / a)
                + 0.0722
                * lin(CGFloat(px[i * 4 + 2]) / 255 / a)
            if (lum > threshold) != (dataLum > threshold) {
                cross += a
            }
        }
        }
        return cross
            / CGFloat(cols * (r1 - r0 + 1))
    }
}

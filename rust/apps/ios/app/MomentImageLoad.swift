import Foundation

// ── 图片加载身份键控（fix_image_card_load）──
//
// 根因（diag_image_card_load.md）：ImageLoader 旧
// 实现以 started 布尔一次性闩锁 + 仅 onAppear 调
// 用一次——图片块/图文卡的选图流是「先出空块、
// 后经 replaceImage 原位塞 fileId」，块视图在
// fileId 为 nil 时已把闩锁打死，选图成功后
// loader 永不重跑、图片会话内永不显示。本文件
// 是键控决策的纯核心（Foundation-only、宿主单
// 测可直跑，沿 MomentUndo 先例）：loader 每
// 次被调用都把当前源键呈给
// gate，gate 只回答「跳过 / 首载 / 重载」；实际
// 加载、发布与 Diag 归 MomentApp 的 ImageLoader
// 单点，视图侧以 onChange 钩子在键变时再呈。

/// 图片源键：fileId 与 url 两路原值（loader 内
/// 部沿既有次序选路，键只记原值供比对）。
struct ImageSourceKey: Equatable {
    var fileId: String?
    var urlString: String?

    /// 有可加载的源（两路皆 nil = 占位态）。
    var hasSource: Bool {
        fileId != nil || urlString != nil
    }

    /// Diag 描述：fid 优先、其次 url host、无源
    /// 记 none（有界标识，不拼用户正文）。
    var diagTag: String {
        if let fileId { return "fid=\(fileId)" }
        if let urlString,
           let host = URL(string: urlString)?.host {
            return "url=\(host)"
        }
        return "none"
    }
}

/// 一次呈键的裁定。
enum ImageLoadDecision: Equatable {
    /// 键未变：不重载（onAppear 重入/滚动复现
    /// 走此路，零副作用）。
    case skip
    /// 本 loader 首次呈键：照常加载。
    case start
    /// 键已变：复位失败态后重载，并记 IMG
    /// reload 行。已发布图的去留在执行侧
    /// （fix_card_edit_image_transitions 起
    /// 保留旧图至新图就绪、不断画）。
    case reload
}

/// 动图帧时长裁定（AUD-D-07 随解码管线批收
/// 口）：解码侧把帧属性里各格式（GIF/APNG/
/// WebP）字典的 unclamped/clamped 候选原值按
/// 优先级呈来，本处只裁定——首个正值胜出、
/// 下限 0.02（防零时长爆速，沿旧 GIF 口径）、
/// 全无正值回缺省 0.1。纯数值面、宿主可测。
enum MediaFrameTiming {
    static let defaultDelay: Double = 0.1
    static let minDelay: Double = 0.02

    static func resolve(candidates: [Double?])
        -> Double {
        for c in candidates {
            if let c, c > 0 { return max(c, minDelay) }
        }
        return defaultDelay
    }
}

/// 解码护栏口径（AUD-E-04/D-06）：块内呈现面
/// 的降采样长边上限（像素）。取值覆盖全幅呈
/// 现的最高实际需求（编辑栏整宽 @3x ≈ 1290、
/// iPad 分栏约 1600）仍留余量；图片页（缩放
/// 查看）不走此上限、恒全尺寸（调用方不传
/// 即 nil）。纯值面、宿主可测。
enum MediaDecodePolicy {
    static let blockMaxPixel: Double = 2048
    /// 背景图呈现面降采样长边上限（feat_bg_image_
    /// option 方案 A 立 2800、fix_bg_bottom_
    /// band_5 改判 4096）：纵向拉伸填充（BgFill-
    /// Policy）下纵向采样密度 = 解码高 / 目标渲染
    /// 高——上限须使横向源图（宽高比 3:4）解码高
    /// 覆盖现行最大渲染高（@3x ≈ 2868px）：2868 /
    /// 0.75 ≈ 3824，取 4096；更扁的源（16:9）由
    /// 原生分辨率封顶、密度为物理上限（账见
    /// fix_bg_bottom_band_5 报告）。与块面 2048
    /// 分桶、缓存不串味（键含 maxPixel 桶，
    /// MediaDecode 面同源派生）。
    static let backgroundMaxPixel: Double = 4096
}

/// 背景图可读性派生口径（feat_bg_blur_
/// adaptive_veil）：模糊半径 + 亮度→面纱
/// alpha 的分段线性映射，两件都在此单点。
/// 模糊半径以「参考长边 2800 的解码图」为
/// 锚：有效半径 = blurRadius × 解码长边 /
/// blurReferenceLongSide（fix_bg_bottom_
/// band_5 随解码上限 4096 改判——半径若恒
/// 以解码像素计，上限提高会让渲染柔化等比
/// 变弱；锚定后渲染柔化与解码桶无关、与
/// 0.9.85 装机定档逐值等价）；40 的量级 =
/// 细节不可辨而色块构图仍在（装机目检可调
/// 点、只许在此改）。映射按外观分两账，锚点表即定档：
/// 浅色账面纱色为根背景 #DAE3F0（相对亮度
/// ≈0.76、与 StatusBarEngine.luminance 同
/// 口径），复合亮度 L'≈α·0.76+(1−α)·L 随
/// 图亮度 L 升而锚点 alpha 降，L' 恒落
/// [0.48, 0.97]（深色正文可读带、下限对
/// 齐状态栏引擎 0.45 翻转阈值留边距）；
/// 深色账面纱色为黑（L=0），L'=(1−α)·L
/// 恒落 [0, 0.38]（白色正文可读带）。两
/// 账各自单调、输出恒在表值域内；纯函数、
/// 宿主表驱动可测。
enum BgVeilPolicy {
    static let blurRadius: Double = 40
    /// 模糊半径的参考解码长边（px）：有效半
    /// 径按解码图长边与此值之比缩放（见上注）。
    static let blurReferenceLongSide: Double = 2800
    static let knots: [Double] =
        [0, 0.1, 0.2, 0.35, 0.55, 0.75, 1]
    static let lightAlphas: [Double] =
        [0.65, 0.58, 0.50, 0.40, 0.28, 0.18, 0.15]
    static let darkAlphas: [Double] =
        [0.12, 0.15, 0.22, 0.32, 0.45, 0.55, 0.62]

    /// 亮度（相对亮度 0…1、采样口径见
    /// StatusBarPixel.imageLuminance）→ 面
    /// 纱 alpha：锚点间线性插值、域外钳到
    /// 端点值。
    static func veilAlpha(luminance: Double,
                          dark: Bool) -> Double {
        let table = dark ? darkAlphas : lightAlphas
        let l = min(max(luminance, 0), 1)
        if l <= knots[0] { return table[0] }
        for i in 1 ..< knots.count {
            if l <= knots[i] {
                let t = (l - knots[i - 1])
                    / (knots[i] - knots[i - 1])
                return table[i - 1]
                    + (table[i] - table[i - 1]) * t
            }
        }
        return table[table.count - 1]
    }
}

/// 背景图填充口径（fix_bg_bottom_band_5，
/// 用户 2026-11-30 17:45 定）：背景图渲染帧
/// 恒 = 宿主层 bounds（构造钉死）；填充只分
/// 两态——图按幅宽铺满时渲染高已达帧高者走
/// 等比填充（fill：等比缩放 + 对称裁切，与
/// 旧 aspect-fill 逐值不变、够高图零改动）；
/// 渲染高不足帧高者只纵向拉伸补足（stretch：
/// 横向恰为等宽映射、构图与采样列逐列不变，
/// 只高度维拉伸 verticalFactor 倍）——等比
/// 放大裁切（center-zoom）经用户明示否掉、
/// 不作任何回退。verticalFactor 即纵向采样
/// 密度的倒数（密度 = 1/factor，源图物理上
/// 限见报告密度账）；factor 超 extreme-
/// Factor 记为极端短缺（拉伸变形/密度损失
/// 必然显著）：处置不静默——层落定记
/// BGFILL extreme 行、报告量化报用户裁，
/// 代码不擅自改走等比放大、也不留带区。
enum BgFillPolicy {
    enum Mode: Equatable {
        case fill
        case stretch
    }

    struct Decision: Equatable {
        let mode: Mode
        /// 纵向拉伸倍率（fill 恒 1）。
        let verticalFactor: Double
        var isExtreme: Bool {
            mode == .stretch
                && verticalFactor > extremeFactor
        }
    }

    /// 极端短缺阈值：纵向密度跌破 0.4 的分界。
    static let extremeFactor: Double = 2.5

    /// 填充判定（纯函数）：任一尺寸非正回
    /// fill/1（无图可拉、由调用方占位）。
    static func resolve(imageSize: CGSize,
                        frameSize: CGSize) -> Decision {
        guard imageSize.width > 0,
              imageSize.height > 0,
              frameSize.width > 0,
              frameSize.height > 0
        else {
            return Decision(mode: .fill,
                            verticalFactor: 1)
        }
        let renderedHeight = frameSize.width
            * imageSize.height / imageSize.width
        if renderedHeight >= frameSize.height {
            return Decision(mode: .fill,
                            verticalFactor: 1)
        }
        return Decision(
            mode: .stretch,
            verticalFactor: frameSize.height
                / renderedHeight)
    }
}

/// 键控闸门（值类型、纯函数面）：当前键单点
/// 持有，比对与推进同在此，杜绝消费方各自缓存
/// 「已加载」布尔再分叉（旧 started 即此病）。
struct ImageLoadGate {
    private var current: ImageSourceKey?

    /// 当前键（loader 发布时据此做代际守卫：
    /// 旧键的在途加载回主线程时若键已变，弃其
    /// 结果、防换图后旧图回闪/覆新）。
    var currentKey: ImageSourceKey? { current }

    mutating func offer(fileId: String?,
                        urlString: String?)
        -> ImageLoadDecision {
        let key = ImageSourceKey(fileId: fileId,
                                 urlString: urlString)
        guard let cur = current else {
            current = key
            return .start
        }
        if cur == key { return .skip }
        current = key
        return .reload
    }

    /// 失败重试复位（audit_perf_data_20261130
    /// D-8）：同键恒 .skip 的另一面是失败永不
    /// 复位——loader 存活期内一次失败即终局，
    /// 朴素重调 load 只会被 .skip 挡回。显式重
    /// 试（失败面点按）经本复位清当前键，下次
    /// offer 回 .start 全程重走；键本身不变、
    /// 不绕代际守卫（loader 侧 serial 推进在
    /// load 本体）。自动重试不在此列（滚动重
    /// 入放大面，视频 D-3 已定案否决）。
    mutating func resetForRetry() {
        current = nil
    }
}

/// 卡封面 URL 构成口径（fix_qq_music_cover_blur）：
/// QQ 音乐封面升分辨率——以 Web proxy_img 的 QQ
/// 分支为参照真值（blocks.rs：原版正则
/// /T002R\d+x\d+/ → T002R300x300 的逐位扫描等价
/// 实现），原生读侧旧形态只有 mzstatic 归一、独
/// 缺此分支：Worker /meta 给 QQ 的 cover 恒为
/// T002R300x300（2026-11-30 活探实证），卡面封
/// 面盒 2.4:1 整宽 @3x 需求约 1080px 宽，300px
/// 源直用即约 3.6 倍放大而糊（用户真机实报、
/// Web 同链高清正常）。本函数与 Web 逐位同构：
/// 主机+路径+标记全对齐才改写，尺寸段按
/// \d+x\d+ 逐位扫描（尺寸后紧跟专辑 ID、字母
/// 数字同形——按「首个非字母数字处截断」会吞
/// ID 拼出 404，Web 注释同戒），不匹配原样返
/// 回、非此形态的 URL 逐字节不变。高清变体由
/// gtimg photo_new 按 URL 尺寸段即时缩放生成
/// （300/500/800/1200 活探全 200 且像素属实），
/// 无「有小图无大图」形态，故不另设加载回退
/// （与 Web 同构造）。纯值面、宿主可测。
enum CardCoverURL {
    static func upgradeQQ(_ url: String) -> String {
        guard url.contains(
            "y.gtimg.cn/music/photo_new/T002R")
        else { return url }
        guard let mark = url.range(of: "T002R")
        else { return url }
        var i = mark.upperBound
        let d1 = i
        while i < url.endIndex,
              url[i].isASCII && url[i].isNumber {
            i = url.index(after: i)
        }
        guard i > d1, i < url.endIndex,
              url[i] == "x" else { return url }
        var j = url.index(after: i)
        let d2 = j
        while j < url.endIndex,
              url[j].isASCII && url[j].isNumber {
            j = url.index(after: j)
        }
        guard j > d2 else { return url }
        return String(url[..<mark.lowerBound])
            + "T002R800x800" + String(url[j...])
    }
}

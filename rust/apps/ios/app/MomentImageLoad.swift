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
    /// option 方案 A）：全屏背景所需 ≈ 屏幕像素长
    /// 边（iPhone 竖屏 @3x 高 ≈ 2796），封顶 2800；
    /// 与块面 2048 分桶、缓存不串味（键含 maxPixel
    /// 桶，MediaDecode 面同源派生）。
    static let backgroundMaxPixel: Double = 2800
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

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
    /// 首页封面专用桶（fix_cover_bucket）：与块
    /// 图同桶 2048——用户 2026-11-30 裁定清晰度
    /// 口径零变化、只修驻留面；原按槽位定桶的
    /// 1664 小桶方案（9:16 截图类竖图放大率
    /// 1.15–1.30）已弃，定案账与沿革见 docs/
    /// reports/fix_cover_bucket.md §0。封面解
    /// 码走独立池（MediaDecode.coverCache），
    /// 与块图 96MB 池隔离，编辑浏览永不逐出
    /// 封面解码。
    static let coverMaxPixel: Double = 2048
    /// 会话驻留层成本上限（字节，fix_img_
    /// skeleton_audit）：打开中备忘的块图工作
    /// 集驻留保证的封顶——定容依据 = 真机图篇
    /// 分布（m-f62fe13d-911 / m-65b54256-95c
    /// 两篇 12–16 fid、2048 桶单图成本 ≤12.6MB，
    /// 整集 ≤ 约 200MB），取 256MB 覆盖分布 +
    /// 余量；超限 fid 不驻留、走既有层（IMG
    /// pin cap 记账）。驻留是会话级强持（关篇
    /// 即释、内存警告即落），与共享解码缓存
    /// 96MB 成本上限分账：后者管跨篇漫游驻留、
    /// 前者管在席篇的整集保证，两者同为内存
    /// 层、探针同点咨询（见 MediaDecode 驻留
    /// 层注）。
    static let pinCostLimit: Double =
        256 * 1024 * 1024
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
    /// 头像呈现面降采样长边上限（feat_media_
    /// scheduling）：头像呈现恒 ≤72pt 圆（首页
    /// 页眉/标题坞两面，@3x = 216px），600 桶留
    /// 约 2.8 倍余量、视觉逐值无差；旧形态头像
    /// 走 data URL 全尺寸直解（选图转码不缩放、
    /// 数据可达 12MP 级）且每 holder 各解一份、
    /// 无共享缓存——调度收口后经 MediaDecode.
    /// avatarImage 单点（本桶解码 + 头像池强
    /// 持），见 MomentMediaDecode 调度契约 ②③。
    static let avatarMaxPixel: Double = 600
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

/// 背景图填充口径（fix_bg_bottom_band_5 立两
/// 态、fix_bg_extreme_blur_band 扩三态，用户
/// 2026-11-30 17:45 填充规格 + 18:04 极端档
/// (c) 案裁定 + 18:06 质感硬要求）：背景图渲
/// 染帧恒 = 宿主层 bounds（构造钉死）；填充
/// 分三态——图按幅宽铺满时渲染高已达帧高者
/// 走等比填充（fill：等比缩放 + 对称裁切，
/// 与旧 aspect-fill 逐值不变、够高图零改
/// 动）；渲染高不足但纵向拉伸倍率未超极端
/// 阈值者只纵向拉伸补足（stretch：横向恰为
/// 等宽映射、构图与采样列逐列不变，只高度
/// 维拉伸 verticalFactor 倍）；倍率超阈值
/// 者改模糊延展带（extend：本体等比居中、几
/// 何不变形，缺口由图缘内容拉伸 + 追加模糊
/// 派生延展、交界以羽化渐变掩码交叉淡化，
/// 见 BgExtendPolicy）——等比放大裁切
/// （center-zoom）经用户明示否掉、不作任何
/// 回退；系统底色在任何状态下不许露。verti-
/// calFactor 即纵向采样密度的倒数（密度 =
/// 1/factor，源图物理上限见 fix_bg_bottom_
/// band_5 报告密度账）；极端档每次落定记
/// BGFILL mode=extend extreme=1（处置不静
/// 默），交界自然度由 BGSEAM 渲染剖面判读
/// （阈值 BgExtendPolicy.maxRowStep）。
enum BgFillPolicy {
    enum Mode: Equatable {
        case fill
        case stretch
        case extend
    }

    struct Decision: Equatable {
        let mode: Mode
        /// 纵向拉伸倍率（fill 恒 1；extend 为
        /// 本体若直拉所需的名义倍率、只记账
        /// 不执行）。
        let verticalFactor: Double
        /// 极端短缺 = extend 态本身（构造同
        /// 义：倍率超阈值才入 extend）。
        var isExtreme: Bool { mode == .extend }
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
        let factor = frameSize.height / renderedHeight
        if factor > extremeFactor {
            return Decision(mode: .extend,
                            verticalFactor: factor)
        }
        return Decision(mode: .stretch,
                        verticalFactor: factor)
    }
}

/// 延展带质感口径（fix_bg_extreme_blur_band，
/// 用户 2026-11-30 18:06 硬要求：不要生硬、
/// 要自然伸展、避免突兀）：全部参数只此一
/// 处可调（装机目检后微调只动本点）——取材
/// 条带宽、追加模糊比、交界羽化宽、剖面阶
/// 跃阈值。延展派生与全图模糊同源（同一高
/// 斯单点、同一参考长边锚定）：条带取自已
/// 模糊的视觉派生物再追加 extraBlurRatio
/// 倍有效半径——模糊档差只出现在羽化交界
/// 区内、被交叉淡化摊平，不成突变断层；条
/// 带纵向拉伸本身再叠一层方向性柔化（拉伸
/// 倍率 = 带高 / 条带渲染高、恒 ≥ 数倍）。
enum BgExtendPolicy {
    /// 取材条带高占图高比例（图缘内容带）。
    static let stripFraction: Double = 0.125
    /// 交界羽化宽（pt）：延展层与本体在此宽
    /// 内以线性 alpha 渐变交叉淡化。
    static let featherPt: Double = 36
    /// 条带追加模糊半径 = 全图有效半径 × 此
    /// 比（同锚同源、非第二套模糊语言）。
    static let extraBlurRatio: Double = 0.5
    /// 交界剖面阶跃阈值：渲染结果沿纵向跨交
    /// 界逐 pt 行的平均亮度相邻阶跃上限
    /// （0…1 相对亮度 / pt）——BGSEAM 判读
    /// 与宿主表驱动同读此值。
    static let maxRowStep: Double = 0.03

    /// 复合剖面单步上界（纯函数、宿主可测）：
    /// 线性羽化下交界两侧场的最大亮度差
    /// seamDelta 被摊到 featherPt 个 pt 行，
    /// 单步阶跃 ≤ seamDelta / featherPt——
    /// 羽化宽与阈值的构造关系锁在此。
    static func compositeStepBound(
        seamDelta: Double) -> Double {
        seamDelta / featherPt
    }
}

/// 延展态几何（纯函数、宿主可测）：本体按
/// 幅宽等比（宽 = 帧宽、高 = 等比高、本体
/// 宽高比与源图恒等 = 几何不变形）、纵向
/// 居中（与 fill 态对称裁切的中心口径同
/// 源）；上/下延展带自帧缘起、向本体侧多
/// 探 feather 与本体带状重叠（羽化交叉淡
/// 化区），本体与两带并集恒 = 全帧（覆盖
/// 构造保证、系统底色无处可露）。任一尺
/// 寸非正回 body = 全帧、两带零高（调用
/// 方按无延展处理）。
enum BgExtendGeometry {
    struct Result: Equatable {
        let bodyRect: CGRect
        let topBandRect: CGRect
        let bottomBandRect: CGRect
    }

    static func resolve(imageSize: CGSize,
                        frameSize: CGSize,
                        feather: CGFloat) -> Result {
        guard imageSize.width > 0,
              imageSize.height > 0,
              frameSize.width > 0,
              frameSize.height > 0
        else {
            let full = CGRect(origin: .zero,
                              size: frameSize)
            return Result(bodyRect: full,
                          topBandRect: .zero,
                          bottomBandRect: .zero)
        }
        let bodyH = frameSize.width
            * imageSize.height / imageSize.width
        let bodyY = (frameSize.height - bodyH) / 2
        let body = CGRect(x: 0, y: bodyY,
                          width: frameSize.width,
                          height: bodyH)
        let fTop = min(feather, bodyH)
        let top = CGRect(
            x: 0, y: 0, width: frameSize.width,
            height: bodyY + fTop)
        let botY = bodyY + bodyH - fTop
        let bottom = CGRect(
            x: 0, y: botY, width: frameSize.width,
            height: frameSize.height - botY)
        return Result(bodyRect: body,
                      topBandRect: top,
                      bottomBandRect: bottom)
    }
}

/// 键控闸门（值类型、纯函数面）：当前键单点
/// 持有，比对与推进同在此，杜绝消费方各自缓存
/// 「已加载」布尔再分叉（旧 started 即此病）。
struct ImageLoadGate {
    private var current: ImageSourceKey?
    /// 内容变更武装（feat_media_scheduling_
    /// 4dim）：同键字节已变（失效通道广播到
    /// 本 loader）时，下一次同键呈报不再
    /// .skip、改判 .reload 一次——键控闸门本
    /// 只认键身份，内容世代由本武装位补齐：
    /// 呈现面只消费带世代的真值（同 fid 换字
    /// 节后已挂载面靠重进收敛的旧形态在此收
    /// 口）。武装只对已呈键有意义、无键恒空转。
    private var armedReload = false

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
        if cur == key {
            if armedReload {
                armedReload = false
                return .reload
            }
            return .skip
        }
        armedReload = false
        current = key
        return .reload
    }

    /// 内容变更武装单点（MediaDecode 失效广
    /// 播的 loader 侧落点）：已呈键在位才武
    /// 装；下一次同键 offer 判 .reload（执行
    /// 侧保留旧图至新图就绪的换图语义不变）。
    mutating func forceReload() {
        if current != nil { armedReload = true }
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

    /// mzstatic 封面归一（fix_music_cover_strip，
    /// Web proxy_img mzstatic 分支同口径）：Worker
    /// /meta 给 Apple Music 的 cover 是
    /// 1200x630wp-60.jpg——方形封面垫进 1200×630
    /// 近白画布、艺术图只占中心（Web blocks.rs
    /// 实测账），满幅裁切也救不回两侧留白。旧
    /// 原生读侧正则只认 \d+x\d+bb\.、wp 形不匹
    /// 配而原样直用（Duo/iPad 音乐卡截图实证：
    /// Apple 卡艺术图居中、两侧大面积留白）。
    /// 现与 Web 逐位同构：只换 URL 末段尺寸段
    /// （<digits>x<digits>(wp|bb)[-<digits>].<ext>
    /// → 600x600bb.<ext>；bb 支保留旧原生升尺
    /// 寸行为、wp 支补齐 Web 已归一而原生独缺
    /// 的一格），逐位扫描、不匹配原样返回，查
    /// 询串不参与匹配、原样带回，非 mzstatic
    /// 主机逐字节不变。纯值面、宿主可测。
    static func normalizeMzstatic(
        _ url: String) -> String {
        guard url.contains("mzstatic.com")
        else { return url }
        let q = url.firstIndex {
            $0 == "?" || $0 == "#"
        } ?? url.endIndex
        let path = url[..<q]
        guard let slash = path.lastIndex(of: "/")
        else { return url }
        let seg = path[path.index(after: slash)...]
        guard let dot = seg.lastIndex(of: ".")
        else { return url }
        let stem = seg[..<dot]
        let ext = seg[seg.index(after: dot)...]
        guard !ext.isEmpty, ext.count <= 5,
              ext.allSatisfy({
                  $0.isASCII
                      && ($0.isLetter || $0.isNumber)
              })
        else { return url }
        var i = stem.startIndex
        while i < stem.endIndex,
              stem[i].isASCII && stem[i].isNumber {
            i = stem.index(after: i)
        }
        guard i > stem.startIndex,
              i < stem.endIndex, stem[i] == "x"
        else { return url }
        var j = stem.index(after: i)
        let d2 = j
        while j < stem.endIndex,
              stem[j].isASCII && stem[j].isNumber {
            j = stem.index(after: j)
        }
        guard j > d2 else { return url }
        let tail = stem[j...]
        let variantOK: Bool
        if tail == "wp" || tail == "bb" {
            variantOK = true
        } else if tail.hasPrefix("wp-")
                    || tail.hasPrefix("bb-") {
            let qd = tail.dropFirst(3)
            variantOK = !qd.isEmpty && qd.allSatisfy {
                $0.isASCII && $0.isNumber
            }
        } else {
            variantOK = false
        }
        guard variantOK else { return url }
        return String(path[...slash])
            + "600x600bb." + String(ext)
            + String(url[q...])
    }
}

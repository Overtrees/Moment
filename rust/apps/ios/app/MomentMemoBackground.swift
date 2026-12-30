// 图像视图·编辑页背景合成族（自 MomentImageViews.swift 按作用拆分迁出，
// 纯搬移零行为变更）。MemoBackgroundLayerView + MemoBgImageLayer。

import Combine
import Foundation
import SwiftUI
import UIKit

// ── 编辑页背景合成族（feat_bg_image_option 方案 A 立、
// fix_bg_bottom_band_5 整面重构收官）──
// 备忘背景的三级合成单点：根/颜色底恒在最下（占
// 位与回落），图在位时强制铺满压其上；图面自
// feat_bg_blur_adaptive_veil 起为模糊图 + 自适
// 应面纱（固定面纱退役）。呈现优先级派生只此一处：
// 图 > 色 > 默认；首页卡面不消费（与颜色背景现
// 行口径一致）。合成本体自本批起为 UIKit 层
// （MemoBackgroundLayerView）——SwiftUI 托管根
// 的安全区协商连续两轮落空（树内出血底缘只达约
// 8pt / Form B 托管根照片仍止于 825.7pt，量测
// 逐值相同）后，帧与铺满改由 UIKit 构造钉死、
// 值应用改命令式单点，见 docs/reports/fix_bg_
// bottom_band_5.md。本族寄居图片视图族文件（呈
// 现面本体是图层加载/合成，与 ItemImageView 同
// 族；独立成文件须动构建 61 遍接线与计数锁全
// 集，本批不值当，寄居为有意取舍、报告已记）。

/// 编辑页根背景层（UIKit 本体，消费点唯一 = 承
/// 载宿主 EditorHostingController 的背景专层）：
/// 三级合成与旧 SwiftUI 形态逐项等价——底 =
/// T.memoBgUI(bgColor) 动态色（无色回根背景、
/// 随外观自动重解），图在位时模糊派生物以
/// UIImageView 强制铺满压其上、面纱为其上均
/// 匀色层（色源 T.bgUI 根背景 + BgVeilPolicy
/// 派生 alpha）；加载期底色占位、失败回底色。
///
/// 本体下沉 UIKit 的定因（fix_bg_bottom_band_
/// 5）：SwiftUI 托管根的安全区协商连续两轮落
/// 空——树内 .background 形态与 Form B 托管根
/// 形态下照片下缘量测逐值相同（止于 825.7pt、
/// 底带 26.3pt 独存），而 UIHostingController
/// 向托管内容传播安全区、托管内 ignoresSafe-
/// Area 不能推翻其底部应用（官方口径 safe-
/// AreaRegions 才是开关、外部实证同型短缺约
/// 21pt）。本层把四件事改成构造级保证：帧 =
/// 本视图 bounds（宿主 layoutSubviews 钉死、
/// 子层帧在自身 layoutSubviews 恒 = bounds）、
/// 铺满 = BgFillPolicy 三态（够高图等比填充
/// 逐值不变；不够高图只纵向拉伸补足、横向构
/// 图不动；极端短缺改延展带——本体等比居中
/// 不变形、缺口由图缘条带拉伸 + 追加模糊延
/// 展、交界羽化渐变掩码交叉淡化，见 BgEx-
/// tendPolicy；等比放大裁切经用户否掉不作
/// 回退；落定记 BGFILL 判读行、交界自然度
/// 由宿主 BGSEAM 剖面判读）、值应用 = apply 命令
/// 式单点（宿主以模型现值同步调用、不经任何
/// 视图重建）、判读 = 宿主对本层渲染条带自
/// 量测（BGBAND）。
///
/// 值应用语义：apply 幂等——(color, fid) 与已
/// 应用值相同且图已落定或加载在途时为空转，
/// 宿主可在订阅/出现/布局任一时机重复同步而
/// 不重演派生；fid 变更即新铸加载器（与旧
/// SwiftUI 形态 .id(fid) 重建同语义），旧图不
/// 串、旧派生回程以代次守卫弃置。淡入沿
/// BG164：缓存直达不淡、异步落定 0.25s 淡入
/// （图与面纱同动）。外观切换：底色为动态
/// UIColor 自动重解、面纱 alpha 在 trait 变
/// 更时按已落定亮度重算（不重派生图）。
final class MemoBackgroundLayerView: UIView {
    /// 已应用的两值（宿主判读面：带区自量测的
    /// 期望面与 BGAPPLY 分账读此）。
    private(set) var appliedColor: String?
    private(set) var appliedFid: String?
    /// 视觉派生物已落定（图面在位）。
    var hasVisual: Bool { visual != nil }

    /// 延展交界（层本地 y、本体上/下缘）：extend
    /// 态且条带在位时在位——宿主 BGSEAM 剖面判
    /// 读的采样锚；其余状态 nil（不判读）。
    var extendJunctions: [CGFloat]? {
        guard fillDecision.mode == .extend,
              extendReady, let visual,
              bounds.width > 0, bounds.height > 0
        else { return nil }
        let g = BgExtendGeometry.resolve(
            imageSize: visual.image.size,
            frameSize: bounds.size,
            feather: CGFloat(
                BgExtendPolicy.featherPt))
        return [g.bodyRect.minY, g.bodyRect.maxY]
    }

    /// 自检探针读面（fix_bg_transition_
    /// flash）：帧采样器（场景 bg_transi-
    /// tion_flash）与落定判据的只读面——填
    /// 充形态/条带就绪/图面 alpha/逐点亮
    /// 度，全为派生读、不写状态。
    var probeFillMode: String {
        switch fillDecision.mode {
        case .fill: return "fill"
        case .stretch: return "stretch"
        case .extend: return "extend"
        }
    }

    var probeExtendReady: Bool { extendReady }

    var probeImageAlpha: Double {
        Double(imageView.alpha)
    }

    /// 渲染层逐点亮度（StatusBarPixel.
    /// layerPoint 同口径、读渲染层实景）：
    /// y 为层本地坐标（带区判读取上带中
    /// 点、本体判读取层心）；读不到回 -1。
    /// 亮度为 sRGB 加权近似（判读阈值两
    /// 侧裕量足，不作色度量测用）。
    func probeLuminance(y: CGFloat) -> Double {
        guard bounds.width > 0, bounds.height > 0,
              let c = StatusBarPixel.layerPoint(
                layer: layer,
                point: CGPoint(
                    x: bounds.width / 2, y: y))
        else { return -1 }
        var r: CGFloat = 0, g: CGFloat = 0
        var b: CGFloat = 0, a: CGFloat = 0
        guard c.getRed(&r, green: &g, blue: &b,
                       alpha: &a) else { return -1 }
        return 0.2126 * Double(r)
            + 0.7152 * Double(g)
            + 0.0722 * Double(b)
    }

    private let imageView = UIImageView()
    private let extendTopView = UIImageView()
    private let extendBottomView = UIImageView()
    private let extendTopMask = CAGradientLayer()
    private let extendBottomMask = CAGradientLayer()
    private let veilView = UIView()
    private var visual: MediaDecode.BgVisual?
    /// 当前填充判定（BgFillPolicy 派生、布局/
    /// 落定两处刷新；BGFILL 判读读此）。
    private var fillDecision = BgFillPolicy
        .Decision(mode: .fill, verticalFactor: 1)
    /// 延展条带已装入（extend 态呈现完整的标
    /// 记：本体与两带同在位才判读交界）。
    private var extendReady = false
    private var loader: BgVisualLoader?
    private var loaderSink: AnyCancellable?
    private var generation = 0
    /// 当前视觉/加载器所绑的 fid（层的工作同一
    /// 性）：apply 的分流只认它——成对值记忆账
    /// （旧「已应用」标记 + (色, fid) 成对账）曾把迟到
    /// 一拍的旧值同步判成「已应用」而吞掉新值，
    /// fix_bg_apply_instant 整组退役。
    private var boundFid: String?
    /// 在飞重建的触发源（落定 BGAPPLY 行沿触发
    /// 源记账：变更那一刻链走没走通以此判）。
    private var pendingTrig = "initial"
    /// 异步路起点（fix_bg_first_entry_flash）：
    /// apply 进异步派生时置位、落定记 BGTIME
    /// settle 行后清零——「apply → 图面落定」
    /// 的间隔即旧形态转场首帧空态的时长，逐
    /// 次实测入账（缓存路不经此点、恒零窗口）。
    private var applyStartAt: CFAbsoluteTime = 0
    /// 落定钩子（宿主接带区自量测调度）：图落
    /// 定 / 回落色面 / 外观变更后各触发一次。
    var onSettled: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        isUserInteractionEnabled = false
        clipsToBounds = true
        // 采样链清链豁免标识（自验批定因）：本层
        // 是合法满幅绘制面（备忘底色/背景图），
        // KbBackdropChain.front 不得按「满幅不透
        // 明无 contents」判据清其底色——188 起清
        // 链误清致自定义底色瞬间回默认（线 H 同
        // 根因）。
        accessibilityIdentifier = "memo-background"
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        // 延展层（extend 态专用、恒居本体之下）：
        // 内容 = 图缘条带拉伸装入（帧由几何单
        // 点给、见 layoutContent），交界羽化靠
        // 渐变掩码（alpha 在重叠区线性渐变）；
        // 掩码先建、内容落定后装。
        for v in [extendTopView, extendBottomView] {
            v.contentMode = .scaleToFill
            v.clipsToBounds = true
            v.isHidden = true
            addSubview(v)
        }
        extendTopView.layer.mask = extendTopMask
        extendBottomView.layer.mask = extendBottomMask
        veilView.isHidden = true
        addSubview(imageView)
        addSubview(veilView)
        // 状态栏媒体面登记（E 线数据判定优先）：
        // 背景图在位时带下实景 = 模糊图 + 面纱，
        // 编辑面数据色（备忘底色）不再是带下真
        // 值——登记自有采样源：带中心图点采样
        // （fill/stretch 档）或派生亮度灰（extend
        // 档带顶为延展条带、本体采样不认），再
        // 按 BgVeilPolicy 面纱 alpha 与 T.bg 合
        // 成。无视觉派生物回 nil（数据色即真
        // 值）。开关关时引擎不查登记表。
        StatusBarEngine.shared.registerMediaSource(
            owner: ObjectIdentifier(self)) { [weak self] ctx in
            guard let self, let visual = self.visual,
                  let hit = StatusBarMediaGeometry
                      .bandHit(view: self,
                               bandH: ctx.bandH)
            else { return nil }
            let dark = ctx.trait.userInterfaceStyle
                == .dark
            let a = CGFloat(BgVeilPolicy.veilAlpha(
                luminance: visual.luminance,
                dark: dark))
            let veil = T.bgUI.resolvedColor(
                with: ctx.trait)
            var under: UIColor?
            if self.fillDecision.mode != .extend {
                let local = self.imageView.convert(
                    hit.local, from: self)
                if let pt = StatusBarMediaGeometry
                    .imageCoord(
                        local: local,
                        bounds: self.imageView.bounds,
                        imageSize: visual.image.size,
                        mode: self.imageView
                            .contentMode),
                   case .measured(let c) = StatusBarPixel
                       .imagePoint(
                           image: visual.image,
                           pointInImageView: pt) {
                    under = c
                }
            }
            if under == nil {
                // 派生亮度灰：sRGB 编码使引擎明度
                // 回读 = visual.luminance（近似，
                // 面纱合成后判侧）。
                let g = CGFloat(pow(
                    min(max(visual.luminance, 0), 1),
                    1.0 / 2.4))
                under = UIColor(white: g, alpha: 1)
            }
            return StatusBarMediaSample(
                coverage: hit.coverage,
                outcome: .measured(
                    StatusBarEngine.blend(
                        top: veil, alpha: a,
                        bottom: under!)),
                kind: "memobg")
        }
    }

    deinit {
        StatusBarEngine.shared.unregisterMediaSource(
            owner: ObjectIdentifier(self))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layoutContent()
    }

    /// 内容布局单点（布局/落定共用）：强制铺
    /// 满的帧钉点——面纱帧恒 = 本层 bounds
    /// （本层帧由宿主钉 = 承载 bounds，见
    /// EditorHostingController），图面帧按填
    /// 充三态：fill/stretch 帧 = bounds（fill
    /// 等比填充、够高图与旧形态逐值同；
    /// stretch 在帧 = bounds 下横向恰为等宽
    /// 映射、只纵向拉伸补高）；extend 本体帧
    /// = BgExtendGeometry 的等比居中 body-
    /// Rect（帧宽高比与源图恒等 = 几何不变
    /// 形），两延展带帧 = 含羽化重叠的 band-
    /// Rect、掩码渐变随交界几何在此对齐。无
    /// 视觉派生物时图面回占位形（帧 =
    /// bounds、无图、延展隐）。
    private func layoutContent() {
        veilView.frame = bounds
        guard let visual else {
            imageView.frame = bounds
            setExtendVisible(false)
            return
        }
        let d = BgFillPolicy.resolve(
            imageSize: visual.image.size,
            frameSize: bounds.size)
        fillDecision = d
        switch d.mode {
        case .fill:
            imageView.frame = bounds
            imageView.contentMode = .scaleAspectFill
            setExtendVisible(false)
        case .stretch:
            imageView.frame = bounds
            imageView.contentMode = .scaleToFill
            setExtendVisible(false)
        case .extend:
            let g = BgExtendGeometry.resolve(
                imageSize: visual.image.size,
                frameSize: bounds.size,
                feather: CGFloat(
                    BgExtendPolicy.featherPt))
            imageView.frame = g.bodyRect
            imageView.contentMode = .scaleToFill
            extendTopView.frame = g.topBandRect
            extendBottomView.frame = g.bottomBandRect
            alignExtendMasks(geometry: g)
            setExtendVisible(extendReady)
        }
    }

    /// 延展掩码对齐：渐变在本视图本地坐标——
    /// 上带 alpha 自带顶恒 1、至交界（body-
    /// Rect.minY）起线性渐变、到交界 + 羽化
    /// 宽处归 0；下带镜像（带顶 0、羽化宽内
    /// 渐变至 1、其后恒 1）。线性渐变下复合
    /// 剖面的单步阶跃 ≤ 两场亮度差 / 羽化宽
    /// （BgExtendPolicy.compositeStepBound
    /// 的构造依据）；掩码更新关隐式动画防布
    /// 局期抖动。
    private func alignExtendMasks(
        geometry g: BgExtendGeometry.Result) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let feather = CGFloat(BgExtendPolicy.featherPt)
        let topH = g.topBandRect.height
        extendTopMask.frame = extendTopView.bounds
        if topH > 0 {
            let seam = g.bodyRect.minY / topH
            let end = min(1, (g.bodyRect.minY
                + feather) / topH)
            extendTopMask.locations = [
                0, NSNumber(value: Double(seam)),
                NSNumber(value: Double(end))]
            extendTopMask.colors = [
                UIColor(white: 1, alpha: 1).cgColor,
                UIColor(white: 1, alpha: 1).cgColor,
                UIColor(white: 1, alpha: 0).cgColor]
        }
        let botH = g.bottomBandRect.height
        extendBottomMask.frame = extendBottomView.bounds
        if botH > 0 {
            let end = min(1, feather / botH)
            extendBottomMask.locations = [
                0, NSNumber(value: Double(end)), 1]
            extendBottomMask.colors = [
                UIColor(white: 1, alpha: 0).cgColor,
                UIColor(white: 1, alpha: 1).cgColor,
                UIColor(white: 1, alpha: 1).cgColor]
        }
        CATransaction.commit()
    }

    private func setExtendVisible(_ on: Bool) {
        extendTopView.isHidden = !on
        extendBottomView.isHidden = !on
    }

    /// 填充判读行（落定单点记）：三态各一行
    /// ——fill 恒定行；stretch 记倍率；extend
    /// 记名义倍率 + extreme=1（极端档处置 =
    /// 用户 (c) 案延展带、本体不再直拉；交界
    /// 自然度另由宿主 BGSEAM 剖面判读）。
    private func logFill(fid: String) {
        switch fillDecision.mode {
        case .fill:
            DiagLog.shared.log(.trace,
                "BGFILL fid=\(fid) mode=fill")
        case .stretch:
            DiagLog.shared.log(.trace,
                "BGFILL fid=\(fid) mode=stretch"
                + " fy=" + String(format: "%.2f",
                    fillDecision.verticalFactor))
        case .extend:
            DiagLog.shared.log(.trace,
                "BGFILL fid=\(fid) mode=extend"
                + " fy=" + String(format: "%.2f",
                    fillDecision.verticalFactor)
                + " extreme=1")
        }
    }

    /// 值应用单点（命令式）：以宿主传入的现值同
    /// 步背景两值。本层无值记忆（fix_bg_apply_
    /// instant）：每次调用按入参全量重申静态面
    /// （底色/读数），图面分流只认工作同一性
    /// boundFid——同 fid 视觉在位即真值在屏、在
    /// 飞等其落定；异 fid 整组重建。每次调用各
    /// 记一行 BGAPPLY 全账（trig 触发源 + 应用
    /// 的 fid/色值 + via 派生来源）——新值的应
    /// 用不靠重进页面、装机后桥读 Diag 即判变
    /// 更那一刻链走没走通；异步落定沿触发源另
    /// 记一行 via=async（落定时刻）。
    func apply(color: String?, fid: String?,
               library: Library, source: String) {
        backgroundColor = T.memoBgUI(color)
        appliedColor = color
        appliedFid = fid
        let hex = color ?? "-"
        guard let fid else {
            // 无图面：视觉族确有绑定才整组回收；
            // 纯色面每次重申底色即全量应用。
            if boundFid != nil || loader != nil
                || visual != nil {
                generation += 1
                boundFid = nil
                loader = nil
                loaderSink = nil
                visual = nil
                extendReady = false
                imageView.image = nil
                veilView.isHidden = true
                layoutContent()
            }
            DiagLog.shared.log(.trace,
                "BGAPPLY trig=\(source) fid=-"
                + " color=" + hex + " via="
                + (color == nil ? "default" : "color"))
            onSettled?()
            return
        }
        if fid == boundFid {
            DiagLog.shared.log(.trace,
                "BGAPPLY trig=\(source)"
                + " fid=\(fid) color=" + hex
                + " via="
                + (visual != nil ? "settled"
                                  : "inflight"))
            return
        }
        // 异 fid：整组重建（代际 +1、旧面即撤）。
        generation += 1
        boundFid = fid
        pendingTrig = source
        extendReady = false
        let key = ImageSourceKey(fileId: fid,
                                 urlString: nil)
        if let hit = MediaDecode.cachedBgVisual(
            for: key) {
            loader = nil
            loaderSink = nil
            visual = hit
            imageView.image = hit.image
            presentSettled(fid: fid, fade: false)
            DiagLog.shared.log(.trace,
                "BGAPPLY trig=\(source)"
                + " fid=\(fid) color=" + hex
                + " via=cache")
            return
        }
        // 异步派生：每 fid 新铸加载器（派生管线
        // 本体 BgVisualLoader/MediaDecode 零改
        // 动——原图汇合/模糊/采样/缓存全沿既有
        // 单点），落定以代次守卫防旧 fid 回覆。
        applyStartAt = CFAbsoluteTimeGetCurrent()
        visual = nil
        imageView.image = nil
        imageView.alpha = 0
        veilView.isHidden = true
        layoutContent()
        let gen = generation
        let fresh = BgVisualLoader()
        loader = fresh
        loaderSink = fresh.$visual.sink {
            [weak self] v in
            guard let self, let v else { return }
            guard self.generation == gen else {
                // 旧代弃置决策行（audit_diag_
                // decision_coverage）：换 fid 后
                // 旧派生落定被代次守卫丢弃此前
                // 静默，背景不换时无从对因。
                DiagLog.shared.log(.info,
                    "BGAPPLY stale drop fid=\(fid)"
                    + " gen=\(gen)"
                    + " cur=\(self.generation) src=media-bg")
                return
            }
            self.visual = v
            self.imageView.image = v.image
            self.presentSettled(fid: fid, fade: true)
            DiagLog.shared.log(.trace,
                "BGAPPLY trig="
                + "\(self.pendingTrig)"
                + " fid=\(fid) color="
                + (self.appliedColor ?? "-")
                + " via=async")
            if self.applyStartAt > 0 {
                let settleMs = Int(
                    (CFAbsoluteTimeGetCurrent()
                        - self.applyStartAt) * 1000)
                DiagLog.shared.log(.trace,
                    "BGTIME settle fid=\(fid) "
                    + "ms=\(settleMs)")
                self.applyStartAt = 0
            }
        }
        veilView.alpha = 0
        extendTopView.alpha = 0
        extendBottomView.alpha = 0
        fresh.load(fileId: fid, library: library)
    }

    /// 落定呈现收口（cache/async 两路共用）：
    /// 布局、面纱、判读行先行；非 extend 态按
    /// fade 直达/淡入（沿 BG164：缓存直达不
    /// 淡、异步落定 0.25s 淡入、图与面纱同
    /// 动）；extend 态转 prepareExtend——条
    /// 带在位后本体与两带同淡，不在条带缺位
    /// 时先亮本体（半成品构图不呈现）。
    private func presentSettled(fid: String,
                                fade: Bool) {
        layoutContent()
        refreshVeil()
        logFill(fid: fid)
        if fillDecision.mode == .extend {
            prepareExtend(fid: fid, fade: fade)
            return
        }
        if fade {
            UIView.animate(withDuration: 0.25) {
                self.imageView.alpha = 1
                self.veilView.alpha = 1
            }
        } else {
            imageView.alpha = 1
            veilView.alpha = 1
        }
        onSettled?()
    }

    /// 延展条带备妥（extend 态落定支）：同
    /// 步备妥后装入——派生源恒为已落定视觉
    /// 派生物（裁切 + 同源追加模糊、纯 CPU
    /// 无 IO），备妥点即落定点：缓存探针/同
    /// 步派生同出 MediaDecode.extendStrips
    /// 单点（其内先查条带缓存），派生失败
    /// （裁不出）以整幅视觉图兜底装带（带面
    /// 仍是图内容、系统底色不露，羽化照
    /// 旧），装入后与本体同淡、落定钩子再
    /// 触发（宿主 BGBAND/BGSEAM 在条带在
    /// 位后才判读）。
    ///
    /// 同步化的定因（fix_bg_transition_
    /// flash）：旧形态条带走后台异步派生 —
    /// —缓存路（视觉命中、重复打开的常态）
    /// 下本体 alpha 从未压过，条带回主线程
    /// 装入前屏幕是「本体居中 + 上下缺口露
    /// 底色」的半幅呈现，与本层「延展未就
    /// 位整幅不呈现」的口径相悖，且窗口恰
    /// 落在开篇过渡的首帧附近（真机实报
    /// 10–20ms 苍白闪）。备妥改同步后任一
    /// 路径下本体与两带同帧在位，窗口按构
    /// 造不存在；异步代次状态（extendReq-
    /// uestedGen 与分发/回装两支）整组退役。
    private func prepareExtend(fid: String,
                               fade: Bool) {
        guard let visual else { return }
        let key = ImageSourceKey(fileId: fid,
                                 urlString: nil)
        let strips = MediaDecode.extendStrips(
            for: key, visual: visual)
        mountExtend(top: strips?.top
                        ?? visual.image,
                    bottom: strips?.bottom
                        ?? visual.image,
                    fade: fade)
    }

    /// 延展装入单点：图装两带、就绪标记置位、
    /// 重布局显形、与本体/面纱同淡（或直达）。
    private func mountExtend(top: UIImage,
                             bottom: UIImage,
                             fade: Bool) {
        extendTopView.image = top
        extendBottomView.image = bottom
        extendReady = true
        layoutContent()
        if fade {
            UIView.animate(withDuration: 0.25) {
                self.imageView.alpha = 1
                self.veilView.alpha = 1
                self.extendTopView.alpha = 1
                self.extendBottomView.alpha = 1
            }
        } else {
            imageView.alpha = 1
            veilView.alpha = 1
            extendTopView.alpha = 1
            extendBottomView.alpha = 1
        }
        onSettled?()
    }

    /// 面纱重算（外观/落定共用）：alpha 由已落
    /// 定亮度经 BgVeilPolicy 按当前外观派生、
    /// 色源恒 T.bgUI（与 SwiftUI 令牌 T.bg 同
    /// 值单源）；无派生物时面纱恒隐。
    private func refreshVeil() {
        guard let visual else {
            veilView.isHidden = true
            return
        }
        let dark = traitCollection
            .userInterfaceStyle == .dark
        let a = BgVeilPolicy.veilAlpha(
            luminance: visual.luminance, dark: dark)
        veilView.backgroundColor = T.bgUI
            .withAlphaComponent(CGFloat(a))
        veilView.isHidden = false
    }

    override func traitCollectionDidChange(
        _ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        guard traitCollection.userInterfaceStyle
            != previous?.userInterfaceStyle
        else { return }
        // 底色是动态 UIColor（系统按新外观自动
        // 重解）；面纱 alpha 按新外观账重算。
        refreshVeil()
        onSettled?()
    }
}

/// 背景图预览层（底表当前图预览专用）：现行解
/// 码管线降采样加载（背景桶 MediaDecode.
/// backgroundMaxPixel——顺带预热全幅视觉派生
/// 的原图缓存），成图淡入；加载失败/未成图时
/// 透明，不另设占位面。可见性由 loader.image
/// 是否在位在 body 内直派生（fix_bg_image_
/// not_applied）：旧形态经 BgFadeState +
/// onChange(of: loader.image) 中介翻转——全
/// 幅面同形态首会话不达（见下视觉层注），本
/// 面一并收口对齐 ItemImageView 的直派生形
/// 态，中介整组退役；淡入走 .animation
/// (value:) 挂在位布尔——缓存直达首帧即在
/// 位不淡、异步成图 0.25s 淡入（沿 BG164
/// 语义）。
struct MemoBgImageLayer: View {
    let fileId: String
    var library: Library
    @StateObject private var loader = ImageLoader()

    var body: some View {
        ZStack {
            if let img = loader.image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .opacity(loader.image == nil ? 0 : 1)
        .animation(.easeIn(duration: 0.25),
                   value: loader.image != nil)
        .onAppear {
            loader.load(
                fileId: fileId, urlString: nil,
                library: library,
                maxPixel: MediaDecode.backgroundMaxPixel)
        }
    }
}

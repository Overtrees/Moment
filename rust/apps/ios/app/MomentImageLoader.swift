// MomentImageLoader.swift：图片加载与承载族（自 MomentMediaDecode.swift 拆分）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentMediaDecode.swift 迁出，解码管线留在原文件。
import Foundation
import SwiftUI
import UIKit
import Combine

/// 块内动图承载（AUD-D-01 根治）：SwiftUI
/// Image 只呈首帧——管线组好的 animated-
/// Image 到呈现面被弃，块内 GIF 恒静
/// 止（与 Web <img> 全面播分叉）。块内各面
/// （图块/gallery 瓦/图文卡/MD 图/附件图/首
/// 页封面）的图片本体统一走本承载：UIImage-
/// View 驱动逐帧；布局语义按 mode 复刻原
/// SwiftUI 口径——fill = 提议尺寸直填（单维
/// 缺失按图比例补、全缺回自然尺寸），fit =
/// 自然比例 contain、不放大（可选高上限）。
/// 非交互：点按/长按手势恒挂容器面，与旧
/// Image 的被动角色一致，不吞手势。
struct AnimImageView: UIViewRepresentable {
    let image: UIImage
    var mode: UIView.ContentMode = .scaleAspectFill
    /// fit 口径的附加高钳（图块 668、MD 图
    /// nil = 只受提议高与自然高约束）。
    var fitMaxHeight: CGFloat? = nil
    /// fill 口径的显示高钳（双栏窄屏媒体限高
    /// 220）：宽认 min(自然宽, 提议宽) 不放大，
    /// 高 = min(按宽原比例高, 钳)——超高竖图
    /// 以栏宽原比例居中裁切（scaleAspectFill
    /// 本义），横向比例与清晰度与不限高时逐值
    /// 同、只少露上下；解码桶不动。nil 现行。
    var fillCapHeight: CGFloat? = nil

    func makeUIView(context: Context) -> UIImageView {
        let iv = UIImageView(image: image)
        iv.contentMode = mode
        iv.clipsToBounds = true
        iv.isUserInteractionEnabled = false
        // 状态栏媒体面登记（E 线数据判定优先）：
        // 本承载是块内各图面（封面/画廊瓦/图文
        // 卡/MD 图/附件图）图片本体单点，登记
        // 一处覆盖全部图面。闭包弱持图体、现读
        // 图与帧：与带区相交才回覆盖比 + 图点
        // 采样（自有数据，不遍历图层树）；开关
        // 关时引擎不查登记表、零行为变化。
        StatusBarEngine.shared.registerMediaSource(
            owner: ObjectIdentifier(iv)) { [weak iv] ctx in
            guard let iv, let img = iv.image,
                  let hit = StatusBarMediaGeometry
                      .bandHit(view: iv,
                               bandH: ctx.bandH),
                  let pt = StatusBarMediaGeometry
                      .imageCoord(
                          local: hit.local,
                          bounds: iv.bounds,
                          imageSize: img.size,
                          mode: iv.contentMode)
            else { return nil }
            return StatusBarMediaSample(
                coverage: hit.coverage,
                outcome: StatusBarPixel.imagePoint(
                    image: img, pointInImageView: pt),
                kind: "image")
        }
        return iv
    }

    static func dismantleUIView(
        _ iv: UIImageView, coordinator: ()) {
        StatusBarEngine.shared.unregisterMediaSource(
            owner: ObjectIdentifier(iv))
    }

    func updateUIView(_ iv: UIImageView,
                      context: Context) {
        if iv.image !== image {
            // 换面交叉淡化（fix_card_edit_image_
            // transitions）：本承载是块内各图面的
            // 唯一换图点——旧图已在面时换新图走
            // UIView 交叉淡化（0.2 easeInOut，
            // 沿徽章/toast 一族的既有动效值），
            // 不再硬切；首图上面（旧图为 nil）与
            // 动画被事务禁用时直换（进入路径的首
            // 帧呈现不经本路改判）。
            if iv.image != nil,
               !context.transaction.disablesAnimations {
                UIView.transition(
                    with: iv, duration: 0.2,
                    options: [.transitionCrossDissolve,
                              .curveEaseInOut]) {
                    iv.image = image
                }
            } else {
                iv.image = image
            }
        }
        iv.contentMode = mode
    }

    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView: UIImageView,
                      context: Context) -> CGSize? {
        let nat = image.size
        guard nat.width > 0, nat.height > 0
        else { return .zero }
        switch mode {
        case .scaleAspectFit:
            var limitW = nat.width
            if let w = proposal.width {
                limitW = min(limitW, w)
            }
            var limitH = fitMaxHeight ?? .infinity
            if let h = proposal.height {
                limitH = min(limitH, h)
            }
            let scale = min(1, limitW / nat.width,
                            limitH / nat.height)
            return CGSize(width: nat.width * scale,
                          height: nat.height * scale)
        default:
            if let cap = fillCapHeight {
                let w = min(nat.width,
                            proposal.width ?? nat.width)
                return CGSize(
                    width: w,
                    height: min(
                        w * nat.height / nat.width,
                        cap))
            }
            switch (proposal.width, proposal.height) {
            case let (w?, h?):
                return CGSize(width: w, height: h)
            case let (w?, nil):
                return CGSize(
                    width: w,
                    height: w * nat.height / nat.width)
            case let (nil, h?):
                return CGSize(
                    width: h * nat.width / nat.height,
                    height: h)
            case (nil, nil):
                return nat
            }
        }
    }
}


final class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    @Published var failed = false
    // 身份键控闸门（fix_image_card_load）：取代旧
    // started 一次性闩锁——源键未变才跳过、键变
    // 即复位重载（决策纯核心在 MomentImageLoad
    // .swift，本类只执行与发布）。loadSerial 为
    // 代际号：键变后旧键在途结果回主线程时已过
    // 期、deliver 单点弃之，防换图后旧图回闪。
    private var gate = ImageLoadGate()
    private var loadSerial = 0
    /// 本轮加载的降采样上限（审计批 3）：块内
    /// 面呈 MediaDecode.blockMaxPixel、图片页
    /// 不传（nil = 全尺寸）；与 serial 同拍更
    /// 新、publish 汇合点消费，作解码与缓存的
    /// 尺寸桶。
    private var activeMaxPixel: CGFloat?
    /// 本轮加载的解码池身份（格二改判）：与
    /// activeMaxPixel 同拍更新——桶值定降采样
    /// 尺寸、lane 定池归属，两者正交；封面面
    /// 经 load 入口显式传 .cover、余面缺省
    /// .standard。publish/diskImage 汇合点消
    /// 费本值，单 loader 实例的全部解析同 lane。
    private var activeLane: MediaDecode.Lane =
        .standard
    /// 本轮冷载计时（fix_image_first_entry_
    /// flash 度量补齐）：load 起点（调用线程
    /// 记）+ 解码段耗时（publish 后台量、deliver
    /// 消费）+ 字节数——首载完成行 IMG load ok
    /// 的数据源。旧形态首载全程无完成行、命中
    /// 只有进程级 logOnce 一行，逐面 hit/miss/
    /// 间隔在真机日志上无从判读（0.9.75 实证
    /// 缺口）。与 activeMaxPixel 同模式：随
    /// serial 同拍更新、代际守卫保消费侧不串。
    private var loadStartAt: CFAbsoluteTime = 0
    private var loadWasStart = false
    private var decodeMs = -1
    private var loadBytes = 0
    /// 本轮图是否经解码缓存同步直达发布（fix_
    /// image_card_skeleton_flash）：注册面 via-
    /// Cache 键读此值作机制判读（重进备忘首帧
    /// 即图面的证据面，不靠时序猜）。
    private(set) var viaCache = false
    /// 本轮出图的解析层（fix_img_skeleton_
    /// audit 呈现判读面）：pin（会话驻留）/
    /// cache（共享解码缓存）/ disk（磁盘派生
    /// 层）/ raw（附件原始解码）/ url（远端）/
    /// svg（光栅路）/ none（未出图）。注册面
    /// via 键 + IMG present 行同读此值——「挂
    /// 载→出图」的层与耗时自此逐面可判，不
    /// 再靠 evict/load 行反推。
    private(set) var resolvedVia = "none"
    /// 本轮是否在 load 调用内同步出图（同步
    /// 直达 = 占位零可见帧的机制键，注册面
    /// sync 键读此）。
    private(set) var syncDirect = false
    /// 内容失效收敛（feat_media_scheduling_
    /// 4dim，失效通道的消费端）：MediaDecode
    /// 失效广播到达时，已挂载面凭上次 load
    /// 的库与参数（activeMaxPixel/activeLane
    /// 同存）同键重载收敛——同 fid 换字节/
    /// 删图/换库后不靠重进页面。lastLibrary
    /// 每 load 更新（skip 早退前赋值、保订
    /// 阅侧恒有现行库可重演）。
    private var lastLibrary: Library?
    private var contentObserver: NSObjectProtocol?

    init() {
        contentObserver = NotificationCenter
            .default.addObserver(
                forName: MediaDecode
                    .contentChangedNotification,
                object: nil, queue: nil
            ) { [weak self] note in
                guard let self else { return }
                let fid = note.userInfo?["fid"]
                    as? String
                let work = {
                    guard let cur = self.gate
                            .currentKey,
                          cur.hasSource,
                          let lib = self.lastLibrary
                    else { return }
                    // 单 fid 广播只收敛同 fid 面；
                    // 无 fid（整库）全源收敛。
                    if let fid, cur.fileId != fid {
                        return
                    }
                    self.gate.forceReload()
                    self.load(
                        fileId: cur.fileId,
                        urlString: cur.urlString,
                        library: lib,
                        maxPixel: self.activeMaxPixel,
                        lane: self.activeLane)
                }
                if Thread.isMainThread { work() }
                else {
                    DispatchQueue.main.async(
                        execute: work)
                }
            }
    }

    deinit {
        if let contentObserver {
            NotificationCenter.default
                .removeObserver(contentObserver)
        }
    }

    func load(block: BlockState, library: Library,
              maxPixel: CGFloat? = nil) {
        load(fileId: block.fileId, urlString: block.imageURL,
             library: library, maxPixel: maxPixel)
    }

    /// 失败重试（audit_perf_data_20261130 D-8）：
    /// 闸门复位 + 失败态先落后重走 load 本体
    /// （缓存/磁盘派生/原始路次序全不变）。消
    /// 费面限失败面的显式点按（图片页），不在
    /// onAppear/滚动路径自动触发。maxPixel 无
    /// 默认值、调用点显式给（MD64-4 的 load 双
    /// 入口默认 nil 计数锁不因此扩面）。
    func retry(fileId: String?, urlString: String?,
               library: Library,
               maxPixel: CGFloat?,
               lane: MediaDecode.Lane = .standard) {
        DiagLog.shared.log(.info,
            "IMG retry "
            + "\(gate.currentKey?.diagTag ?? "none") src=media")
        gate.resetForRetry()
        failed = false
        load(fileId: fileId, urlString: urlString,
             library: library, maxPixel: maxPixel,
             lane: lane)
    }

    func load(fileId: String?, urlString: String?,
              library: Library,
              maxPixel: CGFloat? = nil,
              lane: MediaDecode.Lane = .standard) {
        // 失效收敛的重演凭据先行更新（skip 早
        // 退亦然——见类头 lastLibrary 注）。
        lastLibrary = library
        let decision = gate.offer(fileId: fileId,
                                  urlString: urlString)
        if decision == .skip { return }
        loadSerial += 1
        let serial = loadSerial
        activeMaxPixel = maxPixel
        activeLane = lane
        loadStartAt = CFAbsoluteTimeGetCurrent()
        loadWasStart = decision == .start
        decodeMs = -1
        loadBytes = 0
        let key = gate.currentKey
            ?? ImageSourceKey(fileId: fileId,
                              urlString: urlString)
        if decision == .reload {
            // 换图不断画（fix_card_edit_image_
            // transitions）：已发布图保留至新图
            // 就绪、由 deliver 单点替换——旧形态
            // 在此先清图，呈现面在新图异步到达
            // 前落占位/塌高，是编辑态换图闪白与
            // 高度跳变的源头。失败态先复位：重载
            // 期呈现回加载态而非旧失败面。
            failed = false
            if key.hasSource {
                DiagLog.shared.log(.trace,
                    "IMG reload \(key.diagTag)")
            }
        }
        // 解码缓存同步直达（fix_image_card_
        // skeleton_flash 根治点 + fix_card_edit_
        // image_transitions 选图回程）：源键已
        // 有解码产物（同进程此前任一面载过、或
        // 选图回程由写入侧 MediaDecode.prime 预
        // 热）时在 load 调用内同步发布、整段跳
        // 过异步取数——onAppear/onChange 触发
        // 点与首帧同拍，占位/骨架零可见帧。未
        // 命中才走下方既有异步路（冷载/远端/
        // 缺失语义全不变）。
        viaCache = false
        syncDirect = false
        resolvedVia = "none"
        if key.hasSource,
           let probe = MediaDecode.probeImage(
            for: key, maxPixel: maxPixel,
            lane: lane) {
            image = probe.image
            failed = false
            viaCache = true
            syncDirect = true
            // 命中层判读面（fix_cover_bucket 扩
            // cover）：pin = 会话驻留、cache = 共
            // 享池、cover = 封面专用池。
            switch probe.lane {
            case .pin: resolvedVia = "pin"
            case .cache: resolvedVia = "cache"
            case .cover: resolvedVia = "cover"
            }
            DiagLog.shared.logOnce(
                "img:cachehit", .info,
                "IMG cachehit（解码缓存同步直达，"
                + "首帧即图面）")
            // 逐面命中行（fix_image_first_entry_
            // flash 度量补齐）：进程级 logOnce 只
            // 证「有过命中」、不证哪面命中——逐
            // fid 进程内首行补齐判读面（key 为有
            // 界 id、沿 logOnce 模板纪律）。
            DiagLog.shared.logOnce(
                "img:hit:" + key.diagTag, .info,
                "IMG hit \(key.diagTag)")
            // 呈现判读行（fix_img_skeleton_
            // audit）：同步直达 = 挂载同拍出图、
            // 占位零帧，ms 恒 0、sync 恒 1；与
            // deliver 侧异步行同式，逐面成对判
            // 读（哪层供图、等了多久）。
            DiagLog.shared.log(.trace,
                "IMG present \(key.diagTag) "
                + "via=\(resolvedVia) ms=0 sync=1")
            if decision == .reload {
                DiagLog.shared.log(.trace,
                    "IMG reload cache \(key.diagTag)")
            }
            return
        }
        // 驻留挂等（统一门，feat_media_
        // scheduling，调度契约 ①）：源键在
        // 任一驻留兴趣内且预热未收口时，不
        // 另起磁盘读/网络取数——挂驻留落
        // 定、与预热共用同一份解析。旧形只
        // 挂 fid 支：URL 面（首页 URL 封
        // 面、卡内 URL 图）即便已被呈报进
        // 驻留集，挂载时仍自起网络路、与预
        // 热双付且出图不经驻留层。现 fid/
        // URL 同门：进场首批面与预热同拍起
        // 跑的竞态收敛为确定性——出图恒经
        // 驻留层（via=pin）；预热收口未回
        // 填（解析失败）才回落自有异步路。
        if key.hasSource,
           MediaDecode.pinPending(
            for: key, maxPixel: maxPixel) {
            MediaDecode.pinWait(
                for: key, maxPixel: maxPixel
            ) { [weak self] img in
                guard let self else { return }
                if let img {
                    self.decodeMs = 0
                    self.loadBytes = 0
                    self.deliver(
                        img, isSvg: false,
                        failNote: "图片加载失败 "
                            + "\(key.diagTag) "
                            + "bytes=0",
                        serial: serial, key: key,
                        isReload: decision
                            == .reload,
                        via: "pin")
                } else {
                    self.startAsync(
                        key: key, library: library,
                        maxPixel: maxPixel,
                        lane: lane,
                        serial: serial,
                        decision: decision)
                }
            }
            return
        }
        startAsync(key: key, library: library,
                   maxPixel: maxPixel, lane: lane,
                   serial: serial,
                   decision: decision)
    }

    /// 异步解析分发（load 本体与驻留挂等回
    /// 落共用单点）：fid 走磁盘派生先行支、
    /// URL 走网络支、无源落失败态——三支
    /// 语义与旧 load 内联形态逐项不变。
    private func startAsync(
        key: ImageSourceKey, library: Library,
        maxPixel: CGFloat?,
        lane: MediaDecode.Lane, serial: Int,
        decision: ImageLoadDecision) {
        if let fid = key.fileId {
            startAsyncFid(fid, library: library,
                          maxPixel: maxPixel,
                          lane: lane,
                          serial: serial, key: key,
                          decision: decision)
        } else if let s = key.urlString,
                  let url = URL(string: s) {
            URLSession.shared.dataTask(
                with: url) { data, _, _ in
                self.publish(
                    data: data,
                    failNote: "图片加载失败 url="
                        + "\(url.host ?? "?")",
                    serial: serial, key: key,
                    isReload: decision == .reload)
            }.resume()
        } else {
            failed = true
            // nil 源（占位块无图源）进程级首行留
            // 痕：旧形态此分支无行、本症在日志上
            // 无从判读（diag_image_card_load §2）。
            DiagLog.shared.logOnce(
                "img:nosource", .info,
                "IMG load nosource（占位块无图源）")
        }
    }

    /// 解码汇合点（P2-7 根治，定案 fix_svg_image_
    /// page.md）：fileId/URL 两路数据在此单点收
    /// 口——内容嗅探命中 SVG 走 SvgRasterizer 光
    /// 栅化异步路（ImageIO 对 SVG 无解码、恒失
    /// 败的死路在此改道），未命中走 MediaDecode
    /// 管线汇合（缓存/降采样/逐帧，审计批 3 收
    /// 口；旧 decodeImage 直调已整体退役）。发
    /// 布与失败行沿用既有形态，SVG 失败行加
    /// fmt=svg 标记与光栅图失败分开判读。
    /// 附件 fid 异步解析路（load 的 fid 支本
    /// 体、驻留挂等回落支共用单点）：磁盘派生
    /// 先行（fix_editor_image_face_refactor）
    /// ——内存探针未命中时先读派生图（数百 KB
    /// JPEG 直解、回填内存缓存），命中即
    /// deliver，免原始字节 FFI 读回（2.3–
    /// 4.4MB）+ 全尺寸缩略解码全程；未命中走
    /// 原始路（publish 嗅探/解码/失败语义全
    /// 不变，解码汇合点自带落盘钩子、下次即
    /// 有派生图）。
    private func startAsyncFid(
        _ fid: String, library: Library,
        maxPixel: CGFloat?,
        lane: MediaDecode.Lane, serial: Int,
        key: ImageSourceKey,
        decision: ImageLoadDecision) {
        DispatchQueue.global(qos: .userInitiated).async {
            if let disk = MediaDecode.diskImage(
                for: key, maxPixel: maxPixel,
                lane: lane) {
                self.decodeMs = disk.ms
                self.loadBytes = disk.bytes
                self.deliver(
                    disk.image, isSvg: false,
                    failNote: "图片加载失败 "
                        + "fid=\(fid) bytes=0",
                    serial: serial, key: key,
                    isReload: decision == .reload,
                    via: "disk")
                return
            }
            let data = library.attachmentData(fid)
            self.publish(
                data: data,
                failNote: "图片加载失败 fid=\(fid) "
                    + "bytes=\(data.count)",
                serial: serial, key: key,
                isReload: decision == .reload)
        }
    }

    private func publish(data: Data?, failNote: String,
                         serial: Int, key: ImageSourceKey,
                         isReload: Bool) {
        guard let data else {
            deliver(nil, isSvg: false, failNote: failNote,
                    serial: serial, key: key,
                    isReload: isReload,
                    via: key.fileId != nil
                        ? "raw" : "url")
            return
        }
        loadBytes = data.count
        if isSvgData(data) {
            // 世代令牌先行捕获（feat_media_
            // scheduling_4dim）：光栅异步耗时期
            // 间源失效时，回存点凭令牌弃存旧产
            // 物（store 内校验）。
            let token = MediaDecode.generationToken(
                for: key)
            SvgRasterizer.shared.rasterize(data: data) {
                [weak self] img in
                // 光栅产物回存解码缓存（fix_image_
                // card_skeleton_flash）：与位图同
                // 享 load 同步探查，重进不再重走
                // WKWebView 光栅。失败（nil）不存。
                if let self, let img {
                    MediaDecode.store(
                        img, for: key,
                        maxPixel: self.activeMaxPixel,
                        lane: self.activeLane,
                        token: token)
                }
                self?.deliver(img, isSvg: true,
                              failNote: failNote,
                              serial: serial, key: key,
                              isReload: isReload,
                              via: "svg")
            }
        } else {
            // 解码段计时（fix_image_first_entry_
            // flash 度量补齐）：含在途合流等待——
            // 等待本身即合流生效的证据，与总耗时
            // 并读可分「解码慢」与「排队慢」。
            let decT0 = CFAbsoluteTimeGetCurrent()
            let img = MediaDecode.image(
                for: key, data: data,
                maxPixel: activeMaxPixel,
                lane: activeLane)
            decodeMs = Int(
                (CFAbsoluteTimeGetCurrent() - decT0)
                * 1000)
            deliver(img,
                    isSvg: false,
                    failNote: failNote,
                    serial: serial, key: key,
                    isReload: isReload,
                    via: key.fileId != nil
                        ? "raw" : "url")
        }
    }

    private func deliver(_ img: UIImage?, isSvg: Bool,
                         failNote: String,
                         serial: Int, key: ImageSourceKey,
                         isReload: Bool,
                         via: String) {
        let work = {
            // imgMain 桶（fix_home_scroll_perf 量
            // 测）：图片送达在主线程的占用（赋值 +
            // 触发的视图更新同步段）入桶。
            let deliverT0 = CFAbsoluteTimeGetCurrent()
            defer {
                ScrollPerfBuckets.add(
                    "imgMain",
                    seconds: CFAbsoluteTimeGetCurrent()
                        - deliverT0)
            }
            // 代际守卫（主线程单点）：呈新键后旧
            // 键的在途结果（含 SVG 异步光栅路）到
            // 此已过期，直接弃、不覆新图不记行。
            guard serial == self.loadSerial else { return }
            self.image = img
            self.failed = img == nil
            // 解析层落账（fix_img_skeleton_
            // audit）：只在代际守卫内写——过期结
            // 果不污染现行轮的判读面。
            self.resolvedVia = via
            if img != nil, isReload {
                DiagLog.shared.log(.trace,
                    "IMG reload ok \(key.diagTag)")
            }
            // 首载完成行（fix_image_first_entry_
            // flash 度量补齐）：旧形态只有重载记
            // 完成行、首载成功全程无行——逐面
            // register→ready 间隔（注册行 ts 与
            // 本行 ts 对读）与冷载耗时自此可证。
            if img != nil, self.loadWasStart {
                let ms = Int(
                    (CFAbsoluteTimeGetCurrent()
                     - self.loadStartAt) * 1000)
                DiagLog.shared.log(.trace,
                    "IMG load ok \(key.diagTag) "
                    + "ms=\(ms) dec=\(self.decodeMs) "
                    + "bytes=\(self.loadBytes)")
                // 呈现判读行（fix_img_skeleton_
                // audit）：异步出图的层与总耗时
                // ——占位可见窗 ≈ ms（挂载同拍起
                // 算），与同步路的 ms=0 sync=1 行
                // 成对，逐面判「闪没闪、等哪层」。
                DiagLog.shared.log(.trace,
                    "IMG present \(key.diagTag) "
                    + "via=\(via) ms=\(ms) sync=0")
            }
            // 加载失败结果侧记行（批 C）：附件缺
            // 失/坏图不再只有空白占位无痕。
            if img == nil {
                // 同文去重（G7/G8）：列表滚动可批
                // 量失败，改投 logErrorOnce 只留首
                // 行、不进失败 toast 防冲掉真错误。
                DiagLog.shared.logErrorOnce(
                    failNote + (isSvg ? " fmt=svg" : ""))
            }
        }
        if Thread.isMainThread { work() }
        else { DispatchQueue.main.async(execute: work) }
    }
}


/// 背景视觉加载器（feat_bg_blur_adaptive_
/// veil）：全幅背景层专用——不自备取图管线，
/// 是 ImageLoader 单汇合点的下游派生者：原图
/// 获取（缓存探针/磁盘派生/附件解码/SVG 嗅探
/// 分流/回存/代际守卫）全在既有 ImageLoader
/// 内（恒背景桶），本类只订阅其发布、把成图
/// 呈 MediaDecode.bgVisual 派生为视觉产物再
/// 发布。派生物探针命中则同步直达（首帧即成
/// 图、不淡入——视图侧可见性由 visual 在位直
/// 派生）；原图加载失败则 visual 恒缺位（底
/// 色透出，与旧背景层失败语义一致）。实例随
/// fid 以 .id 重建、load 只呈一次。
final class BgVisualLoader: ObservableObject {
    @Published var visual: MediaDecode.BgVisual?
    private let plain = ImageLoader()
    private var sink: AnyCancellable?
    private var failSink: AnyCancellable?
    private var activeKey: ImageSourceKey?
    /// 冷载分段计时（fix_bg_first_entry_flash）：
    /// load 起点 / 原图到达点 / 派生落定点——
    /// BGTIME 行的数据源（plain 段 = 附件读 +
    /// 解码或磁盘派生直解；derive 段 = 模糊 +
    /// 亮度采样 + 两次跨队回主）。首入闪空的
    /// 窗口时长自此逐段可读、不靠估。
    private var loadStartAt: CFAbsoluteTime = 0
    private var plainAt: CFAbsoluteTime = 0
    /// 就绪收口（fix_bg_first_entry_flash）：
    /// loadAndSettle 的等待者——派生落定回
    /// visual、原图失败回 nil，只回一次、恒
    /// 主线程。呈现门（EditorTransitionHost
    /// 背景就绪门）据此把冷派生前移到转场之
    /// 前；背景层自身的 $visual 订阅路不变。
    private var settleWaiters:
        [(MediaDecode.BgVisual?) -> Void] = []
    private var settleFired = false

    init() {
        sink = plain.$image.sink {
            [weak self] img in
            guard let self, let img,
                  let key = self.activeKey
            else { return }
            self.plainAt = CFAbsoluteTimeGetCurrent()
            DispatchQueue.global(qos: .userInitiated)
                .async { [weak self] in
                    let v = MediaDecode.bgVisual(
                        for: key, plain: img)
                    DispatchQueue.main.async {
                        guard let self else { return }
                        self.visual = v
                        self.logTiming(visual: v)
                        self.fireSettle(v)
                    }
                }
        }
        failSink = plain.$failed.sink {
            [weak self] f in
            guard let self, f,
                  self.activeKey != nil
            else { return }
            self.logTiming(visual: nil)
            self.fireSettle(nil)
        }
    }

    /// 分段计时行（落定/失败各一行）：total =
    /// 异步窗口全长（旧形态下即转场首帧的空
    /// 态时长）；命中缓存的 total=0 行在 load
    /// 探针处记（见 load）。
    private func logTiming(
        visual v: MediaDecode.BgVisual?) {
        guard let key = activeKey, loadStartAt > 0
        else { return }
        let now = CFAbsoluteTimeGetCurrent()
        let total = Int((now - loadStartAt) * 1000)
        if v != nil {
            let plainMs = plainAt > 0
                ? Int((plainAt - loadStartAt) * 1000)
                : -1
            let deriveMs = plainAt > 0
                ? Int((now - plainAt) * 1000)
                : -1
            DiagLog.shared.log(.trace,
                "BGTIME \(key.diagTag) "
                + "plain=\(plainMs) "
                + "derive=\(deriveMs) "
                + "total=\(total)")
        } else {
            DiagLog.shared.log(.info,
                "BGTIME \(key.diagTag) failed=1 "
                + "total=\(total)")
        }
    }

    private func fireSettle(
        _ v: MediaDecode.BgVisual?) {
        let work = { [self] in
            guard !settleFired else { return }
            settleFired = true
            let waiters = settleWaiters
            settleWaiters = []
            for w in waiters { w(v) }
        }
        if Thread.isMainThread { work() }
        else {
            DispatchQueue.main.async(execute: work)
        }
    }

    func load(fileId: String, library: Library) {
        let key = ImageSourceKey(fileId: fileId,
                                 urlString: nil)
        activeKey = key
        loadStartAt = CFAbsoluteTimeGetCurrent()
        plainAt = 0
        if let hit = MediaDecode.cachedBgVisual(
            for: key) {
            visual = hit
            DiagLog.shared.log(.trace,
                "BGTIME \(key.diagTag) total=0 "
                + "via=cache")
            return
        }
        plain.load(fileId: fileId, urlString: nil,
                   library: library,
                   maxPixel: MediaDecode
                       .backgroundMaxPixel)
    }

    /// 就绪收口入口（呈现门的消费点）：与 load
    /// 同管线起载，派生落定回 visual、原图失
    /// 败回 nil；缓存命中在 load 内同步置
    /// visual、本入口即刻收口。completion 恒
    /// 主线程、只回一次。
    func loadAndSettle(
        fileId: String, library: Library,
        completion: @escaping
            (MediaDecode.BgVisual?) -> Void) {
        if settleFired {
            completion(visual)
            return
        }
        settleWaiters.append(completion)
        load(fileId: fileId, library: library)
        if let visual {
            fireSettle(visual)
        }
    }
}


/// 自检读面用图主色调（fix_image_card_load 两景
/// 的图身份判读）：1x1 绘制取平均色 hex——小图
/// 精确、大图近似，场景只用小夹具纯色图。
func imgToneHex(_ img: UIImage?) -> String {
    guard let img, let cg = img.cgImage else { return "" }
    var px: [UInt8] = [0, 0, 0, 0]
    let ctx = CGContext(
        data: &px, width: 1, height: 1,
        bitsPerComponent: 8, bytesPerRow: 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo
            .premultipliedLast.rawValue)
    guard let ctx else { return "" }
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: 1,
                            height: 1))
    return String(format: "%02x%02x%02x",
                  px[0], px[1], px[2])
}

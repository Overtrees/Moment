// 视频族（上帝文件拆分 B3 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。VideoHolder（播放器
// 持有/备源键控）+ InlinePlayerView（AVKit 承载）
// + VideoBlockView（视频块面）整段迁出。
import Foundation
import SwiftUI
import AVKit

final class VideoHolder: ObservableObject {
    @Published var player: AVPlayer?
    /// 已备源键（fix_image_card_load 键控化）：
    /// prepare 按当前源键比对，键变重备、同键
    /// 且 player 在位才跳过——取代旧 `player ==
    /// nil` 一次性守卫（fid 后到/换片永不重备）。
    var preparedKey: String?
    /// 自然比例（AUD-D-04）：Web <video> 宽
    /// 100%、高随内在比例（.blk-media 无比例
    /// 钳），旧形态块面恒 16:9 与之分叉（竖屏
    /// 视频信箱化）。prepare 备源后异步读轨道
    /// 自然尺寸回填，未定/读不到恒 16:9 兜底。
    @Published var aspect: CGFloat = 16 / 9
    /// 失败态（AUD-D-04）：空字节/坏 URL/写盘
    /// 失败/播放项异步失败旧形态恒呈待播占位、
    /// 与加载中不可分辨；现与 Diag 结果行成对
    /// 上屏（备源键变即复位）。
    @Published var failed = false
    /// 无源态（audit_full_20261129 D-2）：块无
    /// url/fileId 时旧形态落入与加载中同形的待
    /// 播占位（可播假象、无文案）；现独立成态
    /// 呈 media.video_no_src 文案面（Web 同形、
    /// 五语键齐备）。备源键变即复位。
    @Published var noSource = false
    /// 播放项失败观察句柄：键变重备时随新项
    /// 替换（旧句柄释放即注销观察）。
    var itemObservation: NSKeyValueObservation?
}

/// 视频呈现判读面注册表（diag_gaps_fill）：块
/// id → 活承载的 VideoHolder（弱持）。只由
/// VideoBlockView 在 onAppear/onDisappear 登
/// 记/注销；行面 video 键读时从活 holder 派生
/// 呈现态（封面/就绪/播放/缓冲/失败/无源）——
/// prepare 记行证备源、本注册表证活承载的实
/// 际呈现，与 IMG present/MdDisplayRegistry
/// 同构（判读面与呈现面分开、读态不改态）。
final class VideoPresentRegistry {
    static let shared = VideoPresentRegistry()

    private final class WeakHolder {
        weak var holder: VideoHolder?
        init(_ h: VideoHolder) { holder = h }
    }
    private var byBlock: [String:
        [ObjectIdentifier: WeakHolder]] = [:]

    func register(blockId: String,
                  holder: VideoHolder) {
        byBlock[blockId, default: [:]][
            ObjectIdentifier(holder)] =
            WeakHolder(holder)
    }

    func remove(blockId: String,
                holder: VideoHolder) {
        byBlock[blockId]?.removeValue(
            forKey: ObjectIdentifier(holder))
    }

    /// 块的活承载呈现态；无活承载回 nil。多
    /// 承载（同块多面）按进阶优先序收敛一值：
    /// failed > playing > buffering > ready >
    /// poster > nosource。
    func state(blockId: String) -> String? {
        guard let m = byBlock[blockId]
        else { return nil }
        var best: String?
        var bestRank = Int.max
        for w in m.values {
            guard let h = w.holder else { continue }
            let s = Self.derive(h)
            let r = Self.rank(s)
            if r < bestRank {
                bestRank = r
                best = s
            }
        }
        return best
    }

    private static func derive(
        _ h: VideoHolder) -> String {
        if h.failed { return "failed" }
        if h.noSource { return "nosource" }
        guard let p = h.player else {
            return "poster"
        }
        switch p.timeControlStatus {
        case .playing: return "playing"
        case .waitingToPlayAtSpecifiedRate:
            return "buffering"
        default: return "ready"
        }
    }

    private static func rank(_ s: String) -> Int {
        switch s {
        case "failed": return 0
        case "playing": return 1
        case "buffering": return 2
        case "ready": return 3
        case "poster": return 4
        default: return 5
        }
    }
}

/// 内嵌播放器面（本工具链 AVKit 的 SwiftUI VideoPlayer
/// 不可见，改用 AVPlayerViewController 承载，与 Web
/// <video controls> 等价）。
struct InlinePlayerView: UIViewControllerRepresentable {
    let player: AVPlayer

    func makeUIViewController(
        context: Context) -> AVPlayerViewController {
        let vc = AVPlayerViewController()
        vc.player = player
        vc.showsPlaybackControls = true
        vc.videoGravity = .resizeAspect
        // 状态栏媒体面登记（E 线数据判定优先）：
        // 视频帧无自有数据色（无海报亮度在册），
        // 登记为未知媒体——覆盖带区时引擎以数
        // 据色判定并带 px=media-unknown 分账，
        // 不渲染播放器图层树冒充采样（视频层
        // 离屏多回黑、假采样比数据回落更差）。
        StatusBarEngine.shared.registerMediaSource(
            owner: ObjectIdentifier(vc)) { [weak vc] ctx in
            guard let vc,
                  let hit = StatusBarMediaGeometry
                      .bandHit(view: vc.view,
                               bandH: ctx.bandH)
            else { return nil }
            return StatusBarMediaSample(
                coverage: hit.coverage,
                outcome: .failed(.noRaster),
                kind: "video")
        }
        return vc
    }

    static func dismantleUIViewController(
        _ vc: AVPlayerViewController,
        coordinator: ()) {
        StatusBarEngine.shared.unregisterMediaSource(
            owner: ObjectIdentifier(vc))
    }

    func updateUIViewController(
        _ vc: AVPlayerViewController, context: Context) {
        if vc.player !== player { vc.player = player }
    }
}

/// 视频块（Web 口径）：整幅视频面内嵌播放器（原生
/// VideoPlayer 即 Web <video controls> 的等价更优形
/// 态），自然比例（AUD-D-04：未定前 16:9 兜底）、
/// 圆角 22；备源/播放失败呈失败面、不再恒占位。
struct VideoBlockView: View {
    @ObservedObject var block: BlockState
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    var library: Library
    @StateObject private var holder = VideoHolder()
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .largeTitle)
    private var f40: CGFloat = 40
    // 无源/失败文案喂点（D-2/D-3）。
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13

    var body: some View {
        Group {
            if holder.failed {
                RoundedRectangle(cornerRadius: Radius.cardS)
                    // 占位面 = 卡面同源（fix_
                    // card_skeleton_face_
                    // color：同引 T.contentBg；
                    // 旧 borderSoft 退役）。
                    .fill(T.contentBg)
                    .aspectRatio(holder.aspect,
                                 contentMode: .fit)
                    .overlay {
                        VStack(spacing: 6) {
                            Image(systemName:
                                Icons.videoBadgeExclamationmark)
                                .font(FontFactory.font(size: f40, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                            // 失败面文案 + 点按重试
                            // （audit_full_20261129
                            // D-3）：旧形态仅图标、无
                            // 文案无重试，且 URL 源失
                            // 败后 prepare 守卫恒挡、
                            // 重进不自愈——失败面是死
                            // 角。点按清备源键重走
                            // prepare（与附件源 player
                            // 为 nil 时可重备同口径）。
                            Text(Lang.t("media.retry"))
                                .font(FontFactory.font(size: f13, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                    }
                    // P-06：失败面收为单一按钮元素。
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        holder.preparedKey = nil
                        prepare()
                    }
            } else if holder.noSource {
                RoundedRectangle(cornerRadius: Radius.cardS)
                    .fill(T.contentBg)
                    .aspectRatio(holder.aspect,
                                 contentMode: .fit)
                    .overlay {
                        Text(Lang.t("media.video_no_src"))
                            .font(FontFactory.font(size: f13, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
            } else if let player = holder.player {
                InlinePlayerView(player: player)
                    .aspectRatio(holder.aspect,
                                 contentMode: .fit)
                    .clipShape(RoundedRectangle(
                        cornerRadius: Radius.cardS))
            } else {
                RoundedRectangle(cornerRadius: Radius.cardS)
                    .fill(T.contentBg)
                    .aspectRatio(holder.aspect,
                                 contentMode: .fit)
                    .overlay {
                        Image(systemName: Icons.playCircleFill)
                            .font(FontFactory.font(size: f40, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
            }
        }
        .onAppear {
            prepare()
            // 呈现判读面登记（diag_gaps_fill）：
            // 活承载在位即入册、离场注销，行面
            // video 键据此读实态。
            VideoPresentRegistry.shared.register(
                blockId: block.id, holder: holder)
        }
        .onDisappear {
            VideoPresentRegistry.shared.remove(
                blockId: block.id, holder: holder)
        }
        // 源键变化重备（fix_image_card_load）：
        // 与图片面同病根治——块视图不重建时靠钩
        // 子再呈 prepare，键控在 prepare 内单点。
        .onChange(of: block.fileId) { _ in prepare() }
        .onChange(of: block.imageURL) { _ in prepare() }
    }

    private func prepare() {
        let key: String?
        if let s = (block.node["url"] as? String)
            ?? block.imageURL {
            key = "u:" + s
        } else if let fid = block.fileId {
            key = "f:" + fid
        } else {
            key = nil
        }
        if holder.preparedKey == key,
           holder.player != nil { return }
        holder.preparedKey = key
        holder.player = nil
        // 键变重备复位（AUD-D-04）：比例回 16:9
        // 兜底、失败态清、旧项观察随新项替换。
        holder.aspect = 16 / 9
        holder.failed = false
        holder.noSource = false
        holder.itemObservation = nil
        guard let key else {
            // 无源独立成态（D-2）：不再落入待播占位。
            holder.noSource = true
            DiagLog.shared.logOnce(
                "video:nosource", .info,
                "VIDEO prepare nosource（视频块无源）")
            return
        }
        if let s = (block.node["url"] as? String)
            ?? block.imageURL {
            guard let u = URL(string: s) else {
                // 静默出口一（AUD-E-05②）：URL 串
                // 在而不可解析——旧形态无痕无播放，
                // 现记结果行；批 3 起同步上失败面
                // （AUD-D-04）。
                DiagLog.shared.log(.warn,
                    "VIDEO prepare badurl key=\(key)")
                holder.failed = true
                return
            }
            let item = AVPlayerItem(url: u)
            holder.player = AVPlayer(playerItem: item)
            // 呈现环记行（diag_gaps_fill）：播
            // 放器就绪入面一行，与 prepare 行成
            // 对（备源 → 呈现），行面 video 键
            // 证活承载实态。
            DiagLog.shared.log(.trace,
                "VIDEO present key=\(key)")
            watchItem(item, key: key)
            resolveAspect(asset: AVURLAsset(url: u),
                          key: key)
            return
        }
        if let fid = block.fileId {
            let lib = library
            DispatchQueue.global(qos: .userInitiated).async {
                let data = lib.attachmentData(fid)
                // 静默出口二（AUD-E-05②）：附件缺
                // 失/空数据——旧形态照建 player 指
                // 空文件、播放死而无痕；现不建
                // player + 记行；批 3 起同步上失败
                // 面（AUD-D-04：空字节无失败态）。
                guard !data.isEmpty else {
                    DiagLog.shared.log(.warn,
                        "VIDEO prepare missing "
                        + "fid=\(fid) bytes=0 src=video")
                    DispatchQueue.main.async {
                        guard holder.preparedKey == key
                        else { return }
                        holder.failed = true
                    }
                    return
                }
                // 临时名扩展名（AUD-D-04）：旧形态
                // 恒名 .mov——按附件 MIME（清单类
                // 型面）派生真扩展名，派生不出回
                // .mov 兜底（播放按内容嗅探、名仅
                // 作提示，不影响可播性）。
                let ext = UTType(
                    mimeType: lib.attachmentTypes[fid]
                        ?? "")?
                    .preferredFilenameExtension ?? "mov"
                let path = NSTemporaryDirectory()
                    + "video-\(fid).\(ext)"
                do {
                    try data.write(
                        to: URL(fileURLWithPath: path))
                } catch {
                    // 静默出口三（AUD-E-05②）：写盘
                    // 失败——旧形态 try? 吞错、player
                    // 指不存在文件；现记行收口；批
                    // 3 起同步上失败面。
                    DiagLog.shared.log(.error,
                        "VIDEO prepare write "
                        + "fid=\(fid) -> error \(error)")
                    DispatchQueue.main.async {
                        guard holder.preparedKey == key
                        else { return }
                        holder.failed = true
                    }
                    return
                }
                DispatchQueue.main.async {
                    // 在途期间键已变（换片）则弃。
                    guard holder.preparedKey == key
                    else { return }
                    let url = URL(
                        fileURLWithPath: path)
                    let item = AVPlayerItem(url: url)
                    holder.player = AVPlayer(
                        playerItem: item)
                    // 呈现环记行（diag_gaps_
                    // fill）：同 URL 源口径。
                    DiagLog.shared.log(.trace,
                        "VIDEO present key=\(key)")
                    watchItem(item, key: key)
                    resolveAspect(
                        asset: AVURLAsset(url: url),
                        key: key)
                }
            }
        }
    }

    /// 自然比例回填（AUD-D-04）：异步读视频轨
    /// 自然尺寸（计 preferredTransform 旋转）回
    /// 主线程落 holder.aspect；在途期间键已变
    /// 则弃、读不到保持 16:9 兜底。
    private func resolveAspect(asset: AVAsset,
                               key: String) {
        let target = holder
        asset.loadValuesAsynchronously(
            forKeys: ["tracks"]) {
            var resolved: CGFloat?
            if let track = asset.tracks(
                withMediaType: .video).first {
                let size = track.naturalSize.applying(
                    track.preferredTransform)
                if size.height != 0 {
                    resolved = abs(size.width)
                        / abs(size.height)
                }
            }
            DispatchQueue.main.async {
                guard target.preparedKey == key,
                      let resolved, resolved > 0
                else { return }
                target.aspect = resolved
            }
        }
    }

    /// 播放项失败观察（AUD-D-04）：URL 源的
    /// 404/坏数据在 AVPlayerItem 异步转 failed，
    /// prepare 当场无从知——观察其 status，失
    /// 败即上失败面 + 记行（与备源失败同面）；
    /// 观察句柄存 holder、键变重备时替换注销。
    private func watchItem(_ item: AVPlayerItem,
                           key: String) {
        let target = holder
        holder.itemObservation = item.observe(
            \.status, options: [.new]
        ) { [weak target] item, _ in
            guard item.status == .failed,
                  let target else { return }
            DispatchQueue.main.async {
                guard target.preparedKey == key
                else { return }
                target.failed = true
                DiagLog.shared.log(.warn,
                    "VIDEO play failed key=\(key) src=video")
            }
        }
    }
}

// 附件异步导入管线（占位先行）：EditorModel 扩展。
extension EditorModel {
    /// 附件异步导入（占位先行+全链后台）：选中
    /// 即占位，拷贝（分块进度）→封面/比例→流式
    /// 入店全后台，完成主线程原位换真块；取消/
    /// 失败/切篇世代守卫，pending 不落盘。
    func startAttachImport(urls: [URL]) {
        for url in urls {
            let name = url.lastPathComponent
            let size = (try? url.resourceValues(
                forKeys: [.fileSizeKey]))?.fileSize ?? 0
            let ftype = (try? url.resourceValues(
                forKeys: [.contentTypeKey]))?.contentType
                ?? UTType(filenameExtension: url.pathExtension)
            let job = AttachImportJob(
                url: url, name: name, size: size,
                isVideo: ftype?.conforms(to: .movie) == true)
            pendingImports.append(job)
            DiagLog.shared.log(.info,
                "ATTACH import start \(name) \(size)B video=\(job.isVideo ? 1 : 0)")
            runAttachImport(job)
        }
    }

    func cancelAttachImport(_ job: AttachImportJob) {
        job.cancelled = true
        pendingImports.removeAll { $0 === job }
        DiagLog.shared.log(.info,
            "ATTACH import cancel \(job.name)")
    }

    func retryAttachImport(_ job: AttachImportJob) {
        job.failed = false; job.cancelled = false
        job.progress = nil
        runAttachImport(job)
    }

    private func runAttachImport(_ job: AttachImportJob) {
        let lib = library
        let itemId = item.id
        DispatchQueue.global(qos: .userInitiated).async {
            [weak self] in
            let t0 = Date()
            // 封面/比例先行（视频）：异步抽帧回填占位。
            if job.isVideo {
                let asset = AVURLAsset(url: job.sourceURL)
                if let track = asset.tracks(
                    withMediaType: .video).first {
                    let sz = track.naturalSize.applying(
                        track.preferredTransform)
                    if sz.height != 0 {
                        let a = abs(sz.width) / abs(sz.height)
                        DispatchQueue.main.async {
                            job.aspect = a
                        }
                    }
                }
                let gen = AVAssetImageGenerator(asset: asset)
                gen.appliesPreferredTrackTransform = true
                if let cg = try? gen.copyCGImage(
                    at: CMTime(seconds: 0.1,
                               preferredTimescale: 600),
                    actualTime: nil) {
                    let img = UIImage(cgImage: cg)
                    DispatchQueue.main.async {
                        job.poster = img
                    }
                }
            }
            if job.cancelled { return }
            // 流式入店（后台）：FFI 分块读源文件，
            // 进度以入店前拷贝段计量——源已是沙盒
            // 拷贝时直入店，不定环呈现。
            let fid = lib.storeAttachmentFileBackground(
                job.sourceURL, name: job.name)
            DispatchQueue.main.async {
                guard let self else { return }
                if job.cancelled {
                    DiagLog.shared.log(.info,
                        "ATTACH import done-after-cancel \(job.name) src=attach-import")
                    return
                }
                self.pendingImports.removeAll { $0 === job }
                guard let fid else {
                    job.failed = true
                    self.pendingImports.append(job)
                    DiagLog.shared.log(.error,
                        "ATTACH import failed \(job.name) src=attach-import")
                    return
                }
                lib.registerAttachmentName(fid, job.name)
                // 切篇守卫：任务归原篇，完成时模型
                // 已换篇则不串块（附件已入店可复用）。
                guard self.item.id == itemId else {
                    DiagLog.shared.log(.warn,
                        "ATTACH import drop cross-memo \(job.name) src=attach-import")
                    return
                }
                if job.isVideo {
                    self.addVideoBlock(fileId: fid)
                } else {
                    self.addAttachmentBlock(
                        fileId: fid, name: job.name,
                        size: job.size)
                }
                DiagLog.shared.log(.info,
                    "ATTACH import done \(job.name) ms=\(Int(Date().timeIntervalSince(t0) * 1000))")
            }
        }
    }

}

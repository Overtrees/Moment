// 块视图余族（上帝文件拆分 B9 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。ListBlockView + 画廊族
// （GalleryBlockView/GalleryTileDropDelegate）+
// MusicPillView + CardBlockView + 分享/附件族
// （ShareState/shareAttachmentFile/AttachmentRow/
// AttachmentBlockView）+ ImgTextBlockView 整段迁出。
import Foundation
import SwiftUI
import UIKit

// ── 列表块（Web 口径：• / N. 标记 + 子项逐项编辑，
// 嵌套列表缩进续排；回车续项、空项回车退出、段首退格
// 并项走 EditorModel 的列表口径） ──────────────────
struct ListBlockView: View {
    @ObservedObject var block: BlockState
    var editor: EditorModel
    var depth: Int = 0

    // 文字大小布局韧性（impl_dt_layout_resilience）：
    // 标记框宽与嵌套缩进与标记字（callout）同源缩放
    // ——定宽 20 在大字号下两位数标记溢出框外、定值
    // 缩进与标记错位；默认档逐值不变（20/19/22）。
    @ScaledMetric(relativeTo: .callout)
    private var markerW: CGFloat = 20
    @ScaledMetric(relativeTo: .callout)
    private var indentBullet: CGFloat = 19
    @ScaledMetric(relativeTo: .callout)
    private var indentOrdered: CGFloat = 22
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .callout)
    private var f16: CGFloat = 16

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(Array(block.itemStates.enumerated()),
                    id: \.element.id) { i, item in
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .top, spacing: 8) {
                        Text(marker(i))
                            .font(FontFactory.font(size: f16, weight: .regular))
                            .foregroundStyle(T.textMain)
                            .frame(width: markerW,
                                   alignment: .trailing)
                            .padding(.top, 3)
                        BlockTextView(
                            block: item, editor: editor,
                            listParent: block) {
                            block.nodeVersion += 1
                            editor.scheduleSave()
                        }
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                    }
                    if let nl = item.nestedList {
                        ListBlockView(block: nl, editor: editor,
                                      depth: depth + 1)
                            // 嵌套缩进（Web：ul 1.2em /
                            // ol 1.4em，线 1 #29；随标记
                            // 字同源缩放，见上 markerW 注）。
                            .padding(.leading,
                                     nl.type == "numbered-list"
                                        ? indentOrdered
                                        : indentBullet)
                    }
                }
            }
        }
    }

    private func marker(_ i: Int) -> String {
        if block.type == "numbered-list" {
            // 起始号走 EditorModel.listStart 单点
            // （audit_full_20261129 A-5）：旧形态直
            // 读 attrs 无 <1 钳制，异常存量呈现
            // 0./-1. 与模型运算分叉。
            return "\(editor.listStart(of: block) + i)."
        }
        return "•"
    }
}

// ── gallery / 卡片 / 视频 / 附件块 ─────────────────
struct GalleryBlockView: View {
    @ObservedObject var block: BlockState
    @ObservedObject var editor: EditorModel
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f18: CGFloat = 18
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .title2)
    private var f22: CGFloat = 22
    // 语义字体喂点（fix_dynamic_type_follow；
    // addBar 图标/文案用，fix_gallery_skeleton_spawn
    // 落码时漏声明、0.9.69 冒烟编译红后补齐）。
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15
    @ScaledMetric(relativeTo: .caption)
    private var f12: CGFloat = 12

    var items: [[String: Any]] {
        (block.node["attrs"] as? [String: Any])?["items"]
            as? [[String: Any]] ?? []
    }

    /// 瓦身份 = 项身份（fix_image_card_load）：
    /// 旧形态 ForEach 按 offset 定身份，换图/删
    /// 项/排序后瓦内 ItemImageView 按位存续、图
    /// 随位置不随项。现以项的 fileId/url 为键，
    /// 同图重复添加以出现序消歧（删其一时另一
    /// 张键变 → 视图重建重载，图仍对——正确性
    /// 优先于该退化例的零重载）；无图项回落位
    /// 键（退化项、实际不可达）。
    struct GalleryTileEntry: Identifiable {
        let key: String
        var id: String { key }
        let ix: Int
        let item: [String: Any]
    }

    private var tileEntries: [GalleryTileEntry] {
        var seen: [String: Int] = [:]
        return items.enumerated().map { ix, it in
            let base: String
            if let fid = it["fileId"] as? String {
                base = "f:" + fid
            } else if let u = (it["url"] as? String)
                ?? (it["src"] as? String) {
                base = "u:" + u
            } else {
                base = "o:\(ix)"
            }
            let n = seen[base, default: 0]
            seen[base] = n + 1
            return GalleryTileEntry(
                key: n == 0 ? base : base + "#\(n)",
                ix: ix, item: it)
        }
    }

    /// 网格间距（单一令牌 MediaGeom.gap）：旧两
    /// 态派生（有图 4 / 空态 6，fix_lift_spacing
    /// 对 Web .gallery-grid/.gallery-empty 的逐
    /// 值移植）已随 2026-11-28 卡内几何改判统一
    /// 为 4——两端同规、Web --media-gap 同值，
    /// 两态同缝（fix_native_gallery_batch.md）。
    private var gridGap: CGFloat { MediaGeom.gap }

    /// 本块卡编辑态（追加入口呈现门与图瓦编
    /// 辑动作的共同前提，单点派生）。
    private var editing: Bool {
        editor.isCardEditing(block.id)
    }

    /// 有图态追加入口在位：只在卡编辑态露出
    /// ——非编辑态无追加入口，与空态占位瓦的
    /// 编辑态点按门同口径。入口形态 = 格网下
    /// 方整宽操作条（addBar），不入格网：图
    /// 瓦形入口（旧 addTile）在偶数张时独占
    /// 格网新行、366 高占位形与空态骨架瓦同
    /// 形，呈现为图卡下方另起一张空卡（用户
    /// 实报定性，fix_gallery_skeleton_spawn）
    /// ——格网只承载图片本体、追加入口独立
    /// 成条，瓦角位计数恒 = items.count。
    private var addEntryShown: Bool {
        editing && !items.isEmpty
    }

    /// 瓦按位取角（内角规矩）：只有网格外轮廓四角
    /// 取 cardS、瓦与瓦的交界角一律直角（用户
    /// 2026-11-27 裁定，含 gallery）。
    private func tileCorners(_ ix: Int,
                             _ count: Int) -> CornerRect {
        let col = ix % 2, row = ix / 2
        let lastRow = (count - 1) / 2
        return CornerRect(
            tl: row == 0 && col == 0 ? Radius.cardS : 0,
            tr: row == 0 && col == 1 ? Radius.cardS : 0,
            bl: row == lastRow && col == 0
                ? Radius.cardS : 0,
            br: row == lastRow && col == 1
                ? Radius.cardS : 0)
    }

    var body: some View {
        // Web 口径：两列网格（间距 MediaGeom.gap）、
        // 瓦高固定 366 cover 裁切、圆角 22（线 1
        // #33——原先正方形瓦高差 200 量级）；点任
        // 一图进图片页；空图库出双占位瓦（高 366、
        // 同缝、标签随编辑态，#34；双底交替已随
        // fix_card_skeleton_face_color 退役——
        // 两瓦同引卡面变量 T.contentBg，图标/
        // 文案的 opacity 差为字形层、不属面色）。
        VStack(spacing: gridGap) {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: gridGap),
            GridItem(.flexible(), spacing: gridGap),
        ], spacing: gridGap) {
            if items.isEmpty {
                ForEach(0..<2, id: \.self) { ix in
                    tileCorners(ix, 2)
                        // 空瓦面 = 卡面同源
                        // （fix_card_skeleton_
                        // face_color：两瓦同引
                        // T.contentBg；旧双底交
                        // 替 fillSubtle/fill-
                        // Subtle2 退役——叠备忘
                        // 底成蓝灰 patch、与卡
                        // 面异色，用户实报）。
                        .fill(T.contentBg)
                        .frame(height: 366)
                        .overlay {
                            // 空态组合单点（fix_
                            // image_empty_state_
                            // overlap：图标 + 文案
                            // 纵向成组构成收口
                            // MediaEmptyState，本
                            // 面只供值——图标
                            // photo f18、文案 f11、
                            // 双瓦 opacity 差与三
                            // 分支文案逐值守恒）。
                            MediaEmptyState(
                                icon: Icons.photo,
                                iconSize: f18,
                                iconOpacity: ix == 0
                                    ? 0.4 : 0.3,
                                text: ix == 0
                                    ? (editor.isCardEditing(
                                        block.id)
                                        ? Lang.t("media.gallery_add")
                                        : Lang.t("media.edit_add_hint"))
                                    : Lang.t("media.gallery_multi"),
                                textSize: f11,
                                textOpacity: ix == 0
                                    ? 0.5 : 0.4)
                        }
                        // 图面命中单点（fix_image_
                        // area_tap_matrix）：分流经
                        // tapGalleryEmptyFace（编辑
                        // 态加图、常态惰性——旧本地
                        // 门内移分流单点）。蓝框线旧
                        // 空瓦 onTapGesture（isCard-
                        // Editing 门）0.9.71 组版不
                        // 回潮：同语义已由分流单点
                        // 承载。
                        .imageFaceHit(
                            tileCorners(ix, 2)) {
                            editor.tapGalleryEmptyFace(
                                block)
                        }
                }
            }
            ForEach(tileEntries) { e in
                galleryTile(ix: e.ix, item: e.item)
            }
        }
        .clipShape(RoundedRectangle(
            cornerRadius: Radius.cardS))
        .background {
            // 拾起框：格网整体即视觉面（Web 标记面口
            // 径），半径 = 瓦圆角（Radius.cardS 同源）。
            if editor.draggingId == block.id {
                LiftFrame(faceRadius: Radius.cardS)
            }
        }
        if addEntryShown {
            addBar
        }
        }
    }

    /// 有图态追加入口（卡编辑态）：格网下方整
    /// 宽操作条，最小高 44（装文字容器生长式、
    /// DT36 口径）——形态为操作条而非图瓦：
    /// 不占格网行、不与空态骨架瓦同形
    /// （fix_gallery_skeleton_spawn）。点按复
    /// 用空态占位瓦的同一对赋值直达 add 消费
    /// 链（galleryPickBlockId +
    /// showGalleryAddPicker 两写，CardEdit
    /// Sheets 消费、applyGalleryAdd 追加语
    /// 义、模型层零改动）。
    private var addBar: some View {
        HStack(spacing: 6) {
            Image(systemName: Icons.photo)
                .font(FontFactory.font(size: f15, weight: .regular))
            Text(Lang.t("media.gallery_add"))
                .font(FontFactory.font(size: f12, weight: .regular))
        }
        .foregroundStyle(T.textSecondary)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 44)
        // 操作条面随空瓦同收卡面变量（fix_
        // card_skeleton_face_color：条与空瓦
        // 同属画廊块未成图呈现面族、同引
        // T.contentBg；旧 fillSubtle 退役）。
        .background(T.contentBg, in:
            RoundedRectangle(
                cornerRadius: Radius.cardS))
        // 图面命中单点（fix_image_area_tap_
        // matrix）：分流经 tapGalleryAddFace。
        .imageFaceHit(RoundedRectangle(
            cornerRadius: Radius.cardS)) {
            editor.tapGalleryAddFace(block)
        }
    }

    /// 单瓦：常态点瓦进图片页、编辑态点瓦换图（既
    /// 有口径不动）；F-14 编辑态增补——右上删项角
    /// 标（overlay 独立命中、不与瓦面点按叠触发）
    /// 与长按拖拽排序。排序不复用 DragPressEngine：
    /// 它是滚动视图级的块行引擎、注册表以块为粒
    /// 度、无瓦级概念，泛化它等于重写三轮根治过的
    /// 仲裁层；故走 onDrag/onDrop 独立轻量路，且编
    /// 辑态下本行块拾起已退场（BlockRow.dragAllowed），
    /// 同一长按触点无竞抢方。
    @ViewBuilder
    private func galleryTile(ix: Int,
                             item it: [String: Any]) -> some View {
        let tile = GeometryReader { geo in
            ItemImageView(
                fileId: it["fileId"] as? String,
                urlString: (it["url"] as? String)
                    ?? (it["src"] as? String),
                library: editor.library)
                .frame(width: geo.size.width,
                       height: geo.size.height)
        }
        .frame(height: 366)
        .clipped()
        .clipShape(tileCorners(ix, items.count))
        // 图面命中单点（fix_image_area_tap_
        // matrix）：旧形态瓦上手势无命中形——
        // 成图态承载 ItemImageView 被动、整链
        // 无 contentShape，点按落空（与图块换
        // 承载回归同构）；现命中形由本声明恒
        // 供、分流经 tapGalleryTileFace。删项
        // 角标 overlay 自带手势在后、独立命中
        // 不叠触发（旧序不变）。蓝框线旧瓦
        // onTapGesture（isCardEditing 分流）
        // 0.9.71 组版不回潮：编辑态换该张语义
        // 已由分流单点承载。
        .imageFaceHit(tileCorners(ix, items.count)) {
            editor.tapGalleryTileFace(
                block, index: ix)
        }
        .overlay(alignment: .topTrailing) {
            if editing {
                Image(systemName: Icons.xmarkCircleFill)
                    .font(FontFactory.font(size: f22, weight: .regular))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(
                        .white, Color.black.opacity(0.55))
                    .padding(6)
                    .onTapGesture {
                        editor.applyGalleryRemove(
                            blockId: block.id, index: ix)
                    }
            }
        }
        if editing {
            tile
                .onDrag {
                    editor.galleryDragTileIndex = ix
                    return NSItemProvider(
                        object: "\(ix)" as NSString)
                }
                .onDrop(of: [.text],
                        delegate: GalleryTileDropDelegate(
                            target: ix, editor: editor,
                            blockId: block.id))
        } else {
            tile
        }
    }
}

/// 图库瓦拖拽排序的 drop 委托（F-14）：进入目标
/// 瓦即实时换位（跟随式），源位随换位链式跟进；
/// 落下收口排序会话（历史已在首动压栈）。载荷本
/// 身不读——源位经模型侧会话变量传递。
struct GalleryTileDropDelegate: DropDelegate {
    let target: Int
    let editor: EditorModel
    let blockId: String

    func dropEntered(info: DropInfo) {
        guard let src = editor.galleryDragTileIndex,
              src != target else { return }
        withAnimation(.easeInOut(duration: 0.18)) {
            editor.applyGalleryMove(blockId: blockId,
                                    from: src, to: target)
        }
        editor.galleryDragTileIndex = target
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }

    func performDrop(info: DropInfo) -> Bool {
        editor.endGalleryReorder()
        return true
    }
}

/// 音乐输入胶囊（Web MusicInputPill 口径）：单行 URL
/// 入口，粘出/回车即解析。原生以 TextField 承载（提示
/// 作文案占位，不入数据——Web 的 hint 是胶囊初始内容、
/// 提交时剥除，等价处理）。
struct MusicPillView: View {
    @ObservedObject var editor: EditorModel
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    var block: BlockState
    @StateObject private var state = PillState()
    @FocusState private var fieldFocus: Bool
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14

    final class PillState: ObservableObject {
        @Published var text = ""
    }

    var body: some View {
        HStack(spacing: 8) {
            TextField("", text: Binding(
                get: { state.text },
                set: { newValue in
                    state.text = newValue
                    // 粘入即检：含可提 URL 立即解析
                    // （Web 输入复检同口径）。
                    if EditorModel.extractCardURL(
                        newValue) != nil {
                        editor.submitMusicInput(
                            block, rawText: newValue)
                    }
                }),
                prompt: Text(Lang.t("media.music_paste_hint"))
                    .foregroundColor(T.textSecondary))
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .keyboardType(.URL)
                .submitLabel(.go)
                .focused($fieldFocus)
                .onSubmit {
                    editor.submitMusicInput(
                        block, rawText: state.text)
                }
                .onChange(of: editor.focusMusicId) { id in
                    // 斜杠 musicCard 落点：焦点落胶囊本身。
                    if id == block.id {
                        fieldFocus = true
                        editor.focusMusicId = nil
                    }
                }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .glassControl(radius: Radius.pill)
    }
}

struct CardBlockView: View {
    @ObservedObject var block: BlockState
    @ObservedObject var editor: EditorModel
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.openURL) private var openURL
    // M30：减弱动态效果时骨架不脉冲（恒常态）。
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @StateObject private var pulse = PulseState()

    final class PulseState: ObservableObject {
        @Published var on = false
    }

    var library: Library { editor.library }

    // 卡数据在 node 顶层 url + meta{title,subtitle,cover,
    // source}（core 口径）；attrs 读法只对旧形兜底。
    var meta: [String: Any] {
        block.node["meta"] as? [String: Any] ?? [:]
    }
    var cardURL: String {
        (block.node["url"] as? String) ?? ""
    }
    var status: String {
        block.node["status"] as? String ?? ""
    }
    var isMusic: Bool { block.type == "musicCard" }
    var title: String { meta["title"] as? String ?? "" }
    var cover: String {
        let c = (meta["cover"] as? String)
            ?? (meta["image"] as? String) ?? ""
        if c.hasPrefix("data:") { return c }
        let raw = EditorModel.extractCardURL(c) ?? ""
        // QQ 音乐封面升分辨率（Web proxy_img 同口
        // 径、构成单点 CardCoverURL.upgradeQQ）：
        // /meta 回的 T002R300x300 直用在 2.4:1 整
        // 宽封面盒上约 3.6 倍放大而糊，尺寸段升
        // 800 与 Web 逐字节同果（fix_qq_music_
        // cover_blur）；非 QQ 形态逐字节不变。
        let u = CardCoverURL.upgradeQQ(raw)
        // mzstatic 封面归一（Web proxy_img 同口径）：
        // Apple 的 og 图是带大面积透明留白的画布、艺
        // 术图只占中心一小块（他平台为紧图、独 Apple
        // 中招，用户实证）；尺寸段改 600x600bb 取紧
        // 方图后再满幅裁切。
        if u.contains("mzstatic.com") {
            return u.replacingOccurrences(
                of: #"\d+x\d+bb\."#,
                with: "600x600bb.",
                options: .regularExpression)
        }
        return u
    }
    var host: String {
        guard let u = URL(string: cardURL),
              let h = u.host else { return "" }
        return h.hasPrefix("www.") ? String(h.dropFirst(4)) : h
    }

    var body: some View {
        // 面型判别收口 CardFace.derive 单点（补丁
        // 债偿还批二 A-2）：本 switch 只按面型选
        // 子视图，判别序不在此重写（旧 if 链与拾
        // 起面派生各持一份判据的形态已退役）。
        Group {
            switch block.cardFace {
            case .fileRow:
                // 带 fileId 的音乐卡 = 音频附件，走文件行。
                fileRow
            case .skeleton:
                skeleton
            case .errorCard:
                errorCard
            case .inputPill:
                // input 胶囊（Web 状态机同位：标题判
                // 定之前；批 K F7——此前无此分支，
                // input 态音乐块整块隐形）。行分发已
                // 先行把 input 态送 MusicPillView，本
                // 支为卡视图本体被直达时的同面兜底。
                inputPill
            case .readyCard:
                readyCard
            case .errCard:
                errCard
            case .urlPill:
                urlPill
            case .emptyPill:
                // 空态胶囊（Web 状态机末支；批 K
                // F7——此前落 EmptyView 整块隐形）。
                // 此支只达音乐卡（链接卡已被 errCard
                // 截走、有 URL 已被 urlPill 截走）。
                emptyPill
            case .singleImage, .plainNote:
                // 附件专属面型，音乐/链接卡派生不达。
                EmptyView()
            }
        }
    }

    // ── ready 卡（Web .link-card-block 口径） ──────
    private var readyCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !cover.isEmpty {
                // 封面整幅出血（Web .lkc-cover 口径）：
                // 2.4:1 盒定几何、图满幅 cover、直角
                // （卡面裁外角）。
                GeometryReader { geo in
                    // bottomSeam（fix_card_zone_
                    // divider）：封面占位态底缘
                    // 与文区接缝恒挂分割线。
                    ItemImageView(fileId: nil,
                                  urlString: cover,
                                  library: library,
                                  anchorScope: "link",
                                  bottomSeam: true)
                        .frame(width: geo.size.width,
                               height: geo.size.height)
                }
                .aspectRatio(2.4, contentMode: .fit)
                // 封面子面按位取角（贴顶只圆上角、
                // 与正文交界直角，内角规矩）。
                .clipShape(CornerRect(tl: Radius.cardL,
                                      tr: Radius.cardL))
                // 封面未成图衬底 = 卡面同源
                // （fix_card_skeleton_face_
                // color：与卡面 contentCard
                // 同引 T.contentBg；旧
                // borderSoft 衬底退役）。
                .background(T.contentBg)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    // 粗体经 FontFactory 按系统
                    // legibility 派生（audit_full_
                    // 20261129 D-1：卡标题/重试钮三
                    // 处旧形态直填 .system .bold 绕
                    // 工厂、与全 App 字重面脱钩，同
                    // 文件 AttachmentRow 已收口形）。
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineSpacing(f14 * 0.4)
                    .lineLimit(2)
                if !subtitleText.isEmpty {
                    Text(subtitleText)
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                        .lineSpacing(f12 * 0.3)
                        .lineLimit(2)
                        .padding(.top, 3)
                }
                sourceRow
                    .padding(.top, 4)
            }
            .padding(.horizontal, 14)
            .padding(.top, cover.isEmpty ? 10 : 6)
            .padding(.bottom, 12)
        }
        .contentCard(radius: Radius.cardL)
        .contentShape(Rectangle())
        .onTapGesture { openCard() }
    }

    private var subtitleText: String {
        // 副标题只认 meta.subtitle（Web 口径，description
        // 不兜底）；哔哩哔哩链接卡不显示副标题。
        let s = meta["subtitle"] as? String ?? ""
        if !isMusic, isBilibili { return "" }
        return s
    }

    /// 哔哩哔哩判定（Web is_bilibili 全式，批 K
    /// F10）：所示来源 == 哔哩哔哩，或 type=video
    /// 且 URL 含 bilibili/b23.tv——此前只判来源，
    /// 来源为空、host 兜底 b23.tv 的视频卡会多显
    /// 一行副标题。sourceText 与 Web shown_source
    /// 同链（source→siteName→host）。
    private var isBilibili: Bool {
        if sourceText == "哔哩哔哩" { return true }
        guard (meta["type"] as? String) == "video"
        else { return false }
        return cardURL.contains("bilibili")
            || cardURL.contains("b23.tv")
    }

    private var sourceText: String {
        if isMusic {
            let s = meta["source"] as? String ?? ""
            return s.isEmpty ? Lang.t("media.music") : s
        }
        let s = (meta["source"] as? String)
            ?? (meta["siteName"] as? String) ?? ""
        return s.isEmpty ? host : s
    }

    private var sourceIcon: String {
        if isMusic { return Icons.musicNote }
        switch meta["type"] as? String {
        case "music": return Icons.musicNote
        case "video": return Icons.playRectangle
        default: return Icons.link
        }
    }

    private var sourceRow: some View {
        HStack(spacing: 5) {
            Image(systemName: sourceIcon)
                .font(FontFactory.font(size: f12, weight: .regular))
            Circle()
                .fill(T.textSecondary.opacity(0.4))
                .frame(width: 3, height: 3)
            Text(sourceText)
                .font(FontFactory.font(size: f11, weight: .regular))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .foregroundStyle(T.textSecondary)
    }

    // ── link-card 无标题 err 卡（Web 口径） ────────
    private var errCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(host.isEmpty ? cardURL : host)
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.textMain)
                .lineLimit(2)
            HStack(spacing: 5) {
                Image(systemName: Icons.link)
                    .font(FontFactory.font(size: f12, weight: .regular))
                Circle()
                    .fill(T.textSecondary.opacity(0.4))
                    .frame(width: 3, height: 3)
                Text(cardURL)
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .foregroundStyle(T.textSecondary)
            .padding(.top, 4)
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentCard(radius: Radius.cardL)
        .contentShape(Rectangle())
        .onTapGesture { openCard() }
    }

    // ── 音乐 loading 骨架（封面 + 三行，整体脉冲） ──
    private var skeleton: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 骨架封面子面按位取角（贴顶只圆上角、
            // 交界直角，内角规矩）。封面 = 图区
            // 占位面、随卡面变量（fix_card_
            // skeleton_face_color 改判
            // T.contentBg）；下方三行为字形占位
            // （面上的线条、非面本身）保留
            // T.borderSoft——与面同色则骨架不
            // 可见，定性见该批报告。
            CornerRect(tl: Radius.cardL, tr: Radius.cardL)
                .fill(T.contentBg)
                .aspectRatio(2.4, contentMode: .fit)
                // 接缝分割线（fix_card_zone_
                // divider）：骨架封面（图区占
                // 位面）与下方字形线条区同卡
                // 面无界——封面底缘（既有接
                // 缝裁切点）恒挂发丝线、供色
                // T.borderSoft 单点（与三线
                // 同令牌，SK89-5 计数随本批
                // 改判 3→4）。
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(T.borderSoft)
                        .frame(height: 0.5)
                }
            GeometryReader { geo in
                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(T.borderSoft)
                        .frame(width: geo.size.width * 0.75,
                               height: 12)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(T.borderSoft)
                        .frame(width: geo.size.width * 0.50,
                               height: 12)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(T.borderSoft)
                        .frame(width: geo.size.width * 0.35,
                               height: 12)
                }
            }
            .frame(height: 52)
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
        .contentCard(radius: Radius.cardL)
        .opacity(pulse.on ? 0.55 : 1)
        .onAppear {
            // M22 脉冲周期对齐 Web（1.4s ease-in-out
            // alternate，此前 0.7 单程快了一倍）。M30：
            // 减弱动态效果时不启动脉冲。
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 1.4)
                    .repeatForever(autoreverses: true)) {
                    pulse.on = true
                }
            }
        }
    }

    // ── 音乐 error 卡（图标 + URL + 重试钮） ───────
    private var errorCard: some View {
        HStack(spacing: 10) {
            Image(systemName: Icons.musicNote)
                .font(FontFactory.font(size: f20, weight: .regular))
                .foregroundStyle(T.textMain)
            // URL 本身可点开（Web error 卡锚口径，
            // 批 K F8）：openCard 内含 http(s) 前缀
            // 闸，与 Web safe_http_url 白名单降级
            // 等价（不过闸则点按无动作）；卡面其余
            // 部分不挂手势（Web cursor default）。
            Text(cardURL)
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture { openCard() }
            Button {
                var n = block.node
                n["status"] = "loading"
                block.node = n
                block.nodeVersion += 1
                editor.scheduleSave()
                editor.startResolveCard(block)
            } label: {
                Text(Lang.t("media.retry"))
                    .font(FontFactory.font(size: f13, weight: .bold))
                    .foregroundStyle(T.accent)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 44)
                    .background(T.fillHoverStrong,
                                in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .contentCard(radius: Radius.cardL)
    }

    // ── 音乐 input 胶囊（Web .music-input-pill：───
    // padding 12/18、radius 999、glass-control 底、
    // 14 号主色、纯文本无图标） ───────────────────
    private var inputPill: some View {
        Text(Lang.t("media.music_paste_hint"))
            .font(FontFactory.font(size: f14, weight: .regular))
            .foregroundStyle(T.textMain)
            .lineLimit(1)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .glassControl(radius: Radius.pill)
    }

    // ── 音乐空态胶囊（Web .music-pill：图标 17 + ──
    // 点击粘贴提示，padding 12/16、glass-content
    // 底；Web 为纯呈现 div、无点按行为） ──────────
    private var emptyPill: some View {
        HStack(spacing: 10) {
            Image(systemName: Icons.musicNote)
                .font(FontFactory.font(size: f17, weight: .regular))
                .foregroundStyle(T.textMain)
            Text(Lang.t("media.music_click_hint"))
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentCard(radius: Radius.pill)
    }

    // ── 音乐兜底胶囊（有 URL 无标题/状态） ─────────
    // Web 同支口径（批 K F9）：URL 常显，status=
    // error 时其后并列注记（media.preview_unavail-
    // able 语言键）——此前以硬编码「预览不可用」
    // 替换 URL 文本，链接本体不可见。
    private var urlPill: some View {
        HStack(spacing: 10) {
            Image(systemName: Icons.musicNote)
                .font(FontFactory.font(size: f17, weight: .regular))
                .foregroundStyle(T.textMain)
            Text(cardURL)
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
                .lineLimit(1)
            if status == "error" {
                Text(Lang.t("media.preview_unavailable"))
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentCard(radius: Radius.pill)
        .contentShape(Rectangle())
        .onTapGesture { openCard() }
    }

    // ── 音频附件文件行 ───────────────────────────
    @StateObject private var shareState = ShareState()
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .caption)
    private var f12: CGFloat = 12
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .body)
    private var f17: CGFloat = 17
    @ScaledMetric(relativeTo: .title3)
    private var f20: CGFloat = 20

    private var fileRow: some View {
        let name = library.attachmentName(for: block.fileId)
            ?? (block.node["name"] as? String)
            ?? (block.node["title"] as? String)
            ?? Lang.t("media.audio")
        return AttachmentRow(icon: Icons.musicNote, name: name,
                             hint: Lang.t("media.music"),
                             wide: editor.columnsActive)
            .contentShape(Rectangle())
            .onTapGesture {
                if let fid = block.fileId {
                    shareAttachmentFile(
                        library: library, state: shareState,
                        fid: fid, name: name)
                }
            }
            .sheet(isPresented: Binding(
                get: { shareState.url != nil },
                set: { if !$0 { shareState.url = nil } })) {
                if let url = shareState.url {
                    ShareSheet(
                        url: url,
                        onComplete: shareState.shareCompletion)
                }
            }
    }

    private func openCard() {
        let s = cardURL
        guard s.hasPrefix("http://") || s.hasPrefix("https://"),
              let u = URL(string: s) else { return }
        openURL(u)
    }
}

final class ShareState: ObservableObject {
    @Published var url: URL?
    /// 本次分享的结局回调：share 发起方在设 url 前
    /// 一并写入，sheet 构建时透传 ShareSheet（批 K
    /// F4 的 ATT 结局打点通道）。
    var shareCompletion: ((Bool, Error?) -> Void)?
}

/// 附件分享发起（Web open_js_file 同口径，批 K
/// F4 单一实现，附件文件行与音频文件行共用）：
/// 字节为空 = 附件缺失——记 ATT missing 且不弹
/// 面（此前照样写出空文件弹分享面）；写盘失败
/// 记 ATT error、不弹面（此前 try? 吞错照弹）；
/// 弹面结局经完成回调记 shared/cancelled/error
/// （此前全程无打点）。
func shareAttachmentFile(library: Library,
                         state: ShareState,
                         fid: String, name: String) {
    DispatchQueue.global(qos: .userInitiated).async {
        let data = library.attachmentData(fid)
        guard !data.isEmpty else {
            DiagLog.shared.log(.warn,
                "ATT open \(fid) -> missing")
            return
        }
        let type = library.attachmentTypes[fid] ?? ""
        let meta = name
            + (type.isEmpty ? "" : " " + type)
            + " \(data.count)B"
        let safe = name.replacingOccurrences(
            of: "/", with: "_")
        let path = NSTemporaryDirectory() + safe
        do {
            try data.write(to: URL(fileURLWithPath: path))
        } catch {
            DiagLog.shared.log(.error,
                "ATT open \(fid) \(meta) "
                + "-> error \(error)")
            return
        }
        DispatchQueue.main.async {
            state.shareCompletion = { completed, error in
                if let error {
                    DiagLog.shared.log(.error,
                        "ATT open \(fid) \(meta) "
                        + "-> error \(error)")
                } else {
                    DiagLog.shared.log(.info,
                        "ATT open \(fid) \(meta) -> "
                        + (completed ? "shared"
                                     : "cancelled"))
                }
            }
            state.url = URL(fileURLWithPath: path)
        }
    }
}

/// 附件文件行（Web .attachment-file 口径）：内边距
/// 16/20、图标 26、名 14 中粗单行省略、右侧提示胶囊
/// （11 号次级字 + 强悬停底 + 2/10 内边距）。
struct AttachmentRow: View {
    var icon: String
    var name: String
    var hint: String
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .title2)
    private var f24: CGFloat = 24
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    /// 宽屏（spread）度量切换（Web 口径）：padding
    /// 14/12、gap 8；常态 20/16、gap 10。半径同走
    /// 宽屏变值：editor.css:726 宽屏段 .attachment-
    /// file 为 --radius-22（特异性 (0,3,0) 胜基础
    /// 32），经 Radius.attachmentFile 派生（S1「恒
    /// 32」裁断已被组版复核实证推翻，见 release_
    /// 0.9.54.md S1 节与 fix_attachment_radius_
    /// wide.md）。
    var wide: Bool = false

    var body: some View {
        HStack(spacing: wide ? 8 : 10) {
            Image(systemName: icon)
                .font(FontFactory.font(size: f24, weight: .regular))
                .foregroundStyle(T.textMain)
            Text(name)
                // 文件名字重：字重两档待裁项终裁
                // （用户 2026-11-29）归粗体（标题
                // 档），经工厂单点出口（legibility
                // 随系统派生，不写死 .bold 直填；
                // 锁 FW94-3）。
                .font(FontFactory.font(
                    size: f14,
                    weight: .bold))
                .foregroundStyle(T.textMain)
                .lineLimit(1)
            Spacer(minLength: 0)
            Text(hint)
                .font(FontFactory.font(size: f11, weight: .regular))
                .foregroundStyle(T.textSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 2)
                .background(T.fillHoverStrong, in: Capsule())
        }
        .padding(.horizontal, wide ? 14 : 20)
        .padding(.vertical, wide ? 12 : 16)
        .contentCard(radius: Radius.attachmentFile(wide: wide))
    }
}

struct AttachmentBlockView: View {
    @ObservedObject var block: BlockState
    @ObservedObject var editor: EditorModel
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    @StateObject private var shareState = ShareState()
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14

    var library: Library { editor.library }

    /// 文件行名单（fid, 显示名）：名 = 清单名优先、
    /// 节点名兜底、再 fid（Web 文件行口径——清单是
    /// 文件名真值源，节点名是导入时的快照）。判图
    /// 统一走 MemoItem.attIsImage（清单 MIME 优先、
    /// 名扩展兜底，含 svg/avif）——旧本地扩展名表
    /// （缺 svg/avif、无 MIME 面）已退役。
    var files: [(String, String)] {
        let attrs = block.node["attrs"] as? [String: Any] ?? [:]
        func displayName(_ fid: String,
                         _ nodeName: String?) -> String {
            library.attachmentNames[fid] ?? nodeName ?? fid
        }
        if let items = attrs["items"] as? [[String: Any]] {
            return items.compactMap { it in
                guard let fid = it["fileId"] as? String
                else { return nil }
                return (fid, displayName(
                    fid, it["name"] as? String))
            }
        }
        if let fid = attrs["fileId"] as? String {
            return [(fid, displayName(
                fid, attrs["name"] as? String))]
        }
        return []
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if block.cardFace == .singleImage,
               let first = files.first {
                // 图片附件（node.image）：整幅图呈现，圆角
                // 32，点按进图片页（Web 口径）。
                ItemImageView(fileId: first.0,
                              urlString: nil,
                              library: library,
                              anchorScope: "att")
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(
                        cornerRadius: Radius.cardL))
                    // 图面命中单点（fix_image_
                    // area_tap_matrix）：分流经
                    // tapAttachmentFace（恒图片页）。
                    // 命中形随裁形（audit_full_
                    // 20261129 D-9）：旧形态 Rectangle
                    // 使圆角外不可见四角仍可点。
                    .imageFaceHit(RoundedRectangle(
                        cornerRadius: Radius.cardL)) {
                        editor.tapAttachmentFace(
                            fileId: first.0,
                            name: first.1)
                    }
            } else {
                ForEach(files, id: \.0) { fid, name in
                    AttachmentRow(
                        icon: Icons.paperclip,
                        name: name, hint: Lang.t("list.open"),
                        wide: editor.columnsActive)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            // 图片类文件进图片页，其余走
                            // 分享（Web 文件行分发口径）：
                            // 判图走 attIsImage 单一口径
                            // （清单 MIME 优先、svg/avif
                            // 在名扩展集内）。
                            if MemoItem.attIsImage(
                                name: name,
                                type: library
                                    .attachmentTypes[fid]) {
                                editor.presentImagePage(
                                    fileId: fid,
                                    urlString: nil,
                                    name: name)
                            } else {
                                shareAttachmentFile(
                                    library: library,
                                    state: shareState,
                                    fid: fid, name: name)
                            }
                        }
                }
                if files.isEmpty {
                    Text(Lang.t("media.att_none"))
                        .font(FontFactory.font(size: f14, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { shareState.url != nil },
            set: { if !$0 { shareState.url = nil } })) {
            if let url = shareState.url {
                ShareSheet(
                    url: url,
                    onComplete: shareState.shareCompletion)
            }
        }
    }

    // 单图判别（Web 口径：node.image == true 的单
    // 文件附件整幅呈现、多文件仍走文件行）已收口
    // CardFace.derive 单点（补丁债偿还批二 A-2：
    // body 首支以 cardFace == .singleImage 判），
    // 本地单图私有判别已删。
}

struct ImgTextBlockView: View {
    @ObservedObject var block: BlockState
    @ObservedObject var editor: EditorModel
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    @StateObject private var ui = ImgTextUI()
    @StateObject private var loader = ImageLoader()
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .title2)
    private var f24: CGFloat = 24
    // 空态图标量测（audit_full_20261129 D-6）：
    // 行空态 camera 30 / 卡空态 camera 15（Web
    // blocks.rs 同值）。
    @ScaledMetric(relativeTo: .title2)
    private var f30: CGFloat = 30
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13

    final class ImgTextUI: ObservableObject {
        @Published var editing = false
        @Published var draft = ""
    }

    var body: some View {
        Group {
            if block.type == "imgTextCard" {
                // Web .img-text-card 口径：圆角 22 内容
                // 卡，上图（整幅、高上限 468）下文（内边
                // 距 12/14、14 号、行高 1.7）。
                VStack(alignment: .leading, spacing: 0) {
                    imageArea
                    textLabel
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                }
                // 卡宽恒满栏（Web .img-text-card
                // 块级 width 口径）：旧形态卡宽随
                // 图区 fit 尺寸走、竖图被高钳反算
                // 缩宽（真机约 78%、右侧露页底
                // 空带），收口于此（fix_imgtext-
                // card_fill_corners.md）。
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .contentCard(radius: Radius.cardS)
            } else {
                // Web .img-text-row 口径：左图占半幅整高、
                // 右文 10/14 内边距、14 号行高 1.7、最多
                // 6 行；整卡高 181–196。
                GeometryReader { geo in
                    HStack(spacing: 10) {
                        rowImageFace(
                            width: geo.size.width * 0.5,
                            height: geo.size.height)
                        textLabel
                            .lineLimit(6)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            // 文本盒整高、文贴顶（Web
                            // .itr-text 口径）：旧实现
                            // 文块在半幅内垂直居中、上
                            // 下留白悬空（截图一实证，
                            // fix_lift_spacing.md）。
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity,
                                   alignment: .topLeading)
                    }
                }
                .frame(height: 188)
                .contentCard(radius: Radius.cardS)
            }
        }
        .onAppear {
            loader.load(fileId: block.fileId,
                        urlString: block.imageURL,
                        library: editor.library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        // 源键变化重呈 loader（fix_image_card_
        // load）：建卡时无图、点图区经 replace 流
        // 塞 fid——靠此钩 + 闸门键控当场出图，旧
        // 形态图区恒灰占位。
        .onChange(of: block.fileId) { _ in
            loader.load(fileId: block.fileId,
                        urlString: block.imageURL,
                        library: editor.library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        .onChange(of: block.imageURL) { _ in
            loader.load(fileId: block.fileId,
                        urlString: block.imageURL,
                        library: editor.library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
        .onChange(of: block.imgTextEditSignal) { _ in
            ui.draft = block.text
            ui.editing = true
        }
        // 图文卡图面注册面（fix_image_card_
        // skeleton_flash 补面：此前图文卡无注册
        // 面、重进首帧判读无从取证；与 image.
        // block 同键集）。
        .background(UITestAnchor(providesFrame: false) {
            UITestSurfaceEntry(
                id: "image.imgtext", kind: "image",
                instance: block.id,
                state: [
                    "fid": { block.fileId ?? "" },
                    "url": { block.imageURL ?? "" },
                    "hasImage": {
                        loader.image != nil
                            ? "true" : "false"
                    },
                    "failed": {
                        loader.failed ? "true" : "false"
                    },
                    "viaCache": {
                        loader.viaCache ? "true" : "false"
                    },
                    "via": { loader.resolvedVia },
                    "sync": {
                        loader.syncDirect
                            ? "true" : "false"
                    },
                    "tone": { imgToneHex(loader.image) },
                ])
        })
        .sheet(isPresented: Binding(
            get: { ui.editing },
            set: { ui.editing = $0 })) {
            NavigationStack {
                TextEditor(text: Binding(
                    get: { ui.draft },
                    set: { ui.draft = $0 }))
                    .padding(12)
                    .navigationTitle(Lang.t("sheet.imgtext_title"))
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(Lang.t("action.cancel")) { ui.editing = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button(Lang.t("action.save")) {
                                block.node["text"] = ui.draft
                                block.text = ui.draft
                                editor.scheduleSave()
                                ui.editing = false
                            }
                        }
                    }
            }
        }
    }

    /// 图文行图半（fix_image_area_tap_matrix）：
    /// 四态（成图/加载/失败/空）共用同一容器与
    /// 命中——旧形态只有成图分支挂手势，加载与
    /// 空占位分支无处理：编辑态点占位落到编辑
    /// 器容器退出手势、无图选不了图（用户实
    /// 报），加载/失败同死。现四态内容只作前景
    /// 入同一 ZStack，命中形与点按由面根
    /// imageFaceHit 单点声明、分流经 tapImg-
    /// TextFace（卡形态同入口）。视觉逐项保
    /// 持：成图 AnimImageView fill 整幅、占位
    /// + photo 图标，贴左只圆左角（按位取
    /// 角）。占位供色沿革：加载/失败 pressBg、
    /// 空 fillSubtle → fix_card_skeleton_
    /// face_color 改判全态同引卡面变量
    /// T.contentBg（与卡面 contentCard 同源）。
    private func rowImageFace(width: CGFloat,
                              height: CGFloat)
        -> some View {
        ZStack {
            if let img = loader.image {
                AnimImageView(
                    image: img,
                    mode: .scaleAspectFill)
            } else if block.fileId != nil
                        || block.imageURL != nil {
                CornerRect(tl: Radius.cardS,
                           bl: Radius.cardS)
                    .fill(T.contentBg)
            } else {
                Rectangle()
                    .fill(T.contentBg)
                // 空态组合单点（fix_image_
                // empty_state_overlap）：与
                // 卡形态同组构成收口 Media-
                // EmptyState——旧形态只有图
                // 标单层、无文案，与卡形态构
                // 成不一致且统一空态文案（门
                // 禁裁定）在行形态缺位，本批
                // 补齐：文案同卡形态状态感知
                // （编辑态「点击添加图片」/
                // 非编辑态「长按编辑添加」、
                // f13 同值）。图标与 Web 同
                // 形（D-6）：camera 30——更
                // 旧形态 photo 24，种类与尺
                // 寸均分叉；0.3 淡度守恒（旧
                // 形色值 alpha、本形组内
                // opacity，呈现等价）。
                MediaEmptyState(
                    icon: Icons.camera,
                    iconSize: f30,
                    iconOpacity: 0.3,
                    text: editor.isCardEditing(
                        block.id)
                        ? Lang.t("media.add_image")
                        : Lang.t("media.edit_add_hint"),
                    textSize: f13)
            }
        }
        .frame(width: width, height: height)
        .clipShape(CornerRect(tl: Radius.cardS,
                              bl: Radius.cardS))
        // 接缝分割线（fix_card_zone_divider）：
        // 无图态（成图支以外三态）图半与文区
        // 同引卡面变量后无界——图半右缘（既
        // 有接缝裁切点、与文交界的直角边）恒
        // 挂 0.5 发丝竖线、供色 T.borderSoft
        // 单点；成图态无线（以图边为界，与图
        // 文卡横线同式）。
        .overlay(alignment: .trailing) {
            if loader.image == nil {
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(width: 0.5)
            }
        }
        .imageFaceHit(Rectangle()) {
            editor.tapImgTextFace(block)
        }
    }

    private var textLabel: some View {
        Text(block.text.isEmpty ? Lang.t("sheet.view_full") : block.text)
            .font(FontFactory.font(size: f14, weight: .regular))
            .lineSpacing(f14 * 0.7)
            .foregroundStyle(block.text.isEmpty
                ? T.textSecondary : T.textMain)
            .frame(minHeight: 44, alignment: .topLeading)
            .contentShape(Rectangle())
            .onTapGesture {
                ui.draft = block.text
                ui.editing = true
            }
    }

    /// 图区单点（fix_imgtextcard_fill_corners）：
    /// 成图/加载/空态三态共用本容器——宽恒满
    /// 卡、高由各态自洽（成图 HeightCapped-
    /// Layout 同步派生 min(全宽自然高, 468)、
    /// 占位恒 160 = Web .itc-placeholder）、
    /// 接缝裁切只此一处（CornerRect 贴顶取
    /// 角、与文交界直角，内角规矩）。三态内
    /// 容一律前景层平铺（成图 AnimImageView
    /// fill、占位 Rectangle 填充 + 空态文案
    /// 居中），不再分支各写一份角值；空态旧
    /// 式 Text.background 出面与显式裁切的
    /// 栅格化交互使底角真机呈圆（≈13–17pt、
    /// 显式裁切一代未动，fix_lift_spacing.md
    /// 记机理 unknown），本批以「占位面改前
    /// 景填充 + 裁切收口容器单点」构造性退
    /// 役该出面方式（定案与分级见批报告）。
    /// 高度口径沿革：初版以背景 Geometry-
    /// Reader 量卡宽回写通道 + 首帧未量得
    /// 不钳高的兜底特例派生，用户
    /// 2026-11-28 18:50 补定「高度限制按原
    /// 有」后核查改 Layout 同步派生——首帧
    /// 即按容器宽出高、兜底特例与量测通道
    /// 一并退役（核查账见批报告沿革段）。
    private var imageArea: some View {
        ZStack {
            if let img = loader.image {
                // 动图承载（AUD-D-01）：fill 语
                // 义由 AnimImageView 复刻、GIF
                // 逐帧由 UIImageView 驱动。
                HeightCappedLayout(cap: 468) {
                    AnimImageView(image: img,
                                  mode: .scaleAspectFill)
                }
            } else {
                Rectangle()
                    // 占位面 = 卡面同源（fix_
                    // card_skeleton_face_
                    // color：卡面 contentCard
                    // 同引 T.contentBg；旧
                    // fillSubtle 灰 patch 退役）。
                    .fill(T.contentBg)
                    .frame(height: 160)
                    // 接缝分割线（fix_card_zone_
                    // divider）：无图态（空/加
                    // 载/失败同在本支）图区与文
                    // 区同引卡面变量后无界、用
                    // 户看不出哪边是图片占位
                    // （0.9.72 装机实报）——占
                    // 位底缘（既有接缝裁切点、
                    // 与文交界的直角边）恒挂
                    // 0.5 发丝线、供色走分隔线
                    // 令牌 T.borderSoft 单点；
                    // 成图态本支不达、无线（以
                    // 图边为界，Web 现行同式、
                    // 定案见该批报告）。
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(height: 0.5)
                    }
                    // 空态组合单点（fix_image_
                    // empty_state_overlap）：
                    // 图标 + 文案纵向成组收口
                    // MediaEmptyState——旧形
                    // 态图标在本 overlay 居中、
                    // 文案作 ZStack 直子级另行
                    // 居中，双层中心重合、图标
                    // 压文案正中（用户截图实
                    // 报），本形态自构成上退
                    // 役。图标存续沿革（audit_
                    // full_20261129 D-6）：Web
                    // 卡面 camera 15 + 文案——
                    // 更旧形态图区只有底色、图
                    // 标缺失（行形态同批对齐
                    // camera 30）。文案状态感
                    // 知（Web add_image_key 同
                    // 式）：卡编辑态点按确实加
                    // 图、示「点击添加图片」；
                    // 非卡编辑态点按惰性（统一
                    // 门禁、fix_image_edit_
                    // gate_uniform），示统一引
                    // 导键「长按编辑添加」。仅
                    // 真空态（无源）呈，加载/
                    // 失败态不入（同旧守卫）。
                    .overlay {
                        if block.fileId == nil
                            && block.imageURL == nil {
                            MediaEmptyState(
                                icon: Icons.camera,
                                iconSize: f15,
                                text: editor
                                    .isCardEditing(
                                        block.id)
                                    ? Lang.t("media.add_image")
                                    : Lang.t("media.edit_add_hint"),
                                textSize: f13)
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .clipShape(CornerRect(tl: Radius.cardS,
                              tr: Radius.cardS))
        // 图面命中单点（fix_image_area_tap_
        // matrix）：四态共用本声明、分流经
        // tapImgTextFace。旧形态此处有一道本地
        // 门（成图/空态才调分流、加载/失败门
        // 闭）——守恒自更早的三分支无手势形
        // 态，使加载/失败态点按恒不达（编辑态
        // 失败图不能重选、与图块口径分叉）；
        // 门退役后两态按同分流可达。
        .imageFaceHit(Rectangle()) {
            editor.tapImgTextFace(block)
        }
        // 换面动画（fix_card_edit_image_transi-
        // tions）：图区高由图比派生（钳 468）——
        // 加图/换图落图时 160 占位高与旧图高到
        // 新图高的变化走既有 0.2 easeInOut 动
        // 画（与承载内像素交叉淡化同拍），不塌
        // 不跳。键 = 当前图身份、无图为 nil。
        .animation(.easeInOut(duration: 0.2),
                   value: loader.image
                    .map(ObjectIdentifier.init))
    }
}

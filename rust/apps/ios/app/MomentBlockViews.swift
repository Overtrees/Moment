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
                            // 标记基线对齐首行正文基
                            // 线（偏移单点 Marks.list-
                            // MarkerTopOffset + 文本
                            // 承载 inset top 2）。
                            .padding(.top, 2 + Marks
                                .listMarkerTopOffset(
                                    font: FontFactory
                                        .uiFont(
                                            size: 16,
                                            weight: .regular,
                                            style: .callout),
                                    block: item))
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
    /// 双栏窄屏媒体限高（nil 瓦高现行 366）。
    @Environment(\.dualNarrowMediaCap)
    private var mediaCap: CGFloat?
    private var tileH: CGFloat { mediaCap ?? 366 }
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
                        .frame(height: tileH)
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
                        // P-06：空瓦仅编辑态可达（加图）。
                        .imageFaceA11y(
                            editor.isCardEditing(block.id)
                            ? Lang.t("media.gallery_add")
                            : nil)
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
        // 一次性手势提示触发点（impl_image_
        // gesture_hint，审计 P-09）：真空态且非
        // 卡编辑态时报到（编辑态内追加入口与文
        // 案已动作属实、无所教）；呈现/只出一次
        // 的裁决在 GestureHintCenter 单点。
        .gestureHintTrigger(
            .imageCard,
            enabled: items.isEmpty && !editing)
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
        // P-06：操作条（加图）补无障碍标签。
        .imageFaceA11y(Lang.t("media.gallery_add"))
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
        .frame(height: tileH)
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
        // P-06：画廊瓦补无障碍标签。
        .imageFaceA11y(Lang.t("a11y.image"))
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
                    // P-06：移除角标补标签 + 按钮特征。
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(
                        Lang.t("a11y.remove_image"))
                    .accessibilityAddTraits(.isButton)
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
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14

    final class PillState: ObservableObject {
        @Published var text = ""
        // 焦点态归状态盒（@State 宏插件缺失口径）。
        @Published var fieldFocus = false
    }

    var body: some View {
        HStack(spacing: 8) {
            ComposeTextField(
                text: Binding(
                    get: { state.text },
                    set: { newValue in
                        state.text = newValue
                        // 粘入即检：含可提 URL 立即
                        // 解析（Web 输入复检同口径）。
                        if EditorModel.extractCardURL(
                            newValue) != nil {
                            editor.submitMusicInput(
                                block, rawText: newValue)
                        }
                    }),
                placeholder: Lang.t(
                    "media.music_paste_hint"),
                fontSize: f14, keyboardType: .URL,
                autocapitalization: .none,
                autocorrection: false,
                returnKey: .go, focus: Binding(
                    get: { state.fieldFocus },
                    set: { state.fieldFocus = $0 }),
                src: "editor-card-field") {
                    editor.submitMusicInput(
                        block, rawText: state.text)
                }
                .onChange(of: editor.focusMusicId) { id in
                    // 斜杠 musicCard 落点：焦点落胶囊本身。
                    if id == block.id {
                        state.fieldFocus = true
                        editor.focusMusicId = nil
                    }
                }
        }
        // 卡内距收敛 14 + 满宽帧（与 CardBlock-
        // View inputPill 同面同值，面恒满行宽）。
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassControl(radius: Radius.pill,
                      face: .content)
    }
}

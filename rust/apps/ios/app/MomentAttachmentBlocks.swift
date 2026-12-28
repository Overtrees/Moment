// 分享/附件块视图族（上帝文件拆分第二轮二次拆分自
// MomentBlockViews.swift 迁出，纯搬移零行为变更）。
// ShareState + shareAttachmentFile + AttachmentRow +
// AttachmentBlockView + ImgTextBlockView 整段迁出。
import Foundation
import SwiftUI
import UIKit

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
                "ATT open \(fid) -> missing src=editor-attach")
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
                + "-> error \(error) src=editor-attach")
            return
        }
        DispatchQueue.main.async {
            state.shareCompletion = { completed, error in
                if let error {
                    DiagLog.shared.log(.error,
                        "ATT open \(fid) \(meta) "
                        + "-> error \(error) src=editor-attach")
                } else {
                    DiagLog.shared.log(.info,
                        "ATT open \(fid) \(meta) -> "
                        + (completed ? "shared"
                                     : "cancelled src=editor-attach"))
                }
            }
            state.url = URL(fileURLWithPath: path)
        }
    }
}

/// 附件文件行（Web .attachment-file 口径）：内边距
/// 16/20、图标 26、名 14 中粗单行省略、右侧提示胶囊
/// （11 号次级字 + 强悬停底 + 2/10 内边距）。
/// 卡内距收敛 14 的登记例外：本行单列 20 认 Web
/// .attachment-file 血统、双栏已 14（见 wide 注），
/// 不随音乐/链接卡面收敛，断言白名单登记此血统。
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
    /// 统一走 core attIsImage（清单 MIME 优先、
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
                    // P-06：附件图面以文件名为标签。
                    .imageFaceA11y(first.1)
            } else {
                ForEach(files, id: \.0) { fid, name in
                    AttachmentRow(
                        icon: Icons.paperclip,
                        name: name, hint: Lang.t("list.open"),
                        wide: editor.columnsActive)
                        // P-06：文件行收为单一按钮元素。
                        .accessibilityElement(
                            children: .combine)
                        .accessibilityAddTraits(.isButton)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            // 图片类文件进图片页，其余走
                            // 分享（Web 文件行分发口径）：
                            // 判图走 attIsImage 单一口径
                            // （清单 MIME 优先、svg/avif
                            // 在名扩展集内）。
                            if attIsImage(
                                name: name,
                                mimeType: library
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
    /// 双栏窄屏媒体限高（nil 图区现行钳 468）。
    @Environment(\.dualNarrowMediaCap)
    private var mediaCap: CGFloat?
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
                ComposeTextEditor(text: Binding(
                    get: { ui.draft },
                    set: { ui.draft = $0 }),
                    src: "editor-card-field")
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
        // 一次性手势提示触发点（impl_image_
        // gesture_hint，审计 P-09）：真空态且
        // 非卡编辑态时报到；裁决在 Gesture-
        // HintCenter 单点。
        .gestureHintTrigger(
            .imageCard,
            enabled: block.fileId == nil
                && block.imageURL == nil
                && !editor.isCardEditing(block.id))
        .imageFaceA11y(editor.faceA11yLabel(block))
    }

    private var textLabel: some View {
        Text(block.text.isEmpty ? Lang.t("sheet.view_full") : block.text)
            .font(FontFactory.font(size: f14, weight: .regular))
            .lineSpacing(f14 * 0.7)
            .foregroundStyle(block.text.isEmpty
                ? T.textSecondary : T.textMain)
            .frame(minHeight: 44, alignment: .topLeading)
            // P-06：说明文字点按编辑补按钮特征 + 提示。
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(Lang.t("a11y.tap_to_edit"))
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
                HeightCappedLayout(
                    cap: mediaCap ?? 468) {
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
        .imageFaceA11y(editor.faceA11yLabel(block))
        // 换面动画（fix_card_edit_image_transi-
        // tions）：图区高由图比派生（钳 468）——
        // 加图/换图落图时 160 占位高与旧图高到
        // 新图高的变化走既有 0.2 easeInOut 动
        // 画（与承载内像素交叉淡化同拍），不塌
        // 不跳。键 = 当前图身份、无图为 nil。
        .animation(.easeInOut(duration: 0.2),
                   value: loader.image
                    .map(ObjectIdentifier.init))
        // 一次性手势提示触发点（impl_image_
        // gesture_hint，审计 P-09）：真空态且
        // 非卡编辑态时报到；裁决在 Gesture-
        // HintCenter 单点。
        .gestureHintTrigger(
            .imageCard,
            enabled: block.fileId == nil
                && block.imageURL == nil
                && !editor.isCardEditing(block.id))
    }
}

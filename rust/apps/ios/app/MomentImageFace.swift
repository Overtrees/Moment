import SwiftUI

// ── 图区点按单点（fix_image_area_tap_matrix）──
// 复发模式根治：图区曾按状态分支各自手搓——有
// 图/加载/空占位/失败各一份视图，命中形与点按
// 只挂在部分分支上，任何承载或结构变更都能静
// 默打死一格且无断言发觉（前科：图块换 Anim-
// ImageView 承载后点按恒不达；图文行空占位点
// 按无反应、选不了图，用户 2026-11-28 实报）。
// 本文件收口两件事，图面此后只许经此两点：
//  1. 命中：imageFaceHit 修饰器——面根单点声
//     明 contentShape + 唯一 onTapGesture，形
//     状取各面自身裁形；状态内容（成图/加载/
//     失败/空）只作前景入同一容器，永不自带
//     手势。承载（AnimImageView 等被动视图）
//     永不承担命中。
//  2. 分流：ImageFaceRoute.resolve 纯函数单
//     点判（编辑态/源有无/空态口径三谓词），
//     各面入口（EditorModel 扩展）只把 route
//     映射到本面的呈现动作（选图器种类/图片
//     页），不再有面内自写门控。
// 命中投递本身不在桥证据面：本文件锁「声明在
// 位 + 分流同体」，真实 tap 达性归真机终判
// （plan_selftest_coverage §7 装机格）。

/// 图区点按分流结果：picker = 本面选/换图流
/// （呈现动作由各面入口按自身口径落）、page =
/// 图片页、none = 惰性（设计内无动作）。
enum ImageFaceRoute: Equatable {
    case picker
    case page
    case none

    /// 分流单点（三谓词）：
    /// - 卡编辑态恒 picker（换图/加图，既有口径）；
    /// - 常态有源恒 page（图片页）；
    /// - 常态无源按面口径：图块开选图器（斜杠
    ///   建空块当场塞图的既有路），图文/画廊空
    ///   瓦惰性（占位文案引导走编辑态，既有口径）。
    static func resolve(cardEditing: Bool,
                        hasSource: Bool,
                        emptyOpensPicker: Bool)
        -> ImageFaceRoute {
        if cardEditing { return .picker }
        if hasSource { return .page }
        return emptyOpensPicker ? .picker : .none
    }
}

/// 图面命中修饰器：命中形与点按入口的唯一声明
/// 点。形状由面根按自身裁形传入（Rectangle /
/// CornerRect / RoundedRectangle 皆既有先例）。
struct ImageFaceHit<S: Shape>: ViewModifier {
    let shape: S
    let onTap: () -> Void

    func body(content: Content) -> some View {
        content
            .contentShape(shape)
            .onTapGesture(perform: onTap)
    }
}

extension View {
    /// 图面根单点声明命中形 + 点按入口（四态共
    /// 用，见文件头）。非图面禁用——普通点按面
    /// 各有其既有接线，本修饰器只服务图区矩阵。
    func imageFaceHit<S: Shape>(
        _ shape: S,
        onTap: @escaping () -> Void
    ) -> some View {
        modifier(ImageFaceHit(shape: shape,
                              onTap: onTap))
    }
}

// ── 各面点按入口（与手指共用同一闭包：视图手
// 势与桥驱动面 editor.blockRow 的 tapFace/
// tapTile/tapEmptyTile/tapAddBar 动作同调本组
// 入口，UITest 单一来源规则）──
extension EditorModel {

    /// 点按留痕：route 与谓词逐次入 Diag——
    /// 「点按无反应」类实报自此有轨迹可查（哪
    /// 面、何态、判到哪路），不再靠猜。
    private func logFaceTap(_ kind: String,
                            _ route: ImageFaceRoute,
                            _ block: BlockState) {
        DiagLog.shared.log(.info,
            "IMG face tap \(kind) route=\(route) "
            + "edit="
            + (cardEditBlockId == block.id
                ? "1" : "0")
            + " block=\(block.id)")
    }

    /// 单图块图面（常态空源亦开选图器——既有
    /// 行级分流逐项等价：编辑态换图 / 常态空
    /// 加图 / 常态有源进图片页）。
    func tapImageBlockFace(_ block: BlockState) {
        let route = ImageFaceRoute.resolve(
            cardEditing: cardEditBlockId == block.id,
            hasSource: block.fileId != nil
                || block.imageURL != nil,
            emptyOpensPicker: true)
        logFaceTap("image", route, block)
        switch route {
        case .picker:
            replaceImageBlockId = block.id
            showReplacePicker = true
        case .page:
            presentImagePage(
                fileId: block.fileId,
                urlString: block.imageURL,
                name: block.node["name"] as? String)
        case .none:
            break
        }
    }

    /// 图文（卡 imgTextCard / 行 imageTextRow）
    /// 图区：两形态共用本入口（旧行形态本地
    /// tapImageArea 与卡形态同式、已并）。常态
    /// 无源惰性（既有口径）；加载/失败态旧被
    /// 门挡死、现按同分流可达（编辑态可重选、
    /// 常态有源进图片页——与图块口径一致）。
    func tapImgTextFace(_ block: BlockState) {
        let route = ImageFaceRoute.resolve(
            cardEditing: cardEditBlockId == block.id,
            hasSource: block.fileId != nil
                || block.imageURL != nil,
            emptyOpensPicker: false)
        logFaceTap(block.type, route, block)
        switch route {
        case .picker:
            replaceImageBlockId = block.id
            showReplacePicker = true
        case .page:
            presentImagePage(
                fileId: block.fileId,
                urlString: block.imageURL,
                name: block.node["name"] as? String)
        case .none:
            break
        }
    }

    /// 画廊瓦：编辑态换该张、常态进图片页（既
    /// 有口径）。退化项（无 fid/url、实际不可
    /// 达）resolve 出 .none 时仍开页——旧瓦点
    /// 按无条件开页、逐项等价。
    func tapGalleryTileFace(_ block: BlockState,
                            index: Int) {
        let items = (block.node["attrs"]
            as? [String: Any])?["items"]
            as? [[String: Any]] ?? []
        guard items.indices.contains(index)
        else { return }
        let it = items[index]
        let fid = it["fileId"] as? String
        let url = (it["url"] as? String)
            ?? (it["src"] as? String)
        let route = ImageFaceRoute.resolve(
            cardEditing: cardEditBlockId == block.id,
            hasSource: fid != nil || url != nil,
            emptyOpensPicker: false)
        logFaceTap("galleryTile", route, block)
        switch route {
        case .picker:
            galleryPickBlockId = block.id
            galleryReplaceIndex = index
            showGalleryReplacePicker = true
        case .page, .none:
            presentImagePage(
                fileId: fid, urlString: url,
                name: it["name"] as? String)
        }
    }

    /// 画廊空瓦：编辑态加图、常态惰性（既有口
    /// 径——旧手势在位、门在分流内）。
    func tapGalleryEmptyFace(_ block: BlockState) {
        let route = ImageFaceRoute.resolve(
            cardEditing: cardEditBlockId == block.id,
            hasSource: false,
            emptyOpensPicker: false)
        logFaceTap("galleryEmpty", route, block)
        if route == .picker {
            galleryPickBlockId = block.id
            showGalleryAddPicker = true
        }
    }

    /// 画廊操作条：仅卡编辑态呈现（呈现即门），
    /// 点按恒加图（既有口径）。
    func tapGalleryAddFace(_ block: BlockState) {
        logFaceTap("galleryAdd", .picker, block)
        galleryPickBlockId = block.id
        showGalleryAddPicker = true
    }

    /// 附件单图面：恒图片页（附件不入卡编辑
    /// 态、无选图语境，既有口径）。
    func tapAttachmentFace(fileId: String,
                           name: String?) {
        DiagLog.shared.log(.info,
            "IMG face tap attachment route=page "
            + "fid=\(fileId)")
        presentImagePage(fileId: fileId,
                         urlString: nil, name: name)
    }
}

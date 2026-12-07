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
//     点判（卡编辑态/源有无二谓词），各面入
//     口（EditorModel 扩展）只把 route 映射
//     到本面的呈现动作（选图器种类/图片
//     页），不再有面内自写门控。门禁语义
//     （fix_image_edit_gate_uniform，用户
//     2026-11-29 钉死）：添加/更新图片必须
//     先经长按菜单进入卡编辑态——非卡编辑
//     态点图面绝不开选图器（防误触设计本
//     身）；全图面严格统一、无面例外（图块
//     旧「斜杠建空块常态直达选图器」例外已
//     收口删除）。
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

    /// 分流单点（二谓词），全图面严格统一
    /// （fix_image_edit_gate_uniform）：
    /// - 卡编辑态恒 picker（添加/更新图片的
    ///   唯一入口——须先经长按菜单「编辑」进
    ///   入，防误触设计本身）；
    /// - 非卡编辑态：有源 page（看图），无源
    ///   恒 none——绝不开选图器、不进任何添
    ///   加路径，无面例外（图块旧 empty-
    ///   OpensPicker 例外已删：其「斜杠建空
    ///   块当场塞图」与统一门禁冲突、用户
    ///   2026-11-29 改判收口）。
    static func resolve(cardEditing: Bool,
                        hasSource: Bool)
        -> ImageFaceRoute {
        if cardEditing { return .picker }
        return hasSource ? .page : .none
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

    /// 图面无障碍收口（P-06）：label 非 nil 时面
    /// 收为单一按钮元素（子内容忽略、标签 +
    /// isButton）；nil = 惰性面不成元素（与
    /// ImageFaceRoute .none 同口径）。与
    /// imageFaceHit 分开声明——命中形计数锁
    /// （TM85/TP70）不因无障碍层漂移。
    @ViewBuilder
    func imageFaceA11y(_ label: String?) -> some View {
        if let label {
            accessibilityElement(children: .ignore)
                .accessibilityLabel(label)
                .accessibilityAddTraits(.isButton)
        } else {
            self
        }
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
        DiagLog.shared.log(.trace,
            "IMG face tap \(kind) route=\(route) "
            + "edit="
            + (isCardEditing(block.id)
                ? "1" : "0")
            + " block=\(block.id)")
    }

    /// 单图块图面（分流逐项：卡编辑态选/换
    /// 图、非卡编辑态有源进图片页、无源惰性
    /// ——旧常态空源开选图器为例外、已按统一
    /// 门禁收口，见 resolve 注）。
    func tapImageBlockFace(_ block: BlockState) {
        let route = ImageFaceRoute.resolve(
            cardEditing: isCardEditing(block.id),
            hasSource: block.fileId != nil
                || block.imageURL != nil)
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

    /// 图面无障碍标签（P-06）：route 惰性恒 nil
    /// （不成元素），余态以节点文件名、无名回落
    /// 通用「图片」为标签。与 tapImageBlockFace /
    /// tapImgTextFace 同谓词（二者 hasSource 口径
    /// 一致），呈现随状态重演算自动更新。
    func faceA11yLabel(_ block: BlockState) -> String? {
        let route = ImageFaceRoute.resolve(
            cardEditing: isCardEditing(block.id),
            hasSource: block.fileId != nil
                || block.imageURL != nil)
        if route == .none { return nil }
        return block.node["name"] as? String
            ?? Lang.t("a11y.image")
    }

    /// 图文（卡 imgTextCard / 行 imageTextRow）
    /// 图区：两形态共用本入口（旧行形态本地
    /// tapImageArea 与卡形态同式、已并）。非卡
    /// 编辑态无源惰性、有源进图片页；加载/失
    /// 败态旧被门挡死、现按同分流可达（卡编辑
    /// 态可重选——与全图面统一门禁一致）。
    func tapImgTextFace(_ block: BlockState) {
        let route = ImageFaceRoute.resolve(
            cardEditing: isCardEditing(block.id),
            hasSource: block.fileId != nil
                || block.imageURL != nil)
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

    /// 画廊瓦：卡编辑态换该张、非卡编辑态进
    /// 图片页（既有口径）。退化项（无 fid/
    /// url、无图可呈）resolve 出 .none 时恒无
    /// 动作——旧形态 .none 仍强开空图片页，与
    /// 统一门禁下「无源恒惰性」冲突、本批收
    /// 口（该项实际不可达、行为面无感）。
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
            cardEditing: isCardEditing(block.id),
            hasSource: fid != nil || url != nil)
        logFaceTap("galleryTile", route, block)
        switch route {
        case .picker:
            galleryPickBlockId = block.id
            galleryReplaceIndex = index
            showGalleryReplacePicker = true
        case .page:
            presentImagePage(
                fileId: fid, urlString: url,
                name: it["name"] as? String)
        case .none:
            break
        }
    }

    /// 画廊空瓦：卡编辑态加图、非卡编辑态惰
    /// 性（既有口径——旧手势在位、门在分流内）。
    func tapGalleryEmptyFace(_ block: BlockState) {
        let route = ImageFaceRoute.resolve(
            cardEditing: isCardEditing(block.id),
            hasSource: false)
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
        DiagLog.shared.log(.trace,
            "IMG face tap attachment route=page "
            + "fid=\(fileId)")
        presentImagePage(fileId: fileId,
                         urlString: nil, name: name)
    }
}

// 编辑器块行族（上帝文件第二轮拆分自 MomentEditorView.swift
// 迁出，纯搬移零行为变更）。CardEditSheets + BlockRow +
// scalarPrefix 整段迁出：卡编辑态选图/输链接面与块行
// 呈现（行面/拖拽拾起/让位）自成一族。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct CardEditSheets: ViewModifier {
    @ObservedObject var editor: EditorModel
    @ObservedObject var ui: EditorView.EditorUI
    // 语言观察（fix_i18n_live_refresh，[197]）：
    // alert 标题/钮文案在 body 内经 Lang.t 现读。
    @EnvironmentObject private var langStore: LangStore

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: Binding(
                get: { editor.showGalleryAddPicker },
                set: { editor.showGalleryAddPicker = $0 })) {
                MultiPhotoPicker { picked in
                    guard let bid = editor.galleryPickBlockId
                    else { return }
                    var fids: [String] = []
                    for (data, pname) in picked {
                        let fid = "att-" + UUID().uuidString
                            .prefix(12).lowercased()
                        guard editor.library.putAttachment(
                            fid, data, name: pname) else {
                            DiagLog.shared.log(.error,
                                "图库加图未成（附件写入失败）"
                                + "fid=\(fid)")
                            continue
                        }
                        fids.append(fid)
                    }
                    editor.applyGalleryAdd(blockId: bid,
                                           fileIds: fids)
                }
                .ignoresSafeArea()
            }
            .sheet(isPresented: Binding(
                get: { editor.showGalleryReplacePicker },
                set: { editor.showGalleryReplacePicker = $0 })) {
                PhotoPicker { data, pname in
                    guard let bid = editor.galleryPickBlockId,
                          let ix = editor.galleryReplaceIndex
                    else { return }
                    let fid = "att-" + UUID().uuidString
                        .prefix(12).lowercased()
                    guard editor.library.putAttachment(
                        fid, data, name: pname) else {
                        DiagLog.shared.log(.error,
                            "图库换图未生效（附件写入失败）"
                            + "fid=\(fid)")
                        return
                    }
                    editor.applyGalleryReplace(blockId: bid,
                                               index: ix,
                                               fileId: fid)
                }
                .ignoresSafeArea()
            }
            .alert(Lang.t("sheet.edit_link"), isPresented: Binding(
                get: { ui.musicEditBlockId != nil },
                set: { if !$0 { ui.musicEditBlockId = nil } })) {
                TextField("https://…", text: Binding(
                    get: { ui.musicURLDraft },
                    set: { ui.musicURLDraft = $0 }))
                Button(Lang.t("action.cancel"), role: .cancel) {}
                Button(Lang.t("action.save")) {
                    guard let bid = ui.musicEditBlockId,
                          let b = editor.blocks.first(
                            where: { $0.id == bid })
                    else { return }
                    let url = ui.musicURLDraft
                        .trimmingCharacters(
                            in: .whitespacesAndNewlines)
                    guard !url.isEmpty else { return }
                    editor.pushHistory()
                    var n = b.node
                    n["url"] = url
                    n["meta"] = nil
                    n["status"] = "loading"
                    b.node = n
                    b.nodeVersion += 1
                    editor.scheduleSave()
                    editor.startResolveCard(b)
                    DiagLog.shared.log(.info,
                        "EDIT music url set \(bid)")
                }
            }
    }
}

struct BlockRow: View {
    @ObservedObject var editor: EditorModel
    @ObservedObject var block: BlockState
    // M30：系统「减弱动态效果」时拖拽类动画降级为
    // 瞬时（Web 全局熔断口径的原生对应）。
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f18: CGFloat = 18
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    // 字形封顶同源度量（impl_dt_layout_resilience）。
    @ScaledMetric(relativeTo: .title2)
    private var f22: CGFloat = 22
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15

    /// 卡片类块（Web CARD_MENU_TYPES）：0.9.49 起与
    /// 文本块同走按压引擎拾起（Web pickup 对全部块
    /// 单元一视同仁、原子块全可拖、卡菜单骑拾起；
    /// 用户 2026-11-27 纠正口径）——本判定现只决定
    /// 拾起后骑哪套菜单（卡菜单 cardMenuBlockId vs
    /// 类型转换菜单 blockMenuBlockId），不再决定武
    /// 装与否。此前「卡片不参与拖拽、菜单优先」是
    /// 0.9.19 的范围裁剪、非 Web 口径，已废；其独
    /// 立 SwiftUI 长按（CardMenuGesture）同轮退役。
    /// 成员集 2026-11-28 起含原生扩展 codeBlock/
    /// embedCard（impl_card_guard_unify）：同集另经
    /// BlockState.isStructuralAtomic 驱动合并守卫与
    /// 选中描边，成员的删除/结构溶解自此只经本菜单。
    private var isCardType: Bool {
        EditorModel.cardMenuTypes.contains(block.type)
    }

    /// MD 段落行分支单源（fix_math_render_chain）：
    /// rowMain 的预览分支判据、行面 branch 状态、
    /// EDIT md branch 迁移记行三面共用本值——判
    /// 据分叉即三面互相矛盾、判读失效，故收口
    /// 一处。口径与旧行内联判据逐项等价（段落 ∧
    /// 未编辑 ∧ 未聚焦 ∧ mdKind 非 none → pre-
    /// view；编辑/聚焦中 → editing；余 → source；
    /// 非段落 → na 不入本口径）。mdKind 求值在
    /// 末位（与旧短路序一致、缓存副作用同位）。
    private var mdBranch: String {
        guard block.type == "paragraph" else {
            return "na"
        }
        if editor.editingBlockId == block.id
            || editor.focusBlockId == block.id {
            return "editing"
        }
        return editor.mdKind(for: block) != "none"
            ? "preview" : "source"
    }

    // 行面口径（Web editor.css）：常态无底无框；引用 =
    // 淡底+3px 蓝竖条+10 圆角，提示 = 语义淡底+12 圆角；
    // 块操作收进长按菜单（与原版一致，常驻按钮已撤）。
    var body: some View {
        // 类型转换/删除菜单已改由按压引擎拾起呈现
        // （blockMenuLayer，0.9.47）：旧 .contextMenu 的
        // UIContextMenuInteraction 自带行级长按识别、
        // 与拾起同抢一个触点，是第二轮根治清零的行级
        // 竞争消费者之一，不再回潮（verify [14] 锁）。
        rowMain
            // 自检驱动注册（U3）：块行面——动作即
            // DragPressAnchor 四回调的同一组方法
            // （dragPickup/dragMove/dragDrop/
            // dragCancel，S3 单一来源）；状态回行
            // 拖拽偏移实值（rowDragOffset 与渲染同
            // 源）与卡面通道读数。几何判读走
            // BlockState 量测通道（探针），本面
            // frameInWindow 只作在位标记。
            .background(UITestAnchor(
                providesFrame: false) {
                UITestSurfaceEntry(
                    id: "editor.blockRow",
                    kind: "block",
                    instance: block.id,
                    actions: [
                        "pickup": { _ in dragPickup() },
                        "drag": { d in
                            dragMove(CGFloat(d ?? 0))
                        },
                        "drop": { _ in dragDrop() },
                        "cancel": { _ in dragCancel() },
                        // 图面点按驱动同体（点按
                        // 矩阵场景 EDT-65）：与各
                        // 图面手势同调 MomentImage-
                        // Face 分流入口，驱动不构
                        // 造命中事件（单一来源规
                        // 则；命中投递不在证据面）。
                        "tapFace": { _ in tapFaceAction() },
                        "tapTile": { d in
                            tapTileAction(d)
                        },
                        "tapEmptyTile": { _ in
                            editor.tapGalleryEmptyFace(
                                block)
                        },
                        "tapAddBar": { _ in
                            editor.tapGalleryAddFace(
                                block)
                        },
                        // 行点按的卡编辑态退出汇聚
                        // （与 simultaneousGesture
                        // 同体，fix_card_edit_
                        // chrome_lifecycle）。
                        "tap": { _ in
                            editor.noteRowTap(block.id)
                        },
                        // MD 预览点按回源码的驱动同
                        // 体（fix_math_render_
                        // chain）：与 MdPreviewView
                        // 的 onTapGesture 同调
                        // beginMdEdit 具名入口，驱
                        // 动不构造命中事件（单一来
                        // 源规则；命中投递不在证据
                        // 面）。
                        "beginMdEdit": { _ in
                            editor.beginMdEdit(block)
                        },
                    ],
                    state: [
                        "type": { block.type },
                        // MD 行分支与公式呈现态
                        // （fix_math_render_chain
                        // 判读面）：branch 与 row-
                        // Main 渲染同源（mdBranch
                        // 单点）；math 走 peek 无
                        // 副作用读态（unrequested
                        // /pending/ready/failed/
                        // display，见 EditorModel
                        // .mdMathSurfaceState）。
                        "branch": { mdBranch },
                        "math": {
                            editor.mdMathSurfaceState(
                                for: block)
                        },
                        // 呈现末环判读（fix_math_
                        // display_link）：活承载实
                        // 际入串附件数 attach:<n>，
                        // 与 math 的 store 态成对
                        // 区分「图已生成」与「图已
                        // 入串上屏」（见 EditorModel
                        // .mdDisplaySurfaceState）。
                        "display": {
                            editor.mdDisplaySurfaceState(
                                for: block)
                        },
                        // 视频呈现判读（diag_gaps_
                        // fill）：活承载呈现态
                        // poster/ready/playing/
                        // buffering/failed/
                        // nosource，非视频块与未
                        // 挂载回 "-"（见 Editor-
                        // Model.videoSurface-
                        // State）。
                        "video": {
                            editor.videoSurfaceState(
                                for: block)
                        },
                        "dragging": {
                            editor.draggingId == block.id
                                ? "true" : "false"
                        },
                        "dragOffset": {
                            "\(rowDragOffset)"
                        },
                        "menuShown": {
                            (editor.cardMenuBlockId
                                == block.id
                             || editor.blockMenuBlockId
                                == block.id)
                                ? "true" : "false"
                        },
                        "faceRadius": {
                            "\(block.faceRadius)"
                        },
                        // 蓝框出现与实际半径回读
                        // （fix_card_edit_chrome_
                        // lifecycle 场景断言源：出
                        // 现走状态机谓词、半径走
                        // EditStroke 同心派生，与
                        // 渲染同源）。
                        "editStroke": {
                            editor.isCardEditing(block.id)
                                ? "on" : "off"
                        },
                        "editRadius": {
                            editor.isCardEditing(block.id)
                                ? "\(editStrokeRadius)"
                                : ""
                        },
                    ])
            })
            // 卡编辑态点外退出（行级汇聚，fix_
            // card_edit_chrome_lifecycle）：与行内
            // 一切自身动作并行识别的点按——点别的
            // 行即退出编辑态（noteRowTap 单点判
            // 定，点编辑卡自身行不退）。旧形态只
            // 靠 EditorView 容器级 onTapGesture：
            // 子面手势/按钮/文本视图截断后父级收
            // 不到，点其他块恒退不出（用户实报）。
            .simultaneousGesture(
                TapGesture().onEnded {
                    editor.noteRowTap(block.id)
                })
            // MD 分支迁移记行（fix_math_render_
            // chain）：行真入选/退出预览在此留
            // 痕——与 EDIT md leave（失焦链）成
            // 对判读：leave 有而 branch 不至 =
            // 行重评断；branch 到了而公式不出
            // = 呈现链断（另有 MD parse / MATH
            // inline / textgroup attach 三面）。
            // na（非段落）不入账。
            .onChange(of: mdBranch) { b in
                if b != "na" {
                    DiagLog.shared.log(.info,
                        "EDIT md branch \(block.id) \(b)")
                }
            }
    }

    private var rowMain: some View {
        // 间距恒 0（2026-11-27 留白根治，fix_lift_
        // spacing.md）：HStack 的 spacing 在每个相邻
        // 子视图间都生效——尾随 Spacer 之前再吃一口，
        // 使内容槽恒比行盒窄 8（todo 10）、且只亏在
        // 右侧：卡面右缘内缩（截图二实测左 16.3 / 右
        // 25pt）、拾起框右间隙 = 4 + 8（截图一实测
        // ≈11.5pt、余三边 4）。语义间隙一律就地挂在
        // 所属元素上（todo 文侧 leading 10、引用条
        // 改面缘 overlay），内容槽恒 = 行盒全宽、卡
        // 面与行盒同源（Web 单元 width:100% 口径）。
        HStack(alignment: block.type == "todo"
                ? .center : .top,
               spacing: 0) {
            if block.type == "todo" {
                Button {
                    editor.toggleTodoChecked(block)
                } label: {
                    Image(systemName: block.checked
                        ? Icons.checkmarkCircleFill
                        : Icons.circle)
                        // 字形封顶（布局韧性批）：title2
                        // 字形在大字号档达 ≈69pt、溢出
                        // 44 命中槽压正文——封顶 30（槽
                        // 内余量 7/侧），命中域 44 与默
                        // 认档逐值不变。
                        .font(FontFactory.font(size: min(f22, 30), weight: .regular))
                        .foregroundStyle(block.checked
                            ? T.checkChecked : T.checkBorder)
                        // M27：勾选过渡 0.15s（Web
                        // checkbox transition 口径）。
                        .animation(.easeInOut(duration: 0.15),
                                   value: block.checked)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // 文起点对齐 Web：行左 padding 8 + 点击
                // 域 44 + gap 10 = 62（线 1 #13；原先
                // trailing −22 压缩使文起点落在 30）。
            }
            if block.type == "image" {
                ImageBlockView(block: block,
                               editor: editor,
                               library: editor.library,
                               lifted: editor.draggingId
                                   == block.id)
                    // 卡面通道（U2）：image 面在行内
                    // （卡槽 = 行盒全宽——旧 36 对称
                    // 内缩已退役，2026-11-28 卡内几
                    // 何改判、与 gallery 同批，见
                    // MediaGeom 登记），由本分支面
                    // GeometryReader 回报四值；半径
                    // 在子视图 LiftFrame 调用点、行
                    // 级无单值——faceRadius 恒记
                    // −1（面在子视图哨兵）。
                    .background(GeometryReader { geo in
                        Color.clear
                            .onAppear {
                                let f = geo.frame(
                                    in: .named("editorScroll"))
                                block.faceMinX = f.minX
                                block.faceMinY = f.minY
                                block.faceW = geo.size.width
                                block.faceH = geo.size.height
                                block.faceRadius = -1
                            }
                            .onChange(of: geo.frame(
                                in: .named("editorScroll")).minX) { x in
                                block.faceMinX = x
                            }
                            .onChange(of: geo.frame(
                                in: .named("editorScroll")).minY) { y in
                                block.faceMinY = y
                            }
                            .onChange(of: geo.size.width) { w in
                                block.faceW = w
                            }
                            .onChange(of: geo.size.height) { h in
                                block.faceH = h
                            }
                    })
                    // 图面点按不在行级：已收口
                    // ImageBlockView 面根 image-
                    // FaceHit 单点（fix_image_area_
                    // tap_matrix）——旧行级手势的
                    // 命中域随状态分支浮动（失败/
                    // 加载态落空），与面根双处接线
                    // 一并退役。蓝框线旧行级 onTap-
                    // Gesture（isCardEditing 分流）
                    // 0.9.71 组版不回潮：编辑态点图
                    // = 换图语义已由面根分流 resolve
                    // （cardEditing 入参）同口径承载。
            } else if block.type == "gallery" {
                // 卡内几何改判（2026-11-28，用户裁
                // 定、两端同规）：旧 Web 口径的图库
                // 左右内缩 36 退役——格网贴卡内缘
                // 全宽、瓦对半分、只留中间缝
                // （MediaGeom.gap 单一令牌）；单双
                // 栏同口径（旧双栏归零分支随内缩
                // 一并消解）。
                GalleryBlockView(block: block, editor: editor)
                    // 卡面通道（U2）：gallery 面同
                    // image 分支口径（格网槽 = 行盒
                    // 全宽、半径在子视图、faceRadius
                    // = −1）。
                    .background(GeometryReader { geo in
                        Color.clear
                            .onAppear {
                                let f = geo.frame(
                                    in: .named("editorScroll"))
                                block.faceMinX = f.minX
                                block.faceMinY = f.minY
                                block.faceW = geo.size.width
                                block.faceH = geo.size.height
                                block.faceRadius = -1
                            }
                            .onChange(of: geo.frame(
                                in: .named("editorScroll")).minX) { x in
                                block.faceMinX = x
                            }
                            .onChange(of: geo.frame(
                                in: .named("editorScroll")).minY) { y in
                                block.faceMinY = y
                            }
                            .onChange(of: geo.size.width) { w in
                                block.faceW = w
                            }
                            .onChange(of: geo.size.height) { h in
                                block.faceH = h
                            }
                    })
            } else if block.type == "musicCard",
                      block.cardFace == .inputPill {
                MusicPillView(editor: editor, block: block)
            } else if block.type == "musicCard"
                        || block.type == "link-card" {
                CardBlockView(block: block,
                              editor: editor)
            } else if block.type == "video" {
                VideoBlockView(block: block,
                               library: editor.library)
            } else if block.type == "attachment" {
                AttachmentBlockView(block: block,
                                    editor: editor)
            } else if block.type == "imgTextCard"
                        || block.type == "imageTextRow" {
                ImgTextBlockView(block: block, editor: editor)
            } else if block.type == "divider" {
                // 渐变线（Web hr 口径，线 1 #25）：1px
                // 透明→边色→透明，上下各 16。
                LinearGradient(
                    colors: [.clear, T.borderSoft, .clear],
                    startPoint: .leading, endPoint: .trailing)
                    .frame(height: 1)
                    .padding(.vertical, 16)
            } else if mdBranch == "preview" {
                // MD 源段落失焦预览（Web 口径）：未编辑时
                // 渲染解析树，点按回源码、光标落末尾。
                // 判据走 mdBranch 单源（fix_math_
                // render_chain：与行面 branch 状态/
                // 迁移记行同值，旧行内联四条件逐项
                // 等价、求值序不变）。
                MdPreviewView(editor: editor, block: block)
            } else if block.type == "callout" {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 8) {
                        Image(systemName: block.calloutIcon)
                            .font(FontFactory.font(size: f18,
                                          weight: .bold))
                            .foregroundStyle(
                                block.calloutAccent)
                        Text(block.calloutTitle)
                            .font(FontFactory.font(size: f15, weight: .bold))
                            .foregroundStyle(T.textMain)
                    }
                    BlockTextView(block: block, editor: editor) {
                        editor.scheduleSave()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else if block.isList {
                ListBlockView(block: block, editor: editor)
            } else if block.isText {
                // 引用左条不在行内占位（旧行内条 + 间
                // 距使文内缩 = 14 + 3 + 8 = 25，Web 与
                // MD 引用块均为 17）：条改挂面左缘
                // overlay（见修饰链），文内缩由行
                // leading padding 17 一处给出
                // （fix_lift_spacing.md）。
                VStack(alignment: .leading, spacing: 0) {
                    BlockTextView(block: block, editor: editor) {
                        editor.scheduleSave()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if block.type == "heading"
                        && block.level == 1 {
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(height: 1)
                            .padding(.top, 7)
                    }
                }
                .padding(.top, block.type == "heading"
                    ? (block.level == 1 ? 24
                        : block.level == 2 ? 20 : 18) : 0)
                // todo 勾选钮与文的间隙 10 就地挂文侧
                // （旧 HStack spacing 10 兼充尾随幻影
                // 间距，已随 spacing 恒 0 退役；文起点
                // 仍 = 8 + 44 + 10 = 62 不变）。
                .padding(.leading,
                         block.type == "todo" ? 10 : 0)
            } else if block.type == "embedCard" {
                // embedCard 无专门卡渲染（原版只读渲染
                // 与 Rust Web 均为兜底段落）：显示
                // children 文本拼接，不露开发文案。
                Text(block.text)
                    .font(FontFactory.font(size: f14, weight: .regular))
                    .foregroundStyle(T.textMain)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(.vertical, 2)
            } else {
                // 未知块降级呈现（E4/F-17，Web audit2
                // 定案口径：降级纯文本 + log_once）：类
                // 型标识小字 + 正文纯文本保全呈现，不露
                // 开发文案、不吞正文。再保存保真由数据
                // 层承担（flushedNode 对未知块原样透
                // 传），本支只改呈现、不动 node。
                VStack(alignment: .leading, spacing: 4) {
                    Text(block.type)
                        .font(FontFactory.font(size: f11, weight: .regular))
                        .foregroundStyle(.secondary)
                    if !block.text.isEmpty {
                        Text(block.text)
                            .font(FontFactory.font(size: f14, weight: .regular))
                            .foregroundStyle(T.textMain)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                    }
                }
                .padding(.vertical, 6)
                .onAppear {
                    DiagLog.shared.logOnce(
                        "unknown-block:\(block.type)",
                        .info,
                        "EDIT unknown block "
                        + "type=\(block.type) "
                        + "chars=\(block.text.count)")
                }
            }
            Spacer(minLength: 0)
        }
        // 左右分开给：引用文内缩对 Web blockquote
        // （左 = 左条 3 + padding 14 = 17、右 = 14，
        // 与 MD 引用块同口径，fix_lift_spacing.md）；
        // 余型左右同值、与旧 .horizontal 等价。
        .padding(.leading,
                 block.type == "quote" ? 17
                    : block.type == "callout"
                        || block.type == "codeBlock"
                        ? 14
                        : block.type == "todo" ? 8 : 0)
        .padding(.trailing,
                 block.type == "callout" || block.type == "quote"
                    || block.type == "codeBlock"
                    ? 14
                    : block.type == "todo" ? 8 : 0)
        .padding(.vertical, block.type == "callout" ? 12
                    : block.type == "quote" ? 10
                    : block.type == "codeBlock" ? 12 : 0)
        .background {
            // 跨块选区行面高亮（F-09，Web ::high-
            // light(mn-xsel) 同值 T.xselHighlight）：
            // 仅端点容器之间的原子行整行着色（Web
            // 原子单元整块着色同面）；文本行走段内
            // 分段着色（BlockTextView 属性层，二
            // 期）不在此面。本层先于行底色落 = 绘
            // 在底色之上、字形之下（CSS Highlight
            // 层序同构）；覆盖判定单点在桥接层
            // xselRowCovered。
            if editor.xselRowCovered(block) {
                RoundedRectangle(cornerRadius:
                    block.type == "quote"
                        ? Radius.quote : Radius.block)
                    .fill(T.xselHighlight)
            }
        }
        .background(rowBackground,
                    in: RoundedRectangle(cornerRadius:
                        block.type == "quote"
                            ? Radius.quote : Radius.block))
        .overlay {
            // 引用/提示/代码块三边 1px 描边（Web
            // --border-color，线 1 #16/#21/#24；引用左
            // 条挂面左缘 overlay，见下一层）。
            if block.type == "quote"
                || block.type == "callout"
                || block.type == "codeBlock" {
                RoundedRectangle(cornerRadius:
                    block.type == "quote"
                        ? Radius.quote : Radius.block)
                    .strokeBorder(T.borderSoft,
                                  lineWidth: 1)
            }
        }
        .overlay {
            // 原子块选中态描边（F-08，Web sel_block
            // 选中呈现的原生对应）：段首退格撞原子
            // 前驱置位、进入文本编辑/块被删即清（清
            // 除面在 EditorModel.selectedBlockId）。
            // 呈现分类与合并守卫同点（isStructural-
            // Atomic）：代码块被带入选中态同显描边。
            if editor.selectedBlockId == block.id,
               block.isStructuralAtomic {
                RoundedRectangle(
                    cornerRadius: Radius.block)
                    .strokeBorder(T.accent,
                                  lineWidth: 2)
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .leading) {
            // 引用左条（Web blockquote border-left
            // 3px、MD 引用块同形态）：贴面左缘全高、
            // 不占行内位；文内缩 17 由行 leading
            // padding 给出（fix_lift_spacing.md）。
            if block.type == "quote" {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(T.quoteBar)
                    .frame(width: 3)
                    .allowsHitTesting(false)
            }
        }
        .background(GeometryReader { geo in
            // 行盒高回报（拖拽落点累加用）：全块型无
            // 条件写——height 的单点口径 = 行盒高（见
            // BlockState height 字段注；旧文本块由
            // UITextView 内容高喂入的双喂已废，内容
            // 高另记 contentH）。块顶位置一并回报
            // （斜杠面板锚定；非 Published 不触发重演算）。
            Color.clear
                .onAppear {
                    block.height = geo.size.height
                    block.rowW = geo.size.width
                    block.frameMinY = geo.frame(
                        in: .named("editorScroll")).minY
                    block.frameMinX = geo.frame(
                        in: .named("editorScroll")).minX
                    // 卡面通道（U2）：行级面（面 ≡
                    // 行槽）与行帧同点回报；面在子
                    // 视图的块型（liftFaceRadius ==
                    // nil）由行内分支面回报，不在此
                    // 写（哨兵 −1/未回报口径见
                    // BlockState face 字段注）。
                    if let r = liftFaceRadius {
                        block.faceMinX = block.frameMinX
                        block.faceMinY = block.frameMinY
                        block.faceW = geo.size.width
                        block.faceH = geo.size.height
                        block.faceRadius = r
                    }
                }
                .onChange(of: geo.size.height) { h in
                    block.height = h
                    if liftFaceRadius != nil {
                        block.faceH = h
                    }
                }
                .onChange(of: geo.size.width) { w in
                    block.rowW = w
                    if liftFaceRadius != nil {
                        block.faceW = w
                    }
                }
                .onChange(of: geo.frame(
                    in: .named("editorScroll")).minY) { y in
                    block.frameMinY = y
                    if liftFaceRadius != nil {
                        block.faceMinY = y
                    }
                }
                .onChange(of: geo.frame(
                    in: .named("editorScroll")).minX) { x in
                    block.frameMinX = x
                    if liftFaceRadius != nil {
                        block.faceMinX = x
                    }
                }
        })
        .background(DragPressAnchor(
            blockId: block.id,
            enabled: dragAllowed,
            onPickup: dragPickup,
            onDrag: dragMove,
            onDrop: dragDrop,
            onCancel: dragCancel,
            editor: editor))
        .background {
            // 拾起框（行级面）：面即行盒的块型在此挂
            // 框；image（有图）/gallery 的面在子视图内
            // （图本体/格网），行级不挂（见 liftFace）。
            if editor.draggingId == block.id,
               let r = liftFaceRadius {
                LiftFrame(faceRadius: r)
            }
        }
        // 拾起缩放（Web liftScaleFor 口径，用户
        // 2026-11-26 点名）：双轴按面尺寸算——每轴
        // scale = max((dim − 2×LIFT_INSET)/dim, 0.9)，
        // 缩小后四边恰让出与框外扩对位的 4；旧固定
        // 0.97 单轴为早期口径（小块几乎无感，用户实
        // 报「没感受到」）。量测缺失时回退 0.97。
        .scaleEffect(
            x: editor.draggingId == block.id
                ? liftScale(block.rowW) : 1,
            y: editor.draggingId == block.id
                ? liftScale(block.height) : 1)
        // M19：拾起/放下的缩放走 0.22s 弹簧过渡。
        // M30：减弱动态效果时降级瞬时。
        .animation(reduceMotion
                       ? nil
                       : .spring(response: 0.22,
                                 dampingFraction: 0.8),
                   value: editor.draggingId == block.id)
        .offset(y: rowDragOffset)
        // M20：兄弟让位以 Web 曲线 260ms 跟随（shift 为
        // 离散两值，动画即 .mn-shift 的 transform 过渡）。
        .animation(reduceMotion
                       ? nil
                       : .timingCurve(0.22, 0.61, 0.36, 1,
                                      duration: 0.26),
                   value: dragShift)
        .zIndex(editor.draggingId == block.id ? 1 : 0)
        .onDisappear {
            // 手势被系统取消时 onEnded 不触发：行卸载即
            // 复位拖拽态，防 draggingId 残留锁死全篇拾
            // 起（三线审计定案）；M-10 起与手势取消共
            // 用单点复位，拾起菜单一并清。
            editor.clearDragState(for: block.id)
        }
        .overlay {
            // 卡编辑态蓝框（Web .card-editing）：
            // 出现由状态机谓词单点判定、半径由面
            // 半径同心派生（EditStroke 构件）。旧
            // 行内手写半径表（图文 22/余 32）已清
            // 零——该表与真实面三处漂移（gallery
            // 面 22 误作 32、image 有图面 22 误作
            // 32、且外扩 3 未入同心换算恒差 3），
            // 即用户实报的圆角对不上（fix_card_
            // edit_chrome_lifecycle）。
            if editor.isCardEditing(block.id) {
                EditStroke(faceRadius: editStrokeFaceRadius)
            }
        }
    }

    // ── 图面点按驱动同体（fix_image_area_tap_
    // matrix）：editor.blockRow 面的 tapFace/
    // tapTile 动作体——按块型分发到 MomentImage-
    // Face 的分流入口，与各图面手势逐字同调
    // （单一来源规则）。附件只覆盖单图面形态
    // （文件行点按不是图面、不入矩阵）。

    /// 图面点按（图块/图文两形态/附件单图面）。
    private func tapFaceAction() {
        switch block.type {
        case "image":
            editor.tapImageBlockFace(block)
        case "imgTextCard", "imageTextRow":
            editor.tapImgTextFace(block)
        case "attachment":
            let attrs = block.node["attrs"]
                as? [String: Any] ?? [:]
            if block.cardFace == .singleImage,
               let fid = attrs["fileId"] as? String {
                editor.tapAttachmentFace(
                    fileId: fid,
                    name: attrs["name"] as? String)
            }
        default:
            break
        }
    }

    /// 画廊瓦点按（参数 = 瓦序）。
    private func tapTileAction(_ d: Double?) {
        editor.tapGalleryTileFace(
            block, index: Int(d ?? 0))
    }

    // ── 拖拽四入口（U3 单点化）──
    // DragPressAnchor 的四回调与自检驱动
    // editor.blockRow 面的四动作共用同一组方法
    // （S3 定案：驱动调识别器回调的同一组入口、
    // 不另起合成路径；合成 touches 喂识别器已
    // 否决）。方法体与抽取前行内闭包逐字等价
    // （行为等价重构，verify [68] 锁接线）。

    /// 拾起（原 onPickup 闭包体）。
    private func dragPickup() {
        if editor.draggingId == nil {
            editor.draggingId = block.id
            // M21 触觉：拾起中震（Web hapticTap
            // 在 iOS Safari 不可靠，原生补齐属
            // 等价更优）。
            UIImpactFeedbackGenerator(style: .medium)
                .impactOccurred()
            DiagLog.shared.log(.info,
                "DRAG pickup id=\(block.id) "
                + "type=\(block.type)")
            // 拾起收敛选区（0.9.49）：文本块拾
            // 起瞬间清本块选区/辞焦（Web pickup
            // 的 removeAllRanges 对应），防并行
            // 放开后选区长按的放大镜与拾起同屏。
            if editor.convergeSelectionOnPickup(
                blockId: block.id) {
                DiagLog.shared.log(.info,
                    "DRAG converge id=\(block.id)")
            }
            // 菜单骑拾起（Web 同构，0.9.47 起文
            // 本块如此、0.9.49 起卡片块同）：拾
            // 起即贴块弹出、转入拖动（>10px）
            // 自动收起、原地松手留存待点选。卡
            // 片块出卡菜单、余者出类型转换菜单
            // （旧 .contextMenu 项集的承接面）。
            if isCardType {
                editor.cardMenuBlockId = block.id
            } else {
                editor.blockMenuBlockId = block.id
            }
            DiagLog.shared.log(.info,
                "DRAG menu show id=\(block.id)")
        }
    }

    /// 跟手（原 onDrag 闭包体）。
    private func dragMove(_ dy: CGFloat) {
        if editor.draggingId == block.id {
            editor.dragDy = dy
            // 转入拖动即收起拾起菜单（Web
            // dragMove >10px 收菜单同口径，两
            // 套菜单同）。
            if abs(dy) > 10 {
                if editor.blockMenuBlockId
                    == block.id {
                    editor.blockMenuBlockId = nil
                }
                if editor.cardMenuBlockId
                    == block.id {
                    editor.cardMenuBlockId = nil
                }
            }
        }
    }

    /// 落位（原 onDrop 闭包体）。
    private func dragDrop() {
        if editor.draggingId == block.id {
            let dy = editor.dragDy
            editor.commitDrag()
            UIImpactFeedbackGenerator(style: .light)
                .impactOccurred()
            // M20 落位回弹：数据已重排，块在新
            // 位以拖尾偏移为起点弹簧归零。
            if dy != 0 {
                editor.settleId = block.id
                editor.settleDy = dy
                DispatchQueue.main.async {
                    if reduceMotion {
                        editor.settleDy = 0
                    } else {
                        withAnimation(.spring(
                            response: 0.26,
                            dampingFraction: 0.82)) {
                            editor.settleDy = 0
                        }
                    }
                }
                DispatchQueue.main
                    .asyncAfter(deadline: .now()
                        + 0.35) {
                    if editor.settleId == block.id {
                        editor.settleId = nil
                    }
                }
            }
        }
    }

    /// 取消（原 onCancel 闭包体）。
    private func dragCancel() {
        // M-10：与行卸载共用单点复位（拾起
        // 菜单一并清，防孤儿菜单）。
        editor.clearDragState(for: block.id)
    }

    /// 行纵向偏移三态：拖拽中跟手（dragDy）、刚落位
    /// 回弹中（settleDy）、兄弟让位（dragShift）。
    /// 拾起缩放单轴（Web liftScaleFor）：dim 方向缩
    /// 小后恰内收 LIFT_INSET×2，下限 0.9；量测未到
    /// （dim ≤ 0）回退旧值 0.97。
    private func liftScale(_ dim: CGFloat) -> CGFloat {
        dim > 0 ? max((dim - 8) / dim, 0.9) : 0.97
    }

    /// 行级拾起框的面半径（nil = 行级不挂框）。
    /// 0.9.52 根治：与各卡真实面同源——Radius 令牌
    /// + 与呈现分支同判据的状态派生，不再独立维护
    /// 第二张表。旧表三处漂移、拾起框与面不同心
    /// （用户点名的圆角不配）：图文/混排卡真面 22
    /// 误作 32、附件常态面 32 误作 22、音乐丸态真
    /// 面胶囊误作 32。对账见 fix_card_radius.md。
    /// image 有图时面是图本体（子视图内挂）、无图
    /// 占位面即行；gallery 面是格网（子视图内挂）。
    /// 补丁债偿还批二（A-2）：音乐/链接/附件三型
    /// 的状态派生已收口 CardFace 单点（呈现分发、
    /// 呈现本体、拾起面共消费同一面型值），旧音
    /// 乐/附件两份拾起面复制判别整删——本 switch
    /// 只剩类型令牌直给面与卡片三型的面型委托。
    private var liftFaceRadius: CGFloat? {
        switch block.type {
        case "quote": return Radius.quote
        case "callout", "codeBlock": return Radius.block
        case "imgTextCard", "imageTextRow":
            return Radius.cardS
        case "video": return Radius.cardS
        case "musicCard", "link-card", "attachment":
            return cardLiftRadius
        case "image":
            // 面恒在子视图内（图本体 cardS / 空占位
            // 面 cardL 各挂各的 LiftFrame），行级恒不
            // 出框（fix_lift_spacing.md）。
            return nil
        case "gallery": return nil
        default: return 0
        }
    }

    /// 蓝框面半径派生（fix_card_edit_chrome_
    /// lifecycle，单点）：与呈现面同令牌同判据——
    /// 面即行盒的块型直读 liftFaceRadius（与拾起
    /// 面同源的面半径表，只读不改）；面在子视图
    /// 的两型在此按呈现分支同判据给值：image 有
    /// 媒体 = 图本体 cardS、无媒体 = 空占位面
    /// cardL（与 ImageBlockView 两分支的面令牌逐
    /// 值同），gallery = 格网面 cardS（与格网裁
    /// 切同令牌）。蓝框实际半径由 EditStroke 以
    /// 同心式自本值派生，本点只给面半径。
    private var editStrokeFaceRadius: CGFloat {
        if let r = liftFaceRadius { return r }
        switch block.type {
        case "image":
            return (block.fileId != nil
                || block.imageURL != nil)
                ? Radius.cardS : Radius.cardL
        case "gallery":
            return Radius.cardS
        default:
            return Radius.cardL
        }
    }

    /// 蓝框实际半径（EditStroke 同心派生同源，
    /// 自检回读 editRadius 的读面）。
    private var editStrokeRadius: CGFloat {
        EditStroke.radius(face: editStrokeFaceRadius)
    }

    /// 卡片拾起面半径：面型经 CardFace.derive 单
    /// 点派生（与呈现同值），本点只把面型的半径
    /// 令牌绑到 Radius 数值（文件行面经 Radius.
    /// attachmentFile 与 AttachmentRow 行面同派
    /// 生：宽屏 cardS、常态 cardL）。
    private var cardLiftRadius: CGFloat {
        switch block.cardFace.radiusToken {
        case .pill: return Radius.pill
        case .cardL: return Radius.cardL
        case .attachmentFile:
            return Radius.attachmentFile(
                wide: editor.columnsActive)
        }
    }

    private var rowDragOffset: CGFloat {
        if editor.draggingId == block.id {
            return editor.dragDy
        }
        if editor.settleId == block.id {
            return editor.settleDy
        }
        return dragShift
    }

    /// M20 兄弟让位量：与 commitDrag 完全同源的落点
    /// 判定（实测高累加、过半换位、栏内钳制）——被拖
    /// 块落点越过本行时，本行反向让出被拖块全高。
    private var dragShift: CGFloat {
        guard let did = editor.draggingId,
              did != block.id,
              let from = editor.blocks.firstIndex(
                  where: { $0.id == did }),
              let me = editor.blocks.firstIndex(
                  where: { $0.id == block.id })
        else { return 0 }
        if editor.columnsActive,
           editor.twoPaneIndependent,
           editor.blocks.count > 1 {
            let b = editor.columnBoundaryIndex
            if (from < b) != (me < b) { return 0 }
        }
        let gap: CGFloat = 6
        func h(_ i: Int) -> CGFloat {
            (editor.blocks[i].height > 0
                ? editor.blocks[i].height : 40) + gap
        }
        let dragH = h(from)
        let dy = editor.dragDy
        if dy > 0, me > from {
            var acc: CGFloat = 0
            var j = from
            while j + 1 <= me {
                let step = h(j + 1)
                if dy > acc + step / 2 {
                    acc += step
                    j += 1
                } else { break }
            }
            return j >= me ? -dragH : 0
        }
        if dy < 0, me < from {
            var acc: CGFloat = 0
            var j = from
            while j - 1 >= me {
                let step = h(j - 1)
                if -dy > acc + step / 2 {
                    acc += step
                    j -= 1
                } else { break }
            }
            return j <= me ? dragH : 0
        }
        return 0
    }

    /// 行底恒为块自身常态底、拾起期不换（0.9.50 根
    /// 治，定案 fix_drag_pickup_visual.md）：Web
    /// .mn-lifted 不给单元加底/换底，拾起反馈由
    /// LiftFrame（视觉面 ⊕4 玻璃框）+ 缩放专责。
    /// 旧实现拾起期把行盒底换成 T.glassTint——面即
    /// 行盒的块型凭空多一层白板；image/gallery 的
    /// 面在行盒内内缩 36pt，白板左右各外凸 36pt，
    /// 即真机截图的「卡片拾起多出白色背景块」（该
    /// 内缩本身已于 2026-11-28 卡内几何改判退役、
    /// 面与行盒同源，本段为 0.9.50 当时定案的历
    /// 史前提）；引
    /// 用/提示/代码块则自身淡底被白板覆盖。三型同
    /// 根、一并清零（尾巴不留）。
    private var rowBackground: Color {
        switch block.type {
        case "callout": return block.calloutBg
        case "quote": return T.quoteBg
        case "codeBlock": return T.codeBg
        default: return .clear
        }
    }

    /// 武装口径（0.9.49，用户纠正 + Web 对账）：全部
    /// 块型一律武装（Web pickup 对 text / atomic /
    /// composite 单元一视同仁）；仅剩两类真守卫——
    /// 正在编辑的文本块长按 = 文本选择，永不拾起；
    /// 按钮类子视图由引擎 shouldReceive 先行排除。
    /// 卡片类 0.9.49 前恒 disarmed（0.9.19 范围裁
    /// 剪、非 Web 口径）已废。卡编辑态的行另行退场
    /// （F-14）：编辑的是卡内容而非块本身，且图库
    /// 瓦的拖拽排序同为长按起手——行保持武装则同
    /// 一触点双路竞抢（拾起史三轮根治的同型病灶），
    /// 退出编辑态（点卡外）即恢复武装。
    private var dragAllowed: Bool {
        !(block.isText && editor.editingBlockId == block.id)
            && !editor.isCardEditing(block.id)
    }

}

/// B-6：按 Unicode 标量取前缀（Web chars() 口径；
/// Swift 字素簇计数会让含 emoji 的标题截断点分叉）。
func scalarPrefix(_ s: String, _ n: Int) -> String {
    var out = ""
    out.unicodeScalars.append(
        contentsOf: s.unicodeScalars.prefix(n))
    return out
}

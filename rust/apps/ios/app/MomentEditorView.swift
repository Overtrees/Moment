// 编辑器视图族（上帝文件拆分 B13 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。CardEditSheets + BlockRow +
// EditorView + EditorHeaderView（编辑页主视图面：块行/
// 页眉标题胶囊/落焦与拖拽呈现）整段迁出。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// 卡编辑态的选图/输链接面打包（图库加图多选、图库
/// 换图单选、音乐卡 URL 编辑）：独立 modifier 承载，
/// 避免 EditorView body 修饰链类型检查超时。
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

struct EditorView: View {
    @ObservedObject var editor: EditorModel
    var onOpenMemo: ((MemoItem) -> Void)? = nil
    /// 返回出口（0.9.50 呈现重构）：由转场宿主注入
    /// （pop 当前承载控制器）；页眉返回钮经
    /// EditorHeaderView.onBack 消费。旧形态靠环境
    /// dismiss 在 NavigationStack 内 pop，呈现改
    /// UIKit push 后改走此确定性出口。
    var onClose: (() -> Void)? = nil
    @StateObject private var ui = EditorUI()
    // 字体代次观察（fix_dynamic_type_follow）：系
    // 统类别变更时整树重演算，驱动 BlockTextView
    // 的 epoch 重刷与各 dynFont 量测重算——编辑器
    // 经 UIHostingController 承载，trait 转发不作
    // 唯一依赖，变更自 hub 的 UIKit 通知直达。
    @ObservedObject private var fontHub = FontHub.shared
    // 语言观察（AUD-C-04）：编辑器整树（含斜杠面板）
    // 随 LangStore 变更重演算，与其余页面同口径。
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    // M30：减弱动态效果时浮层进出场降级瞬时。
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @FocusState private var linkFieldFocused: Bool
    // 文字大小跟随系统（Dynamic Type 全量实装，
    // impl_dynamic_type_full）：无语义样式等值
    // 的字号走 ScaledMetric 相对缩放（基准值与
    // 既有定值逐值一致、默认档不变）。
    @ScaledMetric(relativeTo: .caption2)
    private var f10: CGFloat = 10
    @ScaledMetric(relativeTo: .caption)
    private var f12: CGFloat = 12
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .title)
    private var f28: CGFloat = 28
    @ScaledMetric(relativeTo: .title2)
    private var f22: CGFloat = 22
    @ScaledMetric(relativeTo: .title3)
    private var f19: CGFloat = 19
    // 字形封顶同源度量（impl_dt_layout_resilience）：
    // f20 供斜杠行/菜单行图标封顶（槽 24）、f17 供
    // 双栏行图标封顶（槽 24）、f34 为导出徽章盒
    // （随徽章字 caption2 同源缩放，默认档恒 34）；
    // 均默认档逐值不变。注：菜单/导出面板/双栏行
    // 实属 EditorView 作用域（DT 批 §6 归属口径）。
    @ScaledMetric(relativeTo: .title3)
    private var f20: CGFloat = 20
    @ScaledMetric(relativeTo: .body)
    private var f17: CGFloat = 17
    @ScaledMetric(relativeTo: .caption2)
    private var f34: CGFloat = 34
    @ScaledMetric(relativeTo: .body)
    private var f18: CGFloat = 18
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .caption2)
    private var f9: CGFloat = 9
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    // bgSheet/导出面板/菜单行的 subheadline 语
    // 义点喂点（fix_dynamic_type_follow 补声明）。
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15

    init(editor: EditorModel,
         onOpenMemo: ((MemoItem) -> Void)? = nil,
         onClose: (() -> Void)? = nil) {
        _editor = ObservedObject(wrappedValue: editor)
        self.onOpenMemo = onOpenMemo
        self.onClose = onClose
        // 首帧发布收敛（0.9.48，治 S2）：标题草稿与
        // 反向链接初值在 UI 状态对象诞生时种子化——
        // 旧实现等 EditorView.onAppear 后逐个回写
        // @Published，首帧平白多一轮全量 body。种子
        // 值与旧 onAppear 回写值同源同口径（标题直
        // 取、反链按标题查库），行为等价。
        let ui = EditorUI()
        ui.titleDraft = editor.title
        ui.backlinks = editor.library.backlinks(
            forTitle: editor.title,
            excludeId: editor.item.id)
        _ui = StateObject(wrappedValue: ui)
    }

    final class EditorUI: ObservableObject {
        @Published var showPhotoPicker = false
        @Published var showFilePicker = false
        @Published var showMenu = false
        @Published var showExport = false
        @Published var showBgSheet = false
        /// 背景图选图器呈现（feat_bg_image_option）：
        /// 底表内选/换图直达（门禁豁免面），回程经
        /// putAttachment 落盘后走 EditorModel.
        /// setBgImage 单点生效。
        @Published var showBgImagePicker = false
        /// 背景底表出场态（Web .sheet-wrap.is-closing）：
        /// 关闭先播 220ms 出场（opacity→0 + 下移 20），
        /// 卸载时点才应用待生效颜色（原版 closeWithAnim
        /// 口径）；gen 防快速重入时旧回调误卸载新开的表。
        @Published var bgClosing = false
        var bgGen = 0
        var bgPendingApply = false
        var bgPendingColor: String? = nil
        /// 底安全区（body 的 GeometryReader 喂入，背景
        /// 底表悬浮间距与卡内底距按 Web 口径含 safe）。
        var safeBottom: CGFloat = 0
        /// 键盘可见边沿（编辑页完成胶囊的触发源）：
        /// 单点喂入 = UIKit 键盘通知（keyboardWill
        /// Show/Hide，本类 init 注册、deinit 注销，
        /// 写点收敛于 setKbVisible 一处）。旧喂入
        /// （safeBottom 边沿 sb > 0）已废弃并实证
        /// 为 0.9.56 真机回归根因：safeBottom 是含
        /// 设备安全区的量、静息值 = 主屏指示条高
        /// （Face ID 机型 34）而非 0——键盘升起边
        /// 沿能跨过阈值（展开正常），落下边沿只回
        /// 落到 34、永不跨回 0，本位自首次升起即
        /// 闩锁为真、胶囊永不回缩（点完成/滑动收
        /// 起/失焦各路同病，完成钮只是验出点）。
        /// 量测类消费（safeBottom/kbPad/CREATE 计
        /// 时）不共此病：其数值本身即语义、静息
        /// 34 正是口径。键盘可见性是事实、不是量
        /// 测——只许由平台通知喂入，不许再从任何
        /// 几何量派生（防回潮，F29-2 锁）。
        @Published var kbVisible = false
        private var kbTokens: [NSObjectProtocol] = []

        init() {
            let nc = NotificationCenter.default
            kbTokens.append(nc.addObserver(
                forName: UIResponder
                    .keyboardWillShowNotification,
                object: nil, queue: .main) { [weak self] n in
                let h = (n.userInfo?[
                    UIResponder
                        .keyboardFrameEndUserInfoKey]
                    as? CGRect)?.height ?? 0
                self?.setKbVisible(true, height: h)
            })
            kbTokens.append(nc.addObserver(
                forName: UIResponder
                    .keyboardWillHideNotification,
                object: nil, queue: .main) { [weak self] _ in
                self?.setKbVisible(false, height: 0)
            })
        }

        deinit {
            for t in kbTokens {
                NotificationCenter.default
                    .removeObserver(t)
            }
        }

        /// 键盘可见唯一写点：翻转才写并记行——桥
        /// 侧据此行与 donecapsule expand/collapse
        /// 行对读，可判「键盘事实 → 状态位 → 派
        /// 生 → 呈现」断在哪段。
        private func setKbVisible(_ visible: Bool,
                                  height: CGFloat) {
            guard kbVisible != visible else { return }
            kbVisible = visible
            DiagLog.shared.log(.info,
                "EDIT kb visible=\(visible ? 1 : 0) "
                + "src=notify h=\(Int(height))")
        }

        /// 发起背景底表关闭：只置出场态，实际卸载与
        /// 颜色生效由 EditorView 的 onChange 编排。
        func beginBgClose(apply: Bool, color: String?) {
            if bgClosing { return }
            bgGen += 1
            bgPendingApply = apply
            bgPendingColor = color
            bgClosing = true
        }
        @Published var showAttachChoice = false
        /// 音乐卡「编辑」即时动作（Web 口径：输 URL 重
        /// 解析，无持续编辑态）：EditorView 层 alert 承载。
        @Published var musicEditBlockId: String?
        @Published var musicURLDraft = ""
        @Published var titleDraft = ""
        @Published var linkError = false
        var viewW: CGFloat = 0
        var viewH: CGFloat = 0
        /// 标题编辑会话起点快照（Esc 还原源）。
        @Published var titleBase = ""
        @Published var shareURL: URL?
        @Published var linkDraft = ""
        @Published var backlinks: [MemoItem] = []
        @Published var showAvatarChoice = false
        @Published var showAvatarPicker = false
        /// 宽屏判定（Web 媒体查询口径）：(宽≥768 且 高≥600)
        /// 或 宽≥1100。由 EditorView 的 GeometryReader 喂入。
        @Published var wide = false
        /// 菜单面板整树已建（0.9.48 惰性构建）：隐藏
        /// 态不再每轮 body 重构整树（S2），转场落定
        /// 后预建或首次打开时即时建（见 EditorView）。
        @Published var menuBuilt = false
        /// 键盘落定底距（0.9.48，治 S3）：编辑区内容
        /// 对键盘安全区免疫、框高恒定，键盘遮挡量改
        /// 由内容底 padding 在落定时一次应用（去抖
        /// 80ms，动画期不逐帧重排）；落定值与旧口径
        /// （安全区逐帧收缩框高）的稳态避让量一致。
        @Published var kbPad: CGFloat = 0
        private var kbPadWork: DispatchWorkItem?
        func settleKbPad(_ sb: CGFloat) {
            kbPadWork?.cancel()
            let work = DispatchWorkItem { [weak self] in
                guard let self, self.kbPad != sb else {
                    return
                }
                self.kbPad = sb
            }
            kbPadWork = work
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.08, execute: work)
        }
        /// 斜杠/链接面板实测高（呈现处 onGeometryChange
        /// 回写）：纵向锚按实测高定顶边，不用估高定中
        /// 心（线 2 #52）；0 = 尚未量得，首帧走构成估高。
        @Published var slashPanelH: CGFloat = 0
        /// 斜杠面板限高（cap）回写（U2 P3 扩展）：
        /// slashLayer 以与渲染同一 maxH 公式在既有
        /// onGeometryChange 量测点同点回写，供
        /// slash_panel 探针三值对读（contentH/
        /// renderedH = slashPanelH 实测回写、cap =
        /// 本值）；探针侧不重算公式，防双轨漂移。
        @Published var slashPanelMaxH: CGFloat = 0
        /// ••• 菜单内容实测高（面板内 VStack 的
        /// onGeometryChange 回写）：面板高 = 内容高
        /// （上限沿旧 cap）——旧实现 ScrollView 在
        /// ZStack 里被同级 Color.clear 撑到 cap、
        /// 内容悬空（截图四，fix_lift_spacing.md）；
        /// 0 = 尚未量得，首帧走构成估高。
        @Published var menuPanelH: CGFloat = 0
        /// 背景底表实测内容高（与 menuPanelH 同机制，
        /// impl_dt_layout_resilience）：0 = 未量得，
        /// 首帧走构成估高；帧高 = min(实测， 视口 − 28），
        /// 超出内滚——矮高 × 大字号组合下底表不再顶出屏外。
        @Published var bgSheetH: CGFloat = 0
        /// 导出面板实测内容高（同 bgSheetH 机制）：
        /// 帧高 = min(实测, 视口 − 67)，超高内滚；
        /// 默认档内容恒低于上限、呈现逐值不变。
        @Published var exportPanelH: CGFloat = 0
        /// ••• 菜单面板帧（window 坐标，面板呈现
        /// 处 GeometryReader 回写，非 @Published
        /// 量测通道，与 viewW/viewH 同纪律）：自
        /// 检驱动 menuPanel 面的 frame/renderedH
        /// 来源（U1）。
        var menuPanelFrame: CGRect? = nil
    }

    // 编辑页口径（Web .detail/.editor-fab/.editor-title-dock）：
    // 悬浮玻璃圆钮（左返回/右更多，46px，top=安全区+7）+
    // 居中标题坞（72 头像圆 + 66 高标题胶囊，标题 14/600
    // 居中、副行 10px 日期·字数）；正文上距 155 口径。
    var body: some View {
        // CREATE 量测：body 轮数（S2），仅新建回合在位
        // 时计数，普通打开零开销（guard 即返回）。
        editor.noteBodyPass()
        return ZStack(alignment: .top) {
            // 内容层对键盘安全区免疫（0.9.48，治 S3）：
            // 滚动框高不随键盘动画逐帧变，遮挡量改由
            // 内容底 padding 落定后一次应用（ui.kbPad）。
            contentArea
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .onTapGesture {
                    // 卡编辑态点外退出（惰性区域路）：
                    // 本容器级 tap 只达行间空白/热区
                    // 等无自有手势的区域；行上点按由
                    // BlockRow 的 simultaneousGesture
                    // 汇聚 noteRowTap（fix_card_edit_
                    // chrome_lifecycle——旧形态只有
                    // 本路，子面手势/按钮/文本视图截
                    // 断后父级收不到、点其他块恒退出
                    // 不能）。两路同归 exitCardEdit
                    // 单点。
                    if editor.cardEditBlockId != nil {
                        editor.exitCardEdit(via: "tap")
                    }
                }
            EditorHeaderView(editor: editor, ui: ui,
                             scroll: editor.scrollState,
                             onBack: onClose)
            if editor.slashBlockId != nil {
                slashLayer
            }
            if editor.cardMenuBlockId != nil {
                cardMenuLayer
                    .transition(.opacity)
            }
            if editor.blockMenuBlockId != nil {
                blockMenuLayer
                    .transition(.opacity)
            }
            // ••• 菜单进出场（M13）：右上锚点 scale 0.92 +
            // 上移 10 + 淡入，220ms 弹簧；常驻挂载、隐藏
            // 时禁命中（Web 关闭播满再卸载的等价处理）。
            // 0.9.48 惰性构建（治 S2）：整树（ScrollView +
            // 菜单项）在 ui.menuBuilt 前不构建——旧实现隐
            // 藏态仍每轮 body 全量重构。预建时点 = 转场
            // 落定事件（settleTick，偿还批一 A-7 改挂，
            // 见 onAppear/onChange），窗内抢先打开由
            // showMenu 的 onChange 兜底即时建（首开无进
            // 场动画、其后与旧口径一致）。
            if ui.menuBuilt {
                menuPanel
                    .opacity(ui.showMenu ? 1 : 0)
                    .scaleEffect(ui.showMenu ? 1 : 0.92,
                                 anchor: .topTrailing)
                    .offset(y: ui.showMenu ? 0 : -10)
                    .allowsHitTesting(ui.showMenu)
                    .animation(.spring(response: 0.22,
                                       dampingFraction: 0.82),
                               value: ui.showMenu)
            }
            // 背景色浮动底表（Web .sheet-wrap + .bg-sheet
            // 全形态）：悬浮卡（左右 14、底 = 安全区+14、
            // 全角 radius 28、上限 600 居中）+ 进出场
            // （opacity 200ms / 下移 20px + 250ms 弹簧
            // timingCurve(0.34,1.56,0.64,1)，出场 220ms
            // 后卸载且颜色在卸载时才生效）。不用系统
            // sheet（detent 几何两度翻车）、不用贴底全
            // 宽（那是上版自创形态、且丢了动画）。
            if ui.showBgSheet {
                GeometryReader { geo in
                    ZStack(alignment: .bottom) {
                        Color.clear
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                ui.beginBgClose(
                                    apply: false, color: nil)
                            }
                        bgSheet
                            .frame(maxWidth: 600)
                            .padding(.horizontal, 14)
                            .padding(.bottom,
                                     geo.safeAreaInsets.bottom
                                        + 14)
                            .offset(y: ui.bgClosing ? 20 : 0)
                            .opacity(ui.bgClosing ? 0 : 1)
                            .animation(reduceMotion
                                           ? nil
                                           : .timingCurve(
                                               0.34, 1.56, 0.64, 1,
                                               duration: 0.25),
                                       value: ui.bgClosing)
                    }
                }
                .onAppear { ui.bgClosing = false }
            }
        }
        // 自检驱动注册（U1）：••• 菜单面锚点挂编
        // 辑器根（编辑器在位期间恒在层级）——
        // open/close 与页眉钮 toggle 同写
        // ui.showMenu 一个状态位（显式两向版），
        // frame 读 menuPanelFrame 量测通道。
        .background(UITestAnchor(providesFrame: true) {
            UITestSurfaceEntry(
                id: "editor.menuPanel", kind: "panel",
                instance: "-",
                frameInWindow: { ui.menuPanelFrame },
                actions: [
                    "open": { _ in
                        ui.showMenu = true
                    },
                    "close": { _ in
                        ui.showMenu = false
                    },
                ],
                state: [
                    "open": {
                        ui.showMenu ? "true" : "false"
                    },
                    "renderedH": {
                        ui.menuPanelFrame.map {
                            "\($0.height)"
                        } ?? ""
                    },
                    "contentH": { "\(ui.menuPanelH)" },
                    "capped": {
                        ui.menuPanelH
                            > max(200, ui.viewH - 67)
                            ? "true" : "false"
                    },
                ])
        })
        // 自检驱动注册（U4a）：斜杠面板面挂编辑器
        // 根（恒在层级，面板未开时 open=false 可
        // 读）——状态直读 EditorModel 斜杠三位
        // （slashBlockId/slashQuery/slashSel），选
        // 中命令由 SlashCmds.rowCommands 单源派
        // 生；动作走 slashMoveSel/slashApply-
        // Selected 具名入口（与键盘导航/回车执行
        // 同体），close 为模型 close() 同写（直
        // 置 slashBlockId=nil）。
        .background(UITestAnchor(providesFrame: true) {
            UITestSurfaceEntry(
                id: "editor.slashPanel", kind: "panel",
                instance: "-",
                actions: [
                    "applySelected": { _ in
                        editor.slashApplySelected()
                    },
                    "moveSel": { d in
                        editor.slashMoveSel(
                            Int(d ?? 1))
                    },
                    "close": { _ in
                        editor.slashBlockId = nil
                    },
                ],
                state: [
                    "open": {
                        editor.slashBlockId != nil
                            ? "true" : "false"
                    },
                    "query": { editor.slashQuery },
                    "sel": { "\(editor.slashSel)" },
                    "count": {
                        "\(SlashCmds.rowCommands(editor.slashQuery).count)"
                    },
                    "selAct": {
                        let cmds = SlashCmds
                            .rowCommands(editor.slashQuery)
                        guard !cmds.isEmpty else {
                            return ""
                        }
                        let i = min(max(editor.slashSel, 0),
                                    cmds.count - 1)
                        return cmds[i].act
                    },
                    // U2 P3 扩展三值（EDT-36）：
                    // panelH = 实测回写（内容/实高
                    // 同值口径见探针注）、panelMaxH
                    // = cap 同点回写。
                    "panelH": { "\(ui.slashPanelH)" },
                    "panelMaxH": {
                        "\(ui.slashPanelMaxH)"
                    },
                ])
        })
        .onChange(of: ui.showMenu) { open in
            // 菜单惰性构建的抢先兜底：预建时点（转场
            // 落定）未到就打开，立即建整树。
            if open && !ui.menuBuilt { ui.menuBuilt = true }
        }
        .onChange(of: editor.settleTick) { _ in
            // 菜单预建的落定触发面（A-7）：转场落定
            // 拍建整树，此后稳态打开带进出场动画；
            // 落定前打开由上方 showMenu 兜底即时建。
            if !ui.menuBuilt { ui.menuBuilt = true }
        }
        .onChange(of: ui.bgClosing) { closing in
            // 出场编排：220ms 后（gen 仍有效且仍在出场
            // 态）才应用待生效颜色并卸载底表。
            guard closing else { return }
            let gen = ui.bgGen
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.22) {
                guard ui.bgGen == gen, ui.bgClosing else {
                    return
                }
                if ui.bgPendingApply {
                    editor.applyBgSheetColor(ui.bgPendingColor)
                }
                ui.showBgSheet = false
                ui.bgClosing = false
            }
        }
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    syncWide(geo.size)
                    ui.safeBottom =
                        geo.safeAreaInsets.bottom
                }
                .onChange(of: geo.size) { newSize in
                    syncWide(newSize)
                }
                .onChange(of: geo.safeAreaInsets.bottom) {
                    sb in
                    // CREATE kb 打点：首次由 0 变非零
                    // ≈ 键盘开始呈现（落定近似）。
                    if ui.safeBottom == 0 && sb > 0 {
                        editor.noteCreateKb()
                    }
                    ui.safeBottom = sb
                    // 键盘可见边沿（完成胶囊触发源）
                    // 不在此发布：safeBottom 静息 = 设
                    // 备安全区（非 0），sb > 0 派生会
                    // 在首次升起后闩锁为真、胶囊永不
                    // 回缩（0.9.56 真机回归，定案
                    // fix_donecapsule_retract.md）；
                    // kbVisible 已移交 EditorUI 的键
                    // 盘通知单点喂入，本段只管量测类
                    // 三件（safeBottom/CREATE/kbPad）。
                    // 底距落定应用（0.9.48）：动画期逐
                    // 帧值只记 safeBottom，kbPad 去抖后
                    // 一次生效、不逐帧重排内容。
                    ui.settleKbPad(sb)
                }
        })
        .onAppear {
            Library.markScene(LaunchStep.sceneEditor)
            // 打开留痕单点收敛（G4）：行点按/网格/右
            // 键菜单/wiki/反向链接全部入口都经本页出
            // 现，一处记行即全覆盖（Web row open 口径）。
            DiagLog.shared.log(.info,
                "APP row open \(editor.item.id)")
            DiagLog.shared.log(.info,
                "SCROLL open blocks=\(editor.blocks.count) "
                + "types=\(editor.blocks.map { $0.type }.joined(separator: ","))")
            // 标题草稿/反链初值已在 init 种子化
            // （0.9.48），此处不再回写 @Published 触
            // 发二次全量 body（治 S2）。
            // 菜单整树惰性预建：改挂转场落定事件
            // （editor.settleTick，宿主在转场落定单
            // 点发布）——已落定呈现（关联替换等）
            // settleTick 已 >0、本轮即建；普通 push
            // 由下方 onChange 在落定拍建。旧
            // onAppear + 0.6s 经验常数定时预建已删
            // （补丁债偿还批一 A-7），稳态打开的进
            // 出场动画口径不变。
            if editor.settleTick > 0, !ui.menuBuilt {
                ui.menuBuilt = true
            }
            // 新建篇初始落焦：由首个文本块视图认领
            // （BlockTextView.updateUIView），但须等
            // 转场宿主在 push 落定后开门（0.9.50 呈现
            // 重构：认领不再落在转场中段、键盘不与转
            // 场抢帧）。此处只记 CREATE 计时的出现点。
            editor.markCreateAppear()
        }
        .toolbar(.hidden, for: .navigationBar)
        // 图片页呈现已移交转场宿主（0.9.50）：旧形态
        // 经本视图的 navigationDestination 挂在首页
        // NavigationStack 上；编辑器改由 UIKit push
        // 承载后无栈祖先可挂，改由宿主订阅
        // editor.imageTarget 直接 push 图片页承载控
        // 制器（置位 push/清空 pop/关闭反向清空，语
        // 义逐项等价，见 MomentEditorTransition）。
        .onChange(of: editor.linkFormBlockId) { id in
            if id != nil {
                ui.linkDraft = "https://"
                ui.linkError = false
            }
        }
        .onDisappear {
            let estH = editor.blocks.reduce(0) {
                $0 + $1.height
            } + CGFloat(max(0, editor.blocks.count - 1)) * 6
                + 155 + 220 + 40
            DiagLog.shared.log(.info,
                "SCROLL close maxY=\(Int(editor.scrollState.maxScrollY)) "
                + "estContentH=\(Int(estH)) "
                + "viewH=\(Int(ui.viewH)) "
                + "heights=\(editor.blocks.map { Int($0.height) })")
            editor.saveNow()
        }
        .animation(.easeOut(duration: 0.18),
                   value: editor.slashBlockId ?? "")
        .confirmationDialog(Lang.t("editor.avatar_title"),
            isPresented: Binding(
                get: { ui.showAvatarChoice },
                set: { ui.showAvatarChoice = $0 }),
            titleVisibility: .visible) {
            Button(Lang.t("editor.avatar_change")) { ui.showAvatarPicker = true }
            Button(Lang.t("editor.avatar_reset"), role: .destructive) {
                editor.library.setAvatar(
                    for: editor.item.id, dataURL: nil)
            }
            Button(Lang.t("action.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: Binding(
            get: { ui.showAvatarPicker },
            set: { ui.showAvatarPicker = $0 })) {
            PhotoPicker { data, _ in
                // 统一转 JPEG data URL 存 avatars 通道
                // （与 Web 文件直读形同为 data URL）。
                if let img = UIImage(data: data),
                   let jpg = img.jpegData(
                    compressionQuality: 0.85) {
                    editor.library.setAvatar(
                        for: editor.item.id,
                        dataURL: "data:image/jpeg;base64,"
                            + jpg.base64EncodedString())
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { ui.showBgImagePicker },
            set: { ui.showBgImagePicker = $0 })) {
            PhotoPicker { data, pname in
                let fid = "att-" + UUID().uuidString
                    .prefix(12).lowercased()
                guard editor.library.putAttachment(
                    fid, data, name: pname) else {
                    DiagLog.shared.log(.error,
                        "背景图未生效（附件写入失败）fid=\(fid)")
                    return
                }
                editor.setBgImage(fid)
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { ui.showPhotoPicker },
            set: { ui.showPhotoPicker = $0 })) {
            PhotoPicker(
                onPick: { data, pname in
                    let fid = "att-" + UUID().uuidString
                        .prefix(12).lowercased()
                    guard editor.library.putAttachment(
                        fid, data, name: pname) else {
                        DiagLog.shared.log(.error,
                            "选图未成块（附件写入失败）fid=\(fid)")
                        return
                    }
                    editor.addImageBlock(fileId: fid)
                },
                allowVideo: true,
                onPickVideo: { data, pname in
                    // 选片路视频分流（F-15）：成 video
                    // 块而非图片/附件块。
                    let fid = "att-" + UUID().uuidString
                        .prefix(12).lowercased()
                    guard editor.library.putAttachment(
                        fid, data, name: pname) else {
                        DiagLog.shared.log(.error,
                            "选视频未成块（附件写入失败）fid=\(fid)")
                        return
                    }
                    editor.addVideoBlock(fileId: fid)
                })
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { editor.showReplacePicker },
            set: { editor.showReplacePicker = $0 })) {
            PhotoPicker { data, pname in
                let fid = "att-" + UUID().uuidString
                    .prefix(12).lowercased()
                guard editor.library.putAttachment(
                    fid, data, name: pname) else {
                    DiagLog.shared.log(.error,
                        "换图未生效（附件写入失败）fid=\(fid)")
                    return
                }
                editor.replaceImage(fileId: fid)
            }
            .ignoresSafeArea()
        }
        // B-06（m-05）：系统 sheet 唤起前清斜杠会
        // 话——Web openSlashImage/openSlashGallery
        // 在 input.click 前 closeMenu；原生 sheet
        // 关闭后焦点回文本视图重跑 updateSlash，
        // 陈旧会话令面板在选图返回后复现（幽灵面
        // 板）。三 sheet 呈现真值任一转真即清面板
        // 态；token 文本不动（closeMenu 只关菜单
        // 同界），linkForm 会话独立、不在此列。
        .onChange(of: ui.showPhotoPicker) { v in
            if v { editor.slashBlockId = nil }
        }
        .onChange(of: ui.showFilePicker) { v in
            if v { editor.slashBlockId = nil }
        }
        .onChange(of: editor.showReplacePicker) { v in
            if v { editor.slashBlockId = nil }
        }
        .modifier(CardEditSheets(editor: editor, ui: ui))
        .sheet(isPresented: Binding(
            get: { ui.shareURL != nil },
            set: { if !$0 { ui.shareURL = nil } })) {
            if let url = ui.shareURL {
                ShareSheet(url: url)
            }
        }
        .confirmationDialog(Lang.t("menu.attach"),
            isPresented: Binding(
                get: { ui.showAttachChoice },
                set: { ui.showAttachChoice = $0 }),
            titleVisibility: .visible) {
            Button(Lang.t("attach.pick_media")) { ui.showPhotoPicker = true }
            Button(Lang.t("attach.pick_file")) { ui.showFilePicker = true }
            Button(Lang.t("action.cancel"), role: .cancel) {}
        }
        .fileImporter(isPresented: Binding(
            get: { ui.showFilePicker },
            set: { ui.showFilePicker = $0 }),
            allowedContentTypes: [.item]) { result in
            if case .success(let url) = result {
                let scoped = url.startAccessingSecurityScopedResource()
                defer {
                    if scoped {
                        url.stopAccessingSecurityScopedResource()
                    }
                }
                if let data = try? Data(contentsOf: url) {
                    let fid = "att-" + UUID().uuidString
                        .prefix(12).lowercased()
                    guard editor.library.putAttachment(
                        fid, data,
                        name: url.lastPathComponent) else {
                        DiagLog.shared.log(.error,
                            "附件未成块（写入失败）fid=\(fid)")
                        return
                    }
                    // 视频分流（F-15）：系统内容类型
                    // （资源值优先、扩展名兜底）合
                    // .movie 者成 video 块，不再降为
                    // 附件文件行；余皆维持附件块。
                    let ftype = (try? url.resourceValues(
                        forKeys: [.contentTypeKey]))?
                        .contentType
                        ?? UTType(filenameExtension:
                            url.pathExtension)
                    if ftype?.conforms(to: .movie) == true {
                        editor.addVideoBlock(fileId: fid)
                    } else {
                        editor.addAttachmentBlock(
                            fileId: fid,
                            name: url.lastPathComponent,
                            size: data.count)
                    }
                }
            }
        }
    }

    // 斜杠面板（Web 口径）：空查询 = 最近使用 + 基础块 +
    // 媒体块分组；有查询 = 拼音/关键词/中文过滤平铺；
    // 无匹配出提示行。点选即执行（Editor 作用域）。
    /// 卡片浮层菜单呈现层（Web CardMenuLayer 口径）：
    /// 错误徽章层（Web .eb-badge/.eb-panel 口径）：
    /// 贴卡下 8px、放不下上翻、宽 216、高按项数（有
    /// 编辑 114 / 无 64）；点遮罩关闭（并退出可能残
    /// 留的卡编辑态，Web 口径）。独立成段避免 EditorView
    /// body 类型检查超时。
    private var cardMenuLayer: some View {
        GeometryReader { geo in
            let menuBid = editor.cardMenuBlockId ?? ""
            let blk = editor.blocks.first { $0.id == menuBid }
            let top = (blk?.frameMinY ?? 160)
                + (editor.twoPaneIndependent ? 155 : 0)
            let bh = blk?.height ?? 24
            let hasEdit = blk.map {
                EditorModel.editCardTypes.contains($0.type)
            } ?? false
            let panelH: CGFloat = hasEdit ? 114 : 64
            let below = top + bh + 8
            let panelTop = below + panelH
                > geo.size.height - 12
                ? max(12, top - 8 - panelH)
                : below
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    editor.cardMenuBlockId = nil
                    editor.exitCardEdit(via: "scrim")
                }
            cardMenuPanel(block: blk, hasEdit: hasEdit)
                .frame(width: 216)
                .position(x: panelLeftX(block: blk,
                                        panelW: 216,
                                        viewW: geo.size.width)
                            + 108,
                          y: panelTop + panelH / 2)
        }
        // 自检驱动注册（fix_card_edit_chrome_
        // lifecycle）：卡菜单面——edit 动作与菜单
        // 「编辑」项同体（cardMenuEditAction），
        // 面只在菜单在席时存在（与手指可达性同
        // 条件），场景经 拾起→本面 edit 完成进入
        // 卡编辑态的真链。
        .background(UITestAnchor(providesFrame: false) {
            UITestSurfaceEntry(
                id: "editor.cardMenu", kind: "menu",
                instance: editor.cardMenuBlockId ?? "-",
                actions: [
                    "edit": { _ in
                        if let blk = editor.blocks.first(
                            where: {
                                $0.id
                                    == editor.cardMenuBlockId
                            }) {
                            cardMenuEditAction(blk)
                        }
                    },
                ],
                state: [
                    "blockId": {
                        editor.cardMenuBlockId ?? ""
                    },
                    "hasEdit": {
                        (editor.blocks.first {
                            $0.id
                                == editor.cardMenuBlockId
                        }.map {
                            EditorModel.editCardTypes
                                .contains($0.type)
                        } ?? false) ? "true" : "false"
                    },
                ])
        })
    }

    /// 浮层面板左缘（屏幕坐标）：锚触发块所在栏左缘，
    /// 视口两侧 12 钳制。单列/flow 下块的 frameMinX 已
    /// 是全内容坐标；independent 右栏是栏内坐标，须加
    /// 栏原点（边距 + 栏宽 + 栏距）。
    private func panelLeftX(block: BlockState?,
                            panelW: CGFloat,
                            viewW: CGFloat) -> CGFloat {
        guard let block else { return 16 }
        var x = 16 + block.frameMinX
        if editor.twoPaneIndependent && ui.wide,
           let idx = editor.blocks.firstIndex(
            where: { $0.id == block.id }),
           idx >= min(editor.columnBoundaryIndex,
                      editor.blocks.count) {
            let contentW = min(viewW, 1440)
            let margin = (viewW - contentW) / 2 + 16
            let gap = min(52, max(28, viewW * 0.032))
            // 右栏原点账（L-2 栏内距后）：左栏宽 =
            // （内容宽 − 横边距 32 − 线 1）/ 2，其后
            // 线 1 + 右内距（gap + 15）即右内容左缘。
            let colW = (contentW - 32 - 1) / 2
            x = margin + colW + 1 + gap + 15
                + block.frameMinX
        }
        return min(max(x, 12), max(12, viewW - panelW - 12))
    }

    /// 卡片浮层菜单本体（Web .card-menu-panel：项与
    /// ••• 菜单同 menuItem 度量，浮层档、radius 22）。
    private func cardMenuPanel(block: BlockState?,
                               hasEdit: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if hasEdit, let block {
                menuItem(icon: Icons.pencil, title: Lang.t("cardmenu.edit")) {
                    cardMenuEditAction(block)
                }
            }
            if let block {
                menuItem(icon: Icons.trash, title: Lang.t("editor.delete_block"),
                         danger: true) {
                    // 菜单/编辑态的收口已随 delete-
                    // Block 模型单点（fix_card_edit_
                    // chrome_lifecycle），本项不再手
                    // 动预清。
                    editor.deleteBlock(block)
                    DiagLog.shared.log(.info,
                        "EDIT card menu delete \(block.id)")
                }
            }
        }
        .padding(7)
        .overlayCard()
    }

    /// 卡菜单「编辑」项入口（具名单点，fix_card_
    /// edit_chrome_lifecycle）：菜单项点按与自检
    /// 驱动 editor.view 的 cardEditEnter 动作同体
    /// ——关菜单后，音乐卡走即时输 URL 动作（Web
    /// 口径、无持续编辑态），余者经状态机
    /// enterCardEdit 进入。
    private func cardMenuEditAction(_ block: BlockState) {
        editor.cardMenuBlockId = nil
        if block.type == "musicCard" {
            ui.musicURLDraft =
                block.node["url"] as? String ?? ""
            ui.musicEditBlockId = block.id
        } else {
            editor.enterCardEdit(block)
        }
    }

    /// 块类型转换菜单呈现层（0.9.47）：锚定/翻转/钳
    /// 制与 cardMenuLayer 同口径；由按压引擎拾起时
    /// 置位 blockMenuBlockId（行侧 onPickup），转入
    /// 拖动自动收起、原地松手留存，点遮罩关闭。项
    /// 集 = 旧 .contextMenu 全集（文本块七项转换 +
    /// 删除块；非文本非卡行只有删除块），面板高按
    /// 项数（menuItem 50/项 + 内距 14）、上限 340
    /// 超出内滚。
    private var blockMenuLayer: some View {
        GeometryReader { geo in
            let menuBid = editor.blockMenuBlockId ?? ""
            let blk = editor.blocks.first { $0.id == menuBid }
            let top = (blk?.frameMinY ?? 160)
                + (editor.twoPaneIndependent ? 155 : 0)
            let bh = blk?.height ?? 24
            let itemCount = (blk?.isText == true ? 7 : 0) + 1
            let panelH = min(CGFloat(itemCount) * 50 + 14,
                             340)
            let below = top + bh + 8
            let panelTop = below + panelH
                > geo.size.height - 12
                ? max(12, top - 8 - panelH)
                : below
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    editor.blockMenuBlockId = nil
                }
            blockMenuPanel(block: blk)
                .frame(width: 216, height: panelH)
                .position(x: panelLeftX(block: blk,
                                        panelW: 216,
                                        viewW: geo.size.width)
                            + 108,
                          y: panelTop + panelH / 2)
        }
    }

    /// 类型转换菜单本体（项与动作 = 旧 .contextMenu
    /// 全集同义；浮层档、radius 22 与卡菜单同形态）。
    private func blockMenuPanel(block: BlockState?)
        -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let block, block.isText {
                    menuItem(icon: Icons.textAlignleft,
                             title: Lang.t("menu.paragraph")) {
                        editor.blockMenuBlockId = nil
                        editor.setBlockType(block,
                                            type: "paragraph")
                    }
                    menuItem(icon: Icons.textformatSize,
                             title: Lang.t("slash.heading1")) {
                        editor.blockMenuBlockId = nil
                        editor.setBlockType(block,
                                            type: "heading",
                                            level: 1)
                    }
                    menuItem(icon: Icons.textformatSize,
                             title: Lang.t("slash.heading2")) {
                        editor.blockMenuBlockId = nil
                        editor.setBlockType(block,
                                            type: "heading",
                                            level: 2)
                    }
                    menuItem(icon: Icons.textformatSize,
                             title: Lang.t("slash.heading3")) {
                        editor.blockMenuBlockId = nil
                        editor.setBlockType(block,
                                            type: "heading",
                                            level: 3)
                    }
                    menuItem(icon: Icons.checklist,
                             title: Lang.t("slash.todo")) {
                        editor.blockMenuBlockId = nil
                        editor.setBlockType(block,
                                            type: "todo")
                    }
                    menuItem(icon: Icons.quoteOpening,
                             title: Lang.t("slash.quote")) {
                        editor.blockMenuBlockId = nil
                        editor.setBlockType(block,
                                            type: "quote")
                    }
                    menuItem(icon: Icons.exclamationmarkBubble,
                             title: Lang.t("callout.tip")) {
                        editor.blockMenuBlockId = nil
                        editor.setBlockType(block,
                                            type: "callout")
                    }
                }
                if let block {
                    menuItem(icon: Icons.trash, title: Lang.t("menu.delete_block"),
                             danger: true) {
                        editor.blockMenuBlockId = nil
                        editor.deleteBlock(block)
                        DiagLog.shared.log(.info,
                            "DRAG menu delete id=\(block.id)")
                    }
                }
            }
            .padding(7)
        }
        .overlayCard()
    }

    /// 斜杠/链接面板浮层（从 body 拆出独立计算属性：
    /// EditorView.body 有类型检查超时前科，呈现段一律
    /// 拆出、body 只留一行引用）。锚定触发块（Web
    /// render.rs:651-659 口径）：锚底 + 10 定顶边、放
    /// 不下按实测高上翻、限高随锚位动态收缩（min
    /// (320, 视口 − 顶边 − 16)；上翻支下限 120 为横
    /// 屏矮高保底——Web 仅 320 硬顶、无锚位下限，
    /// 此为原生保底不冲突，审计 L-3）。此前按 320
    /// 写死估高定中心，短列表顶边下移可达约 100px
    /// （线 2 #52）。占位账：纵向锚优先触发行
    /// （B-03：slashAnchor*Y 窗口系，与横向锚同通
    /// 道同源）——belowTop = 行底 + 10、上翻与限
    /// 高按行顶算；锚缺失/异块回退旧账：top = 触
    /// 发块顶（frameMinY，independent +155 与卡
    /// 菜单同口径）、belowTop = top + 块高 + 10。
    /// 底安全距 12（Web 判翻 vh−8 的既有近似）。
    private var slashLayer: some View {
        GeometryReader { geo in
            let blk = editor.blocks.first {
                $0.id == (editor.linkFormBlockId
                    ?? editor.slashBlockId)
            }
            let top = (blk?.frameMinY ?? 160)
                + (editor.twoPaneIndependent ? 155 : 0)
            let bh = blk?.height ?? 24
            let panelW = slashPanelWidth(
                viewW: geo.size.width)
            let viewH = geo.size.height
            let hRaw = min(
                ui.slashPanelH > 0
                    ? ui.slashPanelH
                    : slashEstimateH(), 320)
            let anchored = blk != nil
                && editor.slashAnchorBlockId == blk?.id
            let anchorTop = anchored
                ? editor.slashAnchorTopY : top
            let belowTop = anchored
                ? editor.slashAnchorBottomY + 10
                : top + bh + 10
            let flipped = belowTop + hRaw > viewH - 12
            let panelTop = flipped
                ? max(12, anchorTop - 10 - hRaw) : belowTop
            let maxH = flipped
                ? min(320, max(anchorTop - 10 - 12, 120))
                : min(320, viewH - panelTop - 16)
            let h = max(min(hRaw, maxH), 0)
            Group {
                if editor.linkFormBlockId != nil {
                    linkFormPanel(maxH: maxH)
                } else {
                    slashPanel(maxH: maxH)
                }
            }
            .frame(width: panelW)
            .onGeometryChange(
                for: CGFloat.self
            ) { proxy in
                proxy.size.height
            } action: { newH in
                if abs(newH - ui.slashPanelH) > 0.5 {
                    ui.slashPanelH = newH
                }
                // cap 同点回写（U2）：maxH 与上方渲
                // 染同一局部值，零第二公式。
                if abs(maxH - ui.slashPanelMaxH) > 0.5 {
                    ui.slashPanelMaxH = maxH
                }
            }
            .position(
                x: slashPanelLeft(panelW: panelW,
                                  viewW: geo.size.width)
                    + panelW / 2,
                y: panelTop + h / 2)
        }
        .transition(.opacity)
    }

    /// 斜杠面板宽（J2-F17，Web render.rs:637-650 公
    /// 式逐项移植）：每行估宽 = 24（图标槽）+ 10（行
    /// 间距）+ 标题字数 ×16 +（有 shortcut 时 8 +
    /// 其字数 ×8）+ 22（行右内距），分组命令另 +20
    /// （最近丸预留）；内容宽初值 240、全命令取大；
    /// 面板宽 = min(360, max(220, 内容宽 + 12,
    /// 视口宽 − 24))。标题取当前呈现串（SlashCmds
    /// 数据表即呈现源，与 Web 的 i18n t() 同源口
    /// 径；i18n I4 换键后自动跟随）。
    private func slashPanelWidth(viewW: CGFloat) -> CGFloat {
        var maxContent: CGFloat = 240
        for c in SlashCmds.all {
            var w: CGFloat = 24 + 10
                + CGFloat(c.title.count) * 16 + 22
            if !c.shortcut.isEmpty {
                w += 8 + CGFloat(c.shortcut.count) * 8
            }
            if c.group > 0 { w += 20 }
            if w > maxContent { maxContent = w }
        }
        return min(360, max(220, maxContent + 12,
                            viewW - 24))
    }

    /// 斜杠面板左缘（J2-F18，Web render.rs:650）：
    /// left = min(视口宽 − 面板宽 − 12, 锚 X − 8)，
    /// 再钳 ≥12（窗口左缘即视口左缘 vx=0）。
    private func slashPanelLeft(panelW: CGFloat,
                                viewW: CGFloat) -> CGFloat {
        max(min(viewW - panelW - 12,
                editor.slashAnchorX - 8), 12)
    }

    /// 斜杠面板首帧构成估高（实测回写前避免跳变）：
    /// 16（内距）+ 组头数 × 30 + 行数 × 48，钳
    /// [48, 320]；空态约 120。与 slashPanel 同源
    /// （SlashCmds.rows 单源计数）。
    private func slashEstimateH() -> CGFloat {
        let rows = SlashCmds.rows(editor.slashQuery)
        var headers = 0
        var cmds = 0
        for r in rows {
            switch r {
            case .head: headers += 1
            case .cmd: cmds += 1
            }
        }
        let est: CGFloat = cmds == 0
            && !editor.slashQuery.isEmpty
            ? 120
            : 16 + CGFloat(headers) * 30
                + CGFloat(cmds) * 48
        return min(max(est, 48), 320)
    }

    private func slashPanel(maxH: CGFloat) -> some View {
        let q = editor.slashQuery
        let rows = SlashCmds.rows(q)
        let hasCmd = rows.contains {
            if case .cmd = $0 { return true }
            return false
        }
        return VStack(alignment: .leading, spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if !hasCmd {
                            slashEmptyState
                        } else {
                            ForEach(Array(rows.enumerated()),
                                    id: \.offset) { idx, row in
                                switch row {
                                case .head(let title):
                                    slashGroupHeader(
                                        title,
                                        first: idx == 0)
                                case .cmd(let cmd,
                                          let recent,
                                          let cidx):
                                    slashRow(
                                        cmd, recent: recent,
                                        selected: cidx
                                            == editor.slashSel,
                                        query: q, cidx: cidx)
                                        .id("slash-row-\(cidx)")
                                }
                            }
                        }
                    }
                    .padding(8)
                }
                .onChange(of: editor.slashSel) { sel in
                    // 选中行跟随（Web setSel 的 scroll-
                    // IntoView nearest 口径；scrollTo
                    // 无锚点 = 最小滚动到可见）。
                    proxy.scrollTo("slash-row-\(sel)")
                }
            }
        }
        .frame(maxHeight: maxH)
        .overlayCard()
    }

    /// 斜杠空态（Web .slash-empty-state 口径，J2-F25）：
    /// 容器 padding 24/12/20、主文 13 次级色、图标
    /// 28 + opacity 0.45 + 下距 8、提示 11 次级色
    /// opacity 0.75 + 上距 8。
    private var slashEmptyState: some View {
        VStack(spacing: 0) {
            Image(systemName: Icons.magnifyingglass)
                .font(FontFactory.font(size: f28, weight: .regular))
                .foregroundStyle(
                    T.textSecondary.opacity(0.45))
                .padding(.bottom, 8)
            Text(Lang.t("slash.no_match"))
                .font(FontFactory.font(size: f13, weight: .regular))
                .foregroundStyle(T.textSecondary)
            HStack(spacing: 4) {
                Text(Lang.t("slash.empty_hint_lead"))
                slashKbd("bt")
                Text(Lang.t("slash.empty_hint_1") + " ·")
                slashKbd("tp")
                Text(Lang.t("slash.empty_hint_2") + " ·")
                slashKbd("yykp")
                Text(Lang.t("slash.empty_hint_3"))
            }
            .font(FontFactory.font(size: f11, weight: .regular))
            .foregroundStyle(T.textSecondary)
            .opacity(0.75)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
        .padding(.top, 24)
        .padding(.bottom, 20)
    }

    private func slashKbd(_ t: String) -> some View {
        Text(t)
            .font(.system(size: f10, design: .monospaced))
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(T.fillHover,
                        in: RoundedRectangle(
                            cornerRadius: 4))
    }

    /// 斜杠组头（Web .slash-section-heading 口径，
    /// J2-F22）：padding 6/8/4、11/700、tracking
    /// 0.035em（=0.385pt）、uppercase、opacity 0.8；
    /// 非首组顶缘 0.5 边线（--border-color）贴组头
    /// 盒顶、不另加纵向 spacer。
    private func slashGroupHeader(_ t: String,
                                  first: Bool) -> some View {
        Text(t)
            .font(FontFactory.font(size: f11, weight: .bold))
            .tracking(0.385)
            .textCase(.uppercase)
            .foregroundStyle(
                T.textSecondary.opacity(0.8))
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .overlay(alignment: .top) {
                if !first {
                    Rectangle()
                        .fill(T.borderSoft)
                        .frame(height: 0.5)
                }
            }
    }

    /// 斜杠行命中高亮文本（Web .slash-match）：命
    /// 中段 fill-accent-18 底 + 字重粗体（原 650、
    /// 2026-11-29 两档改判归粗体）+ 主色；padding 0 2px/radius 3 在
    /// AttributedString 无对应面（同 == 高亮先例，
    /// 登记近似：仅底色+字重+字色）。
    private func slashHlText(_ text: String,
                             query: String,
                             size: CGFloat,
                             weight: Font.Weight,
                             color: Color) -> Text {
        // 字体走工厂出口（fix_search_text_font_
        // factory）：旧 .system(size:weight:) 裸构
        // 造不响应 legibility；入参 size 为已缩放
        // 喂点、工厂 SwiftUI 出口不二次缩放。
        // Font.Weight → UIFont.Weight 同名档映射
        // （工厂出口的入参域）。
        let uiWeight: UIFont.Weight
        switch weight {
        case .ultraLight: uiWeight = .ultraLight
        case .thin: uiWeight = .thin
        case .light: uiWeight = .light
        case .medium: uiWeight = .medium
        case .semibold: uiWeight = .semibold
        case .bold: uiWeight = .bold
        case .heavy: uiWeight = .heavy
        case .black: uiWeight = .black
        default: uiWeight = .regular
        }
        func seg(_ s: String) -> AttributedString {
            var a = AttributedString(s)
            a.font = FontFactory.font(size: size,
                                      weight: uiWeight)
            a.foregroundColor = color
            return a
        }
        let (pre, mid, post) = SlashCmds.hlParts(
            text, SlashCmds.normQuery(query))
        guard let mid else { return Text(seg(text)) }
        var m = AttributedString(mid)
        m.font = FontFactory.font(size: size, weight: .bold)
        m.foregroundColor = T.textMain
        m.backgroundColor = T.fillAccent18
        return Text(seg(pre) + m + seg(post))
    }

    private func slashRow(_ cmd: SlashCmd,
                          recent: Bool = false,
                          selected: Bool = false,
                          query: String = "",
                          cidx: Int = -1) -> some View {
        Button {
            editor.applySlash(cmd.act)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: cmd.icon)
                    // 字形封顶（impl_dt_layout_resilience）：
                    // 同 menuItem 口径，封顶至槽宽 24；标题
                    // 三项另乘 iconScale（标题梯度成比例派
                    // 生，见 SlashCmd.iconScale），H1 与其
                    // 余行同大、H2/H3 依次收窄。
                    .font(FontFactory.font(
                        size: min(f20, 24) * cmd.iconScale,
                        weight: .regular))
                    .foregroundStyle(T.accent)
                    .frame(width: 24, height: 24)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        slashHlText(cmd.title, query: query,
                                    size: f14,
                                    weight: .bold,
                                    color: T.textMain)
                        if recent {
                            // 最近丸（Web .slash-recent-
                            // pill + 面板覆盖口径，J2-F24）：
                            // 字 11、glass-label 色、pad
                            // 2/6、胶囊 glass-control 底 +
                            // 0.5 glass-control 边。
                            Text(Lang.t("slash.recent_pill"))
                                .font(FontFactory.font(size: f11, weight: .regular))
                                .foregroundStyle(T.glassLabel)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                // 玻璃面单点（GL80）：旧
                                // 手写 tint 填充无材质层、
                                // 与单点分叉，改走
                                // glassControl 同栈。
                                .glassControl(radius: Radius.pill)
                        }
                    }
                    slashHlText(cmd.sub, query: query,
                                size: f12, weight: .regular,
                                color: T.textSecondary)
                        .lineLimit(1)
                }
                Spacer()
                if !cmd.shortcut.isEmpty {
                    Text(cmd.shortcut)
                        .font(.system(size: f11,
                                      design: .monospaced))
                        .foregroundStyle(T.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            T.fillHover,
                            in: RoundedRectangle(
                                cornerRadius: 6))
                        // 面板内丸整体 opacity 0.78
                        // （Web .slash-panel .slash-
                        // shortcut !important，J2-F23）。
                        .opacity(0.78)
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
            .background {
                // 键盘选中态（Web .slash-row.sel =
                // fill-hover）。
                if selected {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(T.fillHover)
                }
            }
        }
        .buttonStyle(RowPressStyle(radius: 14))
        .onHover { hovering in
            // 指针悬停设选（Web mouseenter → setSel）。
            if hovering && cidx >= 0 {
                editor.slashSel = cidx
            }
        }
        // 行间外距（Web .slash-row margin:1px 0，
        // J2-F21）：相邻行间合成 2、首尾各 1。
        .padding(.vertical, 1)
    }

    /// 链接表单（Web .slash-link-form 口径）：面板内原
    /// 地替换列表——标题、预填 https:// 的输入框、校验
    /// 失败才出现的错误行、右对齐双胶囊钮。
    // maxH = 斜杠层可用高（impl_dt_layout_resilience）：
    // 表单自然高在大字号下约 300，矮高 × 大字号 ×
    // 低位块组合下旧形态靠测量定位、无高帽会两端
    // 溢出锚框——改限高内滚，卡面（overlayCard）
    // 挂滚动容器外层固定；默认档内容恒低于 maxH、
    // 呈现逐值不变。
    private func linkFormPanel(maxH: CGFloat) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 10) {
            Text(Lang.t("slash.link_form_title"))
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.textMain)
            TextField("https://example.com",
                      text: Binding(
                        get: { ui.linkDraft },
                        set: { ui.linkDraft = $0
                               ui.linkError = false }))
                .font(FontFactory.font(size: f14, weight: .regular))
                .keyboardType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                // 输入框（Web .slash-link-input 口径，
                // J2-F26）：padding 9/11、1px
                // --border-color 边、radius 10、
                // fill-subtle 底、min-height 44。
                .padding(.horizontal, 11)
                .padding(.vertical, 9)
                .frame(minHeight: 44)
                .background(T.fillSubtle,
                            in: RoundedRectangle(
                                cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(T.borderSoft,
                                      lineWidth: 1)
                }
                .focused($linkFieldFocused)
                .onSubmit { submitLinkForm() }
            if ui.linkError {
                Text(Lang.t("slash.link_invalid"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.danger)
            }
            HStack(spacing: 8) {
                Spacer()
                // 双钮同规（Web .slash-link-actions 口
                // 径，J2-F27）：字 600 13、min-width 76、
                // min-height 44、padding 0/14、1px 边、
                // radius 999；取消钮边 --border-color，
                // 提交钮边透明（同盒）。
                Button(Lang.t("action.cancel")) {
                    // 回命令列表（Web 口径，与 Esc 同）。
                    editor.linkFormBlockId = nil
                }
                .font(FontFactory.font(size: f13, weight: .bold))
                .foregroundStyle(T.textMain)
                .padding(.horizontal, 14)
                .frame(minWidth: 76, minHeight: 44)
                .background(T.fillHover,
                            in: Capsule())
                .overlay {
                    Capsule().strokeBorder(T.borderSoft,
                                           lineWidth: 1)
                }
                Button(Lang.t("slash.link_insert")) { submitLinkForm() }
                    .font(FontFactory.font(size: f13, weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .padding(.horizontal, 14)
                    .frame(minWidth: 76, minHeight: 44)
                    .background(T.accent, in: Capsule())
                    .overlay {
                        Capsule().strokeBorder(.clear,
                                               lineWidth: 1)
                    }
            }
        }
        .padding(12)
        }
        .frame(maxHeight: maxH)
        .overlayCard()
        .onAppear { linkFieldFocused = true }
    }

    private func submitLinkForm() {
        if editor.applyLink(url: ui.linkDraft) {
            ui.linkDraft = ""
            ui.linkError = false
        } else {
            ui.linkError = true
        }
    }

    // 页眉结构（根治）：单行 HStack = 返回钮 / 坞 / 更多
    // 钮，两侧等宽 Spacer 使坞居中、三者同顶线。旧
    // ZStack 叠层形态在真机上两钮不呈现（用户截图实
    // 证），弃用叠层、改流式同行布局，构造上不可能丢钮。
/// 编辑页页眉（独立视图结构体）：滚动偏移的观察隔离
/// 在此——scrollY 每帧变化只重演算页眉子树，不再连带
/// 整个块列表（长笔记滚动卡死/掉帧的根治；审计外
/// 用户实报「有些笔记滚动不了」）。
struct EditorHeaderView: View {
    @ObservedObject var editor: EditorModel
    @ObservedObject var ui: EditorView.EditorUI
    @ObservedObject var scroll: EditorScrollState
    // 语言观察（fix_i18n_live_refresh，[197]）：
    // 本头重演算同时驱动 TitleTextField 的
    // updateUIView（占位「无标题」经 applyFont
    // 刷新），缺观察时标题占位亦冻结旧语言。
    @EnvironmentObject private var langStore: LangStore
    /// 返回出口（0.9.50）：EditorView.onClose 下传，
    /// 由转场宿主 pop；在位时优先于环境 dismiss
    /// （呈现已改 UIKit push，dismiss 口径不作数）。
    var onBack: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    /// 标题焦点状态位（B-4 路径 B）：单一真相在
    /// TitleFieldControl（普通 Bool 状态）；字段
    /// 执行器（TitleTextField）据此 become/
    /// resign，真实第一响应者经委托回调收敛回
    /// 写。@FocusState 管不了 representable 字
    /// 段故退场；段内读点经 titleFocused 别名保
    /// 持不变（坞锁存/宽度/截断派生同源）。
    @StateObject private var titleControl =
        TitleFieldControl()
    private var titleFocused: Bool {
        titleControl.focused
    }

    /// 页眉量测通道（0.9.48，治 S2）：页眉可用宽只
    /// 被本视图的标题胶囊（capsuleWidth）消费，独立
    /// 观察对象自消费——旧实现经 EditorUI.headerW
    /// （@Published）回写，首帧量得即整页 body 多一
    /// 轮（T4）。与 scrollState 的隔离口径同理：量
    /// 测发布只失效消费它的子树。
    final class HeaderMeasure: ObservableObject {
        @Published var headerW: CGFloat = 0
    }
    @StateObject private var measure = HeaderMeasure()

    // 文字大小跟随系统（Dynamic Type 全量实装，
    // impl_dynamic_type_full）：页眉内无语义样式
    // 等值的字号走 ScaledMetric——f14 与标题字
    // 段字体（Marks.dynFont(size: 14, weight:
    // .bold)，.body 样式）同缩放比、f10 与
    // meta 量测字体（dynFont(size: 10, style:
    // .caption2)）同缩放比，渲染与量测恒同源。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .caption2)
    private var f10: CGFloat = 10
    @ScaledMetric(relativeTo: .title2)
    private var f22: CGFloat = 22
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption)
    private var f12: CGFloat = 12
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15
    @ScaledMetric(relativeTo: .title3)
    private var f20: CGFloat = 20
    // 字体代次观察（fix_dynamic_type_follow）：类
    // 别变更时页眉重演算——TitleTextField 的
    // updateUIView 随之刷新字体三面、胶囊宽量测
    // 以新档 dynFont 重算。
    @ObservedObject private var fontHub = FontHub.shared

    /// 坞态实时派生：滚动过阈值为紧凑。段内阈值
    /// 字面仅此一处（T24-3 锁）。
    private var liveDockCompact: Bool {
        scroll.scrollY > 30
    }

    /// 会话锁存（横排点按卡死根治，定案 fix_title_
    /// compact_freeze.md）：标题会话开始那一刻的坞
    /// 态，整场保持不变。非会话期由 onAppear、滚
    /// 动变化、失焦三点同步为实时值；会话期内无
    /// 任何写者。这是 Web S7 的结构等价——Web 驱
    /// 动坞布局的是 ed_scroll 信号，编辑期滚动处
    /// 理只记抑制行、根本不写该信号，布局值冻结
    /// 在会话起点，失焦后由后续滚动按当刻值归
    /// 位。旧实现是活公式（紧凑 = 滚动过阈值 且
    /// 非编辑中）：紧凑态点按置焦的同一更新内公
    /// 式由真翻假，headerOverlay 在横/竖两分支间
    /// 换结构，焦点事务中的 TextField 随之销毁
    /// 重建——.focused 的目标视图其结构身份是焦
    /// 点值本身的函数（自指涉），焦点回滚与
    /// onChange 写 titleBase 的整树重演算叠加成
    /// 环，横排点按必卡死；竖排公式恒假不翻转，
    /// 故独正常。本工具链无 @State 宏插件，锁存
    /// 与翻转计数由 ObservableObject 承载（与
    /// HeaderMeasure 同纪律）。
    final class DockSession: ObservableObject {
        @Published var latchedCompact = false
        /// 坞分支翻转计数（面包屑）：分支每次真
        /// 翻转 +1 并随翻转行入 Diag；若再现风
        /// 暴，任意一行上的计数即量级证据（与
        /// Web dockflip 逐翻转记行同口径）。
        @Published var flipCount = 0
    }
    @StateObject private var dockSession = DockSession()

    /// 坞分支（单点）：会话中读锁存、非会话读实
    /// 时。headerOverlay、capsuleWidth 与动画值
    /// 共用此派生，防口径漂移。
    private var dockCompact: Bool {
        titleFocused ? dockSession.latchedCompact : liveDockCompact
    }

    var body: some View {
        ZStack {
            headerOverlay
            // Esc 收口的键盘入口（隐形钮，仅硬件键盘）。
            Button("") { handleEscape() }
                .keyboardShortcut(.escape, modifiers: [])
                .opacity(0)
                .frame(width: 0, height: 0)
        }
        // 自检驱动注册（U1）：editor.view 面锚点
        // 挂页眉（编辑器在位期间页眉恒在层级，
        // 注册点即整篇编辑器的在位事实）——
        // frame 读 EditorUI 的 viewW/viewH 量
        // 测，close 走 closeEditor 具名入口，状
        // 态读直取编辑器模型与在席分叉判定。
        .background(UITestAnchor(providesFrame: true) {
            UITestSurfaceEntry(
                id: "editor.view", kind: "editor",
                instance: "-",
                frameInWindow: {
                    ui.viewW > 0
                        ? CGRect(x: 0, y: 0,
                                 width: ui.viewW,
                                 height: ui.viewH)
                        : nil
                },
                actions: [
                    "close": { _ in closeEditor() },
                ],
                state: [
                    "memoId": { editor.item.id },
                    "title": { editor.title },
                    "dirty": {
                        BridgeEditorSeat.isDiverged(
                            editor: editor,
                            library: editor.library)
                            ? "true" : "false"
                    },
                    "focusBlockId": {
                        editor.focusBlockId ?? ""
                    },
                    "draggingId": {
                        editor.draggingId ?? ""
                    },
                    // 卡编辑态在席回读（fix_card_
                    // edit_chrome_lifecycle 场景断
                    // 言源：状态机单点直读）。
                    "cardEditBlockId": {
                        editor.cardEditBlockId ?? ""
                    },
                    // U4a 注册面扩展：坞态与滚动量
                    // （EDT-06 紧凑变体断言源——坞态
                    // 是页眉派生、滚动量在独立滚动
                    // 状态对象，均只此处可读）。
                    "dockCompact": {
                        dockCompact ? "true" : "false"
                    },
                    "scrollY": { "\(scroll.scrollY)" },
                ])
        })
        // 紧凑态切换（Web 口径）：0.25s 缓动。动画值在
        // 本视图内读 scrollY，滚动重演算不外溢。
        .animation(.easeInOut(duration: 0.25),
                   value: dockCompact)
        // —— 会话锁存的同步点与翻转面包屑（写者纪
        // 律见 DockSession 注释：同步写仅此三处，
        // F28-3 锁写者封闭）——
        .onAppear { dockSession.latchedCompact = liveDockCompact }
        .onChange(of: scroll.scrollY) { _ in
            // 非会话期锁存跟随实时；会话期不写（冻
            // 结即 S7 抑制的落点）。值未变不写，免
            // 滚动帧频下无谓失效。
            if !titleFocused
                && dockSession.latchedCompact != liveDockCompact {
                dockSession.latchedCompact = liveDockCompact
            }
        }
        .onChange(of: titleControl.focused) { f in
            // 失焦归位：锁存同步回当刻实时值，分支
            // 随当刻滚动位置重定（Web 失焦后由后续
            // 滚动归位的即时等价）。
            if !f { dockSession.latchedCompact = liveDockCompact }
        }
        .onChange(of: dockCompact) { c in
            dockSession.flipCount += 1
            DiagLog.shared.log(.info,
                "EDIT dockflip compact=\(c ? 1 : 0) "
                + "src=\(titleFocused ? "session" : "scroll") "
                + "n=\(dockSession.flipCount)")
        }
    }

private var headerOverlay: some View {
    HStack(alignment: .top, spacing: 0) {
        Button {
            closeEditor()
        } label: {
            Image(systemName: Icons.chevronLeft)
                .font(FontFactory.font(size: f22, weight: .bold))
                .foregroundStyle(T.textMain)
                .frame(width: 46, height: 46)
                .glassControl(radius: Radius.pill)
        }
        // 无障碍标签（audit_full_20261129 G-9）：
        // 包内既有 editor.back_aria 键此前零消费。
        .accessibilityLabel(Lang.t("editor.back_aria"))
        // 与坞紧贴（Spacer 0）：Web 坞 left/right 62
        // 恰与钮外缘紧贴（62 对 62）；留 8 间隔会使
        // 胶囊宽上限比横排实际可用多 16，长标题顶限
        // 时溢出、胶囊被挤出横排（用户实报定因）。
        Spacer(minLength: 0)
        if dockCompact {
            // 紧凑态（Web .editor-title-dock.scrolled
            // 真值）：同一坞转横排——头像 72 不变、胶囊
            // 66 不变、gap 8、仅 meta 行 display:none。
            // 旧自创小胶囊（头像 32 + 高 46）与 Web 两
            // 模两样，整套弃用、两态共用同一坞组件。
            HStack(spacing: 8) {
                avatarButton
                titleCapsule(compact: true)
            }
        } else {
            VStack(spacing: 6) {
                avatarButton
                titleCapsule(compact: false)
            }
        }
        Spacer(minLength: 0)
        moreCapsule
    }
    .padding(.horizontal, 16)
    .padding(.top, 7)
    .background {
        GeometryReader { geo in
            Color.clear
                .onAppear { measure.headerW = geo.size.width }
                .onChange(of: geo.size.width) { w in
                    measure.headerW = w
                }
        }
    }
}

/// 完成胶囊展开派生（单点）：键盘可见且无更高层
/// 浮层/手势占用时展开。抑制格（状态矩阵，定案
/// impl_editor_done_capsule.md）：菜单/导出面板
/// 在位（showMenu/showExport）、背景底表在位
/// （showBgSheet）、拖拽拾起中（draggingId）、
/// 卡片/块菜单在位（cardMenuBlockId/blockMenu-
/// BlockId）——这些浮层都在页眉之上或接管手势，
/// 完成段一律抑制、胶囊保持圆钮（点 ••• 开菜单
/// 时胶囊同拍缩回、面板自上方盖入，无稳态重
/// 叠）。斜杠面板与链接表单不抑制：同属编辑会
/// 话，完成即既有失焦链的确定性出口（与旧键盘
/// 上方工具栏钮在位时的可达口径一致）。
private var doneExpanded: Bool {
    ui.kbVisible
        && !ui.showMenu && !ui.showExport
        && !ui.showBgSheet
        && editor.draggingId == nil
        && editor.cardMenuBlockId == nil
        && editor.blockMenuBlockId == nil
}

/// 尾随竖向胶囊（用户 2026-11-27 规格）：••• 圆
/// 钮与键盘态「完成」同容器变形——键盘弹起时圆
/// 钮向下延展成竖向胶囊（上段 •••、下段打勾），
/// 点勾收键盘、胶囊随键盘落下缩回圆钮。单容器
/// 单玻璃面：宽恒 46（玻璃钮直径）、帧高 46↔92
/// 动画、顶锚定（容器帧 .top 对齐 + 页眉 HStack
/// .top 对齐，••• 段一像素不动、只向下生长），
/// 展开高 = 两段各 46 同径相接（段间 0、无分隔
/// 线）；玻璃半径 999 在宽 46 下钳为 23，圆↔胶
/// 囊随高连续变形，GlassCard 的 clipShape 同步
/// 裁切下段。勾淡入滞后于高度动画（展开延迟
/// 0.1s 起淡、0.15s 完），收起反序（勾无延迟先
/// 淡出、高度随后缩）。浮层不占位：页眉本身是
/// EditorView ZStack 的悬浮层，胶囊增高不推正
/// 文；右边距 = 页眉横距 16（与圆钮现行一致），
/// z 序在正文之上、菜单面板之下（ZStack 序）。
private var moreCapsule: some View {
    let expanded = doneExpanded
    return VStack(spacing: 0) {
        Button {
            toggleEditorMenu()
        } label: {
            Image(systemName: Icons.ellipsis)
                // 无障碍标签（G-9）：既有 editor.
                // menu_aria 键此前零消费。
                .accessibilityLabel(
                    Lang.t("editor.menu_aria"))
                // 字形封顶（impl_dt_layout_resilience）：
                // 椭圆字形宽 ≈ 1.0em，f22 在大字号档达
                // ≈69pt、超 46 槽且玻璃 clipShape 裁切
                // 两侧圆点——封顶 34（字形 ≈34 宽、槽
                // 内余量 6/侧），帧公式 46↔92 不动、
                // 默认档逐值不变（22 < 34 不触发）。
                .font(FontFactory.font(size: min(f22, 34),
                              weight: .bold))
                .foregroundStyle(T.textMain)
                .frame(width: 46, height: 46)
                .contentShape(Rectangle())
        }
        Button {
            finishEditing()
        } label: {
            CheckmarkGlyph()
                .stroke(T.textMain, style: StrokeStyle(
                    lineWidth: 2.8, lineCap: .round,
                    lineJoin: .round))
                .frame(width: 22, height: 22)
                .frame(width: 46, height: 46)
                .contentShape(Rectangle())
        }
        .opacity(expanded ? 1 : 0)
        .allowsHitTesting(expanded)
        .accessibilityHidden(!expanded)
        .accessibilityLabel(Lang.t("editor.done_aria"))
        .animation(.easeInOut(duration: 0.15)
            .delay(expanded ? 0.1 : 0),
                   value: expanded)
    }
    .frame(width: 46, height: expanded ? 92 : 46,
           alignment: .top)
    // 自检驱动注册（U4a）：完成胶囊面——done 走
    // finishEditing 具名入口（与勾钮同一体），
    // expanded 读 doneExpanded 派生单源、kbVisible
    // 读键盘通知单点写位（EDT-09 断言源）。
    .background(UITestAnchor(providesFrame: false) {
        UITestSurfaceEntry(
            id: "editor.doneCapsule",
            kind: "capsule", instance: "-",
            actions: [
                "done": { _ in finishEditing() },
            ],
            state: [
                "expanded": {
                    doneExpanded ? "true" : "false"
                },
                "kbVisible": {
                    ui.kbVisible ? "true" : "false"
                },
            ])
    })
    .glassControl(radius: Radius.pill)
    .animation(.easeInOut(duration: 0.25),
               value: expanded)
    .onChange(of: expanded) { ex in
        DiagLog.shared.log(.info,
            "EDIT donecapsule \(ex ? "expand" : "collapse")")
    }
}

/// 「完成」（具名入口）：与旧键盘上方工具栏钮逐
/// 字同路——向响应链发送 resignFirstResponder，
/// 当前第一响应者走各自既有失焦链（标题字段 →
/// onEndEditing → commitTitle；块文本视图 →
/// textViewDidEndEditing 的提交/保存；链接表单
/// 字段同理），本入口不另做提交与保存。
private func finishEditing() {
    DiagLog.shared.log(.info, "EDIT donecapsule done")
    // 聚焦请求收口（fix_focus_request_revoke）：
    // 「完成」= 编辑会话收口——先经撤销单点清
    // 待投递聚焦请求，再发辞焦；否则请求投递/
    // 清账窗口内的 done 会被残留请求在辞焦后
    // 拉回编辑（键盘重现、branch 恒 editing，
    // 0.9.92 判读 §1.3）。无条件形：done 时刻
    // 任何待投递请求皆与收口相悖（迁移目标的
    // 请求若已投递成功，其清账/失焦链自洽、
    // 不经此面）。
    editor.revokePendingFocusRequest(via: "done")
    UIApplication.shared.sendAction(
        #selector(UIResponder.resignFirstResponder),
        to: nil, from: nil, for: nil)
    // 「完成」语义收全（fix_card_edit_chrome_
    // lifecycle）：卡编辑态与键盘编辑同为本页编
    // 辑态，完成一并退出（经状态机单点，非在席
    // 时 exitCardEdit 自守卫 no-op、行为不变）。
    editor.exitCardEdit(via: "done")
}

/// 标题提交（Web 口径）：仅失焦/回车提交，编辑中不落
/// 盘；非编辑态超 10 字截断显示。
/// Esc 收口（E5，Web 口径）：硬件键盘 Esc 按浮层
/// 优先级关闭——链接表单 > 斜杠面板 > 卡菜单 >
/// 卡编辑态 > 背景色底表 > 菜单/导出面板 > 标题
/// 编辑（还原草稿并失焦，标题 Esc 还原为 Web
/// 标题控制器口径）。卡两支为 fix_card_edit_
/// chrome_lifecycle 补入（Web overlay.rs 同序，
/// 旧链缺失、Esc 对卡编辑态无出口）。
private func handleEscape() {
    if editor.linkFormBlockId != nil {
        editor.linkFormBlockId = nil
        return
    }
    if editor.slashBlockId != nil {
        editor.slashBlockId = nil
        return
    }
    // 卡菜单/卡编辑态（fix_card_edit_chrome_
    // lifecycle，Web overlay.rs Esc 链同序）：
    // 先关菜单、其次退出编辑态——旧链无此两支，
    // 硬件键盘 Esc 对卡编辑态恒无出口。
    if editor.cardMenuBlockId != nil {
        editor.cardMenuBlockId = nil
        return
    }
    if editor.cardEditBlockId != nil {
        editor.exitCardEdit(via: "esc")
        return
    }
    if ui.showBgSheet {
        ui.beginBgClose(apply: false, color: nil)
        return
    }
    if ui.showMenu || ui.showExport {
        ui.showMenu = false
        ui.showExport = false
        return
    }
    if titleFocused {
        // 组字守卫（m-01，Web title_controller 口
        // 径：composing 时 Esc 全忽略、不还原不
        // blur）——硬件键盘组字中 Esc 归输入法，
        // 不得直接还原草稿并辞焦。
        if titleControl.composing { return }
        ui.titleDraft = ui.titleBase
        titleControl.focused = false
    }
}

private func commitTitle() {
    // Web 口径：提交时 trim、空回退「无标题」（落盘
    // 值即回退值，与 Web 数据口径一致；审计 B-1）。
    // 落盘口径：会话结束即提交点——标题真变更时
    // 同步冲刷（saveNow），不走 scheduleSave 的
    // 0.6s 防抖：防抖是为正文键入流设的，标题提交
    // 是离散提交事件，若提交后库镜像（列表/桥回
    // 读）仍滞后一个防抖窗，提交点语义即不成立
    // （S1 步 3 两遍确定性回读旧标题定案，
    // fix_title_commit_propagation.md）。载荷与防
    // 抖路同一 preparedItem，只提前到提交点。
    let trimmed = ui.titleDraft.trimmingCharacters(
        in: .whitespacesAndNewlines)
    let final = trimmed.isEmpty ? Lang.t("editor.untitled") : trimmed
    if final != editor.title {
        editor.pushHistory()
        editor.title = final
        editor.saveNow()
        ui.backlinks = editor.library.backlinks(
            forTitle: editor.title,
            excludeId: editor.item.id)
    }
    if ui.titleDraft != final {
        ui.titleDraft = final
    }
}

/// ••• 菜单开关（U1 具名入口抽取）：页眉钮与
/// 驱动注册的 menuPanel 面 open/close 共用
/// ui.showMenu 一个状态位、同一呈现链，无第
/// 二入口（open/close 是其显式两向版）。
private func toggleEditorMenu() {
    ui.showMenu.toggle()
}

/// 编辑器关闭（U1 具名入口抽取）：返回钮动作
/// 体——commitTitle + saveNow + 返回出口（在
/// 位走宿主 pop、否则环境 dismiss）；驱动
/// editor.view 的 close 动作同路。
private func closeEditor() {
    commitTitle()
    editor.saveNow()
    if let onBack { onBack() } else { dismiss() }
}

/// 胶囊点按置焦（U1 具名入口 + B-4 落点映
/// 射，签名冻结 activateTitleFromCapsule
/// (atX:)）：截断覆盖层手势与驱动注册动作共
/// 用同一入口（单一来源）。落点映射在置焦之
/// 前以呈现态几何定格（方案 P5）：聚焦后胶
/// 囊宽动画展开、呈现态几何随即失效，故记号
/// 先算完存入 pendingCaret，落定后由字段
/// Coordinator 只施加不重算。无 atX（驱动程
/// 序化置焦）或非截断态不记号、不干预原生落
/// 点（与 Web 无记号口径一致）。
private func activateTitleFromCapsule(
    atX: CGFloat?) {
    DiagLog.shared.log(.info,
        "EDIT title focus via=capsule")
    if let atX, !titleFocused,
       ui.titleDraft.unicodeScalars.count > 10 {
        let full = ui.titleDraft
        let disp = scalarPrefix(full, 10) + "…"
        let caret = TitleTapCaret
            .caretScalarIndex(
                fullScalarCount:
                    full.unicodeScalars.count,
                prefixWidths:
                    titlePrefixWidths(disp),
                tapX: Double(atX),
                rowW: Double(capsuleWidth - 40))
        titleControl.pendingCaret = (
            scalar: caret,
            utf16: TitleTapCaret.utf16Offset(
                ofScalarIndex: caret,
                in: Array(full.unicodeScalars)))
    }
    titleControl.focused = true
}

/// 显示串逐前缀宽量测：属性集与 capsuleWidth
/// 现行量测同源（14 粗体 + kern −0.2，
/// 方案 P2）。耦合钉子已随 Dynamic Type 全量
/// 实装拔除：标题字体三方（字段本体/胶囊量
/// 测/本量测）同走 TitleTextField.fieldFont()
/// 的 dynFont 缩放字体，字号随系统变、量测
/// 与呈现恒一致（impl_dynamic_type_full）。
private func titlePrefixWidths(
    _ disp: String) -> [Double] {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: TitleTextField.fieldFont(),
        .kern: -0.2,
    ]
    var out: [Double] = []
    var prefix = ""
    for s in disp.unicodeScalars {
        prefix.unicodeScalars.append(s)
        out.append(Double(prefix.size(
            withAttributes: attrs).width))
    }
    return out
}

/// 标题坞头像钮（两态共用，Web .editor-avatar-button
/// 形态）：72 圆、本篇头像。换图走加图门禁（用户
/// 2026-11-30 裁定 D-7，与图片类卡块同规）：常态
/// 点按不开选图器；长按（0.48s，与 DragPressEngine
/// 拾起时长同值、最大位移 10 同口径）经
/// enterAvatarEdit 进编辑态（蓝环同卡 EditStroke），
/// 编辑态内点按才换图——有自定义头像时先出选择、
/// 无则直接选图。头像面不设引导文案（与卡块空态
/// 文案口径有意分叉，裁定单点登记于此）。长按承
/// 载沿革：[139] 初版 SwiftUI .onLongPressGesture
/// 真机从未触发（0.9.80 实报），fix_avatar_
/// longpress_dead 收编 UIKit 单识别器形态
/// （AvatarPressAnchor，见 MomentAvatarPress.swift）。
private var avatarButton: some View {
    Button {
        avatarTapAction()
    } label: {
        AvatarView(size: 72,
                   memoId: editor.item.id,
                   library: editor.library)
    }
    .buttonStyle(.plain)
    // 长按进入面：识别器由锚点装到祖先链顶端
    // 视图、命中走头像帧过滤（MomentAvatarPress
    // .swift）；进入投递与自检驱动面 longPress
    // 动作同体 avatarLongPressFired。
    .background(AvatarPressAnchor {
        avatarLongPressFired()
    })
    .overlay {
        if editor.isCardEditing(
            EditorModel.avatarEditId) {
            EditStroke(faceRadius: 36)
        }
    }
    // 自检驱动注册（fix_avatar_longpress_dead）：
    // 头像面锚点——longPress/tap 与手指同体两
    // 单点，状态回读门禁谓词/蓝环/换图面旗/收
    // 尾窗；dismiss = 系统选图面关闭时绑定回写
    // false 的等价写（与菜单面 open/close 直写
    // 呈现旗同例）。
    .background(UITestAnchor {
        UITestSurfaceEntry(
            id: "editor.avatar", kind: "avatar",
            instance: "-",
            actions: [
                "longPress": { _ in
                    avatarLongPressFired()
                },
                "tap": { _ in avatarTapAction() },
                "dismiss": { _ in
                    ui.showAvatarPicker = false
                    ui.showAvatarChoice = false
                },
            ],
            state: [
                "editing": {
                    editor.isCardEditing(
                        EditorModel.avatarEditId)
                        ? "on" : "off"
                },
                "stroke": {
                    editor.isCardEditing(
                        EditorModel.avatarEditId)
                        ? "on" : "off"
                },
                "picker": {
                    ui.showAvatarPicker ? "on" : "off"
                },
                "choice": {
                    ui.showAvatarChoice ? "on" : "off"
                },
                "tail": {
                    editor.avatarTapIsEnterTail()
                        ? "on" : "off"
                },
            ])
    })
}

/// 头像长按进入投递（单点）：UIKit 识别器
/// .began 与自检驱动面 longPress 动作同体调
/// 用本点；进入语义（状态机写 + Diag）在
/// EditorModel.enterAvatarEdit 单点。
private func avatarLongPressFired() {
    editor.enterAvatarEdit()
}

/// 头像点按分流（单点）：钮本体 action 与自
/// 检驱动面 tap 动作同体调用本点。门禁分流
/// （与卡块同一谓词）：非编辑态点按只记行不
/// 开任何换图面，防误触；进入长按的收尾抬手
/// 不算一次点按（模型时戳单点判定，不押手势
/// 仲裁次序）；编辑态内才走换图链——有自定
/// 义头像先出选择、无则直接选图。
private func avatarTapAction() {
    guard editor.isCardEditing(
        EditorModel.avatarEditId) else {
        DiagLog.shared.log(.info,
            "EDIT avatar tap gated \(editor.item.id)")
        return
    }
    if editor.avatarTapIsEnterTail() {
        DiagLog.shared.log(.info,
            "EDIT avatar tap enter-tail "
            + "\(editor.item.id)")
        return
    }
    if editor.library.avatarDataURL(
        for: editor.item.id) != nil {
        ui.showAvatarChoice = true
    } else {
        ui.showAvatarPicker = true
    }
}

private func titleCapsule(compact: Bool) -> some View {
    // 截断呈现态（未聚焦且标题超 10 标量）：旧实现
    // 以普通 Text 替换 TextField、点按时再程序化置
    // 焦——字段与置焦请求同事务入层级，且聚焦瞬间
    // onChange 写 titleBase（@Published）触发整树重
    // 演算，焦点请求被吞、FocusState 回滚到 false，
    // 呈现为「点击没反应、不能二次编辑」（用户
    // 0.9.53 实报；标题 ≤10 时字段常驻、点按走原生
    // 落焦，故首编独独可用）。根治：字段恒常驻层
    // 级（单一身份），截断形态改由覆盖层呈现（字
    // 段 opacity 0 仍在层级），点按覆盖层置焦时字
    // 段早已在层级——与音乐胶囊 focusMusicId 置焦
    // 同构的确定性路径，不再有插入/置焦竞态。
    let truncated = !titleFocused
        && ui.titleDraft.unicodeScalars.count > 10
    return VStack(spacing: 3) {
        ZStack {
            // 字段恒常驻（[24] 不变量的 B-4 结构
            // 版）：UITextField representable 只
            // 建一次、身份由 UIView 实例承载，
            // 常驻比 SwiftUI 字段更硬；截断态仍
            // 以 opacity 0 在层级、覆盖层呈现。
            // 会话开始/结束语义经字段委托回到下
            // 两闭包单点处理（快照/提交/Diag 与
            // 旧 onChange 两支路逐项等价；Enter
            // 收口在 Coordinator 的 shouldReturn
            // 辞焦后由结束支路提交，等价合流）。
            TitleTextField(
                control: titleControl,
                text: Binding(
                    get: { ui.titleDraft },
                    set: { ui.titleDraft = $0 }),
                onBeginEditing: {
                    // 聚焦快照：Esc 还原以会话起
                    // 点为准（审计 B-3）。
                    ui.titleBase = editor.title
                    DiagLog.shared.log(.info,
                        "EDIT title session begin "
                        + "len=\(ui.titleDraft.unicodeScalars.count)")
                },
                onEndEditing: {
                    DiagLog.shared.log(.info,
                        "EDIT title session end")
                    commitTitle()
                },
                onUndoKey: { isRedo in
                    // E2/F-12：标题字段 Cmd+Z 与正文
                    // 同走模型撤销漏斗。
                    if isRedo { editor.redo() }
                    else { editor.undo() }
                })
                .opacity(truncated ? 0 : 1)
                .accessibilityHidden(truncated)
                // 字段帧宽定值钉死（fix_title_
                // center_short_text 四修）：帧
                // 宽 = 胶囊定宽值 − 左右内距，
                // 与落点映射的 rowW 同源同式
                // （T24-12 跨点锁）。沿革：二修
                // （fix_title_capsule_center2）
                // 以弹性帧 (maxWidth: .infinity)
                // 占满行宽——其提议经父级提议
                // 透传，representable 的决定性
                // 量测仍落内容宽一档（与初版按
                // sizeThatFits 契约意图断言同
                // 型），0.9.65 真机复报真实短
                // 标题仍不居中、弹性帧证伪。
                // 定宽帧不经协商：帧布局恒以
                // 定值向子视图提议，sizeThat-
                // Fits 必走 definite 分支回告
                // 行宽、平台帧随之 = 行宽（帧
                // 随回告值的桥行为由 0.9.63 内
                // 容宽帧实况反证）；textAlign-
                // ment .center 与占位段落样式
                // （三修）就此在全行宽帧内生
                // 效。ZStack 宽 = 行宽、覆盖层
                // 几何与手势坐标系（行左缘原
                // 点）零改动，落点映射守恒。
                // 实效由设备探针 title_
                // geometry 量测（T24-12 锁链）。
                .frame(width: capsuleWidth - 40)
            if truncated {
                // 预览态居中（fix_title_capsule_
                // center）：覆盖层须自带字形居中
                // 指令。Text 帧经 maxWidth 占满行
                // 宽后，居中只能由 multiline 指令
                // 给到字形排布——此前缺此指令、
                // 字形按缺省 .leading 贴左内距。
                // 当时定性为「偏心唯一层位」；后
                // 0.9.63 真机复报短标题（字段形
                // 态）仍偏心，二次定性（fix_
                // title_capsule_center2）：预览
                // 态两呈现者各须自带显式居中构
                // 造——覆盖层 = 本指令 + 满宽帧，
                // 字段 = textAlignment .center
                // + 显式满宽帧（见字段侧注记）。
                // frame 与其后手势修饰序不动：
                // 手势坐标系（行左缘原点）不变，
                // 落点映射守恒。
                Text(scalarPrefix(ui.titleDraft, 10) + "…")
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .tracking(-0.2)
                    .foregroundStyle(T.textMain)
                    .lineLimit(1)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .gesture(SpatialTapGesture()
                        .onEnded { v in
                            activateTitleFromCapsule(
                                atX: v.location.x)
                        })
            }
        }
        // meta 行：紧凑态整行不渲染（Web .scrolled 下
        // display:none 的等价），不留占位、不外漏。
        if !compact {
            Text(metaLine)
                .font(FontFactory.font(size: f10, weight: .regular))
                .foregroundStyle(T.textSecondary)
                .lineLimit(1)
        }
    }
    .padding(.horizontal, 20)
    .frame(width: capsuleWidth, height: capsuleHeight)
    .glassControl(radius: Radius.titleCapsule)
    .animation(.easeInOut(duration: 0.2),
               value: capsuleWidth)
    // 自检驱动注册（U1）：胶囊面锚点——frame
    // 由锚点宿主视图几何填充（providesFrame
    // false，锚点即胶囊本体背景、几何同源）；
    // tap 走 activateTitleFromCapsule 具名入
    // 口（与手指同一闭包，驱动传 atX 为 nil 或
    // 指定值）、resign 为 Enter 收口同路、
    // escape 为 handleEscape 标题支同体。
    .background(UITestAnchor(providesFrame: false) {
        UITestSurfaceEntry(
            id: "editor.titleCapsule",
            kind: "capsule", instance: "-",
            actions: [
                "tap": { x in
                    activateTitleFromCapsule(
                        atX: x.map { CGFloat($0) })
                },
                "resign": { _ in
                    commitTitle()
                    titleControl.focused = false
                },
                "escape": { _ in
                    if titleControl.focused {
                        ui.titleDraft = ui.titleBase
                        titleControl.focused = false
                    }
                },
            ],
            state: [
                "focused": {
                    titleControl.focused
                        ? "true" : "false"
                },
                "truncated": {
                    (!titleControl.focused
                        && ui.titleDraft
                            .unicodeScalars.count
                            > 10)
                        ? "true" : "false"
                },
                "draftLen": {
                    "\(ui.titleDraft.unicodeScalars.count)"
                },
                "caretUTF16": {
                    "\(titleControl.caretUTF16)"
                },
                // 设备几何读数（探针 title_
                // geometry 的读源，fix_title_
                // center_short_text）：字段帧/
                // 字形块两缘的窗口坐标单串，
                // 读法与口径在 TitleField-
                // Control.titleGeometryString。
                "titleGeometry": {
                    titleControl
                        .titleGeometryString()
                },
            ],
            setText: { ui.titleDraft = $0 })
    })
}

/// 胶囊高（布局账，Dynamic Type 全量实装）：
/// 前提——默认档帧高 66 = 标题行行高（14
/// 粗体字体）+ 间距 3 + meta 行行高
/// （10 字体）+ 纵向留白（约 34），内容在帧
/// 内纵向居中。字号随系统放大后两行行高增
/// 长，定高 66 会先裁 meta 行；故帧高 = 66
/// + 两行行高相对默认档的增量（紧凑态 meta
/// 不渲染、只计标题行增量），默认档恒 66、
/// 与旧定高逐值一致。
private var capsuleHeight: CGFloat {
    let t = TitleTextField.fieldFont().lineHeight
    let t0 = UIFont.systemFont(
        ofSize: 14, weight: .bold).lineHeight
    var delta = t - t0
    if !dockCompact {
        let m = Marks.dynFont(
            size: 10, style: .caption2).lineHeight
        let m0 = UIFont.systemFont(ofSize: 10)
            .lineHeight
        delta += m - m0
    }
    return 66 + max(0, delta)
}

private var capsuleWidth: CGFloat {
    let font = TitleTextField.fieldFont()
    // 量测串口径 = Web display_title_of（title.
    // rs）：空 →「无标题」；非编辑态超 10 标量 →
    // 前 10 标量 +「…」；编辑态恒全文（AUD-B-02，
    // 用户 2026-11-28 裁定对齐 Web 现行码；旧
    // 「恒显全文」口径作废）。
    let shown = ui.titleDraft.isEmpty
        ? Lang.t("editor.untitled")
        : (ui.titleDraft.unicodeScalars.count > 10 && !titleFocused
            ? scalarPrefix(ui.titleDraft, 10) + "…"
            : ui.titleDraft)
    // 量测须与呈现同字距（Web .editor-title-input
    // letter-spacing:-0.2px，J2-F01）：缺 kern 会按
    // 无字距宽定胶囊、长标题溢出/误截。
    let titleW = shown.size(
        withAttributes: [.font: font,
                          .kern: -0.2]).width
    // 胶囊宽须同时容下 meta 行（旧版只量标题，meta
    // 被截断成「2026年1...」，真机截图实证）；紧凑
    // 态 meta 不渲染、不计宽（Web display:none）。
    let compact = dockCompact
    let metaFont = Marks.dynFont(size: 10,
                                 style: .caption2)
    let metaW = compact ? 0 : metaLine.size(
        withAttributes: [.font: metaFont]).width
    // 最大宽按 Web 坞口径（线 2 #6）：坞左右各内缩
    // 62（= 页眉钮 46 + 外距 16，与 Web left/right
    // 62 同值），列态上限 = 坞宽 W−124；紧凑横排态
    // 再扣头像 72 + gap 8 → W−204。此前按 46+46+16
    // 算比 Web 宽 16，长标题胶囊会压到两侧钮。
    let chrome: CGFloat = compact ? 80 : 0
    let avail = measure.headerW > 0
        ? measure.headerW - 124 - chrome : 240
    // 定宽公式 = Web sync_width（title_contro-
    // ller.rs）：max(标题宽, meta 宽) + 内距 40
    // + 边框 1，钳 [66, avail]。Web 边框走
    // border-box 计入总宽；原生玻璃边框是
    // overlay 内描边、不占布局，边框 1 由公式
    // 侧补足，总宽与 Web 逐值一致（AUD-B-02
    // 对齐；旧 +40 漏计边框项）。算式单点在
    // 纯核心 TitleCapsuleLayout（与居中量测
    // 同源，fix_title_capsule_center），本处
    // 只备量测入参后委托，数值逐值不变。
    return CGFloat(TitleCapsuleLayout.capsuleWidth(
        titleW: Double(titleW), metaW: Double(metaW),
        avail: Double(avail)))
}

/// meta（Web 口径）：相对更新时间 · 正文字数。
private var metaLine: String {
    Lang.tf("editor.meta_line",
            ["ago": editor.item.ago,
             "n": String(editor.wordCount)])
}

}

    /// 背景色底表（Web BgSheet 口径）：8 色点 + 移除行。
    /// 图片区为原生先行面（feat_bg_image_option 方案
    /// A：Web 呈现后置、数据面已共享），形态沿本表行
    /// 口径扩展，不改 Web 既有色面度量。
    private var bgSheet: some View {
        // Web .bg-sheet 全度量：padding 20（底 = 20 +
        // 安全区）、head 居中（标题 20/700 tracking
        // -0.3、副 13 主色 70%、间距 4、head 下 16）、
        // 网格 gap 12、色点 44（选中 = 2px accent 边
        // + 20 号对勾）、移除区顶发丝线 + 居中两行
        // （图标 20 与 15/650 同行、注 11 次级色居其
        // 下）。容器形态（悬浮卡 + 进出场动画）在呈现
        // 段，见 body 的 bgSheet 呈现处。
        // 限高内滚（布局韧性批）：帧高 = min(实测内容
        // 高， 视口高 − 28），与 ••• 菜单 menuPanelH
        // 同机制（实测回写 + 首帧构成估高）；常态内
        // 容恒小于上限、形态逐值不变，矮高（横屏）×
        // 大字号组合下内容超限改内滚，不再顶出屏外
        // 裁掉表头。
        ScrollView(.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 4) {
                Text(Lang.t("bg.title"))
                    .font(FontFactory.font(size: f20, weight: .bold))
                    .tracking(-0.3)
                    .foregroundStyle(T.textMain)
                Text(Lang.t("bg.sub"))
                    .font(FontFactory.font(size: f13, weight: .regular))
                    .foregroundStyle(
                        T.textMain.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 16)
            // 矮高（横屏 viewH < 500）改 8 列 1 行，
            // 省一行高约 56（审计 L-6）；横屏底表宽
            // 600、列宽 (560 − 7×12)/8 ≈ 59 ≥ 色点
            // 44，成立。
            LazyVGrid(columns: Array(
                repeating: GridItem(.flexible()),
                count: ui.viewH < 500 ? 8 : 4),
                      spacing: 12) {
                ForEach(Self.bgColors, id: \.self) { hex in
                    Button {
                        ui.beginBgClose(
                            apply: true, color: hex)
                    } label: {
                        // 选中态 = 生效态（feat_bg_image_
                        // option）：图在位时图优先、色点
                        // 不显对勾（存储色仍作回落面）。
                        let selected = editor.bgColor == hex
                            && editor.bgImageFileId == nil
                        ZStack {
                            Circle()
                                .fill(T.colorOf(hex))
                                .frame(width: 44, height: 44)
                                .overlay(Circle().strokeBorder(
                                    selected
                                        ? T.accent
                                        : T.dotBorder,
                                    lineWidth:
                                        selected
                                            ? 2 : 0.5))
                            if selected {
                                Image(systemName: Icons.checkmark)
                                    .font(FontFactory.font(size: f20, weight: .bold))
                                    .foregroundStyle(T.accent)
                            }
                        }
                    }
                    .buttonStyle(CardPressStyle())
                }
            }
            .padding(.bottom, 16)
            // 图片区（feat_bg_image_option 方案 A）：
            // 与色点同级的图像可选项。选图直达
            // PHPicker——长按加图门禁豁免（用户
            // 2026-11-30 裁定：底表是两级显式导航
            // 到达的页面级设置、与选色同级、无误触
            // 面；卡面加图门禁不变）。有图时预览条
            // + 换/移除两钮：换图重选覆盖引用，移
            // 除回落存储色/默认。
            Rectangle()
                .fill(T.borderSoft)
                .frame(height: 0.5)
                .padding(.top, 4)
            if let bgFid = editor.bgImageFileId {
                MemoBgImageLayer(
                    fileId: bgFid, library: editor.library)
                    .id(bgFid)
                    .frame(height: 64)
                    .clipShape(RoundedRectangle(
                        cornerRadius: 12))
                    .padding(.top, 10)
                HStack(spacing: 12) {
                    Button {
                        ui.showBgImagePicker = true
                    } label: {
                        Text(Lang.t("bg.image_change"))
                            .font(FontFactory.font(size: f15, weight: .bold))
                            .tracking(-0.1)
                            .foregroundStyle(T.accent)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(RowPressStyle(radius: 16))
                    Button(role: .destructive) {
                        editor.setBgImage(nil)
                    } label: {
                        Text(Lang.t("bg.image_remove"))
                            .font(FontFactory.font(size: f15, weight: .bold))
                            .tracking(-0.1)
                            .foregroundStyle(T.dangerBright)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(RowPressStyle(radius: 16))
                }
                .padding(.top, 10)
            } else {
                Button {
                    ui.showBgImagePicker = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: Icons.photo)
                            .font(FontFactory.font(size: f20, weight: .regular))
                        Text(Lang.t("bg.image_add"))
                            .font(FontFactory.font(size: f15, weight: .bold))
                            .tracking(-0.1)
                    }
                    .foregroundStyle(T.accent)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(RowPressStyle(radius: 16))
                .padding(.top, 10)
            }
            if editor.bgColor != nil
                || editor.bgImageFileId != nil {
                // 移除区（Web .bg-remove-wrap 口径，
                // J2-F15）：边线前 margin-top 4、线后
                // padding-top 10（在 Button 上）。
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(height: 0.5)
                    .padding(.top, 4)
                Button(role: .destructive) {
                    ui.beginBgClose(
                        apply: true, color: nil)
                } label: {
                    VStack(spacing: 2) {
                        HStack(spacing: 6) {
                            Image(systemName: Icons.trash)
                                .font(FontFactory.font(size: f20, weight: .regular))
                            Text(Lang.t("bg.remove"))
                                .font(FontFactory.font(size: f15, weight: .bold))
                                .tracking(-0.1)
                        }
                        Text(Lang.t("bg.note"))
                            .font(FontFactory.font(size: f11, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    .foregroundStyle(T.dangerBright)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(RowPressStyle(radius: 16))
                .padding(.top, 10)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 20 + ui.safeBottom)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(
            for: CGFloat.self
        ) { proxy in
            proxy.size.height
        } action: { newH in
            if abs(newH - ui.bgSheetH) > 0.5 {
                ui.bgSheetH = newH
            }
        }
        }
        .frame(height: min(
            ui.bgSheetH > 0
                ? ui.bgSheetH
                : (ui.viewH < 500 ? 240 : 300),
            max(0, ui.viewH - 28)))
        .overlayCard(radius: Radius.panel)
    }

    static let bgColors = ["#eaeef2", "#e8e0d4", "#d4e8d0",
                           "#d0e0e8", "#e8d0d4", "#fff3e0",
                           "#e8e0f0", "#f0e8d0"]

    // ••• 面板（Web .editor-menu-panel 度量：宽 246、radius
    // 22、浮层 overlay 档、行高 50、图标 accent）。条目 =
    // Web 六项口径、无分隔线（双栏开关仅宽屏显示，
    // iPhone 竖屏同 Web 的 display:none 不呈现；删除
    // 备忘项与分隔线已按用户 2026-11-26 裁定移除）。
    private var menuPanel: some View {
        ZStack(alignment: .topTrailing) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    ui.showMenu = false
                    ui.showExport = false
                }
            if ui.showExport {
                exportPanel
                    .transition(.opacity)
            } else {
                // 面板限高（Web editor.css:1230：max-
                // height = 100dvh − safe − 64、超出滚
                // 动）：此前无上限，矮屏/横屏可溢出
                // （线 2 #25）。占位账：顶距 59 现行不
                // 变，可用高 = viewH − 59 − 8（底边距
                // 近似 Web −64 含 safe 的合成，横屏
                // 误差 ≤8，登记）；下限兜底 200。
                ScrollView(.vertical,
                           showsIndicators: false) {
                VStack(spacing: 0) {
                    if ui.wide {
                        twoPaneRow
                    }
                    menuItem(icon: Icons.arrowUturnBackward,
                             title: Lang.t("menu.undo"),
                             sub: Lang.t("menu.undo_sub"),
                             dimmed: !editor.canUndo) {
                        editor.undo()
                        ui.showMenu = false
                    }
                    menuItem(icon: Icons.arrowUturnForward,
                             title: Lang.t("menu.redo"),
                             sub: Lang.t("menu.redo_sub"),
                             dimmed: !editor.canRedo) {
                        editor.redo()
                        ui.showMenu = false
                    }
                    // 附件行上距 4（Web layers.rs 内联
                    // margin-top:4px，J2-F06）。
                    menuItem(icon: Icons.paperclip,
                             title: Lang.t("menu.attach"),
                             sub: Lang.t("menu.attach_sub"),
                             chevron: true) {
                        ui.showMenu = false
                        ui.showAttachChoice = true
                    }
                    .padding(.top, 4)
                    menuItem(icon: Icons.squareAndArrowUp,
                             title: Lang.t("menu.export"),
                             sub: Lang.t("menu.export_sub"),
                             chevron: true) {
                        ui.showExport = true
                    }
                    // 背景行上距 4 + 图标紫（Web
                    // layers.rs 内联 margin-top:4px、
                    // palette stroke --color-purple，
                    // J2-F07/F08）。
                    menuItem(icon: Icons.paintpalette,
                             title: Lang.t("menu.bg"),
                             sub: Lang.t("menu.bg_sub"),
                             chevron: true,
                             iconColor: T.purple) {
                        ui.showMenu = false
                        // 进场从出场态起播（Web sheet-wrap
                        // 首帧 is-closing 的等价处理）。
                        ui.bgClosing = true
                        ui.showBgSheet = true
                    }
                    .padding(.top, 4)
                }
                .padding(7)
                .frame(width: 246)
                .onGeometryChange(
                    for: CGFloat.self
                ) { proxy in
                    proxy.size.height
                } action: { newH in
                    if abs(newH - ui.menuPanelH) > 0.5 {
                        ui.menuPanelH = newH
                    }
                }
                }
                .frame(width: 246)
                // 面板高随内容（实测回写，与 slashPanelH
                // 同机制）：内容高与上限取小——旧
                // maxHeight 只是上限，ScrollView 在
                // ZStack 里被同级 Color.clear 撑满到上
                // 限，5 项内容悬空在近全屏面板上半
                // （截图四实证，fix_lift_spacing.md）。
                // 首帧估高 = 内距 14 + 项数 × 50 + 项
                // 间距 8（宽屏多一项双栏行）。
                .frame(height: min(
                    ui.menuPanelH > 0
                        ? ui.menuPanelH
                        : (ui.wide ? 322 : 272),
                    max(200, ui.viewH - 67)))
                .overlayCard()
                // 面板帧量测（U1 驱动 menuPanel
                // 面的 frame/renderedH 通道）：非
                // @Published 回写，不触发重演算。
                .background {
                    GeometryReader { geo in
                        Color.clear
                            .onAppear {
                                ui.menuPanelFrame =
                                    geo.frame(
                                        in: .global)
                            }
                            .onChange(
                                of: geo.frame(
                                    in: .global)
                            ) { f in
                                ui.menuPanelFrame = f
                            }
                    }
                }
                .padding(.top, 59)
                .padding(.trailing, 16)
                .transition(.opacity)
            }
        }
        // 菜单 ↔ 导出面板切换（M14）：同浮层淡入切换。
        .animation(.easeInOut(duration: 0.18),
                   value: ui.showExport)
    }

    /// 导出面板（Web 口径）：返回钮 + 三格式行 + 尾注。
    private var exportPanel: some View {
        // 限高内滚（impl_dt_layout_resilience）：帧
        // 高 = min(实测内容高, 视口 − 67)，与 bgSheet
        // 同机制——矮高 × 大字号下自然高约 720 超出
        // 可视区且无从滚动；默认档恒低于上限、呈现
        // 逐值不变。定位内距（top 59 / trailing 16）
        // 仍在帧外、与呈现锚位无关。
        ScrollView(.vertical, showsIndicators: false) {
        VStack(spacing: 0) {
            // 头（Web .export-head 口径）：min-height 46、
            // 返回钮 46×46 圆形玻璃钮、标题 15/650 居中
            // （右侧等宽占位补偿）、下边线 0.5。
            HStack(spacing: 0) {
                Button {
                    ui.showExport = false
                } label: {
                    Image(systemName: Icons.chevronLeft)
                        .font(FontFactory.font(size: f22,
                                      weight: .bold))
                        .foregroundStyle(T.textMain)
                        .frame(width: 46, height: 46)
                        .glassControl(radius: Radius.pill)
                }
                Text(Lang.t("export.title"))
                    .font(FontFactory.font(size: f15, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .frame(maxWidth: .infinity)
                Color.clear.frame(width: 46, height: 46)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 5)
            .frame(minHeight: 46)
            .overlay(alignment: .bottom) {
                Rectangle().fill(T.glassBorder)
                    .frame(height: 0.5)
            }
            // 选项列（Web .export-choices 口径，J2-F10）：
            // 行间 gap 3、列首顶距 6。
            VStack(spacing: 3) {
                exportChoice(badge: "MD", label: "Markdown",
                             detail: Lang.t("export.md_detail")) {
                    shareExported(editor.exportFile(
                        format: "md"))
                }
                exportChoice(badge: "<>", label: "HTML",
                             detail: Lang.t("export.html_detail")) {
                    shareExported(editor.exportFile(
                        format: "html"))
                }
                exportChoice(badge: "PDF", label: "PDF",
                             detail: Lang.t("export.pdf_detail")) {
                    ui.showMenu = false
                    ui.showExport = false
                    editor.exportPDF { url in
                        if let url { ui.shareURL = url }
                    }
                }
            }
            .padding(.top, 6)
            // 尾注（Web .export-note 口径，J2-F14）：
            // 10px/行高 1.45、外层 margin 5/4/2、内层
            // padding 9/5/2、顶线挂内层顶缘；文案为
            // iOS 口径改写（Web 原文是浏览器打印口径、
            // 不适用，已登记改判）。
            Text(Lang.t("export.pdf_file_note"))
                .font(FontFactory.font(size: f10, weight: .regular))
                .lineSpacing(f10 * 0.45)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .padding(.horizontal, 5)
                .padding(.top, 9)
                .padding(.bottom, 2)
                .overlay(alignment: .top) {
                    Rectangle().fill(T.glassBorder)
                        .frame(height: 0.5)
                }
                .padding(.horizontal, 4)
                .padding(.top, 5)
                .padding(.bottom, 2)
        }
        .padding(7)
        .onGeometryChange(
            for: CGFloat.self
        ) { proxy in
            proxy.size.height
        } action: { newH in
            if abs(newH - ui.exportPanelH) > 0.5 {
                ui.exportPanelH = newH
            }
        }
        }
        .frame(width: 246, height: min(
            ui.exportPanelH > 0 ? ui.exportPanelH : 300,
            max(160, ui.viewH - 67)))
        .overlayCard()
        .padding(.top, 59)
        .padding(.trailing, 16)
    }

    private func shareExported(_ url: URL?) {
        ui.showMenu = false
        ui.showExport = false
        if let url { ui.shareURL = url }
    }

    private func exportChoice(badge: String, label: String,
                              detail: String,
                              action: @escaping () -> Void)
        -> some View {
        Button(action: action) {
            // 行度量（Web panels.css 最终级联口径）：
            // min-height 54、padding 6/9、radius 14；徽
            // 章 34×34 透明无底、字体族 inherit（非
            // mono，panels.css:239-240 覆盖）、11（PDF
            // 小徽章 9）、tracking -0.2；label 14/650、
            // detail 11 且上距 2；chevron 19 强占位色
            // + 左距 4（J2-F11/F12/F13）。
            HStack(spacing: 11) {
                Text(badge)
                    .font(FontFactory.font(size: badge == "PDF"
                        ? f9 : f11, weight: .bold))
                    .tracking(-0.2)
                    .foregroundStyle(T.accent)
                    // 徽章盒随徽章字同源缩放
                    // （impl_dt_layout_resilience）：定
                    // 尺寸 34 在大字号下「PDF」字宽溢出
                    // 盒外压标签——盒改 f34（caption2
                    // 同源、默认档恒 34）。
                    .frame(width: f34, height: f34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(FontFactory.font(size: f14,
                                      weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text(detail)
                        .font(FontFactory.font(size: f11, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                Spacer()
                Text("›")
                    .font(FontFactory.font(size: f19, weight: .regular))
                    .foregroundStyle(T.placeholderStrong)
                    .padding(.leading, 4)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle(radius: 14))
    }

    private func menuItem(icon: String, title: String,
                          sub: String? = nil,
                          chevron: Bool = false,
                          dimmed: Bool = false,
                          danger: Bool = false,
                          iconColor: Color? = nil,
                          action: @escaping () -> Void)
        -> some View {
        Button(action: action) {
            HStack(spacing: 11) {
                // 度量（Web .menu-item 口径，J2-F03/F04/
                // F05）：高亮圆角 17、图标槽 24 内字形
                // 20、标题 tracking -0.1、副距 2。
                Image(systemName: icon)
                    // 字形封顶（impl_dt_layout_resilience）：
                    // title3 字形在大字号档达 ≈63pt、溢出
                    // 24 槽压住标题文字——封顶至槽宽 24，
                    // 槽与行几何不动、默认档逐值不变。
                    .font(FontFactory.font(size: min(f20, 24), weight: .regular))
                    .foregroundStyle(danger ? T.danger
                                     : (iconColor ?? T.accent))
                    .frame(width: 24, height: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(FontFactory.font(size: f15, weight: .bold))
                        .tracking(-0.1)
                        .foregroundStyle(danger ? T.danger
                                         : T.textMain)
                    if let sub {
                        Text(sub)
                            .font(FontFactory.font(size: f11, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                }
                Spacer()
                if chevron {
                    Text("›")
                        .font(FontFactory.font(size: f18, weight: .regular))
                        .foregroundStyle(
                            T.textSecondary.opacity(0.45))
                }
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
            .opacity(dimmed ? 0.3 : 1)
        }
        .buttonStyle(RowPressStyle(radius: 17))
        // 置灰项仍可点（Web .dis 口径：点按关菜单、
        // 动作自身 no-op）——原先 .disabled 连关菜单
        // 都吞掉（线 2 #17）。
    }

    /// 正文区（单列/双栏分流；从 body 拆出以免
    /// 编译器类型检查超时）。
    @ViewBuilder
    private var contentArea: some View {
        Group {
        if ui.wide {
            wideColumns
        } else {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                scrollProbe
                ForEach(editor.blocks) { block in
                    BlockRow(editor: editor, block: block)
                }
                focusHotZone(slice: editor.blocks)
                backlinksSection
            }
            // 自检驱动注册（U4a）：滚动面锚点挂单
            // 列内容——宿主视图沿 superview 链即达
            // 编辑器 UIScrollView，驱动据此程序化
            // 滚动（EDT-06 紧凑坞变体）；scrollY
            // 读滚动状态对象（探针派生单源）。
            .background(UITestScrollAnchor {
                UITestSurfaceEntry(
                    id: "editor.scroll",
                    kind: "scroll", instance: "-",
                    state: [
                        "scrollY": {
                            "\(editor.scrollState.scrollY)"
                        },
                    ])
            })
            // 整页落焦占位账（单列）：上 padding 155 +
            // 下 40，内容高至少视口 − 195，热区弹性吸
            // 收余高至页底。0.9.48 起下距再加 ui.kbPad
            // （键盘落定遮挡量，内容对键盘安全区免疫
            // 后的等价补偿；无键盘时恒 0、账面不变）。
            .frame(minHeight: max(0, ui.viewH - 195),
                   alignment: .top)
            .padding(.horizontal, 16)
            .padding(.top, 155)
            .padding(.bottom, 40 + ui.kbPad)
        }
        .coordinateSpace(name: "editorScroll")
        .scrollDismissesKeyboard(.interactively)
        }
        }
        // 背景不在本树（fix_bg_bottom_edge 承载重
        // 构立、fix_bg_bottom_band_5 收官）：合成
        // 面（图 > 色 > 默认三级派生）是承载宿主
        // EditorHostingController 的 UIKit 背景
        // 层（MemoBackgroundLayerView、帧 = 承载
        // bounds、值由宿主命令式同步），本树透明
        // 叠其上。旧形态经 .background 挂本 Group
        // 与 Form B 托管根专层两代，合成面均活在
        // 托管 SwiftUI 根内、底部带区两度装机复
        // 现（量测逐值同为照片止于 825.7pt），整
        // 层下沉 UIKit 后退役，见 docs/reports/
        // fix_bg_bottom_band_5.md。
    }

    // ── 编辑页共享段（单列/双栏共用） ──────────────
    /// 滚动偏移回报：基线 = 当前形态下首个有效探针
    /// 值（捕获制）。守卫一：形态（单列/flow/
    /// independent）切换即作废重捕，防跨形态污染；
    /// 守卫二：单列/flow 下探针真实静止值远大于 0，
    /// 首帧的偏好默认值 0 不作数、防竞态锁错基线。
    /// 写入独立 scrollState，发布只失效页眉子树。
    private func updateScrollY(_ y: CGFloat) {
        let s = editor.scrollState
        let mode = ui.wide
            ? (editor.twoPaneIndependent ? 2 : 1) : 0
        if s.baseMode != mode {
            s.baseMode = mode
            s.baseY = nil
        }
        if s.baseY == nil {
            if mode != 2 && y == 0 { return }
            s.baseY = y
            DiagLog.shared.log(.info,
                "SCROLL base mode=\(mode) y=\(Int(y))")
        }
        let v = max(0, (s.baseY ?? y) - y)
        // SCROLL 轨迹（诊断）：探针原始值变化 ≥24pt
        // 且距上行 ≥0.3s 才记一行——一次滚动尝试的完
        // 整轨迹（起点/行程/是否回弹）据此定案。
        if s.traceY.isNaN
            || (abs(y - s.traceY) >= 24
                && Date().timeIntervalSince(s.traceAt) >= 0.3) {
            s.traceY = y
            s.traceAt = Date()
            DiagLog.shared.log(.info,
                "SCROLL y=\(Int(y)) base=\(Int(s.baseY ?? -1)) "
                + "v=\(Int(v))")
        }
        if v > s.maxScrollY { s.maxScrollY = v }
        if abs(v - s.scrollY) > 0.5 {
            s.scrollY = v
            // 状态栏带下内容随滚动变（单列/flow
            // 探针覆盖形态）：同点送引擎重估，答
            // 案跟带下实景（fix_statusbar_band_
            // content）。
            StatusBarEngine.shared.inputChanged()
        }
    }

    /// 滚动偏移探针（页眉紧凑态口径）：1pt 哨兵 +
    /// onGeometryChange 直读坐标。旧路（0 高视图挂
    /// 背景 GeometryReader 发 preference）在真机恒
    /// 报 0——0.9.9/0.9.13 两版日志合证：base 永不
    /// 捕获、轨迹全灭、maxY 恒定——观测链整体换代。
    private var scrollProbe: some View {
        Color.clear
            .frame(height: 1)
            .onGeometryChange(for: CGFloat.self) { geo in
                geo.frame(in: .named("editorScroll")).minY
            } action: { y in
                updateScrollY(y)
            }
    }

    /// 带区触发探针（双栏 independent 右栏专用）：
    /// 右栏无 scrollProbe 喂点（其滚动不入共享
    /// scrollY 基线账），带下内容随其滚动变、答
    /// 案须跟——本探针只送状态栏引擎重估（栏内
    /// 容全局帧纵移即滚动），不写 scrollState
    /// （fix_statusbar_band_content）。左栏与单
    /// 列/flow 已由 scrollProbe 的 updateScrollY
    /// 同点送达，不在此重复挂。
    private var bandTriggerProbe: some View {
        Color.clear
            .frame(height: 1)
            .onGeometryChange(for: CGFloat.self) { geo in
                geo.frame(in: .global).minY
            } action: { _ in
                StatusBarEngine.shared.inputChanged()
            }
    }

    /// 正文下方空白点按落焦（Web canvasFocusRoute +
    /// 用户 2026-11-23 定规：页眉/标题胶囊区以下整
    /// 页落焦、落点 = 点位所在栏的末可编辑文本块末
    /// 尾）。整页化口径：各形态内容 VStack 挂 frame
    /// (minHeight: 视口高 − 上下 padding 账) 撑满视
    /// 口，热区 minHeight 220 + 弹性吸收余高至页
    /// 底；点按即时落焦（原生手势无 Web 的位移门/
    /// 触摸回声问题，手势内同步兑现、等价更优）。
    /// slice = 本栏块切片；栏内无文本块回退全文末
    /// 文本块。
    private func focusHotZone(slice: [BlockState])
        -> some View {
        Color.clear
            .frame(minHeight: 220, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                let target = slice.last(where: { $0.isText })
                    ?? editor.blocks.last(where: {
                        $0.isText
                    })
                if let target {
                    editor.focusBlockId = target.id
                    editor.focusCaretEnd = true
                    DiagLog.shared.log(
                        .info,
                        "EDIT canvas focus -> \(target.id)")
                }
            }
    }

    /// 反向链接区（Web .wiki-backlinks 口径）：宽
    /// min(100%, 720)、上距 24、顶分隔线 1px + 内
    /// 距 14、标题 12/650 次级、列表 gap 2；行扁平
    /// ——min-height 44、padding 6/8、radius 10 命
    /// 中形、透明底、「↗」次级前缀、标题 link 色。
    @ViewBuilder
    private var backlinksSection: some View {
        if !ui.backlinks.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(height: 1)
                Text(Lang.t("editor.backlinks"))
                    .font(FontFactory.font(size: f12, weight: .bold))
                    .foregroundStyle(T.textSecondary)
                    .padding(.top, 14)
                    .padding(.bottom, 6)
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(ui.backlinks) { memo in
                        Button {
                            DiagLog.shared.log(.info,
                                "WIKI backlink -> '\(memo.title)'")
                            onOpenMemo?(memo)
                        } label: {
                            HStack(spacing: 8) {
                                Text("↗")
                                    .font(FontFactory.font(size: f14, weight: .regular))
                                    .foregroundStyle(
                                        T.textSecondary)
                                Text(memo.title.isEmpty
                                     ? Lang.t("editor.untitled") : memo.title)
                                    .font(FontFactory.font(size: f14, weight: .regular))
                                    .foregroundStyle(T.linkBlue)
                                    .lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .frame(minHeight: 44)
                            .contentShape(RoundedRectangle(
                                cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.top, 24)
            .frame(maxWidth: 720, alignment: .leading)
        }
    }

    /// 一栏块列（双栏渲染单元）：栏尾恒挂本栏落焦热
    /// 区（解析本栏末文本块）；反向链接只挂文档末栏
    /// （showBacklinks）。minH > 0 时栏内容撑满栏高
    /// （independent 栏内独立滚动的整页落焦账）。
    @ViewBuilder
    private func blockColumn(_ range: Range<Int>,
                             minH: CGFloat = 0,
                             showBacklinks: Bool = false)
        -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(editor.blocks[range])) { block in
                // 宽屏行宽（Web 口径）：文本类块（段落/
                // 标题/引用/待办，含 MD 预览的段落底块）
                // 72ch ≈ 640 居中，媒体/卡满栏。
                let textual = block.isText
                    || block.type == "quote"
                BlockRow(editor: editor, block: block)
                    .frame(maxWidth: (ui.wide && textual)
                           ? 640 : .infinity)
                    .frame(maxWidth: .infinity,
                           alignment: .center)
            }
            focusHotZone(slice: Array(editor.blocks[range]))
            if showBacklinks {
                backlinksSection
            }
        }
        .frame(minHeight: minH, alignment: .top)
        .environment(\.wikiTap) { target in
            // MD 预览内 wiki 点按跳篇（与反向链接同通道）。
            // 跳转留痕（G12）：命中记行、未命中走 once
            // 防反复点按刷屏。
            if let m = editor.library.memo(
                forWikiTarget: target) {
                DiagLog.shared.log(.info,
                    "WIKI nav '\(target)' "
                    + "from \(editor.item.id) -> \(m.id)")
                onOpenMemo?(m)
            } else {
                DiagLog.shared.logOnce(
                    "wiki-miss:\(target)", .info,
                    "WIKI nav '\(target)' miss")
            }
        }
    }

    /// 宽屏判定同步（Web 媒体查询口径）：进入宽屏且为
    /// 独立模式时触发一次性落锚。
    private func syncWide(_ size: CGSize) {
        ui.viewW = size.width
        ui.viewH = size.height
        let w = (size.width >= 768 && size.height >= 600)
            || size.width >= 1100
        editor.columnsActive = w
        Marks.spreadWidth = w ? size.width : 0
        if w != ui.wide {
            ui.wide = w
            if w { editor.captureAnchorIfNeeded() }
        }
    }

    /// 双栏呈现（Web 口径）：恒两物理栏；flow 整页滚动
    /// + 规范分界，independent 锚分界 + 栏内独立滚动
    /// （栏高 = 视口余高，不照抄 Web 的 187px 页头数）。
    @ViewBuilder
    private var wideColumns: some View {
        let b = min(editor.columnBoundaryIndex,
                    editor.blocks.count)
        let n = editor.blocks.count
        // 栏距（Web editor.css 口径）：clamp(28, 3.2vw,
        // 52)，两模式同值。分隔线色走 --border-color
        // 档。线位分模式：flow 居中（两侧各 (gap-1)/2）；
        // independent 按 Web 栏内距（editor.css:
        // 1006-1011）——左栏 padding-right 16 + 左栏
        // 右缘 1px 线 + 栏间 gap + 右栏 padding-left
        // 16，内容净距 = gap + 32、线贴左栏右缘。
        let gap = min(52, max(28, ui.viewW * 0.032))
        let half = (gap - 1) / 2
        if editor.twoPaneIndependent {
            // 整页落焦占位账（independent）：外层上
            // padding 155 + 下 8 → 栏滚动视口高 =
            // viewH − 163；栏内容再扣自身底 padding
            // 24 → 栏 VStack minHeight = viewH − 187，
            // 两栏热区各自吸收本栏余高。
            let colMinH = max(0, ui.viewH - 187)
            HStack(alignment: .top, spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        scrollProbe
                        // 左栏外层多探针 1 + 间距 6，
                        // minH 相应扣 7 保账平。
                        blockColumn(0..<b,
                                    minH: max(0, colMinH - 7),
                                    showBacklinks: b >= n)
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 24 + ui.kbPad)
                }
                .coordinateSpace(name: "editorScroll")
                .scrollDismissesKeyboard(.interactively)
                .frame(maxHeight: .infinity)
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(width: 1)
                ScrollView {
                    blockColumn(b..<n, minH: colMinH,
                                showBacklinks: b < n)
                        .padding(.leading, gap + 15)
                        .padding(.bottom, 24 + ui.kbPad)
                        .background(bandTriggerProbe)
                }
                .scrollDismissesKeyboard(.interactively)
                .frame(maxHeight: .infinity)
            }
            .frame(maxHeight: .infinity)
            .padding(.horizontal, 16)
            .padding(.top, 155)
            .padding(.bottom, 8)
            .frame(maxWidth: 1440)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    scrollProbe
                    HStack(alignment: .top, spacing: 0) {
                        blockColumn(0..<b)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(width: 1)
                            .padding(.horizontal, half)
                        blockColumn(b..<n)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                    }
                    // 栏下共享热区按栏几何分两半（与上
                    // 方栏列同构：等宽 + 1px 分隔 + half
                    // 横距），左右各解本栏末文本块；栏内
                    // 热区另覆盖高栏旁侧的矮栏空白。
                    HStack(alignment: .top, spacing: 0) {
                        focusHotZone(
                            slice: Array(editor.blocks[0..<b]))
                            .frame(maxWidth: .infinity)
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(width: 1)
                            .padding(.horizontal, half)
                        focusHotZone(
                            slice: Array(editor.blocks[b..<n]))
                            .frame(maxWidth: .infinity)
                    }
                    backlinksSection
                }
                // 整页落焦占位账（flow）：上 padding
                // 155 + 下 24 → 内容高至少 viewH − 179。
                // 下距同单列加 ui.kbPad（0.9.48）。
                .frame(minHeight: max(0, ui.viewH - 179),
                       alignment: .top)
                .padding(.horizontal, 16)
                .padding(.top, 155)
                .padding(.bottom, 24 + ui.kbPad)
                .frame(maxWidth: 1440)
            }
            .coordinateSpace(name: "editorScroll")
            .scrollDismissesKeyboard(.interactively)
        }
    }

    /// 双栏开关行（Web 菜单首行口径）：仅宽屏呈现。
    private var twoPaneRow: some View {
        HStack(spacing: 11) {
            Image(systemName: Icons.rectangleSplit2x1)
                // 字形封顶（impl_dt_layout_resilience）：
                // 同 menuItem 口径，封顶至槽宽 24。
                .font(FontFactory.font(size: min(f17, 24), weight: .regular))
                .foregroundStyle(T.accent)
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(Lang.t("menu.twopane"))
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(Lang.t("menu.twopane_sub"))
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { editor.twoPaneIndependent },
                set: { _ in editor.toggleTwoPane() }))
                .labelsHidden()
                .tint(T.accent)
        }
        .padding(.horizontal, 10)
        // 双栏行自有度量（Web editor.css:896-935）：
        // min-height 56 / 标题 14，与普通菜单项的
        // 50/15 是两套——此前随 menuItem 取值偏小
        // （线 2 #22/#23）。
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

}

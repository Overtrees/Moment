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
                        guard let fid = editor.library
                            .storeAttachment(
                                data, name: pname)
                        else {
                            DiagLog.shared.log(.error,
                                "图库加图未成（附件入店失败）")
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
                    guard let fid = editor.library
                        .storeAttachment(
                            data, name: pname)
                    else {
                        DiagLog.shared.log(.error,
                            "图库换图未生效（附件入店失败）")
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
    // 287 W13：editor 不再观察——行壳失效只经
    // RowSnap 等值差分（父级观察 editor 重演算
    // 快照）；block 观察保留（本块发布直达）。
    var editor: EditorModel
    @ObservedObject var block: BlockState
    // P-06 伴生（IL197 规矩）：本批 body 内新增
    // Lang.t 消费（待办钮无障碍标签），必持
    // LangStore 观察防语言切换冻结。
    @EnvironmentObject private var langStore: LangStore
    // M30：系统「减弱动态效果」时拖拽类动画降级为
    // 瞬时（Web 全局熔断口径的原生对应）。
    @Environment(\.accessibilityReduceMotion)
    var reduceMotion
    // 文字大小跟随系统（Dynamic Type 全量实装）。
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
        editor.mdBranch(for: block)
    }

    /// 行位置量测单点（滚动优化 A）：frameMin/
    /// winMin/faceMin 仅几何门开期与开门拍刷新
    /// 写（editor.rowGeometryLive），平时零回报；
    /// 尺寸类恒随布局在行盒背景回报。
    private func writeRowPosition(
        _ geo: GeometryProxy) {
        // 几何派发判别桶（289）：逐帧 frame
        // onChange 汇入本写者点，入桶判读。
        let geoStamp = ScrollPerfBuckets.stamp()
        defer {
            ScrollPerfBuckets.addStamp(
                "geoDispatch", since: geoStamp)
        }
        // 内容坐标单系（线E F4）：与游程成员
        // convert-to-sv 同系，滚动不改值，块
        // 顶表直认；旧 editorScroll 视口系随
        // 滚动陈旧、表靠 runIds 分系换算退役。
        block.rowMeasured = true
        block.frameMinY = geo.frame(
            in: .named("editorContent")).minY
        block.frameMinX = geo.frame(
            in: .named("editorContent")).minX
        block.winMinX = geo.frame(
            in: .global).minX
        block.winMinY = geo.frame(
            in: .global).minY
        if liftFaceRadius != nil {
            block.faceMinX = block.frameMinX
            block.faceMinY = block.frameMinY
        }
    }
    /// 子视图面（image/gallery）位置单点，同门。
    private func writeFacePosition(
        _ geo: GeometryProxy) {
        let f = geo.frame(
            in: .named("editorContent"))
        block.faceMinX = f.minX
        block.faceMinY = f.minY
    }

    // 行面口径（Web editor.css）：常态无底无框；引用 =
    // 淡底+3px 蓝竖条+10 圆角，提示 = 语义淡底+12 圆角；
    // 块操作收进长按菜单（与原版一致，常驻按钮已撤）。
    var body: some View {
        // 拾起菜单已改由按压引擎拾起呈现（统一层
        // cardMenuLayer，形态 U；旧独立长按菜单
        // 0.9.47 出身、其类型转换项集已于
        // 2026-12-04 退役）：旧 .contextMenu 的
        // UIContextMenuInteraction 自带行级长按识别、
        // 与拾起同抢一个触点，是第二轮根治清零的行级
        // 竞争消费者之一，不再回潮（verify [14] 锁）。
        // BlockRow 物化判别桶（289 续）：行壳
        // body 求值全程入桶（含 MD 预览子面，
        // 与 mdPreviewMat 嵌套包含、判读认差
        // 值）；未起臂 stamp 为 nil 零税。
        let matStamp = ScrollPerfBuckets.stamp()
        defer {
            ScrollPerfBuckets.addStamp(
                "blockRowMat", since: matStamp)
        }
        return rowMain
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
                        // 横向位移驱动同体（跨栏场
                        // 景，P-08）：与引擎路同调
                        // dragMove(dx:dy:) 的 dx 侧，
                        // dy 保持当前值。
                        "dragX": { d in
                            dragMove(
                                dx: CGFloat(d ?? 0),
                                dy: editor.dragDy)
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
                        // MD 渲染态 below 点按的驱动
                        // 同体（fix_editor_md_dual_
                        // state）：与 MdPreviewView
                        // 点按分工的 below 支同调
                        // focusBelowMd 具名入口。
                        "tapBelow": { _ in
                            editor.focusBelowMd(block)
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
                            editor.cardMenuBlockId
                                == block.id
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
        // 待办亦顶对齐（2026-12-09 单行下沉根治）：
        // 旧 .center 使圆心锚整行中心，单行文本字形
        // 中心低于行盒中心、多行更随整段居中；现圆
        // 心以 TodoGeom.firstLineCenterOffset 锚首行
        // 字形中心（+文本承载顶内距 2）。
        HStack(alignment: .top, spacing: 0) {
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
                        .font(FontFactory.font(size: min(f22, TodoGeom.iconCap), weight: .regular))
                        .foregroundStyle(block.checked
                            ? T.checkChecked : T.checkBorder)
                        // M27：勾选过渡 0.15s（Web
                        // checkbox transition 口径）。
                        .animation(.easeInOut(duration: 0.15),
                                   value: block.checked)
                        .frame(width: TodoGeom.slot, height: TodoGeom.slot)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // P-06：纯图标复选钮补标签 + 状态值
                // （紧贴钮身，AX218 普查尾窗可达）。
                .accessibilityLabel(Lang.t("a11y.todo"))
                .accessibilityValue(Lang.t(block.checked
                    ? "a11y.todo_done" : "a11y.todo_pending"))
                .padding(.top, TodoGeom
                    .firstLineCenterOffset(
                        font: Marks.baseFont(for: block),
                        multiple: Marks.rhythmMultiple(
                            for: block))
                    + 2 - TodoGeom.slot / 2)
                .padding(.bottom, Marks.baseFont(for: block)
                    .pointSize * 1.75 - TodoGeom.slot
                    - (TodoGeom.firstLineCenterOffset(
                        font: Marks.baseFont(for: block),
                        multiple: Marks.rhythmMultiple(
                            for: block))
                       + 2 - TodoGeom.slot / 2))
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
                                writeFacePosition(geo)
                                block.faceW = geo.size.width
                                block.faceH = geo.size.height
                                block.faceRadius = -1
                            }
                            // A 案：门关时变换恒 0、
                            // action 不派发（旧 onChange
                            // 逐滚动帧触发再查门）。
                            .onGeometryChange(
                                for: CGFloat.self) { g in
                                editor.rowGeometryLive
                                    ? g.frame(in: .named(
                                        "editorScroll")).minY
                                    : 0
                            } action: { _ in
                                if editor.rowGeometryLive {
                                    writeFacePosition(geo)
                                }
                            }
                            .onChange(of: editor.rowGeometryLive) {
                                live in
                                if live {
                                    writeFacePosition(geo)
                                }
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
                                writeFacePosition(geo)
                                block.faceW = geo.size.width
                                block.faceH = geo.size.height
                                block.faceRadius = -1
                            }
                            // A 案：门关时变换恒 0、
                            // action 不派发（旧 onChange
                            // 逐滚动帧触发再查门）。
                            .onGeometryChange(
                                for: CGFloat.self) { g in
                                editor.rowGeometryLive
                                    ? g.frame(in: .named(
                                        "editorScroll")).minY
                                    : 0
                            } action: { _ in
                                if editor.rowGeometryLive {
                                    writeFacePosition(geo)
                                }
                            }
                            .onChange(of: editor.rowGeometryLive) {
                                live in
                                if live {
                                    writeFacePosition(geo)
                                }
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
                        MdCalloutIconChip(
                            icon: block.calloutIcon,
                            style: block.calloutVariant)
                        Text(block.calloutTitle)
                            .font(FontFactory.font(size: f15, weight: .bold))
                            .foregroundStyle(T.textMain)
                    }
                    BlockTextView(block: block, editor: editor) {
                        editor.scheduleSave()
                    }
                    // 只双栏填栏、单列收宽保留
                    // （与预览/游程面同口径）。
                    .frame(maxWidth: editor
                               .columnsActive
                               ? .infinity : nil,
                           alignment: .leading)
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
                    // 代码块编辑面随文本自适配封顶
                    // （任务24，与预览面同口径）：不
                    // 强制满宽帧，宽由 BlockTextView
                    // 最长行量测回报；引用只双栏填
                    // 栏、单列收宽；余型满宽不变。
                    .frame(maxWidth: block.type
                               == "codeBlock"
                               || (block.type == "quote"
                                   && !editor
                                       .columnsActive)
                               ? nil : .infinity,
                           alignment: .leading)
                    // H1 下划线退役（任务39 融合）。
                }
                // 标题顶距与 RunStyle.topPad 同值
                // （11/8/6，净顶距 17/14/12）。
                .padding(.top, block.type == "heading"
                    ? (block.level == 1 ? 11
                        : block.level == 2 ? 8 : 6) : 0)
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
                        .foregroundStyle(T.textSecondary)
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
            // 代码块编辑面收宽（任务24）：不挂尾随
            // Spacer 撑满行盒，面宽 = 最长行 + 内
            // 距封顶容器（BlockTextView 量测回报），
            // 与预览面同口径交接零跳变；引用/提
            // 示只双栏填栏、单列不挂 Spacer 收
            // 宽保留；余型恒满宽行盒不变。
            if block.type != "codeBlock"
                && !((block.type == "quote"
                      || block.type == "callout")
                     && !editor.columnsActive) {
                Spacer(minLength: 0)
            }
        }
        // 左右分开给：引用文内缩对 Web blockquote
        // （左 = 左条 3 + padding 14 = 17、右 = 14，
        // 与 MD 引用块同口径，fix_lift_spacing.md）；
        // 余型左右同值、与旧 .horizontal 等价。
        .padding(.leading,
                 block.type == "quote"
                    ? T.mdFaceQuoteTextX
                    : block.type == "callout"
                        || block.type == "codeBlock"
                        ? 14
                        : block.type == "todo" ? 8 : 0)
        .padding(.trailing,
                 block.type == "codeBlock"
                    && block.codeLang != nil
                    ? 70
                    : block.type == "callout" || block.type == "quote"
                    || block.type == "codeBlock"
                    ? 14
                    : block.type == "todo" ? 8 : 0)
        .padding(.vertical, block.type == "callout"
                    || block.type == "codeBlock"
                    ? T.mdFacePadV
                    : block.type == "quote"
                        ? T.mdFaceQuotePadV : 0)
        .background(rowBackground,
                    in: RoundedRectangle(
                        cornerRadius: T.mdFaceRadius))
        .overlay {
            // 引用/代码 0.5 mdFaceBorder（任务39
            // 玻璃同族）；callout 淡色面去描边。
            if block.type == "quote"
                || block.type == "codeBlock" {
                RoundedRectangle(
                    cornerRadius: T.mdFaceRadius)
                    .strokeBorder(T.mdFaceBorder,
                                  lineWidth: 0.5)
            }
        }
        .overlay(alignment: .topTrailing) {
            // 块级代码语言 chip（I2，与 MD 预览
            // Code 面同形；尾距预留在 trailing
            // padding，chip 不压字）。
            if block.type == "codeBlock",
               let lang = block.codeLang {
                Text(lang)
                    .font(FontFactory.font(
                        size: 11, weight: .regular))
                    .foregroundStyle(T.glassSubtitle)
                    .padding([.leading, .trailing], 8)
                    .padding(.vertical, 3)
                    .glassControl(
                        radius: T.mdFaceChipRadius)
                    .padding(8)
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
                    cornerRadius: T.mdFaceRadius)
                    .strokeBorder(T.accentFg,
                                  lineWidth: 2)
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .topLeading) {
            // 引用引号标（任务39 去左条）：落左
            // 内距带、文起点 mdFaceQuoteTextX。
            if block.type == "quote" {
                MdQuoteMark()
                    .padding(.leading,
                             T.mdFaceQuoteMarkX)
                    .padding(.top,
                             T.mdFaceQuoteMarkY)
                    .allowsHitTesting(false)
            }
        }
        .background(GeometryReader { geo in
            // 行盒量测：尺寸恒随布局回报（height
            // 单点口径见 BlockState 字段注）；位置
            // 类入几何门（滚动优化 A）——平时零回
            // 报，开门拍刷新、开门期随帧跟随。
            Color.clear
                .onAppear {
                    ScrollPerfBuckets.countAlways(
                        "blockRowAppear")
                    // 同值不发布（289 对齐 RunRow
                    // feedHostMetrics 守卫）：height
                    // 是 @Published，同值写亦发射
                    // 致本行 body 双演。
                    if block.height != geo.size.height {
                        block.height = geo.size.height
                    }
                    block.rowW = geo.size.width
                    writeRowPosition(geo)
                    // 卡面通道（U2）：行级面尺寸/半径
                    // 同点回报；子视图面由分支面回报。
                    if let r = liftFaceRadius {
                        block.faceW = geo.size.width
                        block.faceH = geo.size.height
                        block.faceRadius = r
                    }
                }
                .onChange(of: geo.size.height) { h in
                    if block.height != h {
                        block.height = h
                    }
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
                // A 案：门关变换恒 0 不派发；
                // geoCb 只计门开期真派发。
                .onGeometryChange(
                    for: CGFloat.self) { g in
                    editor.rowGeometryLive
                        ? g.frame(in: .named(
                            "editorScroll")).minY
                            + g.frame(in: .global).minY
                        : 0
                } action: { _ in
                    ScrollPerfBuckets.countAlways(
                        "geoCbBlockFrame")
                    if editor.rowGeometryLive {
                        writeRowPosition(geo)
                    }
                }
                .onChange(of: editor.rowGeometryLive) {
                    live in
                    if live {
                        writeRowPosition(geo)
                        editor.noteGeometryRefreshed(
                            id: block.id)
                    }
                }
        })
        .background(DragPressAnchor(
            blockId: block.id,
            enabled: dragAllowed,
            onPickup: { p, _ in dragPickup(at: p) },
            onDrag: { dx, dy in
                dragMove(dx: dx, dy: dy)
            },
            onDrop: dragDrop,
            onCancel: dragCancel,
            onPressArm: { editor.pressArm(id: block.id) },
            onPressEnd: { editor.pressEnd(id: block.id) },
            editor: editor))
        .background {
            // 拾起框（行级面）：面即行盒的块型在此挂
            // 框；image（有图）/gallery 的面在子视图内
            // （图本体/格网），行级不挂（见 liftFace）。
            if editor.draggingId == block.id,
               let r = liftFaceRadius {
                LiftFrame(faceRadius: r,
                          insets: liftFrameInsets,
                          radiusOverride:
                              liftFrameRadius)
            }
        }
        // 拾起缩放（任务31 整替双轴异因子）：单
        // 因子等比（DragLift.uniformScale，双轴
        // 之小者）——旧双轴下高 < 80 纵轴恒钳
        // 0.9、横轴约 0.98，文本/MD 块拾起预览
        // 相对压扁约 8%（用户真机判读「扁扁
        // 的」）；单因子后预览高随块高动态派
        // 生、纵横比恒等，与游程快照面同口径。
        // 面尺寸优先（收宽面 faceW/H），未量到
        // 回落行盒；量测缺失因子回退 0.97。
        .scaleEffect(
            editor.draggingId == block.id
                ? liftUniformScale : 1)
        // M19/M30：升起弹簧令牌单点（任务34）。
        .animation(reduceMotion
                       ? nil : DragLift.liftSpring,
                   value: editor.draggingId == block.id)
        // 按压充能（任务34，Web .mn-pressing
        // 同口径）：武装期亮度线性加深至拾起
        // 时刻，拾起/取消同拍复位由升起接棒；
        // 减弱动态效果时静态深一档不充能。
        .brightness(editor.pressingId == block.id
                        ? DragLift.pressChargeBrightness
                        : 0)
        .animation(reduceMotion
                       ? nil
                       : .linear(
                           duration:
                               DragLift.pressChargeDuration),
                   value: editor.pressingId == block.id)
        .offset(x: rowDragOffsetX, y: rowDragOffset)
        // M20：兄弟让位以 Web 曲线 260ms 跟随（shift 为
        // 离散两值，动画即 .mn-shift 的 transform 过渡）。
        .animation(reduceMotion
                       ? nil : DragLift.shiftCurve,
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

}

/// B-6：按 Unicode 标量取前缀（Web chars() 口径；
/// Swift 字素簇计数会让含 emoji 的标题截断点分叉）。
func scalarPrefix(_ s: String, _ n: Int) -> String {
    var out = ""
    out.unicodeScalars.append(
        contentsOf: s.unicodeScalars.prefix(n))
    return out
}

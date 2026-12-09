// MD 视图·块级族（自 MomentMdViews.swift 按作用拆分迁出，
// 纯搬移零行为变更）。MdBlockView + MdCalloutView + MdPreviewView。

import Combine
import Foundation
import SwiftUI
import UIKit

/// 解析树单块渲染（递归：Quote/Callout/List 子块）。
struct MdBlockView: View {
    var raw: Any
    var block: BlockState
    var library: Library
    /// 容器字号（线 1 #49/#51/#54）：引用/Callout 子
    /// 块 14、脚注子块 13，顶层 16；Para 与标题梯按
    /// 此缩放。
    var baseSize: CGFloat = 16
    /// 是否为预览顶层块（MdPreviewView 直子）：Web
    /// 宽屏段的 pre/引用/表格规则只命中顶层（选择
    /// 器 .md-preview.block > * 与 .editor-body >
    /// *），递归子块不带此标记。
    var topLevel = false
    /// 编辑器模型（渲染态交互面：待办勾选钮、
    /// 公式图点按回编辑态）；nil = 纯呈现（如
    /// 导出/无宿主面），交互面不挂。
    var editor: EditorModel? = nil
    /// 本块之前同段内的任务项数（解析树先序计
    /// 数，渲染态勾选序号的派生基）：由父层逐
    /// 层传递（顶层由 MdPreviewView 按序累加、
    /// 容器/列表子层按兄弟子树计数推进），与
    /// 模型侧 toggleMdTaskItem 的源文本行序扫
    /// 描同序。
    /// fit-content 收宽（任务21）：引用/callout
    /// 预览面子块全程传播，面宽 = 文本最大右缘
    /// + 内距（编辑面饰 RunDecor 同口径），交接
    /// 零跳变；顶层段落不收（满宽排版不变）。
    var fitWidth: Bool = false
    /// 引用嵌套深度（任务39 面色递进：嵌套
    /// 引用罩层加深一档 mdFaceBgNested）。
    var quoteDepth: Int = 0
    var taskBase: Int = 0

    /// 解析树子树内的任务项数（先序）：List
    /// 项自身（带 checked 键）+ 一切嵌套子块
    /// 递归。呈现面序号派生单源。
    static func taskCount(in raw: Any) -> Int {
        if let d = raw as? [String: Any] {
            if let lv = d["List"] as? [String: Any],
               let items = lv["items"] as? [Any] {
                var n = 0
                for it in items {
                    let id = it as? [String: Any]
                        ?? [:]
                    if id["checked"] != nil { n += 1 }
                    for sub in id["sub"] as? [Any]
                        ?? [] {
                        n += taskCount(in: sub)
                    }
                }
                return n
            }
            var n = 0
            for v in d.values {
                if let vd = v as? [String: Any],
                   let blocks = vd["blocks"]
                    as? [Any] {
                    for sub in blocks {
                        n += taskCount(in: sub)
                    }
                }
            }
            return n
        }
        if let a = raw as? [Any] {
            return a.reduce(0) {
                $0 + taskCount(in: $1)
            }
        }
        return 0
    }

    /// 列表项子树的任务项数（项自身 + sub 递
    /// 归）：List 支逐项推进 taskBase 的单源。
    static func itemTaskCount(
        _ item: [String: Any]) -> Int {
        var n = item["checked"] != nil ? 1 : 0
        for sub in item["sub"] as? [Any] ?? [] {
            n += taskCount(in: sub)
        }
        return n
    }
    /// 宽屏顶层判据：宽屏信号与 EditorView.syncWide
    /// 同源（Marks.spreadWidth）。
    private var wideTop: Bool {
        topLevel && Marks.spreadWidth > 0
    }
    // 字体代次观察（fix_dynamic_type_follow）：类
    // 别变更时本视图重演算，body 内的 dynFont 以
    // 新档重算、base 变化驱动 MdSegsView 重建
    // attributed 串（MdTextGroupView 随之换串）。
    @ObservedObject private var fontHub = FontHub.shared
    // Lang.t 消费（渲染态勾选钮无障碍标签/状
    // 态值，0.9.122 合流门 AX218 补入），必持
    // LangStore 观察防语言切换冻结（IL197 机
    // 制；与同文件 MdPreviewView 同式，环境对
    // 象由 App 根注入）。
    @EnvironmentObject private var langStore: LangStore
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15
    // 渲染态任务勾选与真型 todo 同口径（123 异形
    // 归并）：title2 派生基准 22、封顶 30；命中域
    // 44 见下钮面。
    @ScaledMetric(relativeTo: .title2)
    private var f22: CGFloat = 22
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let name = raw as? String {
            // 单元变体（serde 外部标签为纯字符串）。
            if name == "Divider" {
                // 渐变线（同编辑块 #55；上下距在预览
                // spacing 之外以 padding 近似）。
                LinearGradient(
                    colors: [.clear, T.borderSoft, .clear],
                    startPoint: .leading, endPoint: .trailing)
                    .frame(height: 1)
                    .padding(.vertical, 6)
            }
        } else if let d = raw as? [String: Any],
                  let k = d.keys.first, let v = d[k] {
            content(kind: k, v: v)
        }
    }

    @ViewBuilder
    private func content(kind k: String, v: Any)
        -> some View {
        let lv = v as? [String: Any] ?? [:]
        switch k {
        case "Heading":
            let level = lv["level"] as? Int ?? 2
            // 字号梯（tokens --md-heading-h1..h4 +
            // h5/h6 按审计口径 13/11），容器内按比例
            // 缩放；字重原 .heavy 近似 750（#47），
            // 2026-11-29 两档改判归系统粗体。
            let size: CGFloat = T.mdFaceHeadingSize(
                level: level) * baseSize / 16
            let style: UIFont.TextStyle = level <= 1 ? .title1
                : level == 2 ? .title2
                : level == 3 ? .title3
                : level == 4 ? .headline
                : level == 5 ? .subheadline : .footnote
            // H1 下划线退役（任务39 融合：靠字阶
            // 与段前距分层、与编辑面同口径）。
            MdSegsView(
                segs: lv["segs"] as? [Any] ?? [],
                base: Marks.dynFont(
                    size: size, weight: .bold,
                    style: style),
                block: block, library: library,
                editor: editor, fitWidth: fitWidth)
        case "Para":
            MdSegsView(segs: lv["segs"] as? [Any] ?? [],
                       base: Marks.dynFont(size: baseSize),
                       block: block, library: library,
                       editor: editor,
                       fitWidth: fitWidth)
        case "Code":
            // 代码块（P1 双端对齐 2026-12-07）：Web 口径
            // pre { overflow-x: auto; white-space: pre }
            // ——不折行、超宽横滚，背景/边框/内距在容器
            // 上。旧形态 Text 直排随宽折行（长行被折断，
            // 与 Web 不等价）；现水平 ScrollView 承载、
            // fixedSize(horizontal:) 关折行，padding 留在
            // 外层（滚动内容在 padding box 内，与 pre 的
            // 盒模型一致）。轻点仍由预览根 SpatialTap-
            // Gesture 承接回编辑态，ScrollView 只接管拖拽。
            // 面宽随文本自适配封顶（任务24，任务21
            // 评估矩阵尾巴）：WidthCappedLayout 同步
            // 派生 min(最长行 + 内距, 容器宽)，短代
            // 码面收窄、长行封顶横滚，与 Web pre
            // fit-content + max-width 100% 同构；编
            // 辑面 BlockTextView 同口径量宽，交接零
            // 跳变。旧 .frame(maxWidth: .infinity)
            // 满宽帧退役。纵向定高（任务22 多设备实
            // 测）：横滚容器纵向可压缩，双栏 HStack
            // 有限高提议下被压至一行、余行裁掉不可
            // 达；定高取内容自然高，横滚只管横向。
            WidthCappedLayout {
                ScrollView(.horizontal,
                           showsIndicators: false) {
                    Text(lv["code"] as? String ?? "")
                        .font(.system(size: f13,
                                      design: .monospaced))
                        .lineSpacing(7.8)
                        .foregroundStyle(T.textMain)
                        .fixedSize(horizontal: true,
                                   vertical: false)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, wideTop ? 10 : 12)
                .padding(.horizontal, wideTop ? 12 : 14)
                // 语言 chip 预留尾距防压字（任务39
                // 模拟器实测 chip 覆代码尾）。
                .padding(.trailing,
                         ((lv["lang"] as? String)?
                             .isEmpty == false)
                             ? 56 : 0)
                .background(T.mdFaceCodeBg,
                            in: RoundedRectangle(
                                cornerRadius: T.mdFaceRadius))
                .overlay {
                    RoundedRectangle(
                        cornerRadius: T.mdFaceRadius)
                        .strokeBorder(T.mdFaceBorder,
                                      lineWidth: 0.5)
                }
                .overlay(alignment: .topTrailing) {
                    // 语言标签 chip（任务39）。
                    if let lang = lv["lang"] as? String,
                       !lang.isEmpty {
                        Text(lang)
                            .font(FontFactory.font(
                                size: 11, weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .glassControl(
                                radius: T.mdFaceChipRadius)
                            .padding(8)
                    }
                }
            }
        case "Math":
            MdMathView(tex: lv["tex"] as? String ?? "",
                       editor: editor, block: block)
        case "Quote":
            // 融合口径（任务39，去左条）：玻璃面
            // mdFaceBg（嵌套递进）+0.5 边+圆角
            // 18、正文色 15px、引号标落左内距带、
            // 文距左缘 17 不变；宽屏纵 9 左 15。
            VStack(alignment: .leading, spacing: 3) {
                ForEach(Array(
                    (lv["blocks"] as? [Any] ?? [])
                        .enumerated()), id: \.offset) {
                    idx, sub in
                    MdBlockView(raw: sub, block: block,
                                library: library,
                                baseSize: T.mdFaceQuoteSize,
                                editor: editor,
                                fitWidth: true,
                                quoteDepth: quoteDepth + 1,
                                taskBase: taskBase
                                    + (lv["blocks"]
                                        as? [Any] ?? [])
                                        .prefix(idx)
                                        .reduce(0) {
                                            $0 + Self
                                                .taskCount(
                                                    in: $1)
                                        })
                }
            }
            .padding(.vertical, wideTop ? 9 : 10)
            .padding(.leading, wideTop ? 15 : 17)
            .padding(.trailing, wideTop ? 12 : 14)
            .background(quoteDepth > 0
                            ? T.mdFaceBgNested
                            : T.mdFaceBg,
                        in: RoundedRectangle(
                            cornerRadius: T.mdFaceRadius))
            .overlay {
                RoundedRectangle(cornerRadius: T.mdFaceRadius)
                    .strokeBorder(T.mdFaceBorder,
                                  lineWidth: 0.5)
            }
            .overlay(alignment: .topLeading) {
                MdQuoteMark()
                    .padding(.leading, 6)
                    .padding(.top, 7)
            }
        case "Callout":
            // 标题键化（core P3-3）：默认标题是
            // `md.callout.<type>` 键，此处查包；自定义标题
            // 与未知类型原文不带该前缀，直出（前缀判定与
            // core `callout_style_title` 的键命名空间单点
            // 对齐）。
            let calloutTitle = lv["title"] as? String ?? ""
            MdCalloutView(
                style: lv["style"] as? String ?? "note",
                title: calloutTitle.hasPrefix("md.callout.")
                    ? Lang.t(calloutTitle) : calloutTitle,
                folding: lv["folding"] as? String,
                blocks: lv["blocks"] as? [Any] ?? [],
                block: block, library: library,
                editor: editor, taskBase: taskBase)
        case "List":
            let ordered = lv["ordered"] as? Bool ?? false
            let start = lv["start"] as? Int ?? 1
            VStack(alignment: .leading, spacing: 2) {
                ForEach(Array(
                    (lv["items"] as? [Any] ?? [])
                        .enumerated()), id: \.offset) {
                    idx, itemAny in
                    let item = itemAny as? [String: Any]
                        ?? [:]
                    // 文起点（J2-M09）：非任务支 HStack
                    // 间距 = Web padding-left（ul 1.2em /
                    // ol 1.4em，按容器字号缩放）− 标记框
                    // markerW，基字 16 时为 1.2/4.4；任务
                    // 勾选支维持 8 不动。小字号容器下钳 0。
                    // 标记框（impl_dt_layout_resilience）：
                    // markerW = 1.125em（基字 16 时 = 旧
                    // 定值 18、逐值不变）——旧定宽 18 在
                    // 字号放大时两位数标记溢出框外，现框
                    // 宽随 baseSize 同源缩放、文起点 em
                    // 账恒成立。
                    let isTask = item["checked"] != nil
                    // em 账基字与同行正文同档（fix_
                    // dynamic_type_follow）：正文经
                    // dynFont 按类别缩放，此前标记字/
                    // markerW/文起点用未缩放 baseSize、
                    // 类别变更后与正文脱档；现以工厂缩
                    // 放基字立账（默认档 = baseSize、
                    // 逐值不变，em 账恒成立）。
                    let scaledBase = FontFactory.scaledSize(
                        baseSize, style: .body)
                    let markerW = scaledBase * 1.125
                    // 本项的任务序号（解析树先序）：
                    // taskBase + 前项子树计数和；子
                    // 块基 = 本项序号 + 本项自身（任
                    // 务项时 +1）。
                    let items = (lv["items"] as? [Any]
                        ?? []).map {
                            $0 as? [String: Any] ?? [:]
                        }
                    let itemOrdinal = taskBase + items
                        .prefix(idx).reduce(0) {
                            $0 + Self.itemTaskCount($1)
                        }
                    HStack(alignment: .top,
                           spacing: isTask ? TodoGeom.gap
                               : max(0, (ordered ? 1.4 : 1.2)
                                     * scaledBase - markerW)) {
                        if let checked = item["checked"]
                            as? Bool {
                            // 未选标记与编辑面同走
                            // checkBorder 单源（Web
                            // MD 与编辑面同一 checkbox
                            // 令牌；此前误用 text-
                            // Secondary——浅值近似不可
                            // 见、深值分叉，fix_dark_
                            // mode_full 归令）。
                            // 与编辑面 BlockRow / 游程
                            // 缘饰同形：circle /
                            // checkmark.circle.fill、
                            // min(f22,30)、44 命中槽
                            // （原 f15 方框 = 123 异形）。
                            // 圆心锚首行字形中心（单行
                            // 文本下沉根治）：偏移由字体
                            // 度量单点派生，非布局高/2。
                            let centerOffset = TodoGeom
                                .firstLineCenterOffset(
                                    font: Marks.dynFont(
                                        size: baseSize),
                                    multiple: Marks
                                        .rhythmMultiple(
                                            for: block))
                            let box = Image(
                                systemName: checked
                                ? Icons.checkmarkCircleFill
                                : Icons.circle)
                                .font(FontFactory.font(
                                    size: min(f22, TodoGeom.iconCap),
                                    weight: .regular))
                                .foregroundStyle(checked
                                    ? T.checkChecked
                                    : T.checkBorder)
                                // M27：勾选过渡 0.15s
                                // （真型 todo 同值）。
                                .animation(
                                    .easeInOut(duration: 0.15),
                                    value: checked)
                                .frame(width: TodoGeom.slot,
                                       height: TodoGeom.slot)
                                .contentShape(Rectangle())
                                // 双形态同构（2026-12-09）：
                                // leading 8 使文起点
                                // 8+44+10=62 与种子真型
                                // todo 逐值一致（旧账
                                // 0+44+8=52）；纵向非对称
                                // padding：布局高恒 =
                                // scaledBase×1.75（44 命中
                                // 槽不撑行），圆心落首行
                                // 字形中心 centerOffset
                                // （旧对称负 padding 锚布局
                                // 高/2=14，实测下沉约 10）。
                                .padding(.leading,
                                         TodoGeom.leading)
                                .padding(.top, centerOffset
                                         - TodoGeom.slot / 2)
                                .padding(.bottom,
                                         scaledBase * 1.75
                                         - TodoGeom.slot
                                         - (centerOffset
                                            - TodoGeom.slot / 2))
                            if let editor {
                                // 渲染态勾选钮保持可
                                // 点（主线裁决③）：点
                                // 钮翻源文本标记、点文
                                // 字仍走整块回编辑态
                                // （预览整块点按在
                                // MdPreviewView 分发、
                                // Button 子级消费本点
                                // 不上冒）。
                                Button {
                                    editor
                                        .toggleMdTaskItem(
                                            block,
                                            ordinal:
                                                itemOrdinal)
                                } label: { box }
                                // P-06：纯图标复选钮补
                                // 标签 + 状态值（与编辑
                                // 面 BlockRow 同口径；
                                // 0.9.122 合流门 AX218
                                // 定罪补齐）。
                                .accessibilityLabel(
                                    Lang.t("a11y.todo"))
                                .accessibilityValue(
                                    Lang.t(checked
                                        ? "a11y.todo_done"
                                        : "a11y.todo_pending"))
                                .buttonStyle(.plain)
                            } else {
                                box
                            }
                        } else {
                            Text(ordered
                                 ? "\(start + idx)."
                                 : "•")
                                .font(FontFactory.font(size: scaledBase, weight: .regular))
                                .foregroundStyle(T.textMain)
                                .frame(width: markerW,
                                       alignment: .trailing)
                                // 标记基线对齐首行正文
                                // 基线（行高倍数偏移单
                                // 点 Marks.listMarker-
                                // TopOffset；正文承载
                                // inset 零、不另加）。
                                .padding(.top, Marks
                                    .listMarkerTopOffset(
                                        font: Marks.dynFont(
                                            size: baseSize),
                                        block: block))
                        }
                        VStack(alignment: .leading,
                               spacing: 4) {
                            MdSegsView(
                                segs: item["segs"] as? [Any]
                                    ?? [],
                                base: Marks.dynFont(
                                    size: baseSize),
                                block: block,
                                library: library,
                                editor: editor,
                                done: (item["checked"]
                                    as? Bool) == true,
                                fitWidth: fitWidth)
                            ForEach(Array(
                                (item["sub"] as? [Any] ?? [])
                                    .enumerated()),
                                    id: \.offset) {
                                sidx, sub in
                                MdBlockView(
                                    raw: sub, block: block,
                                    library: library,
                                    baseSize: baseSize,
                                    editor: editor,
                                    fitWidth: fitWidth,
                                    taskBase: itemOrdinal
                                        + (isTask ? 1 : 0)
                                        + (item["sub"]
                                            as? [Any] ?? [])
                                            .prefix(sidx)
                                            .reduce(0) {
                                                $0 + Self
                                                    .taskCount(
                                                        in: $1)
                                            })
                            }
                        }
                    }
                }
            }
        case "Table":
            let head = lv["head"] as? [[Any]] ?? []
            let rows = lv["rows"] as? [[[Any]]] ?? []
            let aligns = lv["align"] as? [Int] ?? []
            // 表格融合口径（任务39）：整表玻璃面
            // mdFaceBg+圆角 18+0.5 边、表头 13
            // 粗体正文色+fill-subtle 底、td 14、
            // cell 横 12 纵 9、max-width 288、横
            // 滚 min 160；宽屏 min-width 80、pad
            // 纵 7 横 9（既有宽屏段保留）。
            ScrollView(.horizontal, showsIndicators: false) {
                Grid(alignment: .leading,
                     horizontalSpacing: 0,
                     verticalSpacing: 0) {
                    GridRow {
                        ForEach(Array(head.enumerated()),
                                id: \.offset) { ci, cell in
                            MdTextGroupView(
                                attr: MdRender.attributed(
                                    cell,
                                    base: Marks.dynFont(
                                        size: 13,
                                        weight: .bold),
                                    block: block,
                                    baseColor: T.textMainUI),
                                interactive:
                                    MdRender.hasInteractive(cell),
                                textColor: T.textMainUI,
                                displayBlockId: block.id,
                                mathRebuild: MdRender
                                    .hasInlineMath(cell)
                                    ? { MdRender.attributed(
                                        cell,
                                        base: Marks.dynFont(
                                            size: 12,
                                            weight: .bold),
                                        block: block,
                                        baseColor: T.textMainUI) }
                                    : nil,
                                onOpenURL: { url in
                                    MdRender.openLink(
                                        url, via: openURL)
                                    return .handled
                                })
                                .frame(minWidth: wideTop
                                           ? 80 : nil,
                                       maxWidth: 288,
                                       alignment: tableAlign(
                                           aligns, ci))
                                .padding(.horizontal,
                                         wideTop ? 9 : 12)
                                .padding(.vertical,
                                         wideTop ? 7 : 9)
                                // 表头 fill-subtle 底
                                // （任务39 融合）。
                                .background(Rectangle()
                                    .fill(T.fillSubtle))
                        }
                    }
                    Divider().gridCellColumns(
                        max(1, head.count))
                    ForEach(Array(rows.enumerated()),
                            id: \.offset) { ri, row in
                        GridRow {
                            ForEach(Array(row.enumerated()),
                                    id: \.offset) { ci, cell in
                                MdTextGroupView(
                                    attr: MdRender.attributed(
                                        cell,
                                        base: Marks.dynFont(
                                            size: 14),
                                        block: block),
                                    interactive:
                                        MdRender.hasInteractive(
                                            cell),
                                    displayBlockId: block.id,
                                    mathRebuild: MdRender
                                        .hasInlineMath(cell)
                                        ? { MdRender.attributed(
                                            cell,
                                            base: Marks.dynFont(
                                                size: 14),
                                            block: block) }
                                        : nil,
                                    onOpenURL: { url in
                                        MdRender.openLink(
                                            url, via: openURL)
                                        return .handled
                                    })
                                    .frame(minWidth: wideTop
                                               ? 80 : nil,
                                           maxWidth: 288,
                                           alignment:
                                               tableAlign(
                                                   aligns, ci))
                                    .padding(.horizontal,
                                             wideTop ? 9 : 12)
                                    .padding(.vertical,
                                             wideTop ? 7 : 9)
                            }
                        }
                        if ri < rows.count - 1 {
                            Divider()
                                .gridCellColumns(
                                    max(1, head.count))
                        }
                    }
                }
                .frame(minWidth: 160, alignment: .leading)
                .background(T.mdFaceBg,
                            in: RoundedRectangle(
                                cornerRadius: T.mdFaceRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: T.mdFaceRadius)
                        .strokeBorder(T.mdFaceBorder,
                                      lineWidth: 0.5)
                }
                .clipShape(RoundedRectangle(
                    cornerRadius: T.mdFaceRadius))
            }
            // 纵向定高（同 Code 支任务22 口径）：表
            // 格横滚容器在双栏有限高提议下同会被压
            // 缩裁行，定高取内容自然高。
            .fixedSize(horizontal: false, vertical: true)
        case "Footnotes":
            // Web 口径（#54）：字 13、--text-secondary、
            // 上边 1px 线、项距 0.2em。
            VStack(alignment: .leading, spacing: 10) {
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(height: 1)
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(Array(
                        (lv["items"] as? [Any] ?? [])
                            .enumerated()), id: \.offset) {
                        idx, itemAny in
                        let item = itemAny as? [String: Any]
                            ?? [:]
                        HStack(alignment: .top, spacing: 6) {
                            // 标签按序号呈现（内部 id 不
                            // 出画，与正文 FootRef 的
                            // number 同源）。
                            Text("\(idx + 1).")
                                .font(FontFactory.font(size: f13, weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                            VStack(alignment: .leading,
                                   spacing: 4) {
                                ForEach(Array(
                                    (item["blocks"] as? [Any]
                                        ?? []).enumerated()),
                                        id: \.offset) {
                                    _, sub in
                                    MdBlockView(
                                        raw: sub, block: block,
                                        library: library,
                                        baseSize: 13)
                                }
                                // 回链（Web .footnote-backlinks
                                // 口径，J2-M02）：按 core 的
                                // ref_ids 逐个出 ↩，32×32 命中
                                // 盒、link 色、行 gap 4、左距
                                // 0.35em（13 号字 ≈ 4.6）。
                                // P1 双端对齐 2026-12-07：旧形态
                                // 只落视觉（注释记「跳转动作
                                // 存疑」），现每个 ↩ 是真按钮，
                                // 经 MdAnchorRegistry 在承载串内
                                // 按 ref_id 反查引用点字符区间
                                // 滚动——与 Web href="#ref_id"
                                // 同语义、同精度。
                                let refIds = item["ref_ids"]
                                    as? [String] ?? []
                                if !refIds.isEmpty {
                                    HStack(spacing: 4) {
                                        ForEach(Array(
                                            refIds.enumerated()),
                                                id: \.offset) {
                                            _, rid in
                                            Button {
                                                MdAnchorRegistry
                                                    .shared
                                                    .scrollToRef(
                                                        refId: rid)
                                            } label: {
                                                Text("↩")
                                                    .font(FontFactory.font(size: f13, weight: .regular))
                                                    .foregroundStyle(
                                                        T.linkBlue)
                                                    .frame(width: 32,
                                                           height: 32)
                                            }
                                            .buttonStyle(.plain)
                                            .accessibilityLabel(
                                                Lang.t("a11y.footnote_back"))
                                        }
                                    }
                                    .padding(.leading, 4.6)
                                }
                            }
                        }
                        // 定义锚点（P1 双端对齐）：Web 的
                        // <li id="{item.id}">，正文 [^n]
                        // 点按滚到此处。window 坐标登记
                        // 跨栏唯一（双栏 independent 两
                        // 滚动面同名坐标系不冲突）；随
                        // 几何变化更新，条目拆除即注销。
                        .onGeometryChange(for: CGRect.self) {
                            $0.frame(in: .global)
                        } action: { f in
                            if let id = item["id"] as? String,
                               !id.isEmpty {
                                MdAnchorRegistry.shared
                                    .setDefFrame(id, f)
                            }
                        }
                        .onDisappear {
                            if let id = item["id"] as? String,
                               !id.isEmpty {
                                MdAnchorRegistry.shared
                                    .clearDefFrame(id)
                            }
                        }
                    }
                }
            }
        default:
            EmptyView()
        }
    }

    private func tableAlign(_ aligns: [Int], _ ci: Int)
        -> Alignment {
        switch aligns.indices.contains(ci) ? aligns[ci] : 0 {
        case 1: return .center
        case 2: return .trailing
        default: return .leading
        }
    }
}

/// MD Callout（折叠兑现）：folding 为 "-"/"+" 时标题
/// 行可开合（"-" 默认收起、"+" 默认展开），无折叠符
/// 恒展开；开合只动呈现、正文点按仍由预览层回源码。
struct MdCalloutView: View {
    var style: String
    var title: String
    var folding: String?
    var blocks: [Any]
    var block: BlockState
    var library: Library
    /// 渲染态交互面与任务序号基（同 MdBlock-
    /// View 口径，父层传递）。
    var editor: EditorModel? = nil
    var taskBase: Int = 0
    @StateObject private var state = CalloutState()
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15

    private final class CalloutState: ObservableObject {
        @Published var open: Bool?
    }

    private var isOpen: Bool {
        state.open ?? (folding != "-")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Button {
                if folding != nil {
                    // M28：箭头旋转 0.16s（Web summary
                    // ::after transition 口径）。
                    withAnimation(.easeInOut(duration: 0.16)) {
                        state.open = !isOpen
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    MdCalloutIconChip(icon: icon,
                                      style: style)
                    Text(title)
                        .font(FontFactory.font(size: f15, weight: .bold))
                        .foregroundStyle(T.textMain)
                    if folding != nil {
                        Image(systemName: Icons.chevronDown)
                            .font(FontFactory.font(size: f11, weight: .bold))
                            .foregroundStyle(
                                T.calloutAccent(style))
                            .rotationEffect(.degrees(
                                isOpen ? 180 : 0))
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(folding == nil)
            if isOpen {
                ForEach(Array(blocks.enumerated()),
                        id: \.offset) { idx, sub in
                    MdBlockView(raw: sub, block: block,
                                library: library,
                                baseSize: 14,
                                editor: editor,
                                fitWidth: true,
                                taskBase: taskBase
                                    + blocks.prefix(idx)
                                        .reduce(0) {
                                            $0 + MdBlockView
                                                .taskCount(
                                                    in: $1)
                                        })
                }
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        // 去描边留淡色面（任务39 融合二选一）。
        .background(T.mdFaceCalloutBg(style),
                    in: RoundedRectangle(
                        cornerRadius: T.mdFaceRadius))
    }

    private var icon: String {
        switch style {
        case "tip": return Icons.lightbulbFill
        case "warning": return Icons.exclamationmarkTriangleFill
        case "important": return Icons.exclamationmarkCircleFill
        case "caution": return Icons.exclamationmarkOctagonFill
        default: return Icons.infoCircleFill
        }
    }
}

/// MD 源段落的预览面：整块点按回源码编辑。
struct MdPreviewView: View {
    @ObservedObject var editor: EditorModel
    var block: BlockState
    // P-06 伴生（IL197 规矩）：本批 body 内新增
    // Lang.t 消费（无障碍自定义动作名），必持
    // LangStore 观察防语言切换冻结。
    @EnvironmentObject private var langStore: LangStore
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .callout)
    private var f16: CGFloat = 16

    /// 标题块的额外顶距（#46，J2-M07 补满；节奏调优
    /// 2026-12-09）：标题 margin-top 1.1em 按各级字号
    /// （26/21/18/17）折净距 28.6/23.1/19.8/18.7，段下
    /// 距 0.5em=8 被其压过；预览统一 spacing 6（与游
    /// 程段间 gap 同源，编辑↔渲染零跳变）之上按级补
    /// 差 22.6/17.1/13.8/12.7（首块不补）。
    private func headingExtraTop(_ raw: Any, _ idx: Int)
        -> CGFloat {
        guard idx > 0, let d = raw as? [String: Any],
              let hv = d["Heading"] as? [String: Any]
        else { return 0 }
        let level = hv["level"] as? Int ?? 2
        return level <= 1 ? 22.6 : level == 2 ? 17.1
            : level == 3 ? 13.8 : level == 4 ? 12.7 : 8.3
    }

    /// 顶层子块帧账（预览坐标系）：点按分工的
    /// 几何单点——整盒高 boxH 与各子帧 maxY
    /// （内容底缘）。判据自 2026-12-07 起与 Web 统一为
    /// 「过半即下」（fix_md_below_mid_parity）：落点超过
    /// 盒高一半 → below 路（下方一行行首）、否则回编辑态。
    /// 旧口径为「超过内容底缘」（盒内尾部空白带才跳），
    /// 与 Web 的 .md-hit 过半判相反，同一手势两端口径
    /// 不一致（点块下半：Web 跳下一行、iOS 进编辑态）。
    @StateObject private var frameStore =
        FrameStore()

    private final class FrameStore:
        ObservableObject {
        @Published var frames: [Int: CGRect] = [:]
        /// 整盒高（含内边距），点按过半判据的分母。
        @Published var boxH: CGFloat = 0
    }

    var body: some View {
        let raws = editor.mdBlocks(for: block)
        VStack(alignment: .leading, spacing: 6) {
            if raws.isEmpty {
                // 解析为空（如全文是未被引用的定义行）：
                // 原文兜底呈现，避免空白块被误认内容
                // 丢失（审计 D-R1；Web 有原文兜底）。
                Text(block.text)
                    .font(FontFactory.font(size: f16, weight: .regular))
                    .foregroundStyle(T.textMain)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
            }
            ForEach(Array(raws.enumerated()),
                    id: \.offset) { idx, raw in
                MdBlockView(raw: raw, block: block,
                            library: editor.library,
                            topLevel: true,
                            editor: editor,
                            taskBase: raws.prefix(idx)
                                .reduce(0) {
                                    $0 + MdBlockView
                                        .taskCount(in: $1)
                                })
                    .padding(.top,
                             headingExtraTop(raw, idx))
                    .onGeometryChange(
                        for: CGRect.self
                    ) { proxy in
                        proxy.frame(in: .named(
                            "mdPreview"))
                    } action: { frame in
                        if frameStore.frames[idx]
                            != frame {
                            frameStore.frames[idx] =
                                frame
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // 整盒高（含内边距）：过半判据的分母，与下方
        // gesture 同一坐标系（.local 于本 contentShape）。
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { h in
            if frameStore.boxH != h {
                frameStore.boxH = h
            }
        }
        .coordinateSpace(name: "mdPreview")
        // P-06：预览内容保留子元素朗读、补「编辑」
        // 自定义动作（点按进编辑的无障碍等价路）。
        .accessibilityElement(children: .contain)
        .accessibilityAction(
            named: Text(Lang.t("cardmenu.edit"))) {
            editor.beginMdEdit(block)
        }
        .contentShape(Rectangle())
        // 点按分工（设计 §5.6，2026-12-07 与 Web 统一为
        // 「过半」）：落点在盒高上半 → 回编辑态；下半 →
        // focusBelowMd 下方行首落点、MD 块保持渲染态。
        // 旧口径「超过内容底缘」只在盒内尾部留白时跳，
        // 点块下半仍进编辑态，跨端不一致。勾选钮等子级
        // Button 自行消费、不达本手势。
        .gesture(SpatialTapGesture().onEnded {
            value in
            let h = frameStore.boxH
            let mid = h > 0
                ? h / 2
                : (frameStore.frames.values.map(\.maxY).max()
                    ?? .infinity)
            if value.location.y > mid {
                editor.focusBelowMd(block)
            } else {
                editor.beginMdEdit(block)
            }
        })
    }
}


/// 宽收至内容布局（任务24 代码块预览面收宽，
/// 任务21 评估矩阵：有面块随文本自适配封顶）：
/// 子视图以不限宽量理想尺寸，容器宽 = min(理
/// 想宽, 提议宽)——短内容面宽 = 内容 + 内距，
/// 超宽封顶容器、子视图（横滚承载）在封顶宽
/// 内滚动，与 Web pre { width: fit-content;
/// max-width: 100%; overflow-x: auto } 同构。
/// Layout 同步派生、无量测回写通道（与 Height-
/// CappedLayout 同为本仓 Layout 先例）。
struct WidthCappedLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        guard let v = subviews.first
        else { return .zero }
        let ideal = v.sizeThatFits(.unspecified)
        let w = min(ideal.width,
                    proposal.width ?? ideal.width)
        let h = v.sizeThatFits(
            ProposedViewSize(width: w, height: nil)
        ).height
        return CGSize(width: w, height: h)
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        guard let v = subviews.first else { return }
        v.place(at: CGPoint(x: bounds.minX,
                            y: bounds.minY),
                proposal: ProposedViewSize(
                    width: bounds.width,
                    height: bounds.height))
    }
}


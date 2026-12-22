// ── MD 预览宽收布局（自 MomentMdBlockViews-
// .swift 按作用拆出，SZ216 体量锁；纯搬移
// 零行为变更）──

import SwiftUI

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

/// 图区高钳布局（fix_imgtextcard_fill_corners 改判）：子视图以宽=提议宽、高不限量
/// 自然尺寸，容器高 = min(自然高, cap)，子视图垂直居中、超出由 clipShape 裁去
/// （Web .itc-img-wrap max-height+overflow:hidden+object-fit:cover 等价）：
/// 布局当场以容器宽派生高，无量测回写、无首帧未钳特例。2026-12-22 自
/// MomentTokens 迁入布局族（令牌文件贴 1000 行上限、玻璃面 RT 整替需入账）。
struct HeightCappedLayout: Layout {
    var cap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        guard let v = subviews.first
        else { return .zero }
        let nat = v.sizeThatFits(
            ProposedViewSize(width: proposal.width,
                             height: nil))
        return CGSize(width: proposal.width
                        ?? nat.width,
                      height: min(nat.height, cap))
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        guard let v = subviews.first else { return }
        let nat = v.sizeThatFits(
            ProposedViewSize(width: bounds.width,
                             height: nil))
        // 垂直居中置入：钳高时上下对称裁切
        // （cover 居中口径），未钳时 nat 高
        // == 容器高、y 落 minY 不变。
        v.place(at: CGPoint(
                    x: bounds.minX,
                    y: bounds.minY
                        + (bounds.height
                           - nat.height) / 2),
                proposal: ProposedViewSize(
                    width: bounds.width,
                    height: nat.height))
    }
}

// ── MD 预览辅助面（wiki 点按通道 + 预览图，
// 2026-12-10 SZ216 体量锁自 MomentMdViews.swift
// 纯搬移迁入）──

/// MD 预览内 wiki 点按通道（EditorView 注入、MdSegsView
/// 消费；环境值穿透 MdBlockView 递归层）。
private struct WikiTapKey: EnvironmentKey {
    static let defaultValue: ((String) -> Void)? = nil
}

extension EnvironmentValues {
    var wikiTap: ((String) -> Void)? {
        get { self[WikiTapKey.self] }
        set { self[WikiTapKey.self] = newValue }
    }
}

/// MD 预览专用图（Web .markdown-render img 口径）：
/// max-width 100%、height auto（自然比例、不放
/// 大）、radius 10、margin 由组间 spacing 兑现。与
/// 编辑块 ItemImageView 分开——后者是填充裁切口
/// 径（封面共用），预览借用会裁切变形（二轮 E8）。
struct MdImageView: View {
    var urlString: String
    var library: Library
    @StateObject private var loader = ImageLoader()

    var body: some View {
        Group {
            if let img = loader.image {
                // 动图承载（AUD-D-01）：fit + 自然
                // 宽上限由 AnimImageView 复刻，GIF
                // 逐帧由 UIImageView 驱动。
                AnimImageView(image: img,
                              mode: .scaleAspectFit)
                    .clipShape(RoundedRectangle(
                        cornerRadius: Radius.mdImage))
            } else {
                RoundedRectangle(cornerRadius: Radius.mdImage)
                    .fill(T.fillSubtle)
                    .frame(height: 120)
                    .overlay {
                        Image(systemName: loader.failed
                            ? Icons.photoBadgeExclamationmark
                            : Icons.photo)
                            .foregroundStyle(T.textSecondary)
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            loader.load(fileId: nil, urlString: urlString,
                        library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
    }
}

// ── MD 预览墨迹账单点（体检线3 A6）────────
// 拾起框留白归一认墨迹界不认子块帧——无面型
// （heading/rich/list）顶层 fitWidth 随文本收
// 宽，math 认居中面帧，divider 认线本体；有面
// 型（quote/callout/code/table）面帧即墨迹界
// 不变。待办列表为例外口径恒满宽（文起点 62
// 账），不收。卡块冻结面零触碰（只入 MD 预览
// 段）。与 WidthCappedLayout 同属 MD 预览收宽
// 面，同文件承载（新文件登记成本，B16-1b）。
enum MdInk {
    /// 顶层子块是否 fit-content 收宽：heading/
    /// Para（rich）恒收；List 无任务项才收（任
    /// 一项带 checked = 待办列表，例外满宽）；
    /// 余型自有面/居中/满宽线几何，不经此路。
    static func topFitWidth(_ raw: Any) -> Bool {
        guard let d = raw as? [String: Any],
              let k = d.keys.first,
              let v = d[k] else { return false }
        switch k {
        case "Heading", "Para":
            return true
        case "List":
            let lv = v as? [String: Any] ?? [:]
            let items = lv["items"] as? [Any] ?? []
            return !items.contains {
                ($0 as? [String: Any])?["checked"]
                    != nil
            }
        default:
            return false
        }
    }

    /// 单子块墨迹帧：Math 以面帧替满宽居中帧
    /// （面帧未到回 nil，入账暂缓不拿满宽充
    /// 数）；Divider 认线本体（帧含上下 6 内
    /// 距，线高 1 居中）；余型帧即墨迹界
    /// （fitWidth/面型已收宽）。
    static func inkFrame(
        _ raw: Any, frame: CGRect,
        mathFaces: [String: CGRect]) -> CGRect? {
        if let name = raw as? String,
           name == "Divider" {
            return CGRect(
                x: frame.minX,
                y: frame.minY + 6,
                width: frame.width, height: 1)
        }
        if let d = raw as? [String: Any],
           let lv = d["Math"] as? [String: Any] {
            let tex = lv["tex"] as? String ?? ""
            return mathFaces["\(tex)|-1"]
        }
        return frame
    }

    /// 墨迹并集入账（MdPreviewView 单点调用）：
    /// 任一子块墨迹未到（math 面帧缺席）整账
    /// 暂缓、保留旧账，面帧到达经 onChange
    /// 重入。账变记决策行（kind/界/行宽一行
    /// 可判框罩面断在哪段）。
    static func noteInk(
        block: BlockState, raws: [Any],
        frames: [Int: CGRect], kind: String) {
        var union: CGRect? = nil
        for (idx, raw) in raws.enumerated() {
            guard let frame = frames[idx],
                  let ink = inkFrame(
                    raw, frame: frame,
                    mathFaces: block.mdMathFaceFrames)
            else { return }
            union = union.map { $0.union(ink) }
                ?? ink
        }
        guard let union, union.width > 0 else {
            return
        }
        let changed =
            abs(union.minX - block.mdContentMinX)
                > 0.5
            || abs(union.minY
                   - block.mdContentMinY) > 0.5
            || abs(union.width
                   - block.mdContentW) > 0.5
            || abs(union.height
                   - block.mdContentH) > 0.5
        guard changed else { return }
        block.mdContentMinX = union.minX
        block.mdContentMinY = union.minY
        block.mdContentW = union.width
        block.mdContentH = union.height
        DiagLog.shared.log(.trace,
            "EDIT md ink \(block.id) "
            + "kind=\(kind) "
            + "x=\(Int(union.minX)) "
            + "y=\(Int(union.minY)) "
            + "w=\(Int(union.width)) "
            + "h=\(Int(union.height)) "
            + "rowW=\(Int(block.rowW))")
    }
}

extension MdPreviewView {
    /// 标题块的额外顶距（#46，J2-M07 补满；
    /// 2026-12-10 收紧）：标题 margin-top .65em
    /// 按各级字号（26/21/18/17）折净距 16.9/
    /// 13.7/11.7/11.1；预览统一 spacing 6（与
    /// 游程段间 gap 同源，编辑↔渲染零跳变）之
    /// 上按级补差 11/8/6/5（首块不补，与
    /// RunStyle.topPad 同值）。自 MdBlockViews
    /// 迁入（体量锁 [216]，纯搬移）。
    func headingExtraTop(_ raw: Any, _ idx: Int)
        -> CGFloat {
        guard idx > 0, let d = raw as? [String: Any],
              let hv = d["Heading"] as? [String: Any]
        else { return 0 }
        let level = hv["level"] as? Int ?? 2
        return level <= 1 ? 11 : level == 2 ? 8
            : level == 3 ? 6 : level == 4 ? 5 : 3
    }
}

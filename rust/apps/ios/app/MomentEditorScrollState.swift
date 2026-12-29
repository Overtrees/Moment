// 编辑器滚动状态（SZ216 拆分自 MomentEditorModel，纯搬移）。
import Foundation
import SwiftUI
import UIKit

struct ImageTarget: Identifiable {
    let id = UUID()
    var fileId: String?
    var urlString: String?
    var name: String
}

/// 编辑页滚动状态（独立对象，0.9.6 隔离定案）：
/// 连续量 scrollY 非发布（写者 updateScrollY 不变，
/// 读方自检面/阈值派生），页眉只认紧凑布尔边沿
/// ——逐帧发布整删（滚动优化 A，2026-12-25）。
final class EditorScrollState: ObservableObject {
    var scrollY: CGFloat = 0 {
        didSet {
            let c = scrollY > 30
            if c != dockCompact { dockCompact = c }
        }
    }
    /// 紧凑坞布尔（阈值字面单点）：仅翻转发布。
    @Published var dockCompact = false
    var maxScrollY: CGFloat = 0
    /// 静止基线捕获制（首个有效探针值+形态，切换重捕）。
    var baseY: CGFloat?
    var baseMode = -1
    /// 双栏逐栏账+恢复种子（2026-12-28）。
    var baseYByCol: [CGFloat?] = [nil, nil]
    var colY: [CGFloat] = [0, 0]
    var lastRawByCol: [CGFloat] = [.nan, .nan]
    var seedY: [CGFloat?] = [nil, nil, nil]
    var seedMode = -1
    /// SCROLL 轨迹打点节流（诊断用）：上次记行值与时刻。
    var traceY: CGFloat = .nan
    var traceAt: Date = .distantPast
}

/// 行值快照（287 W13 滚动根治②）：行 body 实
/// 读的编辑器/块态收敛为值类型，Equatable 等
/// 值即跳过行壳 body 重演算。成员内容认
/// text 哈希+checked+nodeVersion+imgText 信号
/// （runs 变更恒伴 text/nodeVersion 之一，标记
/// 切换走 nodeVersion 面）；交互态只认本单元
/// 成员相关项（拖拽全局量除外：让位偏移认拖
/// 拽位与目标序，拖拽期全行重演算为既有语
/// 义）。叶面子视图（卡/图/MD 预览内层）自有
/// 观察不在本短路内，登记不冒充全行短路。
struct RowSnap: Equatable {
    var key: String
    var members: [String]
    var dark: Bool
    var columnsActive: Bool
    var twoPaneIndependent: Bool
    var columnBoundary: Int
    var rowGeometryLive: Bool
    var findTarget: Bool
    var draggingId: String?
    var dragTarget: Int
    var dragDx: Int
    var dragDy: Int
    var settleId: String?
    var settleDy: Int
    var pressingInUnit: Bool
    var selectedInUnit: Bool
    var editingInUnit: String?
    var focusInUnit: String?
    var cardEditInUnit: Bool
    var cardMenuInUnit: Bool
    var selectAllInUnit: Bool
    var liveSelInUnit: Bool

    static func memberSig(_ b: BlockState) -> String {
        var s = "\(b.id)|\(b.type)|\(b.text.hashValue)"
            + "|\(b.checked ? 1 : 0)|\(b.nodeVersion)"
            + "|\(b.imgTextEditSignal)|\(b.level)"
            + "|\(Int(b.faceW))x\(Int(b.faceH))"
        for item in b.itemStates {
            s += ";" + memberSig(item)
        }
        if let nested = b.nestedList {
            s += ";n:" + memberSig(nested)
        }
        return s
    }

    static func make(unit: RunFormation.Unit,
                     editor: EditorModel,
                     findTargetKey: String?,
                     dark: Bool) -> RowSnap {
        let members: [BlockState]
        switch unit {
        case .run(let blocks): members = blocks
        case .listRun(let host): members = [host]
        case .single(let block): members = [block]
        }
        let ids = Set(members.map(\.id))
        func scoped(_ id: String?) -> String? {
            guard let id, ids.contains(id)
            else { return nil }
            return id
        }
        return RowSnap(
            key: unit.key,
            members: members.map(memberSig),
            dark: dark,
            columnsActive: editor.columnsActive,
            twoPaneIndependent:
                editor.twoPaneIndependent,
            columnBoundary:
                editor.columnBoundaryIndex,
            rowGeometryLive: editor.rowGeometryLive,
            findTarget: findTargetKey == unit.key,
            draggingId: editor.draggingId,
            dragTarget: editor.draggingId == nil
                ? -1 : (editor.dragTargetIndex() ?? -1),
            dragDx: Int(editor.dragDx.rounded()),
            dragDy: Int(editor.dragDy.rounded()),
            settleId: editor.settleId,
            settleDy: Int(editor.settleDy.rounded()),
            pressingInUnit:
                scoped(editor.pressingId) != nil,
            selectedInUnit:
                scoped(editor.selectedBlockId) != nil,
            editingInUnit: scoped(editor.editingBlockId),
            focusInUnit: scoped(editor.focusBlockId),
            cardEditInUnit: members.contains {
                editor.isCardEditing($0.id)
            },
            cardMenuInUnit:
                scoped(editor.cardMenuBlockId) != nil,
            selectAllInUnit:
                (editor.focusSelectAllIds ?? [])
                    .contains { ids.contains($0) },
            liveSelInUnit:
                scoped(editor.liveSelBlockId) != nil)
    }
}

/// 等值短路壳：相等只认快照，内容闭包不入比
/// 较（行身份由 ForEach 键承载）。行壳
/// BlockRow/RunRow 不再观察 editor，发布失效
/// 只经父级快照差分到达；块自身发布
/// （BlockRow 观察 block）仍直达本行。
struct EquatableRow<Content: View>: View,
    Equatable {
    let snap: RowSnap
    let content: Content
    init(snap: RowSnap,
         @ViewBuilder content: () -> Content) {
        self.snap = snap
        // 行内容构造判别桶（扩桶）：内容闭包
        // 构造耗时，与 rowSnap 同嵌父 body、
        // 不入顶层求和（判读认显式字段）。
        let ctorStamp = ScrollPerfBuckets.stamp()
        self.content = content()
        ScrollPerfBuckets.addStamp(
            "rowContentCtor", since: ctorStamp)
    }
    static func == (a: EquatableRow,
                    b: EquatableRow) -> Bool {
        a.snap == b.snap
    }
    var body: some View { content }
}

/// 行高估算与派生顶表（287 W13 滚动根治①配
/// 套）：LazyVStack 窗口外行未物化、无实测帧，
/// 滚动恢复/捕获的块顶表改认派生账——已测行
/// 认实测 frameMinY 锚定游标，未测行以估高累
/// 进（估高只供物化前定位，物化后实测接管，
/// 不入呈现几何）。估高口径：已测认 height，
/// 未测按型别/文本行数粗估，误差由恢复二段
/// （scrollTo 物化后实测落位）收敛。
enum RowEstimate {
    static func height(of b: BlockState) -> CGFloat {
        if b.rowMeasured, b.height > 0 {
            return b.height
        }
        let chars = b.expandedText.count
        func textH(lineH: CGFloat, perLine: Int,
                   pad: CGFloat = 0) -> CGFloat {
            let lines = max(1, (chars + perLine - 1)
                / perLine)
            return CGFloat(lines) * lineH + pad
        }
        switch b.type {
        case "heading":
            return textH(lineH: 34, perLine: 14,
                         pad: 11)
        case "quote":
            return textH(lineH: 24, perLine: 20,
                         pad: 20)
        case "callout":
            return textH(lineH: 23, perLine: 20,
                         pad: 44)
        case "codeBlock":
            let lines = max(1, b.text
                .split(separator: "\n",
                       omittingEmptySubsequences: false)
                .count)
            return CGFloat(lines) * 21 + 20
        case "divider": return 33
        case "image", "gallery": return 240
        case "video": return 200
        case "imgTextCard", "imageTextRow":
            return 160
        case "musicCard", "link-card": return 76
        case "attachment": return 56
        case "bulleted-list", "numbered-list":
            return CGFloat(max(1, b.itemStates.count))
                * 28
        case "paragraph", "todo":
            // MD 表格/公式段粗估加档：物化前定位
            // 用，实测后即弃。
            var h = textH(lineH: 28, perLine: 22)
            if b.text.contains("|") {
                h += CGFloat(b.text
                    .split(separator: "\n").count) * 20
            }
            if b.text.contains("$$") { h += 60 }
            return h
        default:
            return max(40, textH(lineH: 28,
                                 perLine: 22))
        }
    }

    static func unitHeight(
        _ unit: RunFormation.Unit) -> CGFloat {
        switch unit {
        case .run(let blocks):
            return blocks.reduce(0) {
                $0 + height(of: $1)
            }
        case .listRun(let host):
            return height(of: host)
        case .single(let block):
            return height(of: block)
        }
    }

    /// 派生块顶表纯判据：units 序 + gap 序 +
    /// 起点提示 → 顶层块 (id, top, h)。已测锚
    /// 块（rowMeasured）以实测 frameMinY 校正
    /// 游标；游程成员顶在单元内累进。行为锁
    /// 负对照面（verify [415]）。
    static func derivedTable(
        units: [RunFormation.Unit],
        gaps: [CGFloat],
        originHint: CGFloat
    ) -> [(id: String, top: Double, h: Double)] {
        var out: [(id: String, top: Double,
                   h: Double)] = []
        var cursor = originHint
        for (i, unit) in units.enumerated() {
            let members: [BlockState]
            switch unit {
            case .run(let blocks): members = blocks
            case .listRun(let host): members = [host]
            case .single(let block):
                members = [block]
            }
            if let anchor = members.first,
               anchor.rowMeasured {
                cursor = anchor.frameMinY
            }
            var top = cursor
            for m in members {
                let h = height(of: m)
                out.append((id: m.id,
                            top: Double(top),
                            h: Double(h)))
                top += h
            }
            cursor = top + (i < gaps.count
                ? gaps[i] : 6)
        }
        return out
    }
}

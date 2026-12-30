// 每笔记滚动位置恢复（2026-12-25 裁定）：锚=块 ID+
// 块内偏移比例+块顶 Y，不存裸 offset；离开写、进入
// 恢复，新建/初始落焦不恢复，恢复优先于 reveal。
import Foundation
import SwiftUI
import UIKit

/// 恢复整关判别臂（294）：scrollRestoreOff 默认关；
/// 开则 capture/restore 两入口零触达，共享测量群
/// 明留不动。桥 toggle 白名单置键。
enum ScrollRestoreGate {
    static let offKey = "moment.scrollRestoreOff"
    static var off: Bool {
        UserDefaults.standard.bool(forKey: offKey)
    }
}

/// scrollPosition 落位正式接入开关
/// （方案 §12，2026-12-30 用户裁定）：
/// 未置键默认开=restore 落位认系统
/// scrollPosition(id:anchor:)（iOS17
/// 形，部署目标 17）；显式置 false
/// 回退现行重试环落位。capture/pick/
/// store/跨形态映射与锚格式全不动、
/// 旧锚可读。桥 toggle 置键回退/重测，
/// EditorView @AppStorage 观察切容器。
enum ScrollPositionProtoGate {
    static let key = "moment.scrollPositionProto"
    static var on: Bool {
        UserDefaults.standard
            .object(forKey: key) as? Bool ?? true
    }
    static func set(_ v: Bool) {
        UserDefaults.standard.set(v, forKey: key)
    }
    /// 入口决策行（logOnce 带 src/开关值）。
    static func noteEntry(_ entry: String) {
        DiagLog.shared.logOnce(
            "scroll-pos-proto-\(entry)-\(on ? 1 : 0)",
            .info,
            "EDIT scroll-pos-proto entry=\(entry) "
            + "on=\(on ? 1 : 0) src=editor-scroll")
    }
    /// 哨兵写回映射前块 frac>1，不当锚块。
    static func sentinelKind(
        _ id: String) -> String? {
        if id.hasPrefix("gap:") { return "gap" }
        if id.hasPrefix("tail:") { return "tail" }
        if id == "backlinks" { return "backlinks" }
        return nil
    }
}

/// 滚动面小容器：观察逐面 id 盒，写回只重演本容器；
/// 关=裸 ScrollView（回退形），开挂 scrollPosition
/// (id:anchor:.top)，写回只记账不回写不微调。
extension View {
    /// 行栈目标布局门控：开挂 scrollTargetLayout
    /// 枚举行/gap/tail/backlinks，关零挂载。
    @ViewBuilder
    func protoTargetLayout(_ on: Bool)
        -> some View {
        if on {
            self.scrollTargetLayout()
        } else {
            self
        }
    }
    /// 哨兵 id 门控挂载（同上）。
    @ViewBuilder
    func protoId(_ on: Bool, _ id: String)
        -> some View {
        if on {
            self.id(id)
        } else {
            self
        }
    }
}

struct ProtoScrollSurface<Content: View>: View {
    @ObservedObject var box:
        EditorView.EditorUI.ScrollPosBox
    let enabled: Bool
    let onWriteback: (String?) -> Void
    @ViewBuilder let content: () -> Content
    var body: some View {
        if enabled {
            ScrollView {
                content()
            }
            .scrollPosition(
                id: Binding(
                    get: { box.id },
                    set: { onWriteback($0) }),
                anchor: .top)
        } else {
            ScrollView {
                content()
            }
        }
    }
}

enum ScrollRestoreStore {
    private static let key = "scrollRestoreAnchors"
    struct Anchor {
        var surface: String = "single"
        var blockId: String
        var frac: Double      // 顶线相对块顶比例：
                              // 块内 0...1，块间隙/文末
                              // 尾区 >1（越界量同式编码，
                              // 不钳 1 丢尾区偏移）
        var topY: Double      // 保存时块顶内容 Y
    }
    /// 当前形态滚动面集（266 双栏补齐）：
    /// 单列 single、宽屏 flow 整页一面、
    /// independent 左右栏各一面。
    static func surfaces(wide: Bool,
                         independent: Bool)
        -> [String] {
        if !wide { return ["single"] }
        return independent
            ? ["col0", "col1"] : ["flow"]
    }
    /// 锚面→当前面映射：同形态直认，跨形态认栏。
    static func restoreSurface(
        anchorSurface: String, wide: Bool,
        independent: Bool, boundary: Int,
        blockIndex: Int) -> String {
        let cur = surfaces(wide: wide,
                           independent: independent)
        if cur.contains(anchorSurface) {
            return anchorSurface
        }
        if !wide { return "single" }
        if !independent { return "flow" }
        return blockIndex < boundary
            ? "col0" : "col1"
    }
    static func loadAll(noteId: String) -> [Anchor] {
        let dict = UserDefaults.standard
            .dictionary(forKey: key) as? [String: String]
        guard let raw = dict?[noteId] else { return [] }
        return raw.split(separator: ";").compactMap {
            let p = $0.split(separator: "|")
            // 旧形 block|frac|topY 认 single。
            if p.count == 3, let f = Double(p[1]),
               let y = Double(p[2]) {
                return Anchor(
                    blockId: String(p[0]),
                    frac: max(f, 0), topY: y)
            }
            guard p.count == 4, let f = Double(p[2]),
                  let y = Double(p[3]) else { return nil }
            return Anchor(
                surface: String(p[0]),
                blockId: String(p[1]),
                frac: max(f, 0), topY: y)
        }
    }
    static func save(noteId: String,
                     anchors: [Anchor]) {
        var dict = UserDefaults.standard
            .dictionary(forKey: key) as? [String: String]
            ?? [:]
        if !anchors.isEmpty {
            dict[noteId] = anchors.map {
                "\($0.surface)|\($0.blockId)"
                    + "|\($0.frac)|\($0.topY)"
            }.joined(separator: ";")
        } else {
            dict.removeValue(forKey: noteId)
        }
        // 上限 500 篇任意序截断（丢锚只回顶部）。
        if dict.count > 500 {
            dict = Dictionary(
                uniqueKeysWithValues:
                    Array(dict.prefix(500)))
        }
        UserDefaults.standard.set(dict, forKey: key)
    }
    /// 纯判据：块表/顶线恒内容坐标（263 单源）。
    /// 顶线落间隙/尾区锚上方最近块、frac>1 编码
    /// 越界量不钳 1（旧口径误判 header/丢尾区
    /// 偏移，2026-12-26 真机偏低 261–317pt）；
    /// 首块之上（页眉区）才回 nil=合法不存。
    static func pick(
        blocks: [(id: String, top: Double, h: Double)],
        topLine: Double) -> Anchor? {
        let live = blocks.filter { $0.h > 0 }
        guard let first = live.first,
              topLine >= first.top else { return nil }
        // 块内命中优先（flow 顶非单调）。
        for b in live {
            if b.top <= topLine
                && topLine < b.top + b.h {
                return Anchor(
                    blockId: b.id,
                    frac: (topLine - b.top) / b.h,
                    topY: b.top)
            }
        }
        // 间隙/尾区：锚上方最近块，frac>1 不钳。
        guard let prev = live
            .filter({ $0.top <= topLine })
            .max(by: { $0.top < $1.top })
        else { return nil }
        return Anchor(
            blockId: prev.id,
            frac: (topLine - prev.top) / prev.h,
            topY: prev.top)
    }
    /// 目标 offset=锚块顶+比例偏移−顶距（263）。
    static func targetOffset(anchor: Anchor,
                             curTop: Double,
                             curH: Double,
                             topPad: Double) -> Double {
        curTop + anchor.frac * curH - topPad
    }
}

extension EditorView {
    /// 面→块切片：col 认分界，single/flow 认全文。
    func scrollSlices(
        surface: String) -> [[BlockState]] {
        let b = min(editor.columnBoundaryIndex,
                    editor.blocks.count)
        switch surface {
        case "col0":
            return [Array(editor.blocks[0..<b])]
        case "col1":
            return [Array(
                editor.blocks[b..<editor.blocks.count])]
        case "flow":
            return [Array(editor.blocks[0..<b]),
                    Array(editor.blocks[
                        b..<editor.blocks.count])]
        default:
            return [editor.blocks]
        }
    }

    /// 块顶内容坐标表（F4 单系+287 派生账）：
    /// 已测认实测、未测估高派生，capture/restore
    /// 同表；起点=静息顶距+探针 7pt。
    func scrollContentTable(
        surface: String
    ) -> [(id: String, top: Double, h: Double)] {
        scrollSlices(surface: surface).flatMap {
            slice in
            let units = rowUnits(for: slice)
            return RowEstimate.derivedTable(
                units: units,
                gaps: units.map {
                    gapHeight(after: $0)
                },
                originHint: editorRestingTopPad + 7)
        }
    }

    /// 锚块所在行单元键（游程认首成员键）。
    func scrollUnitKey(surface: String,
                       blockId: String) -> String? {
        for slice in scrollSlices(surface: surface) {
            for unit in rowUnits(for: slice) {
                switch unit {
                case .run(let blocks)
                    where blocks.contains(
                        where: { $0.id == blockId }):
                    return unit.key
                case .listRun(let host)
                    where host.id == blockId:
                    return unit.key
                case .single(let block)
                    where block.id == blockId:
                    return unit.key
                default:
                    continue
                }
            }
        }
        return nil
    }

    /// 离开写锚（onDisappear 单点）：逐面 pick
    /// 内容坐标表，flow 一锚/independent 两锚
    /// （266）；nil 分页眉合法不存 vs 几何缺失，
    /// 逐面独立、全缺失不删旧锚；顶线恒静息
    /// 顶距。返回锚集供旋转迁移。
    @discardableResult
    func captureScrollAnchor()
        -> [ScrollRestoreStore.Anchor] {
        ScrollPositionProtoGate.noteEntry("capture")
        if ScrollRestoreGate.off {
            DiagLog.shared.logOnce(
                "scroll-restore-off-capture",
                .info,
                "EDIT scroll-restore off "
                + "entry=capture src=editor-scroll")
            return []
        }
        let topPad = Double(editorRestingTopPad)
        let surfaces = ScrollRestoreStore.surfaces(
            wide: ui.wide,
            independent: editor.twoPaneIndependent)
        var anchors: [ScrollRestoreStore.Anchor] = []
        var captured = 0
        for surface in surfaces {
            guard let sv = ui.scrollViewByKey[surface]?.sv
            else {
                DiagLog.shared.log(.info,
                    "EDIT scroll-restore save "
                    + "note=\(editor.item.id) "
                    + "surface=\(surface) "
                    + "block=none why=geom-missing "
                    + "src=editor-scroll")
                continue
            }
            let offsetY = sv.contentOffset.y
            let table = scrollContentTable(
                surface: surface)
            guard table.contains(where: { $0.h > 0 })
            else {
                DiagLog.shared.log(.info,
                    "EDIT scroll-restore save "
                    + "note=\(editor.item.id) "
                    + "surface=\(surface) "
                    + "block=none why=geom-missing "
                    + "offset=\(Int(offsetY)) "
                    + "src=editor-scroll")
                continue
            }
            captured += 1
            let topLine = Double(offsetY) + topPad
            var anchor = ScrollRestoreStore.pick(
                blocks: table, topLine: topLine)
            anchor?.surface = surface
            if let anchor { anchors.append(anchor) }
            // 五格判据页眉格：落位开且 pick
            // nil=页眉区合法不存，决策行留痕
            // （终 offset 认顶部、无锚可落）。
            if anchor == nil,
               ScrollPositionProtoGate.on {
                DiagLog.shared.log(.info,
                    "EDIT scroll-pos-proto cell=header "
                    + "surface=\(surface) stored=0 "
                    + "offset=\(Int(offsetY)) "
                    + "src=editor-scroll")
            }
            DiagLog.shared.log(.info,
                "EDIT scroll-restore save "
                + "note=\(editor.item.id) "
                + "surface=\(surface) "
                + "block=\(anchor?.blockId ?? "none") "
                + "frac=\(anchor.map { Int($0.frac * 100) } ?? -1) "
                + "why=\(anchor == nil ? "header" : "ok") "
                + "offset=\(Int(offsetY)) "
                + "topLine=\(Int(topLine)) "
                + "topPad=\(Int(topPad)) "
                + "band=\(inputBandActive ? 1 : 0) "
                + "anchorTop=\(Int(anchor?.topY ?? -1)) "
                + "firstTop=\(Int(table.first?.top ?? -1)) "
                + "lastTop=\(Int(table.last?.top ?? -1)) "
                + "src=editor-scroll")
        }
        if captured > 0 {
            ScrollRestoreStore.save(
                noteId: editor.item.id,
                anchors: anchors)
        }
        return anchors
    }

    /// 进入恢复：首布局后有界重试（块帧/滚动面
    /// 注册就绪即恢复，渲染落定前完成）；新建/
    /// 初始落焦不恢复。光标 reveal 不在本拍
    /// 触发（恢复优先）。形态
    /// 未同步（viewW=0）不抢先认单列面，重试
    /// 拍逐拍重解当前面（跨形态锚认映射）。
    func restoreScrollAnchorIfNeeded() {
        guard !editor.wantsInitialFocus,
              editor.emptyNewNote == nil
        else { return }
        let anchors = ScrollRestoreStore.loadAll(
            noteId: editor.item.id)
        guard !anchors.isEmpty else { return }
        // 恢复整关判别臂优先于落位机制：
        // 默认开后 proto 支不得绕过 off 门
        // （2×2 B/D 臂零恢复语义不变）。
        if ScrollRestoreGate.off {
            DiagLog.shared.logOnce(
                "scroll-restore-off-restore",
                .info,
                "EDIT scroll-restore off "
                + "entry=restore src=editor-scroll")
            return
        }
        ScrollPositionProtoGate.noteEntry("restore")
        if ScrollPositionProtoGate.on {
            // pending 锚一份：形态未定不
            // 重试环，syncWide/onAppear
            // 单次消费（consume 内清零）。
            ui.protoPendingAnchors = anchors
            consumeProtoPending(src: "onAppear")
            return
        }
        attemptScrollRestore(anchors, left: 30)
    }

    /// pending 单次消费单点：形态未定
    /// （viewW=0）留 pending 等 syncWide，
    /// 不重试环；消费即清零，抢滚取消
    /// 不带入。src 记消费入口。
    func consumeProtoPending(src: String) {
        guard let anchors = ui.protoPendingAnchors
        else { return }
        // 关开关期间 pending 直接丢弃：
        // 再开不消费陈旧锚抢滚。
        if !ScrollPositionProtoGate.on {
            ui.protoPendingAnchors = nil
            DiagLog.shared.log(.info,
                "EDIT scroll-pos-proto pending-drop "
                + "reason=gate-off via=\(src) "
                + "src=editor-scroll")
            return
        }
        guard ui.viewW > 0 else {
            DiagLog.shared.log(.info,
                "EDIT scroll-pos-proto pending-wait "
                + "src=editor-scroll via=\(src)")
            return
        }
        ui.protoPendingAnchors = nil
        protoRestore(anchors, src: src)
    }

    /// 页眉量种子单点（旋转迁移/进入
    /// 恢复/落位微调后同口径）：恢复量
    /// = 终 offset − 静止位，先于首探
    /// 针落 offset 时基线捕获加回此量，
    /// 页眉紧凑由恢复位派生不归零；探
    /// 针已捕基线时其下拍自会算对，种
    /// 子只在捕获拍消费、形态锁防残种。
    func seedScrollHeader(surface: String,
                          sv: UIScrollView) {
        let minY = -sv.adjustedContentInset.top
        let restored = max(0,
            sv.contentOffset.y - minY)
        let sState = editor.scrollState
        sState.seedMode = ui.wide
            ? (editor.twoPaneIndependent
                ? 2 : 1) : 0
        switch surface {
        case "col0":
            sState.seedY[1] = restored
            sState.colY[0] = restored
        case "col1":
            sState.seedY[2] = restored
            sState.colY[1] = restored
        default:
            sState.seedY[0] = restored
        }
        sState.scrollY = sState.seedMode == 2
            ? max(sState.colY[0], sState.colY[1])
            : restored
    }

    func attemptScrollRestore(
        _ anchors: [ScrollRestoreStore.Anchor],
        left: Int,
        materialized: Set<String> = []) {
        if ScrollRestoreGate.off {
            DiagLog.shared.logOnce(
                "scroll-restore-off-restore",
                .info,
                "EDIT scroll-restore off "
                + "entry=restore src=editor-scroll")
            return
        }
        ScrollPositionProtoGate.noteEntry("restore")
        if ScrollPositionProtoGate.on {
            // 系统落位零重试环：形态未定
            // 转 pending 一份等 syncWide
            // 单次消费，余直落 protoRestore。
            if ui.viewW > 0 {
                protoRestore(anchors, src: "attempt")
            } else {
                ui.protoPendingAnchors = anchors
            }
            return
        }
        guard left > 0 else {
            DiagLog.shared.log(.info,
                "EDIT scroll-restore giveup "
                + "block=\(anchors.first?.blockId ?? "none") "
                + "src=editor-scroll")
            return
        }
        func retry(
            _ subset: [ScrollRestoreStore.Anchor]? = nil,
            _ mat: Set<String>? = nil) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.05) {
                attemptScrollRestore(
                    subset ?? anchors,
                    left: left - 1,
                    materialized: mat ?? materialized)
            }
        }
        guard ui.viewW > 0 else { retry(); return }
        let boundary = min(
            editor.columnBoundaryIndex,
            editor.blocks.count)
        // 锚块已删的锚丢弃，不挡其余面恢复。
        let live = anchors.filter { a in
            editor.blocks.contains { $0.id == a.blockId }
        }
        guard !live.isEmpty else { return }
        var plan: [(surface: String,
                    anchor: ScrollRestoreStore.Anchor,
                    sv: UIScrollView,
                    row: (id: String, top: Double,
                          h: Double))] = []
        // 逐面独立恢复（线E F4）：未就绪面进
        // pending 有界重试子集，就绪面先落，
        // 一面缺失不拖整表。
        var pending: [ScrollRestoreStore.Anchor]
            = []
        var matNext = materialized
        for anchor in live {
            guard let idx = editor.blocks.firstIndex(
                    where: { $0.id == anchor.blockId })
            else { continue }
            let surface = ScrollRestoreStore
                .restoreSurface(
                    anchorSurface: anchor.surface,
                    wide: ui.wide,
                    independent:
                        editor.twoPaneIndependent,
                    boundary: boundary,
                    blockIndex: idx)
            // 同面多锚（跨形态汇入）认首锚。
            if plan.contains(where: {
                $0.surface == surface }) { continue }
            guard let sv = ui.scrollViewByKey[surface]?.sv,
                  sv.window != nil
            else { pending.append(anchor); continue }
            let table = scrollContentTable(
                surface: surface)
            guard let row = table.first(where: {
                      $0.id == anchor.blockId }),
                  row.h > 0
            else { pending.append(anchor); continue }
            // 287 W13 二段落位：锚行未物化（Lazy
            // 窗口外）先 scrollTo 物化、实测帧到
            // 后再认派生表落位；重试将尽（left≤8）
            // 回落派生估高落位不无界等。flow 全行
            // 常驻恒已测、不入本支。
            let anchorBlock = editor.blocks[idx]
            let matKey = surface + "|"
                + anchor.blockId
            if !anchorBlock.rowMeasured,
               left > 8,
               let scrollTo = ui
                   .scrollToUnitByKey[surface],
               let unitKey = scrollUnitKey(
                   surface: surface,
                   blockId: anchor.blockId) {
                if !materialized.contains(matKey) {
                    scrollTo(unitKey)
                    DiagLog.shared.log(.info,
                        "EDIT scroll-restore "
                        + "materialize surface="
                        + "\(surface) block="
                        + "\(anchor.blockId) "
                        + "src=editor-scroll")
                    matNext.insert(matKey)
                }
                pending.append(anchor)
                continue
            }
            plan.append((surface, anchor, sv, row))
        }
        for item in plan {
            let target = ScrollRestoreStore
                .targetOffset(
                    anchor: item.anchor,
                    curTop: item.row.top,
                    curH: item.row.h,
                    topPad: Double(
                        editorRestingTopPad))
            let sv = item.sv
            let minY = -sv.adjustedContentInset.top
            let maxY = max(minY,
                sv.contentSize.height
                    + sv.adjustedContentInset.bottom
                    - sv.bounds.height)
            sv.contentOffset = CGPoint(
                x: sv.contentOffset.x,
                y: min(max(CGFloat(target), minY),
                       maxY))
            seedScrollHeader(surface: item.surface,
                             sv: sv)
            DiagLog.shared.log(.info,
                "EDIT scroll-restore apply "
                + "surface=\(item.surface) "
                + "block=\(item.anchor.blockId) "
                + "frac=\(Int(item.anchor.frac * 100)) "
                + "target=\(Int(target)) "
                + "offset=\(Int(sv.contentOffset.y)) "
                + "curTop=\(Int(item.row.top)) "
                + "src=editor-scroll")
        }
        if !pending.isEmpty, left > 1 {
            retry(pending, matNext)
        } else if !pending.isEmpty {
            DiagLog.shared.log(.info,
                "EDIT scroll-restore giveup "
                + "block=\(pending.first?.blockId ?? "none") "
                + "why=geom-missing "
                + "src=editor-scroll")
        }
    }
}

extension EditorView {
    /// 系统落位单点（§12 正式接入）：锚块→
    /// scrollUnitKey→逐面 id 盒写 id，
    /// anchor .top 认系统落位；frac+顶
    /// 距落位后一拍微调（protoTrim）。
    /// 恢复写 id 前手势在途整段放弃记
    /// restore-cancel、pending 不带入。
    /// 跨形态映射认 restoreSurface 不
    /// 动；同面多锚认首锚；锚块已删丢弃。
    func protoRestore(
        _ anchors: [ScrollRestoreStore.Anchor],
        src: String) {
        let boundary = min(
            editor.columnBoundaryIndex,
            editor.blocks.count)
        var plan: [(surface: String,
                    anchor: ScrollRestoreStore.Anchor,
                    unitKey: String)] = []
        for anchor in anchors {
            guard let idx = editor.blocks
                    .firstIndex(where: {
                        $0.id == anchor.blockId })
            else { continue }
            let surface = ScrollRestoreStore
                .restoreSurface(
                    anchorSurface: anchor.surface,
                    wide: ui.wide,
                    independent:
                        editor.twoPaneIndependent,
                    boundary: boundary,
                    blockIndex: idx)
            if plan.contains(where: {
                $0.surface == surface }) { continue }
            guard let unitKey = scrollUnitKey(
                    surface: surface,
                    blockId: anchor.blockId)
            else {
                DiagLog.shared.log(.info,
                    "EDIT scroll-pos-proto giveup "
                    + "surface=\(surface) "
                    + "block=\(anchor.blockId) "
                    + "why=no-unit src=editor-scroll")
                continue
            }
            plan.append((surface, anchor, unitKey))
        }
        // 写 id 前手势在途整段放弃（抢滚
        // 缺陷不带入）：任一面拖拽/追踪
        // 在途即全段取消、零 id 写。
        for item in plan {
            let sv = ui.scrollViewByKey[
                item.surface]?.sv
            if sv?.isDragging == true
                || sv?.isTracking == true {
                DiagLog.shared.log(.info,
                    "EDIT scroll-pos-proto "
                    + "restore-cancel "
                    + "surface=\(item.surface) "
                    + "reason=user-scroll via=\(src) "
                    + "src=editor-scroll")
                return
            }
        }
        for item in plan {
            ui.protoTrimGen += 1
            let gen = ui.protoTrimGen
            ui.protoTrimByKey[item.surface] =
                EditorUI.ProtoTrimArm(
                    gen: gen,
                    unitKey: item.unitKey,
                    anchor: item.anchor,
                    armedAt:
                        CFAbsoluteTimeGetCurrent(),
                    beatsLeft: 2)
            ui.scrollPosBox(item.surface).id =
                item.unitKey
            DiagLog.shared.log(.info,
                "EDIT scroll-pos-proto write-id "
                + "surface=\(item.surface) "
                + "block=\(item.anchor.blockId) "
                + "unit=\(item.unitKey) "
                + "frac=\(Int(item.anchor.frac * 100)) "
                + "gen=\(gen) via=\(src) "
                + "src=editor-scroll")
            DispatchQueue.main.async { [self] in
                protoTrim(surface: item.surface, gen: gen)
            }
        }
    }

    /// 落位后一拍微调：delta 认
    /// frac*curH−restingTopPad（id 落位
    /// 终 offset=curTop 时与 target−
    /// current 恒等；实写认 target−
    /// current 吸收系统锚定内距差，终
    /// offset 对 targetOffset 公式误差
    /// ≤2pt 逐格决策行），不用
    /// UnitPoint 分数锚。clamp 认现行
    /// minY/maxY 式；页眉种子认微调后
    /// 终 offset。武装核世代+期望
    /// unitKey，至多等 2 拍；微调拍前
    /// userScrollAt 晚于武装或手势在途
    /// →取消记 trim-cancel reason=
    /// user-scroll、零 offset 写。
    func protoTrim(surface: String, gen: Int) {
        guard let arm = ui.protoTrimByKey[surface],
              arm.gen == gen else { return }
        let sv = ui.scrollViewByKey[surface]?.sv
        let gateOff = !ScrollPositionProtoGate.on
        let userScrolled =
            (ui.userScrollAtByKey[surface] ?? 0)
                > arm.armedAt
            || sv?.isDragging == true
            || sv?.isTracking == true
        if gateOff || userScrolled {
            ui.protoTrimByKey[surface] = nil
            ui.scrollPosBox(surface).id = nil
            DiagLog.shared.log(.info,
                "EDIT scroll-pos-proto trim-cancel "
                + "surface=\(surface) "
                + "reason=\(gateOff ? "gate-off" : "user-scroll") "
                + "gen=\(gen) src=editor-scroll")
            return
        }
        let box = ui.scrollPosBox(surface)
        let table = scrollContentTable(
            surface: surface)
        let row = table.first(where: {
            $0.id == arm.anchor.blockId })
        guard let sv, sv.window != nil,
              let row, row.h > 0,
              box.id == arm.unitKey
                || box.lastWritebackId
                    == arm.unitKey
        else {
            if arm.beatsLeft > 0 {
                var next = arm
                next.beatsLeft -= 1
                ui.protoTrimByKey[surface] = next
                DispatchQueue.main.async { [self] in
                    protoTrim(surface: surface, gen: gen)
                }
            } else {
                ui.protoTrimByKey[surface] = nil
                box.id = nil
                DiagLog.shared.log(.info,
                    "EDIT scroll-pos-proto "
                    + "trim-cancel surface=\(surface) "
                    + "reason=geom-missing gen=\(gen) "
                    + "src=editor-scroll")
            }
            return
        }
        ui.protoTrimByKey[surface] = nil
        let target = ScrollRestoreStore
            .targetOffset(
                anchor: arm.anchor,
                curTop: row.top, curH: row.h,
                topPad: Double(editorRestingTopPad))
        let specDelta = arm.anchor.frac * row.h
            - Double(editorRestingTopPad)
        let delta = target
            - Double(sv.contentOffset.y)
        let minY = -sv.adjustedContentInset.top
        let maxY = max(minY,
            sv.contentSize.height
                + sv.adjustedContentInset.bottom
                - sv.bounds.height)
        let clamped = min(
            max(CGFloat(target), minY), maxY)
        sv.contentOffset = CGPoint(
            x: sv.contentOffset.x, y: clamped)
        seedScrollHeader(surface: surface, sv: sv)
        // 一次性落位：微调后清 id，系统
        // 不再锚定顶行拉回 find/reveal
        // 外部滚动（互扰格）。
        box.id = nil
        let isLast = editor.blocks.last?.id
            == arm.anchor.blockId
        let cross = arm.anchor.surface != surface
        let dual = surface == "col0"
            || surface == "col1"
        let cell = arm.anchor.frac > 1
            ? (isLast ? "tail-card" : "gap")
            : (cross ? "cross-form"
               : (dual ? "dual" : "standard"))
        let err = Double(sv.contentOffset.y)
            - target
        DiagLog.shared.log(.info,
            "EDIT scroll-pos-proto apply "
            + "cell=\(cell) surface=\(surface) "
            + "block=\(arm.anchor.blockId) "
            + "frac=\(Int(arm.anchor.frac * 100)) "
            + "target=\(Int(target)) "
            + "offset=\(Int(sv.contentOffset.y)) "
            + "err=\(Int(err.rounded())) "
            + "delta=\(Int(delta.rounded())) "
            + "specDelta=\(Int(specDelta.rounded())) "
            + "clamp=\(clamped != CGFloat(target) ? 1 : 0) "
            + "cross=\(cross ? 1 : 0) "
            + "dual=\(dual ? 1 : 0) gen=\(gen) "
            + "src=editor-scroll")
    }

    /// 系统 binding 写回记账单点：写回
    /// 只记账、永不回写 id、永不微调。
    /// id 只由恢复落位武装、微调/外部
    /// 滚动解除：写回回写 id 会使顶行
    /// 锚定常驻，组字折行改内容高时
    /// 系统逐折把锚行拉回顶写 offset
    /// （2026-12-30 真机超长组字跳顶，
    /// offsetjump 逐折 +115），与揭示
    /// 双写者竞争。哨兵写回映射前块
    /// frac>1 语义不当锚块。程序化落
    /// 位确认（写回=武装期望 unitKey）
    /// 同记账。
    func protoNoteWriteback(surface: String,
                            id: String?) {
        let box = ui.scrollPosBox(surface)
        box.lastWritebackId = id
        guard let id else { return }
        let armed = ui.protoTrimByKey[surface]
        if let armed, armed.unitKey == id {
            DiagLog.shared.logOnce(
                "scroll-pos-proto-landed-\(surface)"
                    + "-\(armed.gen)",
                .info,
                "EDIT scroll-pos-proto landed "
                + "surface=\(surface) unit=\(id) "
                + "gen=\(armed.gen) "
                + "src=editor-scroll")
            return
        }
        if let kind = ScrollPositionProtoGate
            .sentinelKind(id) {
            DiagLog.shared.logOnce(
                "scroll-pos-proto-writeback-"
                    + "\(surface)-\(id)",
                .info,
                "EDIT scroll-pos-proto writeback "
                + "surface=\(surface) id=\(id) "
                + "sentinel=\(kind) fracGt1=1 "
                + "anchorBlock=prev "
                + "src=editor-scroll")
        }
    }

    /// 外部滚动互扰解除单点（find 跳转/
    /// revealCaret 前调用）：清顶行锚 id
    /// +取消在飞微调，外部落位不被拉回，
    /// 决策行留痕。开关关零触达。
    func protoExternalScroll(surface: String,
                             reason: String) {
        guard ScrollPositionProtoGate.on else { return }
        let box = ui.scrollPosBox(surface)
        let hadArm = ui.protoTrimByKey[surface] != nil
        ui.protoTrimByKey[surface] = nil
        if box.id != nil || hadArm {
            box.id = nil
            DiagLog.shared.log(.info,
                "EDIT scroll-pos-proto disarm "
                + "surface=\(surface) "
                + "reason=\(reason) "
                + "trimArmed=\(hadArm ? 1 : 0) "
                + "src=editor-scroll")
        }
    }

    /// 开关翻转全清单点（正式接入回退
    /// 语义）：pending/微调武装/逐面陈
    /// 旧 id 一并清零，关期间手滚后重开
    /// 不被旧锚拉回、陈旧 pending 不抢
    /// 滚；世代递增使在飞微调拍失效。
    func protoDisarmAll(reason: String) {
        let had = ui.protoPendingAnchors != nil
            || !ui.protoTrimByKey.isEmpty
            || ui.scrollPosBoxes.values
                .contains { $0.id != nil }
        ui.protoPendingAnchors = nil
        ui.protoTrimByKey = [:]
        ui.protoTrimGen += 1
        for box in ui.scrollPosBoxes.values {
            box.id = nil
            box.lastWritebackId = nil
        }
        if had {
            DiagLog.shared.log(.info,
                "EDIT scroll-pos-proto disarm-all "
                + "reason=\(reason) "
                + "src=editor-scroll")
        }
    }
}

extension EditorModel {
    /// 面板锚写者单点（线H F11）：窗口系矩形
    /// 入、宿主相对坐标存——斜杠 caret/原子
    /// 面/浏览入口三写者同经本点，旋转/切栏/
    /// 滚动时浮层按活宿主帧同拍重投影，不再
    /// 存窗口旧锚靠 0.05s 延迟刷新补一帧。
    /// 无宿主（景直驱）存窗口系回落并标明。
    func notePanelAnchor(blockId: String,
                         windowRect: CGRect,
                         tv: EditorTextView?) {
        slashAnchorBlockId = blockId
        if let tv {
            let origin = tv.convert(
                tv.bounds.origin, to: nil)
            slashAnchorRelX = windowRect.minX - origin.x
            slashAnchorRelTopY =
                windowRect.minY - origin.y
            slashAnchorRelBottomY =
                windowRect.maxY - origin.y
            slashSession.anchorRelative = true
        } else {
            slashAnchorRelX = windowRect.minX
            slashAnchorRelTopY = windowRect.minY
            slashAnchorRelBottomY = windowRect.maxY
            slashSession.anchorRelative = false
        }
    }
    /// 面板锚横向跟随单点（浏览模式光标横
    /// 移）：只更新相对 X，纵向账不动。
    func notePanelAnchorX(blockId: String,
                          windowX: CGFloat,
                          tv: EditorTextView?) {
        slashAnchorBlockId = blockId
        if let tv {
            slashAnchorRelX = windowX
                - tv.convert(tv.bounds.origin,
                             to: nil).x
            slashSession.anchorRelative = true
        } else {
            slashAnchorRelX = windowX
            slashSession.anchorRelative = false
        }
    }
    /// 面板锚重投影单点：相对坐标按活宿主
    /// 当前窗帧换回窗口系（浮层 .position
    /// 同系）；宿主已拆回 nil 由浮层退块帧。
    func panelAnchorWindowRect() -> CGRect? {
        guard let bid = slashAnchorBlockId
        else { return nil }
        let h = max(0, slashAnchorRelBottomY
                    - slashAnchorRelTopY)
        if slashSession.anchorRelative {
            guard let tv = tvForBlock(bid)
            else { return nil }
            let origin = tv.convert(
                tv.bounds.origin, to: nil)
            return CGRect(
                x: origin.x + slashAnchorRelX,
                y: origin.y + slashAnchorRelTopY,
                width: 0, height: h)
        }
        return CGRect(x: slashAnchorRelX,
                      y: slashAnchorRelTopY,
                      width: 0, height: h)
    }
    /// 旋转/尺寸变后面板锚刷新：相对坐标同
    /// 拍重投影、零延迟——只 bump 几何代次
    /// 迫浮层按新宿主帧重算放置并记决策行。
    func refreshPanelAnchorAfterResize() {
        guard panelSessionActive,
              slashAnchorBlockId != nil
                || panelAnchorBlockId != nil
        else { return }
        geometryEpoch += 1
        let rect = panelAnchorWindowRect()
        DiagLog.shared.log(.info,
            "EDIT panel anchor refresh "
            + "x=\(Int(rect?.minX ?? -1)) "
            + "y=\(Int(rect?.minY ?? -1)) "
            + "rel=\(slashSession.anchorRelative ? 1 : 0) "
            + "src=panel")
    }
}

// 每笔记滚动位置恢复（用户 2026-12-25 裁定）：
// 锚点 = 块 ID + 块内偏移比例 + 块顶视口 Y，
// 不存裸 offset——内容增删改块序、字号变化改
// 块高时锚点仍指同一块同一相对位置。离开时
// 写、进入首布局后恢复；新建/初始落焦（搜索
// 跳转同走初始落焦意图）不恢复走原路径；恢复
// 优先于光标 reveal（恢复拍不触发 followCaret，
// 且清跟随目标防守卫抢回）。
import Foundation
import SwiftUI
import UIKit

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
    /// 锚面→当前面映射纯判据：同形态直认；
    /// 跨形态按锚块所在栏落面（单列锚进双栏
    /// 认栏、双栏锚回单列认 single）。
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
        // 上限防膨胀：超 500 篇清最旧不可判序，
        // 整表保留最近写入不可得——直接截断字典
        // 任意序（锚点丢失只回落顶部、无数据损）。
        if dict.count > 500 {
            dict = Dictionary(
                uniqueKeysWithValues:
                    Array(dict.prefix(500)))
        }
        UserDefaults.standard.set(dict, forKey: key)
    }
    /// 纯判据（行为锁负对照面）：块表与顶线
    /// 恒内容坐标（263 单源，topY=块顶内容
    /// Y）；选锚块与比例，内容增删后同块仍
    /// 命中、字号变高比例不变。块表不平铺
    /// 内容线（块间 6pt 热区、文末 focusHot-
    /// Zone/底距尾区均不在块高内）：顶线落
    /// 间隙/尾区时锚其上方最近块、frac>1 同
    /// 式编码越界量，恢复一式原样复现顶线；
    /// 旧口径间隙回 nil 误判 header 且删旧锚、
    /// 尾区钳 frac=1 丢尾区偏移（2026-12-26
    /// 真机纯块长笔记文末 save why=header、
    /// apply 偏低 261–317pt 实证）。顶线在
    /// 首块之上（页眉区）才回 nil=合法不存。
    static func pick(
        blocks: [(id: String, top: Double, h: Double)],
        topLine: Double) -> Anchor? {
        let live = blocks.filter { $0.h > 0 }
        guard let first = live.first,
              topLine >= first.top else { return nil }
        // 块内命中优先（flow 两栏表拼接、顶
        // 非单调，含顶线块即锚块）。
        for b in live {
            if b.top <= topLine
                && topLine < b.top + b.h {
                return Anchor(
                    blockId: b.id,
                    frac: (topLine - b.top) / b.h,
                    topY: b.top)
            }
        }
        // 间隙/尾区：锚顶不高于顶线的最近块，
        // frac>1 编码越界量（不钳 1）。
        guard let prev = live
            .filter({ $0.top <= topLine })
            .max(by: { $0.top < $1.top })
        else { return nil }
        return Anchor(
            blockId: prev.id,
            frac: (topLine - prev.top) / prev.h,
            topY: prev.top)
    }
    /// 恢复目标 offset 纯判据一式（263）：锚块
    /// 当前内容顶 + 比例内偏移 − 视口顶线内距
    /// = 目标 contentOffset.y，删 delta 双义。
    static func targetOffset(anchor: Anchor,
                             curTop: Double,
                             curH: Double,
                             topPad: Double) -> Double {
        curTop + anchor.frac * curH - topPad
    }
}

extension EditorView {
    /// 面→块切片：col0/col1 认分界切片，
    /// single/flow 认全文（flow 两栏同页，
    /// 表按两栏切片各自组游程合并）。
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

    /// 块顶内容坐标表（263 单源）：frameMinY
    /// 两写者两系——游程成员 RunLayout 写内容
    /// 坐标（convert to sv），单块/宿主行写
    /// editorScroll 视口坐标；本表统一换算内容
    /// 坐标（视口系 +contentOffset），capture/
    /// restore 同表同系。262 前混系直比 pick
    /// 恒 nil、save 全 block=none 实证。
    func scrollContentTable(
        offsetY: CGFloat, surface: String
    ) -> [(id: String, top: Double, h: Double)] {
        var runIds = Set<String>()
        var sliceBlocks: [BlockState] = []
        for slice in scrollSlices(surface: surface) {
            sliceBlocks += slice
            for unit in RunFormation.units(
                for: slice, editor: editor) {
                if case .run(let members) = unit {
                    runIds.formUnion(members.map(\.id))
                }
            }
        }
        return sliceBlocks.map { b in
            let top = runIds.contains(b.id)
                ? Double(b.frameMinY)
                : Double(b.frameMinY + offsetY)
            return (id: b.id, top: top,
                    h: Double(b.height))
        }
    }

    /// 离开时写锚（onDisappear 单点）：逐面
    /// 内容线 = contentOffset.y + editorTopPad，
    /// pick 认内容坐标表；双栏 flow 一锚、
    /// independent 两栏各一锚（266 补齐，旧
    /// guard wide 整段跳过致双栏重进重置）。
    /// pick nil 分两类：页眉区合法不存（该面
    /// 无锚回顶部即原位）vs 几何缺失（sv 不
    /// 在/块高全零，整表不写、不删旧锚）。
    /// 返回锚集供旋转会话内迁移同拍 restore；
    /// 几何缺失回空（不迁移、不删旧锚）。
    @discardableResult
    func captureScrollAnchor()
        -> [ScrollRestoreStore.Anchor] {
        let topPad = Double(duoChrome.editorTopPad)
        let surfaces = ScrollRestoreStore.surfaces(
            wide: ui.wide,
            independent: editor.twoPaneIndependent)
        var anchors: [ScrollRestoreStore.Anchor] = []
        for surface in surfaces {
            guard let sv = ui.scrollViewByKey[surface]?.sv
            else {
                DiagLog.shared.log(.info,
                    "EDIT scroll-restore save "
                    + "note=\(editor.item.id) "
                    + "surface=\(surface) "
                    + "block=none why=geom-missing "
                    + "src=editor-scroll")
                return []
            }
            let offsetY = sv.contentOffset.y
            let table = scrollContentTable(
                offsetY: offsetY, surface: surface)
            guard table.contains(where: { $0.h > 0 })
            else {
                DiagLog.shared.log(.info,
                    "EDIT scroll-restore save "
                    + "note=\(editor.item.id) "
                    + "surface=\(surface) "
                    + "block=none why=geom-missing "
                    + "offset=\(Int(offsetY)) "
                    + "src=editor-scroll")
                return []
            }
            let topLine = Double(offsetY) + topPad
            var anchor = ScrollRestoreStore.pick(
                blocks: table, topLine: topLine)
            anchor?.surface = surface
            if let anchor { anchors.append(anchor) }
            DiagLog.shared.log(.info,
                "EDIT scroll-restore save "
                + "note=\(editor.item.id) "
                + "surface=\(surface) "
                + "block=\(anchor?.blockId ?? "none") "
                + "frac=\(anchor.map { Int($0.frac * 100) } ?? -1) "
                + "why=\(anchor == nil ? "header" : "ok") "
                + "offset=\(Int(offsetY)) "
                + "topLine=\(Int(topLine)) "
                + "anchorTop=\(Int(anchor?.topY ?? -1)) "
                + "firstTop=\(Int(table.first?.top ?? -1)) "
                + "lastTop=\(Int(table.last?.top ?? -1)) "
                + "src=editor-scroll")
        }
        ScrollRestoreStore.save(
            noteId: editor.item.id, anchors: anchors)
        return anchors
    }

    /// 进入恢复：首布局后有界重试（块帧/滚动面
    /// 注册就绪即恢复，渲染落定前完成）；新建/
    /// 初始落焦不恢复。恢复写 offset 后清跟随
    /// 目标，防 offset 守卫按旧目标抢回、光标
    /// reveal 不在本拍触发（恢复优先）。形态
    /// 未同步（viewW=0）不抢先认单列面，重试
    /// 拍逐拍重解当前面（跨形态锚认映射）。
    func restoreScrollAnchorIfNeeded() {
        guard !editor.wantsInitialFocus,
              editor.emptyNewNote == nil
        else { return }
        let anchors = ScrollRestoreStore.loadAll(
            noteId: editor.item.id)
        guard !anchors.isEmpty else { return }
        attemptScrollRestore(anchors, left: 30)
    }

    func attemptScrollRestore(
        _ anchors: [ScrollRestoreStore.Anchor],
        left: Int) {
        guard left > 0 else {
            DiagLog.shared.log(.info,
                "EDIT scroll-restore giveup "
                + "block=\(anchors.first?.blockId ?? "none") "
                + "src=editor-scroll")
            return
        }
        func retry() {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.05) {
                attemptScrollRestore(
                    anchors, left: left - 1)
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
            else { retry(); return }
            let table = scrollContentTable(
                offsetY: sv.contentOffset.y,
                surface: surface)
            guard let row = table.first(where: {
                      $0.id == anchor.blockId }),
                  row.h > 0,
                  row.top != 0
                      || table.first?.id
                          == anchor.blockId
            else { retry(); return }
            plan.append((surface, anchor, sv, row))
        }
        for item in plan {
            let target = ScrollRestoreStore
                .targetOffset(
                    anchor: item.anchor,
                    curTop: item.row.top,
                    curH: item.row.h,
                    topPad: Double(
                        duoChrome.editorTopPad))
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
            // 页眉量种子（旋转迁移/进入恢复同
            // 口径）：恢复量 = offset − 静止位，
            // 先于首探针落 offset 时基线捕获加
            // 回此量，页眉紧凑由恢复位派生不归
            // 零；探针已捕基线时其下拍自会算对，
            // 种子只在捕获拍消费、形态锁防残种。
            let restored = max(0,
                sv.contentOffset.y - minY)
            let sState = editor.scrollState
            sState.seedMode = ui.wide
                ? (editor.twoPaneIndependent
                    ? 2 : 1) : 0
            switch item.surface {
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
        ui.followTargetOffsetByKey.removeAll()
    }
}

extension EditorModel {
    /// 旋转/尺寸变后面板锚重算（2026-12-28
    /// 页眉等价根治）：锚为窗口系旧值，布局
    /// 落定后按活光标窗帧重写，斜杠锚不陈
    /// 旧；无活视图退锚块窗帧（winMinX/Y 由
    /// 行几何同拍更新）。geometryEpoch  bump
    /// 迫浮层按新锚重算放置。
    func refreshPanelAnchorAfterResize() {
        guard let bid = slashAnchorBlockId
            ?? atomEdit?.blockId
            ?? linkFormBlockId else { return }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.05) { [weak self] in
            guard let self else { return }
            if let tv = tvForBlock(bid),
               let end = tv.position(
                   from: tv.beginningOfDocument,
                   offset: tv.selectedRange.location
                       + tv.selectedRange.length) {
                let rect = tv.convert(
                    tv.caretRect(for: end), to: nil)
                slashAnchorX = rect.minX
                slashAnchorTopY = rect.minY
                slashAnchorBottomY = rect.maxY
            } else if let blk = blocks.first(
                where: { $0.id == bid }) {
                slashAnchorX = blk.winMinX
                slashAnchorTopY = blk.winMinY
                slashAnchorBottomY =
                    blk.winMinY + blk.height
            } else { return }
            slashAnchorBlockId = bid
            geometryEpoch += 1
            DiagLog.shared.log(.trace,
                "EDIT panel anchor refresh "
                + "x=\(Int(slashAnchorX)) "
                + "y=\(Int(slashAnchorTopY)) "
                + "src=panel")
        }
    }

}

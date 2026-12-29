// 每笔记滚动位置恢复（用户 2026-12-25 裁定）：
// 锚点 = 块 ID + 块内偏移比例 + 块顶视口 Y，
// 不存裸 offset——内容增删改块序、字号变化改
// 块高时锚点仍指同一块同一相对位置。离开时
// 写、进入首布局后恢复；新建/初始落焦（搜索
// 跳转同走初始落焦意图）不恢复走原路径；恢复
// 优先于光标 reveal（恢复拍不触发 revealCaret，
// 且清跟随目标防守卫抢回）。
import Foundation
import SwiftUI
import UIKit

/// 恢复整关判别臂（294 用户裁定同包量
/// 帧）：moment.scrollRestoreOff 默认关、
/// 零生产行为；开则 capture/restore 两
/// 入口零触达，共享测量群（rowMeasured/
/// derivedTable/行高 snap）明留不动，
/// 判别位置记忆引入面与滚动卡顿因果。
/// 桥 toggle 白名单同批入册置键。
enum ScrollRestoreGate {
    static let offKey = "moment.scrollRestoreOff"
    static var off: Bool {
        UserDefaults.standard.bool(forKey: offKey)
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

    /// 块顶内容坐标表（线E F4 单系 + 287 W13
    /// Lazy 派生账）：已测行认实测 frameMinY
    /// 锚定，未测行（窗口外未物化）以估高累
    /// 进派生（RowEstimate.derivedTable 单
    /// 点）；capture/restore 同表。起点提示 =
    /// 静息顶距 + 探针 7pt（行顶坐标旧账）。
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

    /// 锚块所在行单元键（scrollTo 物化锚）：
    /// 游程成员锚认单元首成员键。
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

    /// 离开时写锚（onDisappear 单点）：逐面
    /// 内容线 = contentOffset.y + editorTopPad，
    /// pick 认内容坐标表；双栏 flow 一锚、
    /// independent 两栏各一锚（266 补齐，旧
    /// guard wide 整段跳过致双栏重进重置）。
    /// pick nil 分两类：页眉区合法不存（该面
    /// 无锚回顶部即原位）vs 几何缺失（sv 不
    /// 在/块高全零）。逐面独立 capture（线E
    /// F4）：一面缺失只跳该面、余面照写，全
    /// 面缺失才不写不删旧锚。顶线恒静息顶距
    /// 口径（editorRestingTopPad），输入带回
    /// 收值不入锚。返回锚集供旋转迁移。
    @discardableResult
    func captureScrollAnchor()
        -> [ScrollRestoreStore.Anchor] {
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
        attemptScrollRestore(anchors, left: 30)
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

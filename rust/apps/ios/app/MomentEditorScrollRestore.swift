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
        var blockId: String
        var frac: Double      // 块内偏移比例 0...1
        var topY: Double      // 保存时块顶视口 Y
    }
    static func load(noteId: String) -> Anchor? {
        let dict = UserDefaults.standard
            .dictionary(forKey: key) as? [String: String]
        guard let raw = dict?[noteId] else { return nil }
        let p = raw.split(separator: "|")
        guard p.count == 3, let f = Double(p[1]),
              let y = Double(p[2]) else { return nil }
        return Anchor(blockId: String(p[0]),
                      frac: min(max(f, 0), 1), topY: y)
    }
    static func save(noteId: String, anchor: Anchor?) {
        var dict = UserDefaults.standard
            .dictionary(forKey: key) as? [String: String]
            ?? [:]
        if let anchor {
            dict[noteId] = "\(anchor.blockId)"
                + "|\(anchor.frac)|\(anchor.topY)"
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
    /// 命中、字号变高比例不变。顶线在首块
    /// 之上（页眉区）回 nil=合法不存；顶线
    /// 在末块之下锚末块 frac=1。
    static func pick(
        blocks: [(id: String, top: Double, h: Double)],
        topLine: Double) -> Anchor? {
        let live = blocks.filter { $0.h > 0 }
        for b in live {
            if b.top <= topLine
                && topLine < b.top + b.h {
                return Anchor(
                    blockId: b.id,
                    frac: (topLine - b.top) / b.h,
                    topY: b.top)
            }
        }
        if let last = live.last,
           topLine >= last.top + last.h {
            return Anchor(blockId: last.id,
                          frac: 1, topY: last.top)
        }
        return nil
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
    /// 块顶内容坐标表（263 单源）：frameMinY
    /// 两写者两系——游程成员 RunLayout 写内容
    /// 坐标（convert to sv），单块/宿主行写
    /// editorScroll 视口坐标；本表统一换算内容
    /// 坐标（视口系 +contentOffset），capture/
    /// restore 同表同系。262 前混系直比 pick
    /// 恒 nil、save 全 block=none 实证。
    func scrollContentTable(
        offsetY: CGFloat
    ) -> [(id: String, top: Double, h: Double)] {
        var runIds = Set<String>()
        for unit in RunFormation.units(
            for: editor.blocks, editor: editor) {
            if case .run(let members) = unit {
                runIds.formUnion(members.map(\.id))
            }
        }
        return editor.blocks.map { b in
            let top = runIds.contains(b.id)
                ? Double(b.frameMinY)
                : Double(b.frameMinY + offsetY)
            return (id: b.id, top: top,
                    h: Double(b.height))
        }
    }

    /// 离开时写锚（onDisappear 单点）：内容线
    /// = contentOffset.y + editorTopPad，pick
    /// 认内容坐标表；双栏暂不存（登记未覆盖
    /// 面）。pick nil 分两类：页眉区合法不存
    /// （删锚回顶部即原位）vs 几何缺失（sv
    /// 不在/块高全零，不删旧锚）。
    func captureScrollAnchor() {
        guard !ui.wide else { return }
        let topPad = Double(duoChrome.editorTopPad)
        guard let sv = ui.scrollViewByKey["single"]?.sv
        else {
            DiagLog.shared.log(.info,
                "EDIT scroll-restore save "
                + "note=\(editor.item.id) "
                + "block=none why=geom-missing "
                + "src=editor-scroll")
            return
        }
        let offsetY = sv.contentOffset.y
        let table = scrollContentTable(offsetY: offsetY)
        guard table.contains(where: { $0.h > 0 }) else {
            DiagLog.shared.log(.info,
                "EDIT scroll-restore save "
                + "note=\(editor.item.id) "
                + "block=none why=geom-missing "
                + "offset=\(Int(offsetY)) "
                + "src=editor-scroll")
            return
        }
        let topLine = Double(offsetY) + topPad
        let anchor = ScrollRestoreStore.pick(
            blocks: table, topLine: topLine)
        ScrollRestoreStore.save(
            noteId: editor.item.id, anchor: anchor)
        DiagLog.shared.log(.info,
            "EDIT scroll-restore save "
            + "note=\(editor.item.id) "
            + "block=\(anchor?.blockId ?? "none") "
            + "frac=\(anchor.map { Int($0.frac * 100) } ?? -1) "
            + "why=\(anchor == nil ? "header" : "ok") "
            + "offset=\(Int(offsetY)) "
            + "topLine=\(Int(topLine)) "
            + "firstTop=\(Int(table.first?.top ?? -1)) "
            + "lastTop=\(Int(table.last?.top ?? -1)) "
            + "src=editor-scroll")
    }

    /// 进入恢复：首布局后有界重试（块帧/滚动面
    /// 注册就绪即恢复，渲染落定前完成）；新建/
    /// 初始落焦不恢复。恢复写 offset 后清跟随
    /// 目标，防 offset 守卫按旧目标抢回、光标
    /// reveal 不在本拍触发（恢复优先）。
    func restoreScrollAnchorIfNeeded() {
        guard !editor.wantsInitialFocus,
              editor.emptyNewNote == nil,
              !ui.wide,
              let anchor = ScrollRestoreStore.load(
                  noteId: editor.item.id)
        else { return }
        attemptScrollRestore(anchor, left: 30)
    }

    private func attemptScrollRestore(
        _ anchor: ScrollRestoreStore.Anchor,
        left: Int) {
        guard left > 0 else {
            DiagLog.shared.log(.info,
                "EDIT scroll-restore giveup "
                + "block=\(anchor.blockId) "
                + "src=editor-scroll")
            return
        }
        guard let block = editor.blocks.first(
                where: { $0.id == anchor.blockId }),
              let sv = ui.scrollViewByKey["single"]?.sv,
              sv.window != nil, block.height > 0,
              block.frameMinY != 0
                  || editor.blocks.first?.id
                      == anchor.blockId
        else {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.05) {
                attemptScrollRestore(
                    anchor, left: left - 1)
            }
            return
        }
        // 目标 offset 一式（263 内容坐标单源）：
        // 锚块当前内容顶（同 capture 表换算）+
        // 比例内偏移 − 顶线内距。
        let table = scrollContentTable(
            offsetY: sv.contentOffset.y)
        guard let row = table.first(
            where: { $0.id == anchor.blockId })
        else {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.05) {
                attemptScrollRestore(
                    anchor, left: left - 1)
            }
            return
        }
        let target = ScrollRestoreStore.targetOffset(
            anchor: anchor, curTop: row.top,
            curH: row.h,
            topPad: Double(duoChrome.editorTopPad))
        let minY = -sv.adjustedContentInset.top
        let maxY = max(minY,
            sv.contentSize.height
                + sv.adjustedContentInset.bottom
                - sv.bounds.height)
        sv.contentOffset = CGPoint(
            x: sv.contentOffset.x,
            y: min(max(CGFloat(target), minY), maxY))
        ui.followTargetOffsetByKey.removeAll()
        DiagLog.shared.log(.info,
            "EDIT scroll-restore apply "
            + "block=\(anchor.blockId) "
            + "target=\(Int(target)) "
            + "offset=\(Int(sv.contentOffset.y)) "
            + "curTop=\(Int(row.top)) "
            + "src=editor-scroll")
    }
}

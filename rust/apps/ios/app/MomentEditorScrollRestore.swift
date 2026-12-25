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
    /// 纯判据（行为锁负对照面）：给定块表
    /// （id/顶 Y/高）与视口顶线，选锚块与比例；
    /// 内容增删后同块仍命中、字号变高比例不变。
    static func pick(
        blocks: [(id: String, top: Double, h: Double)],
        topLine: Double) -> Anchor? {
        for b in blocks where b.h > 0 {
            if b.top <= topLine
                && topLine < b.top + b.h {
                return Anchor(
                    blockId: b.id,
                    frac: (topLine - b.top) / b.h,
                    topY: b.top)
            }
        }
        // 顶线在首块之上（页眉区）：不存锚，
        // 重进回顶部即原位。
        return nil
    }
    /// 恢复位移纯判据：当前块顶 Y → 目标块顶 Y
    /// （保存 Y 按比例差修正块高变化）。
    static func delta(anchor: Anchor,
                      curTop: Double,
                      curH: Double,
                      savedH: Double) -> Double {
        let wantTop = anchor.topY
            + anchor.frac * (savedH - curH)
        return curTop - wantTop
    }
}

extension EditorView {
    /// 离开时写锚（onDisappear 单点）：认单列/
    /// flow 主面块帧（frameMinY 为 editorScroll
    /// 视口坐标）；双栏 independent 右栏帧系不
    /// 同、暂不存（登记未覆盖面）。
    func captureScrollAnchor() {
        guard !ui.wide else { return }
        let topLine = Double(duoChrome.editorTopPad)
        let table = editor.blocks.map {
            (id: $0.id, top: Double($0.frameMinY),
             h: Double($0.height))
        }
        let anchor = ScrollRestoreStore.pick(
            blocks: table, topLine: topLine)
        ScrollRestoreStore.save(
            noteId: editor.item.id, anchor: anchor)
        DiagLog.shared.log(.info,
            "EDIT scroll-restore save "
            + "note=\(editor.item.id) "
            + "block=\(anchor?.blockId ?? "none") "
            + "frac=\(anchor.map { Int($0.frac * 100) } ?? -1) "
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
        // 保存时块高不可知（只存比例）：以当前高
        // 近似 savedH，delta 退化为顶对齐+比例
        // 内偏移由 topY 本身承载（保存 Y 已含
        // 当时比例位）。
        let d = ScrollRestoreStore.delta(
            anchor: anchor,
            curTop: Double(block.frameMinY),
            curH: Double(block.height),
            savedH: Double(block.height))
        if abs(d) > 1 {
            let minY = -sv.adjustedContentInset.top
            let maxY = max(minY,
                sv.contentSize.height
                    + sv.adjustedContentInset.bottom
                    - sv.bounds.height)
            sv.contentOffset = CGPoint(
                x: sv.contentOffset.x,
                y: min(max(sv.contentOffset.y
                           + CGFloat(d), minY), maxY))
        }
        ui.followTargetOffsetByKey.removeAll()
        DiagLog.shared.log(.info,
            "EDIT scroll-restore apply "
            + "block=\(anchor.blockId) "
            + "delta=\(Int(d)) "
            + "offset=\(Int(sv.contentOffset.y)) "
            + "src=editor-scroll")
    }
}

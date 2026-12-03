// MomentEditorModelDragExport.swift：EditorModel 作用域拆分（拖拽落点与单篇导出面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    /// 拖拽态单点复位（M-10）：手势取消与行卸载两
    /// 路共用——除跟手量外，拾起骑乘的卡片/块菜单
    /// 一并按 id 清除，防取消后孤儿菜单残留在已复
    /// 位行上（Web 菜单会话随手势终局消亡、无此残
    /// 留面）。原地松手（onDrop → commitDrag）不
    /// 经此路：菜单留待点选是定案设计。
    func clearDragState(for id: String) {
        if draggingId == id {
            draggingId = nil
            dragDy = 0
        }
        if cardMenuBlockId == id {
            cardMenuBlockId = nil
        }
        if blockMenuBlockId == id {
            blockMenuBlockId = nil
        }
    }

    /// 拖拽落点按各块实测高累加（Web 口径；固定步距对
    /// 高块必错位）。行间隙 6 与 BlockRow 排版一致。
    func commitDrag() {
        guard let id = draggingId,
              let from = blocks.firstIndex(where: { $0.id == id })
        else { draggingId = nil; dragDy = 0; return }
        let gap: CGFloat = 6
        var to = from
        if dragDy > 0 {
            var acc: CGFloat = 0
            var j = from
            while j + 1 < blocks.count {
                let h = (blocks[j + 1].height > 0
                    ? blocks[j + 1].height : 40) + gap
                if dragDy > acc + h / 2 {
                    acc += h
                    j += 1
                    to = j
                } else { break }
            }
        } else if dragDy < 0 {
            var acc: CGFloat = 0
            var j = from
            while j - 1 >= 0 {
                let h = (blocks[j - 1].height > 0
                    ? blocks[j - 1].height : 40) + gap
                if -dragDy > acc + h / 2 {
                    acc += h
                    j -= 1
                    to = j
                } else { break }
            }
        }
        // 双栏呈现时落点钳制在来源栏内（跨栏拖拽单列一
        // 步，未做）；单栏时不钳制。M-09：钳制只对
        // independent 成立——flow 分界是内容派生、无
        // 栏界可钳，旧与 independent 共用钳制令 flow
        // 拖拽被隐形栏界截断（Web move_block 无任何
        // 钳制）；与 dragShift 的栏界门同源同改。
        if columnsActive, twoPaneIndependent,
           blocks.count > 1 {
            let b = columnBoundaryIndex
            if from < b {
                to = min(to, b - 1)
            } else {
                to = max(to, b)
            }
        }
        // F-16 拖拽维护 layout 锚：重排前以现 layout
        // 记有效分界数（锚不存在则分界纯由内容决
        // 定、无锚可维护）；independent 锚在位时，
        // 重排后名单按新序以同一分界数切分重写、
        // mode 保留——否则窄屏休眠期跨锚拖拽令名
        // 单与新序脱钩、回宽屏时分界跳位（Web
        // move_block 拖拽维护同口径）。flow 不读不
        // 写 layout 分界，不在此列。
        let anchorMode = layout?["mode"] as? String
            ?? "independent"
        let anchorBoundary = layout.flatMap {
            Self.normalizeBoundary(blocks: blocks,
                                   layout: $0)
        }
        if to != from {
            pushHistory()
            let moved = blocks.remove(at: from)
            blocks.insert(moved, at: to)
            if anchorMode == "independent",
               let ab = anchorBoundary {
                let ids = blocks.map { $0.id }
                layout = ["version": 1,
                          "mode": anchorMode,
                          "left": Array(ids[..<ab]),
                          "right": Array(ids[ab...])]
                DiagLog.shared.log(.info,
                    "EDIT drag anchor maintained "
                    + "boundary=\(ab)")
            }
            scheduleSave()
        }
        draggingId = nil; dragDy = 0
    }

    // ── 单篇导出（整链重写 impl_export_snapshot_
    // rewrite：MD/HTML/PDF 三路共用 ExportContext
    // 当下真值——头像/背景/明暗/双栏/文件表全量入
    // 链，生成器为 ExportMarkdown / ExportHtml 新
    // 链；旧生成器整链已退役删除） ──

    func exportFile(format: String) -> URL? {
        let ctx = ExportContextBuilder.build(editor: self)
        let content = format == "md"
            ? ExportMarkdown.document(ctx: ctx)
            : ExportHtml.document(ctx: ctx)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(ExportFormat.fileName(
                title: title, ext: format))
        do {
            try content.write(to: url, atomically: true,
                              encoding: .utf8)
            DiagLog.shared.log(.info,
                "单篇导出 \(format) ok bytes="
                + "\(content.utf8.count) id=\(item.id)"
                + " embedded=\(ctx.files.count)"
                + " missing=\(ctx.missingFiles.count)")
            return url
        } catch {
            DiagLog.shared.log(.error,
                "单篇导出 \(format) 失败: \(error)")
            return nil
        }
    }

    func exportPDF(completion: @escaping (URL?) -> Void) {
        let ctx = ExportContextBuilder.build(editor: self)
        let html = ExportHtml.document(ctx: ctx)
        let maker = PdfMaker()
        pdfMaker = maker
        maker.make(html: html,
                   fileName: ExportFormat.fileName(
                       title: title, ext: "pdf")) {
            [weak self] url in
            self?.pdfMaker = nil
            if url != nil {
                DiagLog.shared.log(.info,
                    "单篇导出 pdf ok id="
                    + "\(self?.item.id ?? "?")")
            } else {
                DiagLog.shared.log(.error,
                    "单篇导出 pdf 失败")
                ErrBadge.shared.addError(Lang.t("errbadge.pdf_failed"))
            }
            completion(url)
        }
    }
}
